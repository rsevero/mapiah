// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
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

  const MPUndoStep({
    required this.command,
    required this.fromState,
    required this.toState,
  });

  /// The step that takes the drawing back, for the other stack.
  MPUndoStep get reversed => MPUndoStep(
    command: command.copyWith(
      mapUndo: command.mapRedo,
      mapRedo: command.mapUndo,
    ),
    fromState: toState,
    toState: fromState,
  );

  MPUndoStep withCommand(MPUndoRedoCommand newCommand) =>
      MPUndoStep(command: newCommand, fromState: fromState, toState: toState);
}
