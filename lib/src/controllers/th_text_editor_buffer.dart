// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show TextRange;

import 'package:flutter/widgets.dart' show FocusNode;
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_lexical_types.dart';
import 'package:mapiah/src/controllers/th_text_editor_find_controller.dart';

/// What `THTextEditorWidget` reads and calls on the text it edits. Implemented
/// by the project text editor controller and the TH2 text session controller.
abstract interface class THTextEditorBuffer {
  String get content;

  /// Replaces the content. [cursorOffset] is the cursor offset in
  /// [newContent] after the change, when known. [undoMode] and
  /// [undoGroupID] say how the change enters the undo history (see
  /// `docs/plans/2026-12-16-text-file-undo-history.md`), and
  /// [selectionBefore] is the selection undo gives back. Returns whether the
  /// change was accepted.
  bool setContent(
    String newContent, {
    int? cursorOffset,
    MPTextUndoMode undoMode = MPTextUndoMode.typing,
    int? undoGroupID,
    MPTextSelection? selectionBefore,
  });

  /// Whether [undo] has a step to undo.
  bool get canUndo;

  /// Whether [redo] has a step to redo.
  bool get canRedo;

  /// Undoes the last step of the text: the new text and the selection to
  /// show, or null when nothing changed.
  MPTextUndoResult? undo();

  /// Redoes the last undone step, as [undo] does.
  MPTextUndoResult? redo();

  bool get isDirty;

  /// The line ending Enter inserts.
  String get lineEnding;

  THTextEditorLanguage get language;

  /// The kind of file autocomplete suggests words for.
  THTextCompletionDialect get completionDialect;

  /// The canonical path of the edited file, whose project names and
  /// neighbouring files autocomplete suggests; empty when there is none.
  String get completionFilePath;

  /// Gives the tokens of [content] that are in the lines from the offset
  /// `start`, where a line starts, to `end`, where one starts or the text
  /// ends; tokens of other lines may come with them. Read it where [content]
  /// is observed: the function it gives reads nothing of the buffer, so it can
  /// be called later, as during the layout.
  List<THTextEditorToken> Function(int start, int end) get tokensIn;

  int get cursorLine;

  void setCursorPosition({required int line, required int column});

  /// 0-based line to scroll to, or `null`.
  int? get pendingScrollToLine;

  void clearPendingScrollToLine();

  /// An exact selection to apply once the widget has synchronized content.
  TextRange? get pendingSelectionRange;

  /// Whether applying [pendingSelectionRange] also focuses the text field.
  bool get pendingSelectionRequestsFocus;

  void clearPendingSelectionRange();

  /// How many lines to show above and below the change an undo or redo shows,
  /// or [pendingSelectionRange], if there are as many.
  int get contextLinesAroundChange;

  /// The main field's scroll offset: its initial offset and the target of the
  /// widget's scroll listener.
  double get lastScrollOffset;

  set lastScrollOffset(double offset);

  /// The editor's wrapper focus node, for Tab and Esc.
  FocusNode get textEditorFocusNode;

  /// The main text field's focus node, for typing.
  FocusNode get textFieldFocusNode;

  List<THTextEditorDiagnostic> get diagnostics;

  /// Whether the toolbar's Save is enabled.
  bool get canSave;

  /// Whether every buffer mutation is refused.
  bool get isReadOnly;

  /// The Revert button's tooltip, or `null` for the default one.
  String? get revertTooltip;

  Future<void> save();

  Future<void> revert();

  /// Changes whenever a new text session starts, as on a new `.th2` text
  /// mode baseline: the field remounts.
  int get baselineRevision;

  /// Whether the buffer changed since its baseline, even when undo restored
  /// it.
  bool get hasTextEdits;

  /// The text the overview ruler compares [content] with to mark changed
  /// lines: the file as last loaded or saved. For a drawing never saved, the
  /// text its text session started with.
  String get savedContent;

  /// Whether undo, or redo, has anything to do, in the text or in the
  /// drawing: the toolbar's buttons.
  bool hasHistory({required bool redo});

  /// Whether the next undo or redo is the drawing's, not the text's: the
  /// text is the drawing's and has no step of its own to undo or redo.
  bool wantsCanvasHistory({required bool redo});

  /// Undoes or redoes the drawing's history: see [wantsCanvasHistory].
  Future<void> requestCanvasHistory({required bool redo});

  THTextEditorFindController get find;
}
