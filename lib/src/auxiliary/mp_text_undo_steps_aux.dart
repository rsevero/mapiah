// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';

/// Lists of text undo steps, oldest first, that lead from one text to
/// another: what a drawing's undo history keeps of each text edit. See
/// `docs/plans/2026-12-26-drawing-undo-history.md`.
class MPTextUndoStepsAux {
  /// The step that takes [step] back.
  static MPTextUndoStep inverseOf(MPTextUndoStep step) => MPTextUndoStep(
    offset: step.offset,
    removed: step.inserted,
    inserted: step.removed,
    selectionBefore: step.selectionAfter,
    selectionAfter: step.selectionBefore,
    groupID: step.groupID,
    isCommand: step.isCommand,
    time: step.time,
  );

  /// The steps that lead back from the last text of [steps] to the first.
  static List<MPTextUndoStep> inverseOfAll(List<MPTextUndoStep> steps) =>
      <MPTextUndoStep>[
        for (final MPTextUndoStep step in steps.reversed) inverseOf(step),
      ];

  /// The single step that turns [oldText] into [newText]; none when they are
  /// equal.
  static List<MPTextUndoStep> between(String oldText, String newText) =>
      (MPTextUndoHistory()
            ..record(oldText: oldText, newText: newText, isCommand: true))
          .undoSteps;

  /// The text [steps] make of [text], or null when they don't fit it.
  static String? apply(String text, List<MPTextUndoStep> steps) {
    for (final MPTextUndoStep step in steps) {
      if (!text.startsWith(step.removed, step.offset.clamp(0, text.length)) ||
          (step.offset > text.length)) {
        return null;
      }

      text = text.replaceRange(
        step.offset,
        step.offset + step.removed.length,
        step.inserted,
      );
    }

    return text;
  }
}
