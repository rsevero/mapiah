// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_state_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// What a command can change: the drawing and what the screen shows of it.
typedef _Outcome = ({
  String drawing,
  MPTH2FileEditStateType state,
  Set<int> selected,
  int selectedPoints,
  double scale,
});

/// The commands of the drawing area by their name, as the menu bar of macOS
/// asks for them, and by their keys.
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
    locator.mpGeneralController.reset();

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-14-001-area_with_2_lines.th2'),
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

  /// Puts the drawing area in [state], with a selection that suits it.
  Future<void> enter(
    WidgetTester tester,
    TH2FileEditController controller,
    MPTH2FileEditStateType state,
  ) async {
    switch (state) {
      case MPTH2FileEditStateType.selectEmptySelection:
        controller.selectionController.deselectAllElements();
      case MPTH2FileEditStateType.selectNonEmptySelection:
        controller.selectionController.selectAllElements();
      case MPTH2FileEditStateType.editSingleLine:
        controller.selectionController.setSelectedElements(<THElement>[
          controller.th2File.getLines().first,
        ], setState: true);
      default:
    }
    controller.stateController.setState(state);
    await tester.pumpAndSettle();
    if (state == MPTH2FileEditStateType.editSingleLine) {
      controller.selectionController.selectAllEndPoints();
      await tester.pumpAndSettle();
    }
  }

  _Outcome outcomeOf(TH2FileEditController controller) => (
    drawing: TH2FileWriter().serialize(controller.th2File),
    state: controller.stateController.state.type,
    selected: controller.selectionController.mpSelectedElementsLogical.keys
        .toSet(),
    selectedPoints:
        controller.selectionController.selectedEndControlPoints.length,
    scale: controller.canvasScale,
  );

  Future<void> press(WidgetTester tester, MPShortcutKeys keys) async {
    final List<LogicalKeyboardKey> modifiers = <LogicalKeyboardKey>[
      if (keys.main) MPShortcutTestAux.mainModifier,
      if (keys.control) LogicalKeyboardKey.controlLeft,
      if (keys.alt) LogicalKeyboardKey.altLeft,
      if (keys.shift) LogicalKeyboardKey.shiftLeft,
    ];

    for (final LogicalKeyboardKey modifier in modifiers) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(keys.key!);
    for (final LogicalKeyboardKey modifier in modifiers.reversed) {
      await tester.sendKeyUpEvent(modifier);
    }
  }

  const Map<MPTH2FileEditStateType, List<MPShortcut>> commands =
      <MPTH2FileEditStateType, List<MPShortcut>>{
        MPTH2FileEditStateType.selectEmptySelection: <MPShortcut>[
          MPShortcut.addPoint,
          MPShortcut.addLine,
          MPShortcut.addArea,
          MPShortcut.addFreehandLine,
          MPShortcut.selectAll,
          MPShortcut.zoomOut,
        ],
        MPTH2FileEditStateType.selectNonEmptySelection: <MPShortcut>[
          MPShortcut.duplicate,
          MPShortcut.cut,
          MPShortcut.remove,
          MPShortcut.toggleClose,
          MPShortcut.toggleReverse,
          MPShortcut.toggleSmooth,
          MPShortcut.toggleVisibility,
          MPShortcut.mergeAreas,
          MPShortcut.simplifyLinesToStraight,
          MPShortcut.close,
        ],
        MPTH2FileEditStateType.editSingleLine: <MPShortcut>[
          MPShortcut.toggleSmooth,
          MPShortcut.toggleClose,
          MPShortcut.toggleReverse,
          MPShortcut.convertToStraight,
          MPShortcut.close,
        ],
      };

  for (final MapEntry<MPTH2FileEditStateType, List<MPShortcut>> entry
      in commands.entries) {
    testWidgets(
      '${entry.key.name}: a command does the same by its keys and its name',
      (WidgetTester tester) async {
        for (final MPShortcut command in entry.value) {
          final List<_Outcome> outcomes = <_Outcome>[];
          late _Outcome initial;

          for (final bool isByKeys in <bool>[true, false]) {
            final TH2FileEditController controller = await openFile(tester);

            await enter(tester, controller, entry.key);
            initial = outcomeOf(controller);
            expect(
              controller.stateController.canPerformCommand(command),
              isTrue,
              reason: command.name,
            );
            if (isByKeys) {
              await press(
                tester,
                command.keys.firstWhere(
                  (MPShortcutKeys keys) => keys.key != null,
                ),
              );
            } else {
              controller.stateController.performCommand(command);
            }
            await tester.pumpAndSettle();
            outcomes.add(outcomeOf(controller));
          }

          expect(
            outcomes.first.toString(),
            outcomes.last.toString(),
            reason: command.name,
          );
          expect(
            outcomes.first.toString(),
            isNot(initial.toString()),
            reason: '${command.name} did nothing',
          );
        }
      },
    );
  }

  testWidgets('no two commands of a state have the same keys', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    for (final MPTH2FileEditStateType state in <MPTH2FileEditStateType>[
      MPTH2FileEditStateType.selectEmptySelection,
      MPTH2FileEditStateType.selectNonEmptySelection,
      MPTH2FileEditStateType.editSingleLine,
      MPTH2FileEditStateType.addPoint,
      MPTH2FileEditStateType.addLine,
      MPTH2FileEditStateType.addArea,
      MPTH2FileEditStateType.elementRotate,
    ]) {
      if (state == MPTH2FileEditStateType.elementRotate) {
        await enter(
          tester,
          controller,
          MPTH2FileEditStateType.selectNonEmptySelection,
        );
      }
      await enter(tester, controller, state);

      final Map<String, MPShortcut> commandOfKeys = <String, MPShortcut>{};

      for (final MPShortcut command in MPShortcut.values) {
        if (controller.stateController.state.commandAction(command) == null) {
          continue;
        }
        for (final MPShortcutKeys keys in command.keys) {
          expect(
            commandOfKeys[keys.label] ?? command,
            command,
            reason: '${state.name}: ${keys.label} is also of ${command.name}',
          );
          commandOfKeys[keys.label] = command;
        }
      }
      expect(commandOfKeys, isNotEmpty);
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a command without anything to act on does not apply', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);
    final TH2FileEditStateController stateController =
        controller.stateController;

    await enter(
      tester,
      controller,
      MPTH2FileEditStateType.selectEmptySelection,
    );
    for (final MPShortcut command in const <MPShortcut>[
      MPShortcut.undo,
      MPShortcut.redo,
      MPShortcut.remove,
      MPShortcut.zoomToSelection,
      MPShortcut.editLine,
      MPShortcut.nextScrap,
      MPShortcut.toggleImages,
      MPShortcut.toggleGrids,
      MPShortcut.toggleHidden,
      MPShortcut.copy,
      MPShortcut.toggleReverse,
    ]) {
      expect(
        stateController.canPerformCommand(command),
        isFalse,
        reason: command.name,
      );
    }

    await enter(
      tester,
      controller,
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    expect(stateController.canPerformCommand(MPShortcut.copy), isTrue);
    expect(stateController.canPerformCommand(MPShortcut.joinLines), isTrue);
    expect(stateController.canPerformCommand(MPShortcut.toggleBorder), isFalse);
    expect(
      stateController.canPerformCommand(MPShortcut.panToOtherLineEnd),
      isFalse,
    );
    stateController.performCommand(MPShortcut.duplicate);
    expect(stateController.canPerformCommand(MPShortcut.undo), isTrue);
    await tester.pumpAndSettle();

    await enter(tester, controller, MPTH2FileEditStateType.editSingleLine);
    controller.selectionController.deselectAllEndPoints();
    expect(
      stateController.canPerformCommand(MPShortcut.addLinePoints),
      isFalse,
    );
    expect(stateController.canPerformCommand(MPShortcut.remove), isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('a command leaves the selection window zoom and acts', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    controller.stateController.setState(
      MPTH2FileEditStateType.selectionWindowZoom,
    );
    controller.stateController.performCommand(MPShortcut.addPoint);
    expect(
      controller.stateController.state.type,
      MPTH2FileEditStateType.addPoint,
    );
    await tester.pumpAndSettle();
  });
}
