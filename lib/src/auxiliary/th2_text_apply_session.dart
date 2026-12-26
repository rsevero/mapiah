// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';

/// What applying a text buffer to the model needs from a text session.
abstract interface class TH2TextApplySession {
  /// Changes whenever the session ends or is replaced.
  int get sessionRevision;

  bool get isOpen;

  /// The current buffer.
  String get content;

  /// The live model's text when the session started, or in a raw session
  /// (a broken file's) the decoded disk text of the file.
  String get initialContent;

  /// The writer map of [initialContent], or in a raw session an unowned map
  /// ([TH2TextLineMap.unowned]).
  TH2TextLineMap get initialLineMap;

  /// The raw cursor line, 0-based.
  int get cursorLine;

  TH2TextValidationCache get validationCache;

  /// The text undo steps, oldest first, that lead from [initialContent] to
  /// [content], or none when they aren't known.
  List<MPTextUndoStep> get textSteps;

  /// The text edit of the drawing's history the session is halfway through,
  /// or null.
  TH2LoadedTextEdit? get loadedTextEdit;

  /// Text typed and undone that nothing else keeps, as the steps that redo it
  /// from [content].
  List<MPTextUndoStep> get undoneTextSteps;

  /// Takes the operation-owned buffer lock.
  void lockBuffer();
}

/// A text edit of the drawing's history that text mode is halfway through.
class TH2LoadedTextEdit {
  /// Whether it was being redone: the drawing is at its start, not its end.
  final bool isRedo;

  /// Its steps still in the text, oldest first.
  final List<MPTextUndoStep> keptSteps;

  /// Its steps not in the text, the ones after [keptSteps].
  final List<MPTextUndoStep> undoneSteps;

  /// What was typed after [keptSteps].
  final List<MPTextUndoStep> typedSteps;

  /// The text of the edit's other end, the one the drawing isn't at.
  final String otherEndText;

  const TH2LoadedTextEdit({
    required this.isRedo,
    required this.keptSteps,
    required this.undoneSteps,
    required this.typedSteps,
    required this.otherEndText,
  });
}

/// The outcome of `TH2FileEditController.applyTextContent`.
sealed class TH2TextApplyResult {
  const TH2TextApplyResult();
}

/// The text was applied as one canvas undo step.
class TH2TextApplyApplied extends TH2TextApplyResult {
  /// The live writer map after the apply.
  final TH2TextLineMap lineMap;

  /// The mapped cursor line in [lineMap].
  final int cursorLine;

  const TH2TextApplyApplied(this.lineMap, this.cursorLine);
}

/// The text describes the live model already: nothing changed.
class TH2TextApplyUnchanged extends TH2TextApplyResult {
  final TH2TextLineMap lineMap;
  final int cursorLine;

  const TH2TextApplyUnchanged(this.lineMap, this.cursorLine);
}

/// The text is invalid: nothing changed.
class TH2TextApplyRejected extends TH2TextApplyResult {
  final List<TH2TextDiagnostic> diagnostics;

  /// The text [diagnostics] describe.
  final String content;

  const TH2TextApplyRejected(this.diagnostics, {required this.content});
}

/// The session ended, was replaced or the controller was disposed during
/// validation: nothing changed.
class TH2TextApplyCancelled extends TH2TextApplyResult {
  const TH2TextApplyCancelled();
}

/// A rejected text buffer and the diagnostics that describe it, shown by
/// the text mode's "can't apply" banner while the buffer still equals it.
class TH2TextApplyRejection {
  final String content;

  final List<TH2TextDiagnostic> diagnostics;

  const TH2TextApplyRejection({
    required this.content,
    required this.diagnostics,
  });
}
