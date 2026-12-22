// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';

/// An edited `join` line ready to be written: where it was, or moved to a
/// place from which it can name all its items. See
/// `docs/plans/2026-12-22-join-command.md`, phase 5.
class THJoinEditPlan extends THProjectCommandPlan {
  /// Where the line moves to; null when it stays where it is.
  final THProjectCommandPlace? movedTo;

  /// The file the line leaves and its content without it; null when the line
  /// stays in its file, whose [newContent] then has every change.
  final ({String filePath, String newContent})? leftFile;

  const THJoinEditPlan({
    required super.filePath,
    required super.line,
    required super.lineNumber,
    required super.newContent,
    this.movedTo,
    this.leftFile,
  });
}
