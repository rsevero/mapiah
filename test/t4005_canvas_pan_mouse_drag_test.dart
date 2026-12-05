// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_pan_mouse_button.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';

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

  group('canvas panning by mouse drag', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      MPTextToUser.initialize();
      mpLocator.mpGeneralController.reset();
      addTearDown(
        () => mpLocator.mpSettingsController.resetEnum(
          MPSettingID.TH2Edit_PanMouseButton,
        ),
      );
    });

    Future<TH2FileEditController> pumpCanvas(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final TH2FileEditController th2Controller = mpLocator
          .mpGeneralController
          .getTH2FileEditController(
            filename: './test/auxiliary/2026-02-17-001-slope_straight_line.th2',
          );

      await tester.runAsync(() async {
        await th2Controller.load();
      });

      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
      );
      await tester.pump();

      th2Controller.zoomToFit(zoomFitToType: MPZoomToFitType.file);
      th2Controller.stateController.setState(
        MPTH2FileEditStateType.selectEmptySelection,
      );
      await tester.pump();

      return th2Controller;
    }

    Future<void> drag(
      WidgetTester tester,
      TH2FileEditController th2Controller,
      int buttons,
    ) async {
      final Finder listenerFinder = find.byKey(
        ValueKey('MPListenerWidget|${th2Controller.th2FileMPID}'),
      );

      expect(listenerFinder, findsOneWidget);

      final Offset start = tester.getCenter(listenerFinder);
      final TestPointer mouse = TestPointer(1, PointerDeviceKind.mouse);

      await tester.sendEventToBinding(mouse.down(start, buttons: buttons));
      await tester.pump();
      for (int i = 1; i <= 10; i++) {
        await tester.sendEventToBinding(
          mouse.move(start + Offset(10.0 * i, 0), buttons: buttons),
        );
        await tester.pump();
      }
      await tester.sendEventToBinding(mouse.up());
      await tester.pumpAndSettle();
    }

    Finder optionsWindowFinder() => find.byWidgetPredicate((widget) {
      final Key? k = widget.key;

      return (k is ValueKey) &&
          (k.value is String) &&
          (k.value as String).startsWith('MPOptionsEditWidget|');
    }, description: 'ValueKey starts with MPOptionsEditWidget|');

    void expectPannedRight(
      TH2FileEditController th2Controller,
      Offset canvasAtScreenOriginBefore,
    ) {
      final Offset canvasAtScreenOriginAfter = th2Controller
          .offsetScreenToCanvas(Offset.zero);
      final double expectedDelta = th2Controller.scaleScreenToCanvas(100.0);

      expect(
        canvasAtScreenOriginAfter.dx,
        closeTo(canvasAtScreenOriginBefore.dx - expectedDelta, 1e-6),
      );
      expect(
        canvasAtScreenOriginAfter.dy,
        closeTo(canvasAtScreenOriginBefore.dy, 1e-6),
      );
    }

    testWidgets('middle button drag pans the canvas when set to pan', (
      tester,
    ) async {
      mpLocator.mpSettingsController.setEnum(
        MPSettingID.TH2Edit_PanMouseButton,
        MPPanMouseButton.middle,
      );

      final TH2FileEditController th2Controller = await pumpCanvas(tester);
      final Offset before = th2Controller.offsetScreenToCanvas(Offset.zero);

      await drag(tester, th2Controller, kMiddleMouseButton);

      expectPannedRight(th2Controller, before);
      expect(optionsWindowFinder(), findsNothing);
    });

    testWidgets('middle button drag does not pan the canvas by default', (
      tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpCanvas(tester);
      final Offset before = th2Controller.offsetScreenToCanvas(Offset.zero);

      await drag(tester, th2Controller, kMiddleMouseButton);

      expect(th2Controller.offsetScreenToCanvas(Offset.zero), before);
    });

    testWidgets(
      'right button drag pans the canvas without opening the options window',
      (tester) async {
        final TH2FileEditController th2Controller = await pumpCanvas(tester);
        final Offset before = th2Controller.offsetScreenToCanvas(Offset.zero);

        await drag(tester, th2Controller, kSecondaryMouseButton);

        expectPannedRight(th2Controller, before);
        expect(optionsWindowFinder(), findsNothing);
      },
    );
  });
}
