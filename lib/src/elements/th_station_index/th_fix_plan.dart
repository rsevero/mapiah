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

/// What the _Fix station…_ dialog shows for a station: its `fix` line, when
/// it has one, and the coordinate system in effect where its lines go.
class THFixStationInfo {
  /// The station's first `fix` line; null when it has none.
  final int? fixLineNumber;

  /// The number of `fix` lines of the station in its centreline.
  final int fixCount;

  /// The coordinates written on [fixLineNumber]; null without a readable
  /// one.
  final ({String x, String y, String z})? values;

  /// The `cs` in effect for the station's `fix` line, or where a new one
  /// goes; null when there is none.
  final String? cs;

  const THFixStationInfo({
    required this.fixLineNumber,
    required this.fixCount,
    required this.values,
    required this.cs,
  });

  bool get isFixed => fixLineNumber != null;
}

/// How writing a `fix` line ended.
enum THFixStatus { added, updated, projectChanged, failed }
