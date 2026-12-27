// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What a `TH2TextEditController` needs from the controller that owns its
/// file. `TH2FileEditController` implements it, so the text session has no
/// operation coordinator of its own.
abstract interface class TH2TextEditOwner {
  /// The file's name, for validation.
  String get filename;

  /// The `TH2File`'s MPID, for validation.
  int get th2FileMPID;

  /// The file's line ending: Enter's ending and the validation default.
  String get defaultLineEnding;

  bool get isDisposed;

  /// Whether the file can be saved. Observable.
  bool get canSave;

  /// The operation-owned buffer lock. Observable.
  bool get isBufferLocked;

  /// Takes the buffer lock. Taking it while held changes nothing.
  void acquireBufferLock();

  /// Releases the buffer lock. Only an owner operation releases it,
  /// unconditionally at its end; releasing it when not held changes nothing.
  void releaseBufferLock();

  Future<void> save();

  /// The gated operation that ends the text session without an apply.
  Future<void> discardTextEdits();

  /// The gated undo or redo of the drawing's history in text mode, while the
  /// session's text is the drawing's.
  Future<void> requestCanvasHistory({required bool redo});

  /// Whether the drawing's history has something to undo, or to redo.
  /// Observable.
  bool hasCanvasHistory({required bool redo});

  /// The gated return to the canvas after an undo or redo in a text shown by
  /// an undo or redo made there: the text stays while it has errors.
  Future<void> followTextHistory({required bool redo});

  /// The gated undo or redo of the text edit whose steps the session loaded,
  /// once its text went through all of them: the drawing follows the text.
  Future<void> finishLoadedTextEdit({required bool redo});
}
