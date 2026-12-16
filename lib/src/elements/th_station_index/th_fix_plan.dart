// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The `cs` and `fix` lines a station's `fix` gets in its centreline, and the
/// file's content with them (`docs/plans/2026-12-16-fix-station-dialog.md`).
class THFixPlan {
  final String filePath;

  /// The `cs` and `fix` lines as written, with their indentation.
  final List<String> lines;

  /// The 1-based number the `fix` line has in [newContent].
  final int fixLineNumber;

  final String newContent;

  /// Whether an existing `fix` line is edited, rather than a new one added.
  final bool isUpdate;

  const THFixPlan({
    required this.filePath,
    required this.lines,
    required this.fixLineNumber,
    required this.newContent,
    required this.isUpdate,
  });
}

/// How writing a `fix` line ended.
enum THFixStatus { added, updated, projectChanged, failed }
