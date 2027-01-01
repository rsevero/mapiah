// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _valid =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

/// The saved point of a drawing's undo history (step A1 of
/// `docs/plans/2026-12-26-drawing-undo-history.md`).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  MPCommand addPointCommand(TH2FileEditController controller, double x) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    return MPAddPointCommand(
      newPoint: THPoint.pointTypeFromString(
        parentMPID: scrapMPID,
        pointTypeString: 'station',
        position: THPositionPart(coordinates: Offset(x, 5)),
      ),
      posCommand: null,
    );
  }

  void addPoint(TH2FileEditController controller, double x) =>
      controller.execute(addPointCommand(controller, x));

  String textOf(TH2FileEditController controller) =>
      controller.serializeForTextMode().$1;

  test('undoing every change clears the unsaved mark; redo sets it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    expect(controller.hasUnsavedChanges, isFalse);

    addPoint(controller, 5);
    addPoint(controller, 6);

    expect(controller.hasUnsavedChanges, isTrue);

    controller.undo();

    expect(controller.hasUnsavedChanges, isTrue);

    controller.undo();

    expect(controller.hasUnsavedChanges, isFalse);
    expect(controller.canSave, isFalse);

    controller.redo();

    expect(controller.hasUnsavedChanges, isTrue);
    expect(controller.canSave, isTrue);
  });

  test('a new change after undos keeps the states of the steps copied '
      'back', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );
    final String savedText = textOf(controller);

    addPoint(controller, 5);
    addPoint(controller, 6);
    addPoint(controller, 7);
    controller.undo();
    controller.undo();
    controller.undo();
    addPoint(controller, 8);

    /// The 3 steps, forth and back, and the new one.
    expect(controller.undoCount, 7);

    final List<bool> isMarked = <bool>[];

    /// The mark is there exactly when the drawing differs from the saved
    /// one, at every step.
    while (controller.hasUndo) {
      controller.undo();
      isMarked.add(controller.hasUnsavedChanges);

      expect(
        controller.hasUnsavedChanges,
        textOf(controller) != savedText,
        reason: 'after ${isMarked.length} undos',
      );
    }

    expect(isMarked, <bool>[false, true, true, true, true, true, false]);

    while (controller.hasRedo) {
      controller.redo();

      expect(controller.hasUnsavedChanges, textOf(controller) != savedText);
    }
  });

  test('a substituted step and a reverted one keep the mark right', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    addPoint(controller, 5);
    controller.executeSubstitutingLastUndo(addPointCommand(controller, 6));

    expect(controller.undoCount, 1);
    expect(controller.hasUnsavedChanges, isTrue);

    controller.revertLastUndoWithoutRedo();

    expect(controller.hasUnsavedChanges, isFalse);

    addPoint(controller, 7);
    controller.executeSubstitutingLastUndo(addPointCommand(controller, 8));
    controller.undo();

    expect(controller.hasUnsavedChanges, isFalse);
  });

  test('clearing the history makes the drawing the saved one', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    addPoint(controller, 5);
    controller.undoRedoController.clearUndoRedoStack();
    controller.updateUndoRedoStatus();

    expect(controller.hasUnsavedChanges, isFalse);

    addPoint(controller, 6);

    expect(controller.hasUnsavedChanges, isTrue);

    controller.undo();

    expect(controller.hasUnsavedChanges, isFalse);
  });
}
