// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

enum THLineEditKind {
  /// Puts a new line before [THLineEdit.lineNumber].
  insert,

  /// Replaces the line [THLineEdit.lineNumber].
  replace,

  /// Removes the line [THLineEdit.lineNumber].
  remove,
}

/// One change to a line of a project file, by its 1-based number in the
/// file as it is before any edit. `THProjectTextEditAux.applyLineEdits`
/// applies several of them at once.
class THLineEdit {
  final THLineEditKind kind;

  final int lineNumber;

  /// The new line, without line ending; empty for [THLineEditKind.remove].
  final String line;

  const THLineEdit.insert(this.lineNumber, this.line)
    : kind = THLineEditKind.insert;

  const THLineEdit.replace(this.lineNumber, this.line)
    : kind = THLineEditKind.replace;

  const THLineEdit.remove(this.lineNumber)
    : kind = THLineEditKind.remove,
      line = '';

  @override
  String toString() => 'THLineEdit($kind, $lineNumber, "$line")';
}
