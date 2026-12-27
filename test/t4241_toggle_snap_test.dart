// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

/// Shift+S turns all snapping off and on, and keeps the snap targets.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MPLocator mpLocator = MPLocator();
  final AppLocalizationsEn loc = AppLocalizationsEn();
  const Offset pointPosition = Offset(200, 200);
  const Offset nearPointPosition = Offset(200.5, 199.5);

  MPSettingsController settings() => mpLocator.mpSettingsController;

  setUp(() async {
    THTestAux.ensureTestEnvironment();
    mpLocator.appLocalizations = loc;
    mpLocator.mpGeneralController.reset();
    await settings().initialized;
    settings().resetBool(MPSettingID.TH2Edit_EnableSnap);
  });

  tearDown(() => settings().resetBool(MPSettingID.TH2Edit_EnableSnap));

  Future<TH2FileEditController> pumpEditor(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath(
            '2026-03-18-002-two_scraps_with_point_line_area.th2',
          ),
        );

    await tester.runAsync(() async {
      await controller.load();
    });
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
    controller.zoomOneToOne();
    controller.snapController.setSnapTargets(
      pointTarget: MPSnapPointTarget.point,
    );
    controller.snapController.setSnapPointToInactiveScraps(true);
    await tester.pumpAndSettle();

    return controller;
  }

  Future<void> pressShiftS(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
  }

  double snapButtonElevation(WidgetTester tester) => tester
      .widget<FloatingActionButton>(
        find.ancestor(
          of: find.byTooltip(loc.th2FileEditPageSnapButton),
          matching: find.byType(FloatingActionButton),
        ),
      )
      .elevation!;

  for (final MPTH2FileEditStateType stateType in <MPTH2FileEditStateType>[
    MPTH2FileEditStateType.selectEmptySelection,
    MPTH2FileEditStateType.addLine,
    MPTH2FileEditStateType.addPoint,
  ]) {
    testWidgets('Shift+S toggles snapping in ${stateType.name}', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await pumpEditor(tester);
      final TH2FileEditSnapController snapController =
          controller.snapController;

      Offset snapped() => snapController.getCanvasSnapedOffsetFromCanvasOffset(
        nearPointPosition,
      );

      controller.stateController.setState(stateType);
      await tester.pumpAndSettle();
      expect(snapped(), pointPosition);

      final double elevationOn = snapButtonElevation(tester);

      await pressShiftS(tester);
      expect(settings().isSnapEnabled, isFalse);
      expect(snapped(), nearPointPosition);
      expect(snapController.isSomeSnapTargetActive, isFalse);
      expect(snapController.snapPointTargetType, MPSnapPointTarget.point);
      expect(snapButtonElevation(tester), lessThan(elevationOn));
      expect(controller.stateController.state.type, stateType);

      await pressShiftS(tester);
      expect(settings().isSnapEnabled, isTrue);
      expect(snapped(), pointPosition);
      expect(snapButtonElevation(tester), elevationOn);
    });
  }

  testWidgets('the snap options show and change whether snapping is on', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await pumpEditor(tester);

    controller.overlayWindowController.setShowOverlayWindow(
      MPWindowType.snapTargets,
      true,
    );
    await tester.pumpAndSettle();

    final Finder checkbox = find.widgetWithText(
      CheckboxListTile,
      MPShortcut.toggleSnap.tooltip(loc.mpSettingsSettingTH2EditEnableSnap),
    );

    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);

    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(settings().isSnapEnabled, isFalse);
    expect(tester.widget<CheckboxListTile>(checkbox).value, isFalse);

    await pressShiftS(tester);
    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
  });
}
