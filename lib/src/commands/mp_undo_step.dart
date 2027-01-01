// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_edit_base.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/src/commands/mp_undo_redo_command.dart';

/// An entry of a drawing's undo or redo stack: executing [command]'s undo
/// command takes the drawing from the state [fromState] to [toState].
///
/// The states are numbers `MPUndoRedoController` gives. Two equal numbers are
/// the same drawing, so it can tell whether the drawing is as it was saved.
/// See `docs/plans/2026-12-26-drawing-undo-history.md`.
class MPUndoStep {
  final MPUndoRedoCommand command;

  final int fromState;

  final int toState;

  /// For a text edit, the small steps of the text, oldest first, that lead
  /// from the text of [toState] to the one of [fromState]: what text mode
  /// undoes one by one. Empty for any other change.
  final List<MPTextUndoStep> textSteps;

  /// For a text edit with [textSteps], the text of one of its two states.
  final MPTextEditBase? textBase;

  /// The run of a project command the step belongs to, the same as in the
  /// steps of the other files it changed; null for any other change. See
  /// `docs/plans/2026-12-26-project-undo.md`.
  final int? groupID;

  const MPUndoStep({
    required this.command,
    required this.fromState,
    required this.toState,
    this.textSteps = const <MPTextUndoStep>[],
    this.textBase,
    this.groupID,
  });

  /// The step that takes the drawing back, for the other stack.
  MPUndoStep get reversed => MPUndoStep(
    command: command.copyWith(
      mapUndo: command.mapRedo,
      mapRedo: command.mapUndo,
    ),
    fromState: toState,
    toState: fromState,
    textSteps: MPTextUndoStepsAux.inverseOfAll(textSteps),
    textBase: textBase,
    groupID: groupID,
  );

  MPUndoStep get withoutGroup => MPUndoStep(
    command: command,
    fromState: fromState,
    toState: toState,
    textSteps: textSteps,
    textBase: textBase,
  );

  MPUndoStep withCommand(
    MPUndoRedoCommand newCommand, {
    List<MPTextUndoStep>? textSteps,
    MPTextEditBase? textBase,
  }) => MPUndoStep(
    command: newCommand,
    fromState: fromState,
    toState: toState,
    textSteps: textSteps ?? this.textSteps,
    textBase: textBase ?? this.textBase,
    groupID: groupID,
  );

  /// The text of [toState], from which [textSteps] start. Null when it isn't
  /// known.
  String? get toStateText {
    final MPTextEditBase? textBase = this.textBase;

    if (textBase == null) {
      return null;
    }

    return (textBase.state == toState)
        ? textBase.text
        : MPTextUndoStepsAux.apply(
            textBase.text,
            MPTextUndoStepsAux.inverseOfAll(textSteps),
          );
  }
}
