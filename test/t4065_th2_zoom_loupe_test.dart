// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mp_non_selected_elements_widget.dart';
import 'package:mapiah/src/widgets/mp_station_hover_tooltip_widget.dart';
import 'package:material_ui/material_ui.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  MPSettingsController settings() => mpLocator.mpSettingsController;

  void resetLoupeSettings() {
    settings().resetBool(MPSettingID.TH2Edit_ShowLoupe);
    settings().resetDouble(MPSettingID.TH2Edit_LoupeMagnification);
    settings().resetString(MPSettingID.Internal_LoupePosition);
  }

  group('loupe settings', () {
    setUp(() async {
      THTestAux.ensureTestEnvironment();
      await settings().initialized;
      resetLoupeSettings();
    });

    tearDown(resetLoupeSettings);

    test('Show loupe is on by default', () {
      expect(
        settings().getBoolWithDefault(MPSettingID.TH2Edit_ShowLoupe),
        isTrue,
      );
      expect(settings().showLoupe, isTrue);
    });

    test('the magnification is 4 by default', () {
      expect(settings().loupeMagnification, mpLoupeDefaultMagnification);
      expect(mpLoupeDefaultMagnification, 4.0);
    });

    test('the magnification is clamped to 2..10', () {
      settings().setDouble(MPSettingID.TH2Edit_LoupeMagnification, 1);
      expect(settings().loupeMagnification, mpLoupeMinMagnification);
      expect(mpLoupeMinMagnification, 2.0);

      settings().setDouble(MPSettingID.TH2Edit_LoupeMagnification, 20);
      expect(settings().loupeMagnification, mpLoupeMaxMagnification);
      expect(mpLoupeMaxMagnification, 10.0);

      settings().setDouble(MPSettingID.TH2Edit_LoupeMagnification, 6.5);
      expect(settings().loupeMagnification, 6.5);
    });
  });

  group('MPLoupeAux geometry', () {
    const Size screen = Size(1000, 600);

    test('the loupe is in the bottom left corner, above the scale bar', () {
      expect(
        MPLoupeAux.rect(screen),
        Rect.fromLTWH(
          mpLoupeMargin,
          screen.height - mpLoupeBottomMargin - mpLoupeSize,
          mpLoupeSize,
          mpLoupeSize,
        ),
      );

      final double scaleBarTop =
          screen.height - mpGraphicalScalePadding - mpLoupeScaleBarClearance;

      expect(MPLoupeAux.rect(screen).bottom, lessThanOrEqualTo(scaleBarTop));
    });

    test('positions are stored as "x,y" fractions, clamped to 0..1', () {
      expect(
        MPLoupeAux.parsePosition(
          MPLoupeAux.formatPosition(const Offset(0.25, 0.75)),
        ),
        const Offset(0.25, 0.75),
      );
      expect(MPLoupeAux.parsePosition(''), isNull);
      expect(MPLoupeAux.parsePosition('abc'), isNull);
      expect(MPLoupeAux.parsePosition('0.5'), isNull);
      expect(MPLoupeAux.parsePosition('1.5,-2'), const Offset(1, 0));
    });

    test('a stored position places the loupe in the free room', () {
      expect(
        MPLoupeAux.rect(screen, fraction: Offset.zero),
        const Rect.fromLTWH(0, mpLoupeGripHeight, mpLoupeSize, mpLoupeSize),
      );

      final Rect farCorner = MPLoupeAux.rect(
        screen,
        fraction: const Offset(1, 1),
      );

      expect(farCorner.right, screen.width);
      expect(farCorner.bottom, screen.height);

      final Rect middle = MPLoupeAux.rect(
        screen,
        fraction: const Offset(0.5, 0.5),
      );

      expect(middle.left, (screen.width - mpLoupeSize) / 2);
      expect(
        middle.top,
        mpLoupeGripHeight +
            (screen.height - mpLoupeSize - mpLoupeGripHeight) / 2,
      );
      expect(MPLoupeAux.rect(screen, fraction: null), MPLoupeAux.rect(screen));
    });

    test('fractionFor is the inverse of rect', () {
      for (final Offset fraction in <Offset>[
        Offset.zero,
        const Offset(0.3, 0.8),
        const Offset(1, 1),
      ]) {
        final Offset back = MPLoupeAux.fractionFor(
          MPLoupeAux.rect(screen, fraction: fraction),
          screen,
        );

        expect(back.dx, closeTo(fraction.dx, _tolerance));
        expect(back.dy, closeTo(fraction.dy, _tolerance));
      }
    });

    test('clampRect keeps the loupe and its grip inside', () {
      const Rect outside = Rect.fromLTWH(-50, -50, mpLoupeSize, mpLoupeSize);
      final Rect clamped = MPLoupeAux.clampRect(outside, screen);

      expect(clamped.left, 0);
      expect(clamped.top, mpLoupeGripHeight);

      final Rect clampedFar = MPLoupeAux.clampRect(
        outside.shift(const Offset(2000, 2000)),
        screen,
      );

      expect(clampedFar.right, screen.width);
      expect(clampedFar.bottom, screen.height);
    });

    test('the grip is centered on the loupe, above its top edge', () {
      const Rect loupe = Rect.fromLTWH(100, 100, mpLoupeSize, mpLoupeSize);
      final Rect grip = MPLoupeAux.gripRect(loupe);

      expect(grip.width, mpLoupeGripWidth);
      expect(grip.height, mpLoupeGripHeight);
      expect(grip.center.dx, loupe.center.dx);
      expect(grip.bottom, loupe.top);
    });

    test('a small drawing area has no loupe', () {
      expect(MPLoupeAux.isScreenBigEnough(screen), isTrue);
      expect(
        MPLoupeAux.isScreenBigEnough(
          const Size(mpLoupeSize * mpLoupeMinScreenSizeFactor - 1, 600),
        ),
        isFalse,
      );
      expect(
        MPLoupeAux.isScreenBigEnough(
          const Size(1000, mpLoupeSize * mpLoupeMinScreenSizeFactor - 1),
        ),
        isFalse,
      );
    });

    test('the content transform puts the focus at the loupe center', () {
      for (final double magnification in <double>[2, 4, 7.5]) {
        for (final Offset focus in <Offset>[
          const Offset(123, 456),
          const Offset(10, 20),
        ]) {
          final Matrix4 transform = MPLoupeAux.contentTransform(
            focus: focus,
            magnification: magnification,
          );
          final Offset mapped = MatrixUtils.transformPoint(transform, focus);

          expect(mapped.dx, closeTo(mpLoupeSize / 2, _tolerance));
          expect(mapped.dy, closeTo(mpLoupeSize / 2, _tolerance));

          final Offset mappedNeighbor = MatrixUtils.transformPoint(
            transform,
            focus + const Offset(1, 1),
          );

          expect(
            mappedNeighbor.dx,
            closeTo(mpLoupeSize / 2 + magnification, _tolerance),
          );
          expect(
            mappedNeighbor.dy,
            closeTo(mpLoupeSize / 2 + magnification, _tolerance),
          );
        }
      }
    });
  });

  group('UI: zoom loupe', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      resetLoupeSettings();
    });

    tearDown(resetLoupeSettings);

    Future<TH2FileEditController> openFile(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final String testFilename = THTestAux.testPath(
        '2025-10-07-002-point.th2',
      );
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

    Finder loupeFinder(TH2FileEditController controller) {
      return find.byKey(ValueKey('MPLoupe|${controller.th2FileMPID}'));
    }

    Finder loupeTransformFinder(TH2FileEditController controller) {
      return find.byKey(ValueKey('MPLoupeTransform|${controller.th2FileMPID}'));
    }

    Offset canvasTopLeft(WidgetTester tester, TH2FileEditController c) =>
        tester.getTopLeft(listenerFinder(c));

    /// A mouse hovering at [local], in the canvas's coordinates.
    Future<TestGesture> hoverAt(
      WidgetTester tester,
      TH2FileEditController controller,
      Offset local,
    ) async {
      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );

      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(canvasTopLeft(tester, controller) + local);
      await tester.pump();

      return gesture;
    }

    Offset loupeCenterContent(
      WidgetTester tester,
      TH2FileEditController controller,
    ) {
      final Transform transform = tester.widget<Transform>(
        loupeTransformFinder(controller),
      );
      final Matrix4 inverse = Matrix4.inverted(transform.transform);

      return MatrixUtils.transformPoint(
        inverse,
        const Offset(mpLoupeSize / 2, mpLoupeSize / 2),
      );
    }

    testWidgets(
      'the loupe shows when the drawing opens, centered on the drawing area',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);

        expect(loupeFinder(controller), findsOneWidget);
        expect(controller.loupeFocus, isNull);

        final Offset center = loupeCenterContent(tester, controller);
        final Offset screenCenter = controller.screenSize.center(Offset.zero);

        expect(center.dx, closeTo(screenCenter.dx, _tolerance));
        expect(center.dy, closeTo(screenCenter.dy, _tolerance));
      },
    );

    testWidgets('leaving the canvas keeps the loupe at the last focus', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );

      expect(loupeFinder(controller), findsOneWidget);
      expect(controller.loupeFocus, const Offset(500, 200));

      await gesture.moveTo(const Offset(-50, -50));
      await tester.pump();

      expect(loupeFinder(controller), findsOneWidget);
      expect(controller.loupeFocus, const Offset(500, 200));

      final Offset center = loupeCenterContent(tester, controller);

      expect(center.dx, closeTo(500, _tolerance));
      expect(center.dy, closeTo(200, _tolerance));
    });

    testWidgets('the loupe is in the bottom left corner of the canvas', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(500, 200));

      final Rect expected = MPLoupeAux.rect(controller.screenSize)
          .shift(canvasTopLeft(tester, controller));

      expect(tester.getRect(loupeFinder(controller)), expected);
    });

    testWidgets('the loupe stays in place when the cursor is over it', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final Rect loupeRect = MPLoupeAux.rect(controller.screenSize);

      await hoverAt(tester, controller, loupeRect.center);

      expect(
        tester.getRect(loupeFinder(controller)),
        loupeRect.shift(canvasTopLeft(tester, controller)),
      );
    });

    testWidgets('with Show loupe off, hovering shows no loupe', (
      WidgetTester tester,
    ) async {
      settings().setBool(MPSettingID.TH2Edit_ShowLoupe, false);

      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(500, 200));

      expect(loupeFinder(controller), findsNothing);

      settings().setBool(MPSettingID.TH2Edit_ShowLoupe, true);
      await tester.pump();

      expect(loupeFinder(controller), findsOneWidget);
    });

    testWidgets('the content under the cursor is at the loupe center', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      for (final double magnification in <double>[4, 6]) {
        settings().setDouble(
          MPSettingID.TH2Edit_LoupeMagnification,
          magnification,
        );

        for (final Offset local in <Offset>[
          const Offset(500, 200),
          const Offset(700, 150),
        ]) {
          final TestGesture gesture = await hoverAt(tester, controller, local);
          final Transform transform = tester.widget<Transform>(
            loupeTransformFinder(controller),
          );
          final Offset mapped = MatrixUtils.transformPoint(
            transform.transform,
            local,
          );

          expect(mapped.dx, closeTo(mpLoupeSize / 2, _tolerance));
          expect(mapped.dy, closeTo(mpLoupeSize / 2, _tolerance));
          expect(
            transform.transform.getMaxScaleOnAxis(),
            closeTo(magnification, _tolerance),
          );

          await gesture.removePointer();
          await tester.pump();
        }
      }
    });

    testWidgets('the loupe ignores pointer input', (WidgetTester tester) async {
      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(500, 200));

      final IgnorePointer ignorePointer = tester.widget<IgnorePointer>(
        loupeFinder(controller),
      );

      expect(ignorePointer.ignoring, isTrue);
    });

    testWidgets(
      'the loupe shows the element layers but not the station tooltip',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);

        await hoverAt(tester, controller, const Offset(500, 200));

        expect(
          find.descendant(
            of: loupeFinder(controller),
            matching: find.byType(MPNonSelectedElementsWidget),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: loupeFinder(controller),
            matching: find.byType(MPStationHoverTooltipWidget),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('moving the mouse doesn\'t rebuild the loupe\'s layers', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );
      final Widget firstChild = tester
          .widget<Transform>(loupeTransformFinder(controller))
          .child!;

      await gesture.moveTo(
        canvasTopLeft(tester, controller) + const Offset(520, 230),
      );
      await tester.pump();

      final Widget secondChild = tester
          .widget<Transform>(loupeTransformFinder(controller))
          .child!;

      expect(controller.loupeFocus, const Offset(520, 230));
      expect(identical(firstChild, secondChild), isTrue);
    });

    testWidgets('dragging moves the loupe focus, not the mouse position', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final Offset topLeft = canvasTopLeft(tester, controller);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );
      final Offset mousePositionBeforeDrag = controller.mousePosition;

      await gesture.down(topLeft + const Offset(500, 200));
      await tester.pump();
      await gesture.moveTo(topLeft + const Offset(560, 260));
      await tester.pump();

      expect(controller.loupeFocus, const Offset(560, 260));
      expect(controller.mousePosition, mousePositionBeforeDrag);
      expect(loupeFinder(controller), findsOneWidget);

      await gesture.up();
      await tester.pump();
    });

    testWidgets('Ctrl+Alt+Z toggles Show loupe', (WidgetTester tester) async {
      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(500, 200));
      expect(loupeFinder(controller), findsOneWidget);

      Future<void> pressCtrlAltZ({bool shift = false}) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        if (shift) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyZ);
        await tester.pump();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyZ);
        if (shift) {
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
      }

      await pressCtrlAltZ();

      expect(
        settings().getBoolWithDefault(MPSettingID.TH2Edit_ShowLoupe),
        isFalse,
      );
      expect(loupeFinder(controller), findsNothing);

      await pressCtrlAltZ(shift: true);

      expect(
        settings().getBoolWithDefault(MPSettingID.TH2Edit_ShowLoupe),
        isFalse,
      );

      await pressCtrlAltZ();

      expect(
        settings().getBoolWithDefault(MPSettingID.TH2Edit_ShowLoupe),
        isTrue,
      );
      expect(loupeFinder(controller), findsOneWidget);
    });

    Finder gripFinder(TH2FileEditController controller) {
      return find.byKey(ValueKey('MPLoupeGrip|${controller.th2FileMPID}'));
    }

    /// Lets the double-click countdown a pointer down on the grip starts
    /// run out.
    Future<void> settleGripTimers(WidgetTester tester) async {
      await tester.pump(kDoubleTapTimeout);
    }

    String storedPosition() =>
        settings().getStringWithDefault(MPSettingID.Internal_LoupePosition);

    testWidgets('the grip shows with the loupe, with the grab cursor', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      expect(gripFinder(controller), findsOneWidget);
      expect(
        tester.widget<MouseRegion>(gripFinder(controller)).cursor,
        SystemMouseCursors.grab,
      );
      expect(
        tester.getRect(gripFinder(controller)),
        MPLoupeAux.gripRect(MPLoupeAux.rect(controller.screenSize))
            .shift(canvasTopLeft(tester, controller)),
      );
    });

    testWidgets('the loupe stays shown on the grip and after leaving it', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );

      await gesture.moveTo(tester.getCenter(gripFinder(controller)));
      await tester.pump();

      expect(loupeFinder(controller), findsOneWidget);
      expect(gripFinder(controller), findsOneWidget);

      await gesture.moveTo(const Offset(-50, -50));
      await tester.pump();

      expect(loupeFinder(controller), findsOneWidget);
    });

    testWidgets(
      'dragging the grip moves the loupe, not the drawing, and saves once',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final TestGesture gesture = await hoverAt(
          tester,
          controller,
          const Offset(500, 200),
        );
        final Rect startRect = tester.getRect(loupeFinder(controller));
        final MPTH2FileEditStateType stateType =
            controller.stateController.state.type;
        final Offset canvasTranslation = controller.canvasTranslation;
        const Offset delta = Offset(300, -120);

        await gesture.moveTo(tester.getCenter(gripFinder(controller)));
        await tester.pump();
        await gesture.down(tester.getCenter(gripFinder(controller)));
        await tester.pump();
        await gesture.moveBy(delta / 2);
        await tester.pump();
        await gesture.moveBy(delta / 2);
        await tester.pump();

        expect(storedPosition(), isEmpty);
        expect(tester.getRect(loupeFinder(controller)), startRect.shift(delta));

        await gesture.up();
        await tester.pump();

        expect(storedPosition(), isNotEmpty);
        expect(
          tester.getRect(loupeFinder(controller)).topLeft.dx,
          closeTo(startRect.shift(delta).left, 1e-3),
        );
        expect(
          tester.getRect(loupeFinder(controller)).topLeft.dy,
          closeTo(startRect.shift(delta).top, 1e-3),
        );
        expect(controller.stateController.state.type, stateType);
        expect(controller.canvasTranslation, canvasTranslation);
        expect(
          controller.selectionController.mpSelectedElementsLogical,
          isEmpty,
        );

        await settleGripTimers(tester);
      },
    );

    testWidgets('dragging past the edges keeps the loupe inside', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );

      await gesture.moveTo(tester.getCenter(gripFinder(controller)));
      await tester.pump();
      await gesture.down(tester.getCenter(gripFinder(controller)));
      await tester.pump();
      await gesture.moveBy(const Offset(-500, 900));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      // The pointer ended outside the drawing area, which hides the loupe.
      final Rect rect = controller.loupeRect;

      expect(rect.left, closeTo(0, 1e-3));
      expect(rect.bottom, closeTo(controller.screenSize.height, 1e-3));

      await settleGripTimers(tester);
    });

    testWidgets('a stored position is used and kept on resize', (
      WidgetTester tester,
    ) async {
      settings().setString(MPSettingID.Internal_LoupePosition, '0.5,0.25');

      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(100, 100));

      expect(
        tester.getRect(loupeFinder(controller)),
        MPLoupeAux.rect(
          controller.screenSize,
          fraction: const Offset(0.5, 0.25),
        ).shift(canvasTopLeft(tester, controller)),
      );

      tester.view.physicalSize = const Size(1600, 900);
      await tester.pump();
      await tester.pump();

      expect(
        controller.loupeRect,
        MPLoupeAux.rect(
          controller.screenSize,
          fraction: const Offset(0.5, 0.25),
        ),
      );
    });

    testWidgets('double-clicking the grip puts the loupe back', (
      WidgetTester tester,
    ) async {
      settings().setString(MPSettingID.Internal_LoupePosition, '0.5,0.25');

      final TH2FileEditController controller = await openFile(tester);
      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(100, 100),
      );
      final Offset gripCenter = tester.getCenter(gripFinder(controller));

      await gesture.moveTo(gripCenter);
      await tester.pump();
      await gesture.down(gripCenter);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.down(gripCenter);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(storedPosition(), isEmpty);
      expect(controller.loupeRect, MPLoupeAux.rect(controller.screenSize));

      // The grip moved away from the pointer, which is over the drawing
      // again: the loupe stays shown, without the mouse moving.
      expect(loupeFinder(controller), findsOneWidget);
      expect(
        controller.loupeFocus,
        gripCenter - canvasTopLeft(tester, controller),
      );
    });

    testWidgets(
      'a drag that ends with the pointer off the grip keeps the loupe shown',
      (WidgetTester tester) async {
        settings().setString(MPSettingID.Internal_LoupePosition, '0.5,0.5');

        final TH2FileEditController controller = await openFile(tester);
        final TestGesture gesture = await hoverAt(
          tester,
          controller,
          const Offset(100, 100),
        );
        final Offset gripCenter = tester.getCenter(gripFinder(controller));

        await gesture.moveTo(gripCenter);
        await tester.pump();
        await gesture.down(gripCenter);
        await tester.pump();
        // The loupe stops at the bottom edge; the pointer goes on, over the
        // loupe's square, which is still over the drawing.
        await gesture.moveBy(const Offset(0, 300));
        await tester.pump();
        await gesture.up();
        await tester.pump();
        await tester.pump();

        expect(
          controller.loupeRect.bottom,
          closeTo(controller.screenSize.height, 1e-3),
        );
        expect(loupeFinder(controller), findsOneWidget);
        expect(
          controller.loupeFocus,
          gripCenter + const Offset(0, 300) - canvasTopLeft(tester, controller),
        );

        await settleGripTimers(tester);
      },
    );
  });
}
