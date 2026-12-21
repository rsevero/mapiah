// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th_test_aux.dart';

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();
  final MPLocator mpLocator = MPLocator();

  group('Escape in single-line edit mode', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
    });

    tearDown(() {
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    Future<(TH2FileEditController, THLine)> enterSingleLineEdit({
      required bool selectEndPoint,
    }) async {
      final TH2FileParser parser = TH2FileParser();
      final String path = THTestAux.testPath(
        '2026-03-18-002-two_scraps_with_point_line_area.th2',
      );
      final (_, isSuccessful, errors) = await parser.parse(
        path,
        forceNewController: true,
      );

      expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');

      final TH2FileEditController controller = mpLocator.mpGeneralController
          .getTH2FileEditController(filename: path);
      final THScrap scrap = controller.th2File.getScraps().first;

      controller.setActiveScrap(scrap.mpID);

      final THLine line = scrap.getLines(controller.th2File).first;

      controller.selectionController.setSelectedElements(<THElement>[line]);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );

      if (selectEndPoint) {
        controller.selectionController.setSelectedEndPoints(<THLineSegment>[
          line.getLineSegments(controller.th2File).first,
        ]);
      }

      expect(
        controller.stateController.state.type,
        MPTH2FileEditStateType.editSingleLine,
      );

      return (controller, line);
    }

    void pressEscape(TH2FileEditController controller) {
      controller.stateController.onKeyDownEvent(
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.escape,
          logicalKey: LogicalKeyboardKey.escape,
          timeStamp: Duration.zero,
        ),
      );
    }

    void expectLineStillSelected(
      TH2FileEditController controller,
      THLine line,
    ) {
      expect(
        controller.stateController.state.type,
        MPTH2FileEditStateType.selectNonEmptySelection,
      );
      expect(controller.selectionController.isSingleLineSelected(), isTrue);
      expect(
        controller.selectionController.mpSelectedElementsLogical.keys,
        contains(line.mpID),
      );
      expect(
        controller.selectionController.selectedEndControlPoints.isEmpty,
        isTrue,
      );
    }

    test('with no line point selected', () async {
      final (TH2FileEditController controller, THLine line) =
          await enterSingleLineEdit(selectEndPoint: false);

      pressEscape(controller);

      expectLineStillSelected(controller, line);
    });

    test(
      'with a line point selected, deselects the line points first',
      () async {
        final (TH2FileEditController controller, THLine line) =
            await enterSingleLineEdit(selectEndPoint: true);

        pressEscape(controller);

        expect(
          controller.stateController.state.type,
          MPTH2FileEditStateType.editSingleLine,
        );
        expect(controller.selectionController.isSingleLineSelected(), isTrue);
        expect(
          controller.selectionController.selectedEndControlPoints.isEmpty,
          isTrue,
        );

        pressEscape(controller);

        expectLineStillSelected(controller, line);
      },
    );

    test('after leaving line edit, Escape deselects all', () async {
      final (TH2FileEditController controller, THLine line) =
          await enterSingleLineEdit(selectEndPoint: false);

      pressEscape(controller);
      expectLineStillSelected(controller, line);

      pressEscape(controller);

      expect(
        controller.stateController.state.type,
        MPTH2FileEditStateType.selectEmptySelection,
      );
      expect(
        controller.selectionController.mpSelectedElementsLogical.isEmpty,
        isTrue,
      );
    });
  });
}
