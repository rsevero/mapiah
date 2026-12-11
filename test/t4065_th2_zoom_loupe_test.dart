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

    test('the default place is the bottom left corner', () {
      expect(
        MPLoupeAux.defaultRect(screen),
        Rect.fromLTWH(
          mpLoupeMargin,
          screen.height - mpLoupeMargin - mpLoupeSize,
          mpLoupeSize,
          mpLoupeSize,
        ),
      );
    });

    test(
      'the alternate place is at the bottom, left of the action buttons',
      () {
        expect(
          MPLoupeAux.alternateRect(screen),
          Rect.fromLTWH(
            screen.width - mpLoupeRightClearance - mpLoupeSize,
            screen.height - mpLoupeMargin - mpLoupeSize,
            mpLoupeSize,
            mpLoupeSize,
          ),
        );
      },
    );

    test('a cursor near the loupe sends it to the other place and back', () {
      final Rect defaultRect = MPLoupeAux.defaultRect(screen);
      final Rect alternateRect = MPLoupeAux.alternateRect(screen);

      // Far from both: stays where it is.
      expect(
        MPLoupeAux.nextIsAlternate(
          isAlternate: false,
          focus: const Offset(500, 100),
          screenSize: screen,
        ),
        isFalse,
      );
      // Inside the default place: moves away.
      expect(
        MPLoupeAux.nextIsAlternate(
          isAlternate: false,
          focus: defaultRect.center,
          screenSize: screen,
        ),
        isTrue,
      );
      // Just outside it, within the avoidance margin: moves away too.
      expect(
        MPLoupeAux.nextIsAlternate(
          isAlternate: false,
          focus:
              defaultRect.topRight +
              const Offset(mpLoupeAvoidanceMargin / 2, 0),
          screenSize: screen,
        ),
        isTrue,
      );
      // At the alternate place, a cursor far away doesn't bring it back.
      expect(
        MPLoupeAux.nextIsAlternate(
          isAlternate: true,
          focus: const Offset(500, 100),
          screenSize: screen,
        ),
        isTrue,
      );
      // Near the alternate place: goes back.
      expect(
        MPLoupeAux.nextIsAlternate(
          isAlternate: true,
          focus: alternateRect.center,
          screenSize: screen,
        ),
        isFalse,
      );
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

    testWidgets('hovering the canvas shows the loupe; leaving hides it', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      expect(loupeFinder(controller), findsNothing);

      final TestGesture gesture = await hoverAt(
        tester,
        controller,
        const Offset(500, 200),
      );

      expect(loupeFinder(controller), findsOneWidget);
      expect(controller.loupeFocus, const Offset(500, 200));

      await gesture.moveTo(const Offset(-50, -50));
      await tester.pump();

      expect(loupeFinder(controller), findsNothing);
    });

    testWidgets('the loupe is in the bottom left corner of the canvas', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      await hoverAt(tester, controller, const Offset(500, 200));

      final Rect expected = MPLoupeAux.defaultRect(controller.screenSize)
          .shift(canvasTopLeft(tester, controller));

      expect(tester.getRect(loupeFinder(controller)), expected);
    });

    testWidgets('the loupe moves aside when the cursor gets close', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final Rect defaultRect = MPLoupeAux.defaultRect(controller.screenSize);

      await hoverAt(tester, controller, defaultRect.center);

      final Rect expected = MPLoupeAux.alternateRect(controller.screenSize)
          .shift(canvasTopLeft(tester, controller));

      expect(controller.isLoupeAtAlternatePosition, isTrue);
      expect(tester.getRect(loupeFinder(controller)), expected);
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
  });
}
