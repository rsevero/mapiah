// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  group('UI: area border selection shortcuts', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    tearDown(() {
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    /// Opens an area with two border lines, and gives where both of them are
    /// clicked alone.
    Future<
      ({
        TH2FileEditController controller,
        int areaMPID,
        List<int> lineMPIDs,
        Offset position,
      })
    >
    openArea(WidgetTester tester) async {
      await _configureTestSurface(tester);

      final ({TH2File th2File, TH2FileEditController th2Controller}) editor =
          await _pumpExistingEditor(
            tester,
            mpLocator,
            filename: '2025-10-14-001-area_with_2_lines.th2',
          );
      final THArea area = editor.th2File.getAreas().first;
      final List<int> lineMPIDs = area.getLineMPIDs(editor.th2File);

      return (
        controller: editor.th2Controller,
        areaMPID: area.mpID,
        lineMPIDs: lineMPIDs,
        position: _getLineClickPosition(
          line: editor.th2File.lineByMPID(lineMPIDs.last),
          th2File: editor.th2File,
          th2Controller: editor.th2Controller,
        ),
      );
    }

    Set<int> clickedAt(TH2FileEditController controller, Offset position) =>
        controller.selectionController
            .getSelectableElementsClickedWithoutDialog(
              screenCoordinates: position,
              selectionType: THSelectionType.pla,
            )
            .keys
            .toSet();

    for (final bool withMainModifier in <bool>[false, true]) {
      testWidgets(
        '${withMainModifier ? 'the main modifier+' : ''}Shift-click goes '
        'through the area, its border lines and each one of them',
        (WidgetTester tester) async {
          final (
            :TH2FileEditController controller,
            :int areaMPID,
            :List<int> lineMPIDs,
            :Offset position,
          ) = await openArea(
            tester,
          );

          MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
            LogicalKeyboardKey.shiftLeft,
            if (withMainModifier) MPShortcutTestAux.mainModifier,
          };

          for (final Set<int> expected in <Set<int>>[
            <int>{areaMPID},
            lineMPIDs.toSet(),
            for (final int lineMPID in lineMPIDs) <int>{lineMPID},
            <int>{areaMPID},
          ]) {
            expect(clickedAt(controller, position), expected);
          }
        },
        variant: TargetPlatformVariant.desktop(),
      );
    }

    testWidgets(
      'without Shift, or with Alt, a click finds the area and the line',
      (WidgetTester tester) async {
        final (
          :TH2FileEditController controller,
          :int areaMPID,
          :List<int> lineMPIDs,
          :Offset position,
        ) = await openArea(
          tester,
        );

        for (final Set<LogicalKeyboardKey> keys in <Set<LogicalKeyboardKey>>[
          <LogicalKeyboardKey>{},
          <LogicalKeyboardKey>{MPShortcutTestAux.mainModifier},
          <LogicalKeyboardKey>{
            MPShortcutTestAux.mainModifier,
            LogicalKeyboardKey.altLeft,
          },
        ]) {
          MPInteractionAux.debugPressedKeysOverride = keys;
          expect(
            clickedAt(controller, position),
            containsAll(<int>[areaMPID, lineMPIDs.last]),
          );
        }
      },
      variant: TargetPlatformVariant.desktop(),
    );
  });
}

Future<void> _configureTestSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<({TH2File th2File, TH2FileEditController th2Controller})>
_pumpExistingEditor(
  WidgetTester tester,
  MPLocator mpLocator, {
  required String filename,
}) async {
  final TH2FileEditController th2Controller = mpLocator.mpGeneralController
      .getTH2FileEditController(filename: THTestAux.testPath(filename));

  await tester.runAsync(() async {
    await th2Controller.load();
  });

  final TH2File th2File = th2Controller.th2File;

  await tester.pumpWidget(
    buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
  );
  await tester.pumpAndSettle();

  th2Controller.zoomOneToOne();
  th2Controller.setActiveScrap(th2File.getScraps().first.mpID);
  await tester.pumpAndSettle();

  return (th2File: th2File, th2Controller: th2Controller);
}

Offset _getLineClickPosition({
  required THLine line,
  required TH2File th2File,
  required TH2FileEditController th2Controller,
}) {
  final List<THLineSegment> lineSegments = line.getLineSegments(th2File);
  final THLineSegment firstLineSegment = lineSegments.first;
  final Offset canvasPosition = firstLineSegment.endPoint.coordinates;

  return th2Controller.offsetCanvasToScreen(canvasPosition);
}
