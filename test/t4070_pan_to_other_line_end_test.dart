// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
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

  /// Line "blaus" in this file starts at (2736.2, -808.5) and ends at
  /// (2264.5, -205.7): about 765 units apart.
  const String filename = '2025-10-04-001-area_and_line.th2';
  const Size screenSize = Size(400, 300);
  const Offset screenCenter = Offset(200, 150);
  const double tolerance = 0.001;

  group('pan to other line end', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    tearDown(() {
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    Future<TH2FileEditController> loadController() async {
      final TH2FileParser parser = TH2FileParser();
      final String path = THTestAux.testPath(filename);
      final (_, isSuccessful, errors) = await parser.parse(
        path,
        forceNewController: true,
      );

      expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');

      final TH2FileEditController controller = mpLocator.mpGeneralController
          .getTH2FileEditController(filename: path);

      controller.setActiveScrap(controller.th2File.getScraps().first.mpID);
      controller.updateScreenSize(screenSize);
      controller.zoomOneToOne();

      return controller;
    }

    THLine getLine(TH2FileEditController controller, String thID) {
      return controller.th2File.elementByTHID(thID) as THLine;
    }

    Offset lineStart(TH2FileEditController controller, THLine line) {
      return line
          .getLineSegments(controller.th2File)
          .first
          .endPoint
          .coordinates;
    }

    Offset lineEnd(TH2FileEditController controller, THLine line) {
      return line.getLineSegments(controller.th2File).last.endPoint.coordinates;
    }

    void selectInState(
      TH2FileEditController controller,
      List<THElement> elements,
      MPTH2FileEditStateType stateType,
    ) {
      controller.selectionController.setSelectedElements(elements);
      controller.stateController.setState(stateType);
    }

    void pressE(TH2FileEditController controller) {
      controller.stateController.onKeyDownEvent(
        KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.keyE,
          logicalKey: LogicalKeyboardKey.keyE,
          timeStamp: Duration.zero,
        ),
      );
    }

    void expectOnScreenAt(
      TH2FileEditController controller,
      Offset canvasPoint,
      Offset expectedScreenPoint,
    ) {
      final Offset screenPoint = controller.offsetCanvasToScreen(canvasPoint);

      expect(screenPoint.dx, closeTo(expectedScreenPoint.dx, tolerance));
      expect(screenPoint.dy, closeTo(expectedScreenPoint.dy, tolerance));
    }

    for (final MPTH2FileEditStateType stateType in <MPTH2FileEditStateType>[
      MPTH2FileEditStateType.selectNonEmptySelection,
      MPTH2FileEditStateType.editSingleLine,
    ]) {
      test('$stateType: start visible centers end, then E goes back', () async {
        final TH2FileEditController controller = await loadController();
        final THLine line = getLine(controller, 'blaus');

        selectInState(controller, <THElement>[line], stateType);
        controller.centerCanvasOn(lineStart(controller, line));

        pressE(controller);
        expectOnScreenAt(controller, lineEnd(controller, line), screenCenter);

        pressE(controller);
        expectOnScreenAt(controller, lineStart(controller, line), screenCenter);
      });

      test('$stateType: FAB button pans like the shortcut', () async {
        final TH2FileEditController controller = await loadController();
        final THLine line = getLine(controller, 'blaus');

        selectInState(controller, <THElement>[line], stateType);
        controller.centerCanvasOn(lineEnd(controller, line));

        controller.stateController.onButtonPressed(
          MPButtonType.panToOtherLineEnd,
        );
        expectOnScreenAt(controller, lineStart(controller, line), screenCenter);
      });
    }

    test('no end visible pans to the line start', () async {
      final TH2FileEditController controller = await loadController();
      final THLine line = getLine(controller, 'blaus');

      selectInState(controller, <THElement>[
        line,
      ], MPTH2FileEditStateType.selectNonEmptySelection);
      controller.centerCanvasOn(const Offset(-50000, 50000));

      pressE(controller);
      expectOnScreenAt(controller, lineStart(controller, line), screenCenter);
    });

    test('an end inside the screen margin counts as not visible', () async {
      final TH2FileEditController controller = await loadController();
      final THLine line = getLine(controller, 'blaus');
      final Offset start = lineStart(controller, line);
      final double insideMargin = mpPanToOtherLineEndScreenMargin / 2;

      selectInState(controller, <THElement>[
        line,
      ], MPTH2FileEditStateType.selectNonEmptySelection);

      /// Puts the start [insideMargin] pixels from the left screen edge and
      /// the end further left, off screen.
      controller.centerCanvasOn(
        start + Offset(screenCenter.dx - insideMargin, 0),
      );
      expectOnScreenAt(
        controller,
        start,
        Offset(insideMargin, screenCenter.dy),
      );

      pressE(controller);
      expectOnScreenAt(controller, start, screenCenter);
    });

    test('both ends visible does nothing', () async {
      final TH2FileEditController controller = await loadController();
      final THLine line = getLine(controller, 'blaus');
      final Offset start = lineStart(controller, line);
      final Offset end = lineEnd(controller, line);
      final Offset middle = (start + end) / 2;

      selectInState(controller, <THElement>[
        line,
      ], MPTH2FileEditStateType.selectNonEmptySelection);
      controller.setCanvasScale(0.2);
      controller.centerCanvasOn(middle);

      pressE(controller);
      expectOnScreenAt(controller, middle, screenCenter);
    });

    test('two selected lines do nothing', () async {
      final TH2FileEditController controller = await loadController();
      final THLine line = getLine(controller, 'blaus');
      final THLine borderLine = getLine(controller, 'l85-3732--20');
      final Offset start = lineStart(controller, line);

      selectInState(controller, <THElement>[
        line,
        borderLine,
      ], MPTH2FileEditStateType.selectNonEmptySelection);
      controller.centerCanvasOn(start);

      pressE(controller);
      expectOnScreenAt(controller, start, screenCenter);
    });

    test('a selected area does nothing', () async {
      final TH2FileEditController controller = await loadController();
      final THLine line = getLine(controller, 'blaus');
      final THArea area = controller.th2File.getAreas().first;
      final Offset start = lineStart(controller, line);

      selectInState(controller, <THElement>[
        area,
      ], MPTH2FileEditStateType.selectNonEmptySelection);
      controller.centerCanvasOn(start);

      pressE(controller);
      expectOnScreenAt(controller, start, screenCenter);
    });
  });
}
