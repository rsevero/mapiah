// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_image_transform_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/painters/types/mp_selection_handle_type.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_mac_control_press_test_aux.dart';
import 'mp_shortcut_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// The keys of the mouse: adding to the selection, scaling, and Control as the
/// right button on macOS.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
    locator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_EnableElementTransforms,
      false,
    );
    locator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openFile(
    WidgetTester tester,
    String name,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(filename: THTestAux.testPath(name));

    await tester.runAsync(controller.load);
    await tester.runAsync(controller.loadXVIFiles);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  const String areaFile = '2026-03-18-002-two_scraps_with_point_line_area.th2';

  /// Where a click finds only one element, for each such element.
  Map<THElement, Offset> singleHits(TH2FileEditController controller) {
    final Map<THElement, Offset> result = <THElement, Offset>{};
    final TH2File th2File = controller.th2File;
    final List<Offset> places = <Offset>[
      for (final THPoint point in th2File.getPoints())
        point.position.coordinates,
      for (final THLine line in th2File.getLines())
        for (final THLineSegment segment in line.getLineSegments(th2File))
          segment.endPoint.coordinates,
    ];

    for (final Offset place in places) {
      final Offset screen = controller.offsetCanvasToScreen(place);
      final Iterable<THElement> hits = controller.selectionController
          .getSelectableElementsClickedWithoutDialog(
            screenCoordinates: screen,
            selectionType: THSelectionType.pla,
          )
          .values;

      if (hits.length == 1) {
        result[hits.single] = screen;
      }
    }

    return result;
  }

  Future<void> click(
    WidgetTester tester,
    TH2FileEditController controller,
    Offset position,
    Set<LogicalKeyboardKey> keys,
  ) async {
    MPInteractionAux.debugPressedKeysOverride = keys;
    controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(position: position, buttons: kPrimaryButton),
    );
    await controller.stateController.onPrimaryButtonClick(
      PointerUpEvent(position: position),
    );
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
    await tester.pumpAndSettle();
  }

  Set<int> selectedMPIDs(TH2FileEditController controller) =>
      controller.selectionController.mpSelectedElementsLogical.keys.toSet();

  /// The elements that aren't the border line of an area, with where to click
  /// each one.
  List<MapEntry<THElement, Offset>> hitsOutsideAreas(
    TH2FileEditController controller,
  ) => singleHits(controller).entries
      .where(
        (MapEntry<THElement, Offset> hit) =>
            controller.th2File.getAreaMPIDByLineMPID(hit.key.mpID) == null,
      )
      .toList();

  testWidgets('the main modifier adds to the selection and takes out', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester, areaFile);
    final List<MapEntry<THElement, Offset>> hits = hitsOutsideAreas(controller);

    expect(hits.length, greaterThanOrEqualTo(2));

    final MapEntry<THElement, Offset> first = hits[0];
    final MapEntry<THElement, Offset> second = hits[1];
    final Set<LogicalKeyboardKey> main = <LogicalKeyboardKey>{
      MPShortcutTestAux.mainModifier,
    };

    await click(tester, controller, first.value, <LogicalKeyboardKey>{});
    await click(tester, controller, second.value, main);
    expect(selectedMPIDs(controller), <int>{first.key.mpID, second.key.mpID});

    /// A click on an empty place keeps the selection.
    await click(tester, controller, const Offset(-5000, -5000), main);
    expect(selectedMPIDs(controller), <int>{first.key.mpID, second.key.mpID});

    await click(tester, controller, first.value, main);
    expect(selectedMPIDs(controller), <int>{second.key.mpID});
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Shift does not add to the selection', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester, areaFile);
    final List<MapEntry<THElement, Offset>> hits = hitsOutsideAreas(controller);

    await click(tester, controller, hits[0].value, <LogicalKeyboardKey>{});
    await click(tester, controller, hits[1].value, <LogicalKeyboardKey>{
      LogicalKeyboardKey.shiftLeft,
    });
    expect(selectedMPIDs(controller), <int>{hits[1].key.mpID});
  }, variant: TargetPlatformVariant.desktop());

  /// The border line of an area in the active scrap, its area and where to
  /// click it.
  ({int lineMPID, int areaMPID, Offset position}) areaBorder(
    TH2FileEditController controller,
  ) {
    final TH2File th2File = controller.th2File;
    final THLine border = th2File.getLines().firstWhere(
      (THLine line) =>
          (line.parentMPID == controller.activeScrapID) &&
          (th2File.getAreaMPIDByLineMPID(line.mpID) != null),
    );
    final List<THLineSegment> segments = border.getLineSegments(th2File);

    return (
      lineMPID: border.mpID,
      areaMPID: th2File.getAreaMPIDByLineMPID(border.mpID)!,
      position: controller.offsetCanvasToScreen(
        Offset.lerp(
          segments[0].endPoint.coordinates,
          segments[1].endPoint.coordinates,
          0.3,
        )!,
      ),
    );
  }

  for (final bool areTransformsEnabled in <bool>[false, true]) {
    testWidgets(
      'on the border line of an area, Shift selects the area and then its '
      'border line, and with the main modifier keeps the rest'
      '${areTransformsEnabled ? ', also with transforms' : ''}',
      (WidgetTester tester) async {
        locator.mpSettingsController.setBool(
          MPSettingID.TH2Edit_EnableElementTransforms,
          areTransformsEnabled,
        );

        final TH2FileEditController controller = await openFile(
          tester,
          areaFile,
        );
        final (:int lineMPID, :int areaMPID, :Offset position) = areaBorder(
          controller,
        );
        final MapEntry<THElement, Offset> other = hitsOutsideAreas(controller)
            .first;

        /// Not under a handle: the press on one starts to scale.
        void expectNoHandle() {
          expect(
            controller.moveScaleRotateElementController
                .getSelectionHandleAtScreenPosition(position),
            isNull,
          );
        }

        for (final bool keepsOthers in <bool>[false, true]) {
          final Set<int> kept = <int>{if (keepsOthers) other.key.mpID};

          await click(tester, controller, other.value, <LogicalKeyboardKey>{});

          for (final int expected in <int>[areaMPID, lineMPID, areaMPID]) {
            await click(tester, controller, position, <LogicalKeyboardKey>{
              LogicalKeyboardKey.shiftLeft,
              if (keepsOthers) MPShortcutTestAux.mainModifier,
            });
            expect(selectedMPIDs(controller), <int>{...kept, expected});
            expectNoHandle();
            expect(
              controller.stateController.state.type,
              MPTH2FileEditStateType.selectNonEmptySelection,
            );
          }

          /// Quick clicks aren't a double-click, which edits the line.
          MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
            LogicalKeyboardKey.shiftLeft,
          };
          await controller.stateController.onPrimaryButtonDoubleClick(
            PointerUpEvent(position: position),
          );
          MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
          expect(
            controller.stateController.state.type,
            MPTH2FileEditStateType.selectNonEmptySelection,
          );
        }
      },
      variant: TargetPlatformVariant.desktop(),
    );
  }

  testWidgets(
    'on the border line of an area, the main modifier adds the choice of the '
    'dialog',
    (WidgetTester tester) async {
      final TH2FileEditController controller = await openFile(tester, areaFile);
      final (:int lineMPID, :int areaMPID, :Offset position) = areaBorder(
        controller,
      );
      final MapEntry<THElement, Offset> other = hitsOutsideAreas(controller)
          .first;

      await click(tester, controller, other.value, <LogicalKeyboardKey>{});

      for (final Set<int> expected in <Set<int>>[
        <int>{other.key.mpID, areaMPID},
        <int>{other.key.mpID},
      ]) {
        final Future<void> clicked = click(
          tester,
          controller,
          position,
          <LogicalKeyboardKey>{MPShortcutTestAux.mainModifier},
        );

        await tester.pump();
        expect(
          controller.selectionController.clickedElements.keys,
          containsAll(<int>[areaMPID, lineMPID]),
        );
        controller.selectionController.performMultipleElementsClickedChoosen(
          areaMPID,
        );
        await clicked;
        expect(selectedMPIDs(controller), expected);
      }
    },
    variant: TargetPlatformVariant.desktop(),
  );

  /// Checks what each key did to [scaled], the bounds after dragging the right
  /// handle, or the bottom right one, of [start].
  void expectScaled({
    required Map<LogicalKeyboardKey?, Rect> scaled,
    required Rect start,
  }) {
    final Rect plain = scaled[null]!;
    final Rect proportional = scaled[LogicalKeyboardKey.shiftLeft]!;
    final Rect centered = scaled[LogicalKeyboardKey.altLeft]!;
    final Rect fine = scaled[MPShortcutTestAux.mainModifier]!;
    const double tolerance = 0.05;

    expect(plain.width, greaterThan(start.width * 1.1));
    expect(plain.left, closeTo(start.left, tolerance));
    expect(
      plain.width / plain.height,
      isNot(closeTo(start.width / start.height, tolerance)),
    );

    expect(
      proportional.width / proportional.height,
      closeTo(start.width / start.height, tolerance),
    );
    expect(proportional.width, greaterThan(start.width));

    expect(centered.center.dx, closeTo(start.center.dx, tolerance));
    expect(centered.width, greaterThan(start.width));

    expect(fine.left, closeTo(start.left, tolerance));
    expect(fine.width, greaterThan(start.width));
    expect(fine.width - start.width, lessThan((plain.width - start.width) / 2));
  }

  /// The keys tried while scaling.
  List<LogicalKeyboardKey?> scaleKeys() => <LogicalKeyboardKey?>[
    null,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.altLeft,
    MPShortcutTestAux.mainModifier,
  ];

  /// Drags from [from] to the right with [key] held.
  void drag(
    TH2FileEditController controller,
    Offset from,
    LogicalKeyboardKey? key,
  ) {
    final Offset to = from + const Offset(60, 0);

    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{?key};
    controller.stateController
      ..onPrimaryButtonPointerDown(
        PointerDownEvent(position: from, buttons: kPrimaryButton),
      )
      ..onPrimaryButtonDragUpdate(
        PointerMoveEvent(
          position: to,
          delta: to - from,
          buttons: kPrimaryButton,
        ),
      )
      ..onPrimaryButtonDragEnd(PointerUpEvent(position: to));
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
  }

  testWidgets('the keys that scale elements', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester, areaFile);
    final THLine line = controller.th2File.getLines().firstWhere((THLine line) {
      final Rect bounds = line.getBoundingBox(controller)!;

      return (line.parentMPID == controller.activeScrapID) &&
          (bounds.width > 1) &&
          (bounds.height > 1);
    });

    locator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_EnableElementTransforms,
      true,
    );

    late Rect start;
    final Map<LogicalKeyboardKey?, Rect> scaled = <LogicalKeyboardKey?, Rect>{};

    for (final LogicalKeyboardKey? key in scaleKeys()) {
      controller.selectionController.setSelectedElements(<THElement>[
        controller.th2File.lineByMPID(line.mpID),
      ]);
      controller.stateController.setState(
        MPTH2FileEditStateType.selectNonEmptySelection,
      );
      start = controller.selectionController.selectedElementsBoundingBox;
      drag(
        controller,
        controller.offsetCanvasToScreen(
          controller.selectionController
              .getSelectionHandleCenters()[MPSelectionHandleType.bottomRight]!,
        ),
        key,
      );
      scaled[key] = controller.selectionController.selectedElementsBoundingBox;
      controller.undo();
    }

    expectScaled(scaled: scaled, start: start);
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the keys that scale images', (WidgetTester tester) async {
    late Rect start;
    final Map<LogicalKeyboardKey?, Rect> scaled = <LogicalKeyboardKey?, Rect>{};

    /// A changed image loads its file again: each key gets a new drawing.
    for (final LogicalKeyboardKey? key in scaleKeys()) {
      locator.mpGeneralController.reset();

      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditController(
            filename: THTestAux.testPath('2025-10-26-001-with_image.th2'),
          );

      await tester.runAsync(controller.load);
      await tester.runAsync(controller.loadXVIFiles);

      final int imageMPID = controller.th2File.imageMPIDs.first;

      controller.moveScaleRotateElementController.prepareImageMoveState(
        imageMPID,
      );

      MPImageInsertConfig image() => controller.moveScaleRotateElementController
          .imageAsMPImageInsertConfig(imageMPID);

      final Rect localBounds = image().getLocalBounds(controller)!;

      Rect bounds() => Rect.fromPoints(
        image().transformLocalPoint(localBounds.topLeft),
        image().transformLocalPoint(localBounds.bottomRight),
      );

      start = bounds();
      drag(
        controller,
        MPImageTransformGeometry.forImage(
          th2FileEditController: controller,
          image: image(),
        )!.screenHandleRects[MPImageTransformHandleType.bottomRight]!.center,
        key,
      );
      scaled[key] = bounds();
    }

    expectScaled(scaled: scaled, start: start);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'in the drawing area, Control+click is a right click only on macOS',
    (WidgetTester tester) async {
      final TH2FileEditController controller = await openFile(tester, areaFile);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await mpTapWithMacControlPress(
        tester,
        find.byKey(ValueKey('MPListenerWidget|${controller.th2File.mpID}')),
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(
        controller.overlayWindowController.getIsOverlayWindowShown(
          MPWindowType.defaultOptions,
        ),
        defaultTargetPlatform == TargetPlatform.macOS,
      );
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets('a press stays of the right button after Control is released', (
    WidgetTester tester,
  ) async {
    final List<int> buttons = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (PointerDownEvent event) => buttons.add(event.buttons),
          onPointerMove: (PointerMoveEvent event) => buttons.add(event.buttons),
          child: const SizedBox.expand(),
        ),
      ),
    );

    final TestGesture mouse = mpMacControlPressMouse(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await mouse.down(const Offset(100, 100));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await mouse.moveBy(const Offset(50, 0));
    await mouse.up();

    /// The next press, without Control, is a plain one.
    await mouse.down(const Offset(100, 100));
    await mouse.up();

    expect(buttons, <int>[kSecondaryButton, kSecondaryButton, kPrimaryButton]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('in a text, Control+click opens the menu on macOS', (
    WidgetTester tester,
  ) async {
    final TextEditingController text = TextEditingController(text: 'survey');

    addTearDown(text.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: text)),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await mpTapWithMacControlPress(tester, find.byType(TextField));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
