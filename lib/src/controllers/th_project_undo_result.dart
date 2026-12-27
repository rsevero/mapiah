// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';

enum THProjectUndoStatus {
  /// Undone or redone in all the files.
  done,

  /// Nothing changed: some files changed since the command, or lost their
  /// undo history.
  blocked,

  /// Nothing changed: a file is being saved, another undo is running or the
  /// project changed.
  notNow,
}

/// What `THProjectController.undoProjectCommand` did.
class THProjectUndoResult {
  final THProjectUndoStatus status;

  /// The canonical paths of the files that prevented it, when
  /// [THProjectUndoStatus.blocked].
  final List<String> blockingPaths;

  /// The new text of each text file, by its canonical path, when
  /// [THProjectUndoStatus.done].
  final Map<String, MPTextUndoResult> textResults;

  const THProjectUndoResult(
    this.status, {
    this.blockingPaths = const <String>[],
    this.textResults = const <String, MPTextUndoResult>{},
  });
}
