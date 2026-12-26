// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

class _CountIntent extends Intent {
  const _CountIntent();
}

/// The keys that repeat while held, and those that don't.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
  });

  tearDown(() {
    locator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-07-002-point.th2'),
        );

    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
    controller.th2FileFocusNode.requestFocus();
    await tester.pumpAndSettle();

    return controller;
  }

  /// Holds [key] with the main modifier for [repeats] repetitions, drawing a
  /// frame before each one when [hasFrames].
  Future<void> hold(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    required int repeats,
    bool hasFrames = true,
  }) async {
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.sendKeyDownEvent(key);
    for (int i = 0; i < repeats; i++) {
      if (hasFrames) {
        await tester.pump();
      }
      expect(await tester.sendKeyRepeatEvent(key), isTrue);
    }
    await tester.sendKeyUpEvent(key);
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pumpAndSettle();
  }

  /// Makes [count] changes, each one an undo step.
  Future<void> duplicate(WidgetTester tester, int count) async {
    for (int i = 0; i < count; i++) {
      await hold(tester, LogicalKeyboardKey.keyD, repeats: 0);
    }
  }

  testWidgets('undo and redo repeat while held', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester);
    final int initial = controller.th2File.elements.length;

    controller.selectionController.selectAllElements();
    controller.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    await tester.pumpAndSettle();
    await duplicate(tester, 3);

    final int changed = controller.th2File.elements.length;

    expect(changed, greaterThan(initial));
    await hold(tester, LogicalKeyboardKey.keyZ, repeats: 5);
    expect(controller.th2File.elements.length, initial);
    expect(controller.hasUndo, isFalse);

    await hold(tester, LogicalKeyboardKey.keyY, repeats: 5);
    expect(controller.th2File.elements.length, changed);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('repetitions faster than the screen are dropped', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    controller.selectionController.selectAllElements();
    controller.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    await tester.pumpAndSettle();
    await duplicate(tester, 2);
    await hold(tester, LogicalKeyboardKey.keyZ, repeats: 5, hasFrames: false);
    expect(controller.hasUndo, isTrue);
  });

  testWidgets('duplicating acts once while held', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester);

    controller.selectionController.selectAllElements();
    controller.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    await tester.pumpAndSettle();
    await hold(tester, LogicalKeyboardKey.keyD, repeats: 4);
    expect(controller.hasUndo, isTrue);
    controller.undo();
    expect(controller.hasUndo, isFalse);
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('zoom repeats while held', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester);
    final double initial = controller.canvasScale;

    await hold(tester, LogicalKeyboardKey.minus, repeats: 0);

    final double once = controller.canvasScale;

    await hold(tester, LogicalKeyboardKey.minus, repeats: 3);
    expect(once, lessThan(initial));
    expect(controller.canvasScale, lessThan(once * once / initial));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'Backspace held deletes the points of the line, and nothing else',
    (WidgetTester tester) async {
      final TH2FileEditController controller = await openFile(tester);
      final int initialPoints = controller.th2File.getPoints().length;
      final Finder listener = find.byKey(
        ValueKey('MPListenerWidget|${controller.th2File.mpID}'),
      );
      final Offset origin = tester.getTopLeft(listener);

      controller.stateController.setState(MPTH2FileEditStateType.addLine);
      await tester.pumpAndSettle();
      for (final Offset point in const <Offset>[
        Offset(120, 120),
        Offset(200, 160),
        Offset(280, 120),
        Offset(360, 160),
        Offset(440, 120),
      ]) {
        await tester.tapAt(origin + point, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
      }

      expect(controller.th2File.getLines(), hasLength(1));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.backspace);
      for (int i = 0; i < 10; i++) {
        await tester.pump();
        expect(
          await tester.sendKeyRepeatEvent(LogicalKeyboardKey.backspace),
          isTrue,
        );
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();

      expect(
        controller.areaLineCreationController.canRemoveLastCreatedLineNode(),
        isFalse,
      );
      expect(controller.th2File.getPoints(), hasLength(initialPoints));
      expect(
        controller.stateController.state.type,
        MPTH2FileEditStateType.addLine,
      );
    },
  );

  testWidgets(
    'the shortcuts of the texts act once while held, unless they repeat',
    (WidgetTester tester) async {
      int count = 0;

      Future<void> pumpShortcut(MPShortcut shortcut) => tester.pumpWidget(
        MaterialApp(
          home: Shortcuts(
            shortcuts: shortcut.intentsTo(const _CountIntent()),
            child: Actions(
              actions: <Type, Action<Intent>>{
                _CountIntent: CallbackAction<_CountIntent>(
                  onInvoke: (_) => count++,
                ),
              },
              child: const Focus(autofocus: true, child: SizedBox.expand()),
            ),
          ),
        ),
      );

      await pumpShortcut(MPShortcut.toggleComment);
      await tester.pumpAndSettle();
      await hold(tester, LogicalKeyboardKey.slash, repeats: 3);
      expect(count, 1);

      count = 0;
      await pumpShortcut(MPShortcut.undo);
      await tester.pumpAndSettle();
      await hold(tester, LogicalKeyboardKey.keyZ, repeats: 3);
      expect(count, 4);
    },
    variant: TargetPlatformVariant.desktop(),
  );
}
