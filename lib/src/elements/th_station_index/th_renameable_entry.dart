// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// A survey, a scrap or a station of the project, as the field of its rename
/// dialog offers it.
abstract interface class THRenameableEntry {
  /// Its own ID.
  String get id;

  /// Therion's full name of it: `main.cave`, `xs@main.cave`.
  String get fullName;

  String get filePath;

  /// Null when unknown.
  int? get lineNumber;
}
