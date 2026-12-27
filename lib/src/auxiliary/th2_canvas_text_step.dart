// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_apply_session.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';

/// The text an undo or redo on the canvas leads to, halfway through a text
/// edit of the drawing's history, to be applied without opening text mode.
/// See `docs/plans/2026-12-26-drawing-undo-history.md`.
class TH2CanvasTextStep implements TH2TextApplySession {
  @override
  final String content;

  @override
  final String initialContent;

  @override
  final TH2TextLineMap initialLineMap;

  @override
  final List<MPTextUndoStep> textSteps;

  @override
  final TH2LoadedTextEdit? loadedTextEdit;

  @override
  final List<MPTextUndoStep> undoneTextSteps;

  @override
  final TH2TextValidationCache validationCache = TH2TextValidationCache();

  /// Whether the drawing still is the one the step starts from.
  final bool Function() _isCurrent;

  TH2CanvasTextStep._({
    required this.content,
    required this.initialContent,
    required this.initialLineMap,
    required this.textSteps,
    required this.loadedTextEdit,
    required this.undoneTextSteps,
    required bool Function() isCurrent,
  }) : _isCurrent = isCurrent;

  /// [count] steps into the text edit whose steps are [editSteps], oldest
  /// first, from the drawing's text [initialContent]: its end, or with
  /// [redo] its start. Null when the steps don't fit the text.
  static TH2CanvasTextStep? intoTextEdit({
    required String initialContent,
    required TH2TextLineMap initialLineMap,
    required List<MPTextUndoStep> editSteps,
    required int count,
    required bool redo,
    required bool Function() isCurrent,
  }) {
    final int kept = redo ? count : editSteps.length - count;
    final List<MPTextUndoStep> keptSteps = editSteps.sublist(0, kept);
    final List<MPTextUndoStep> undoneSteps = editSteps.sublist(kept);
    final List<MPTextUndoStep> textSteps = redo
        ? keptSteps
        : MPTextUndoStepsAux.inverseOfAll(undoneSteps);
    final String? content = MPTextUndoStepsAux.apply(initialContent, textSteps);
    final String? otherEndText = MPTextUndoStepsAux.apply(
      initialContent,
      redo ? editSteps : MPTextUndoStepsAux.inverseOfAll(editSteps),
    );

    if ((content == null) || (otherEndText == null)) {
      return null;
    }

    return TH2CanvasTextStep._(
      content: content,
      initialContent: initialContent,
      initialLineMap: initialLineMap,
      textSteps: textSteps,
      loadedTextEdit: TH2LoadedTextEdit(
        isRedo: redo,
        keptSteps: keptSteps,
        undoneSteps: undoneSteps,
        typedSteps: const <MPTextUndoStep>[],
        otherEndText: otherEndText,
      ),
      undoneTextSteps: const <MPTextUndoStep>[],
      isCurrent: isCurrent,
    );
  }

  /// The first [count] of [undoneText], the steps that bring back text typed
  /// and undone in text mode. Null when they don't fit the text.
  static TH2CanvasTextStep? intoUndoneText({
    required String initialContent,
    required TH2TextLineMap initialLineMap,
    required List<MPTextUndoStep> undoneText,
    required int count,
    required bool Function() isCurrent,
  }) {
    final List<MPTextUndoStep> textSteps = undoneText.sublist(0, count);
    final String? content = MPTextUndoStepsAux.apply(initialContent, textSteps);

    if (content == null) {
      return null;
    }

    return TH2CanvasTextStep._(
      content: content,
      initialContent: initialContent,
      initialLineMap: initialLineMap,
      textSteps: textSteps,
      loadedTextEdit: null,
      undoneTextSteps: undoneText.sublist(count),
      isCurrent: isCurrent,
    );
  }

  @override
  int get sessionRevision => 0;

  @override
  bool get isOpen => _isCurrent();

  @override
  int get cursorLine => 0;

  /// There is no text field to lock.
  @override
  void lockBuffer() {}
}
