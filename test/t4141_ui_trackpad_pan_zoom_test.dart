// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

const double _tolerance = 1e-6;

/// The pan the platform's embedder reports when the fingers move by
/// [fingers]: for Linux's, see [mpLinuxTrackpadPanDeltaCorrection].
Offset _reportedPan(Offset fingers) =>
    (defaultTargetPlatform == TargetPlatform.linux)
    ? fingers / mpLinuxTrackpadPanDeltaCorrection
    : fingers;

/// The platforms where a pinch can pan too: on Windows, an update that
/// changes the finger distance doesn't pan (see
/// `TH2FileEditController.updateTrackpadPanZoom`).
const TargetPlatformVariant _pinchPans = TargetPlatformVariant(<TargetPlatform>{
  TargetPlatform.linux,
  TargetPlatform.macOS,
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final String testFilename = THTestAux.testPath('2025-10-07-002-point.th2');
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(filename: testFilename);

    await tester.runAsync(() async {
      await controller.load();
    });

    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    controller.zoomOneToOne();
    await tester.pump();

    return controller;
  }

  Finder listenerFinder(TH2FileEditController controller) {
    return find.byKey(ValueKey('MPListenerWidget|${controller.th2FileMPID}'));
  }

  /// A pointer position on the canvas, in global coordinates.
  Offset globalPointer(WidgetTester tester, TH2FileEditController controller) {
    return tester.getTopLeft(listenerFinder(controller)) +
        const Offset(400, 300);
  }

  /// [globalPointer] in the listener's local coordinates, the screen
  /// coordinates of the canvas transform.
  Offset localPointer(WidgetTester tester, TH2FileEditController controller) {
    return globalPointer(tester, controller) -
        tester.getTopLeft(listenerFinder(controller));
  }

  /// Sends a trackpad pan/zoom gesture made of one update per entry of
  /// [steps], each with the cumulative pan and scale since the start.
  Future<void> sendGesture(
    WidgetTester tester,
    TH2FileEditController controller,
    List<({Offset pan, double scale})> steps, {
    Offset? globalLocation,
  }) async {
    final Offset location = globalLocation ?? globalPointer(tester, controller);
    final TestPointer trackpad = TestPointer(1, PointerDeviceKind.trackpad);

    await tester.sendEventToBinding(trackpad.panZoomStart(location));
    await tester.pump();
    for (final ({Offset pan, double scale}) step in steps) {
      await tester.sendEventToBinding(
        trackpad.panZoomUpdate(location, pan: step.pan, scale: step.scale),
      );
      await tester.pump();
    }
    await tester.sendEventToBinding(trackpad.panZoomEnd());
    await tester.pump();
  }

  void expectOffsetClose(Offset actual, Offset expected) {
    expect(actual.dx, closeTo(expected.dx, _tolerance));
    expect(actual.dy, closeTo(expected.dy, _tolerance));
  }

  group('UI: trackpad two-finger pan and pinch zoom', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    testWidgets('a two-finger drag pans the drawing with the fingers', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset pan = Offset(40, -25);

      await sendGesture(tester, controller, [
        (pan: _reportedPan(const Offset(20, -10)), scale: 1.0),
        (pan: _reportedPan(pan), scale: 1.0),
      ]);

      expect(controller.canvasScale, initialScale);
      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer + pan),
        canvasUnderPointer,
      );
    });

    /// The canvas point in the middle of the canvas, the drawing area.
    Offset canvasCenter(TH2FileEditController controller) {
      return Offset(controller.canvasCenterX, controller.canvasCenterY);
    }

    testWidgets(
      'spreading the fingers zooms in around the middle of the canvas',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset initialCenter = canvasCenter(controller);

        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: Offset.zero, scale: 2.2),
        ]);

        expect(controller.canvasScale, closeTo(initialScale * 2, _tolerance));
        expectOffsetClose(canvasCenter(controller), initialCenter);
      },
    );

    testWidgets(
      'bringing the fingers together zooms out around the middle of the '
      'canvas',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset initialCenter = canvasCenter(controller);

        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 0.9),
          (pan: Offset.zero, scale: 0.45),
        ]);

        expect(controller.canvasScale, closeTo(initialScale / 2, _tolerance));
        expectOffsetClose(canvasCenter(controller), initialCenter);
      },
    );

    testWidgets('small finger distance changes pan without zooming', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset pan = Offset(-30, 15);

      await sendGesture(tester, controller, [
        (pan: _reportedPan(const Offset(-10, 5)), scale: 1.03),
        (pan: _reportedPan(const Offset(-20, 10)), scale: 0.98),
        (pan: _reportedPan(pan), scale: 1.04),
      ]);

      expect(controller.canvasScale, initialScale);
      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer + pan),
        canvasUnderPointer,
      );
    }, variant: _pinchPans);

    testWidgets('crossing the zoom threshold does not make the zoom jump', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;

      await sendGesture(tester, controller, [
        (pan: Offset.zero, scale: 1.04),
        (pan: Offset.zero, scale: 1.06),
      ]);

      expect(controller.canvasScale, initialScale);

      await sendGesture(tester, controller, [
        (pan: Offset.zero, scale: 1.06),
        (pan: Offset.zero, scale: 1.06 * 1.5),
      ]);

      expect(controller.canvasScale, closeTo(initialScale * 1.5, _tolerance));
    });

    /// Windows' DirectManipulation reports, as the gesture's pan, the
    /// translation of its own zoom around [zoomPoint] too: the pan of a
    /// pinch that doesn't move the fingers is zoomPoint * (1 - scale).
    ({Offset pan, double scale}) windowsPinchStep(
      Offset zoomPoint,
      double scale,
    ) {
      return (pan: zoomPoint * (1 - scale), scale: scale);
    }

    testWidgets(
      'on Windows, a pinch zooms around the middle of the canvas despite the '
      'zoom translation in the pan',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset initialCenter = canvasCenter(controller);
        const Offset zoomPoint = Offset(900, 500);

        await sendGesture(tester, controller, [
          windowsPinchStep(zoomPoint, 1.03),
          windowsPinchStep(zoomPoint, 1.1),
          windowsPinchStep(zoomPoint, 1.65),
          windowsPinchStep(zoomPoint, 2.2),
        ]);

        expect(controller.canvasScale, closeTo(initialScale * 2, _tolerance));
        expectOffsetClose(canvasCenter(controller), initialCenter);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'on Windows, a two-finger drag still pans the drawing with the fingers',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset pointer = localPointer(tester, controller);
        final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
          pointer,
        );
        const Offset pan = Offset(40, -25);

        await sendGesture(tester, controller, [
          (pan: const Offset(20, -10), scale: 1.0),
          (pan: pan, scale: 1.0),
        ]);

        expect(controller.canvasScale, initialScale);
        expectOffsetClose(
          controller.offsetScreenToCanvas(pointer + pan),
          canvasUnderPointer,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    /// Selects the file's first point, in the non-empty selection state,
    /// and returns the canvas point in the middle of the selection, where
    /// the zoom buttons center the view.
    Future<Offset> selectFirstPoint(
      WidgetTester tester,
      TH2FileEditController controller,
    ) async {
      final THElement point = controller.th2File.getPoints().first;

      controller.selectionController.addSelectedElement(point);
      controller.stateController.setState(
        MPTH2FileEditStateType.selectNonEmptySelection,
      );
      await tester.pump();

      final double scale = controller.canvasScale;

      controller.zoomOneToOne();

      final Offset selectionCenter = canvasCenter(controller);

      controller.setCanvasScale(scale);

      /// Away from the middle of the canvas, where the pinch would zoom
      /// without a selection.
      controller.moveCanvasByScreenDelta(const Offset(150, -90));
      await tester.pump();

      return selectionCenter;
    }

    testWidgets(
      'with a selection, a pinch zooms around the selection without moving '
      'it',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final Offset selectionCenter = await selectFirstPoint(
          tester,
          controller,
        );
        final double initialScale = controller.canvasScale;
        final Offset selectionOnScreen = controller.offsetCanvasToScreen(
          selectionCenter,
        );

        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: Offset.zero, scale: 3.3),
        ]);

        expect(controller.canvasScale, closeTo(initialScale * 3, _tolerance));
        expectOffsetClose(
          controller.offsetCanvasToScreen(selectionCenter),
          selectionOnScreen,
        );
      },
    );

    testWidgets(
      'with a selection, a pinch that also pans moves the selection with '
      'the fingers',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final Offset selectionCenter = await selectFirstPoint(
          tester,
          controller,
        );
        final double initialScale = controller.canvasScale;
        final Offset selectionOnScreen = controller.offsetCanvasToScreen(
          selectionCenter,
        );
        const Offset pan = Offset(60, 40);

        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: _reportedPan(const Offset(30, 20)), scale: 1.65),
          (pan: _reportedPan(pan), scale: 2.2),
        ]);

        expect(controller.canvasScale, closeTo(initialScale * 2, _tolerance));
        expectOffsetClose(
          controller.offsetCanvasToScreen(selectionCenter),
          selectionOnScreen + pan,
        );
      },
      variant: _pinchPans,
    );

    testWidgets('with a selection, a two-finger drag still pans', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      await selectFirstPoint(tester, controller);

      final double initialScale = controller.canvasScale;
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset pan = Offset(40, -25);

      await sendGesture(tester, controller, [
        (pan: _reportedPan(const Offset(20, -10)), scale: 1.0),
        (pan: _reportedPan(pan), scale: 1.0),
      ]);

      expect(controller.canvasScale, initialScale);
      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer + pan),
        canvasUnderPointer,
      );
    });

    testWidgets(
      'a pinch ignores the mouse pointer and the position the event reports',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset initialCenter = canvasCenter(controller);

        /// Linux's GTK embedder reports the position of the last click as
        /// the position of a pinch, not where the pointer is.
        final Offset staleClickGlobal =
            tester.getTopLeft(listenerFinder(controller)) +
            const Offset(100, 80);
        final TestGesture mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );

        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: globalPointer(tester, controller));
        await mouse.moveTo(globalPointer(tester, controller));
        await tester.pump();

        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: Offset.zero, scale: 2.2),
        ], globalLocation: staleClickGlobal);

        expect(controller.canvasScale, closeTo(initialScale * 2, _tolerance));
        expectOffsetClose(canvasCenter(controller), initialCenter);
      },
    );

    /// A position outside the canvas, in global coordinates: the top left
    /// corner of the window, on the page's top bar.
    Offset globalOutsideCanvas(
      WidgetTester tester,
      TH2FileEditController controller,
    ) {
      const Offset outside = Offset(5, 5);

      expect(
        tester.getRect(listenerFinder(controller)).contains(outside),
        false,
      );

      return outside;
    }

    /// Adds a mouse pointer hovering at [globalPosition].
    Future<TestGesture> hoverMouse(
      WidgetTester tester,
      Offset globalPosition,
    ) async {
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );

      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: globalPosition);
      await mouse.moveTo(globalPosition);
      await tester.pump();

      return mouse;
    }

    testWidgets(
      'a pinch reported outside the canvas zooms while the mouse pointer '
      'hovers over it',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset initialCenter = canvasCenter(controller);

        /// Linux's GTK embedder reports a pinch at the last click's
        /// position, here a click on the top bar.
        await hoverMouse(tester, globalPointer(tester, controller));
        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: Offset.zero, scale: 2.2),
        ], globalLocation: globalOutsideCanvas(tester, controller));

        expect(controller.canvasScale, closeTo(initialScale * 2, _tolerance));
        expectOffsetClose(canvasCenter(controller), initialCenter);
      },
    );

    testWidgets(
      'a pinch outside the canvas does nothing while the mouse pointer is '
      'outside it too',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset outside = globalOutsideCanvas(tester, controller);

        final TestGesture mouse = await hoverMouse(
          tester,
          globalPointer(tester, controller),
        );

        await mouse.moveTo(outside);
        await tester.pump();
        await sendGesture(tester, controller, [
          (pan: const Offset(10, 10), scale: 1.1),
          (pan: const Offset(20, 20), scale: 2.2),
        ], globalLocation: outside);

        expect(controller.canvasScale, initialScale);
      },
    );

    testWidgets(
      'a pinch reported over the canvas does nothing after the mouse pointer '
      'left it',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset canvasSpot = globalPointer(tester, controller);
        final TestGesture mouse = await hoverMouse(tester, canvasSpot);

        await mouse.moveTo(globalOutsideCanvas(tester, controller));
        await tester.pump();

        /// Linux's GTK embedder reports the pinch at the last click, here an
        /// earlier click on the canvas.
        await sendGesture(tester, controller, [
          (pan: Offset.zero, scale: 1.1),
          (pan: Offset.zero, scale: 2.2),
        ], globalLocation: canvasSpot);

        expect(controller.canvasScale, initialScale);
      },
    );

    testWidgets('a trackpad scroll event pans instead of zooming', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset scrollDelta = Offset(12, 30);

      await tester.sendEventToBinding(
        PointerScrollEvent(
          kind: PointerDeviceKind.trackpad,
          position: globalPointer(tester, controller),
          scrollDelta: _reportedPan(scrollDelta),
        ),
      );
      await tester.pump();

      expect(controller.canvasScale, initialScale);
      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer - scrollDelta),
        canvasUnderPointer,
      );
    });

    testWidgets(
      'on Linux, a two-finger drag pans the drawing as far as the fingers '
      'moved, undoing the embedder mouse wheel scale',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;
        final Offset pointer = localPointer(tester, controller);
        final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
          pointer,
        );
        const Offset pan = Offset(106, -53);

        await sendGesture(tester, controller, [
          (pan: const Offset(53, -26.5), scale: 1.0),
          (pan: pan, scale: 1.0),
        ]);

        expect(controller.canvasScale, initialScale);
        expectOffsetClose(
          controller.offsetScreenToCanvas(
            pointer + pan * mpLinuxTrackpadPanDeltaCorrection,
          ),
          canvasUnderPointer,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );

    testWidgets('the two-finger drag speed setting scales the drag', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setDouble(
        MPSettingID.TH2Edit_TwoFingerDragSpeed,
        2.0,
      );
      addTearDown(() {
        mpLocator.mpSettingsController.resetDouble(
          MPSettingID.TH2Edit_TwoFingerDragSpeed,
        );
      });

      final TH2FileEditController controller = await openFile(tester);
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset pan = Offset(40, -25);

      await sendGesture(tester, controller, [
        (pan: _reportedPan(const Offset(20, -10)), scale: 1.0),
        (pan: _reportedPan(pan), scale: 1.0),
      ]);

      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer + pan * 2.0),
        canvasUnderPointer,
      );
    });

    testWidgets('the two-finger drag speed setting scales the momentum', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setDouble(
        MPSettingID.TH2Edit_TwoFingerDragSpeed,
        0.5,
      );
      addTearDown(() {
        mpLocator.mpSettingsController.resetDouble(
          MPSettingID.TH2Edit_TwoFingerDragSpeed,
        );
      });

      final TH2FileEditController controller = await openFile(tester);
      final Offset pointer = localPointer(tester, controller);
      final Offset canvasUnderPointer = controller.offsetScreenToCanvas(
        pointer,
      );
      const Offset scrollDelta = Offset(12, 30);

      await tester.sendEventToBinding(
        PointerScrollEvent(
          kind: PointerDeviceKind.trackpad,
          position: globalPointer(tester, controller),
          scrollDelta: _reportedPan(scrollDelta),
        ),
      );
      await tester.pump();

      expectOffsetClose(
        controller.offsetScreenToCanvas(pointer - scrollDelta * 0.5),
        canvasUnderPointer,
      );
    });

    testWidgets('a two-finger drag speed out of range is clamped', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setDouble(
        MPSettingID.TH2Edit_TwoFingerDragSpeed,
        -3.0,
      );
      addTearDown(() {
        mpLocator.mpSettingsController.resetDouble(
          MPSettingID.TH2Edit_TwoFingerDragSpeed,
        );
      });

      expect(
        mpLocator.mpSettingsController.twoFingerDragSpeed,
        mpTwoFingerDragSpeedMin,
      );
    });

    testWidgets('a mouse wheel scroll event still zooms', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;

      await tester.sendEventToBinding(
        PointerScrollEvent(
          kind: PointerDeviceKind.mouse,
          position: globalPointer(tester, controller),
          scrollDelta: const Offset(0, -20),
        ),
      );
      await tester.pump();

      expect(controller.canvasScale, greaterThan(initialScale));
    });
  });
}
