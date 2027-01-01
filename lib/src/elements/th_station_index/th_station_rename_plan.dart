// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';

/// Why a station can't be renamed to the name typed.
enum THStationRenameProblem {
  /// No name typed.
  empty,

  /// Characters Therion doesn't accept in a station name, or an `@`.
  invalidName,

  /// The station's own name.
  sameName,

  /// A centreline or scrap adds a `station-names` prefix or suffix the new
  /// name doesn't have, so it can't be written there.
  prefixMismatch,

  /// Nothing in the project names the station.
  noReferences,

  /// A `.th2` file couldn't be read ([THStationRenamePlan.problemFilePath]),
  /// so not every reference is known.
  th2NotLoaded,
}

/// What renaming a station changes, or why it can't be done. See
/// `docs/plans/2026-12-16-rename-station.md`, step 2.
class THStationRenamePlan {
  final List<THNameRenameTextEdit> textEdits;

  final List<TH2NameRenameEdit> th2Edits;

  final THStationRenameProblem? problem;

  /// The file whose `station-names` prefix or suffix the new name lacks,
  /// for [THStationRenameProblem.prefixMismatch], or that couldn't be read,
  /// for [THStationRenameProblem.th2NotLoaded].
  final String? problemFilePath;

  /// The full name of the station the new name already belongs to: renaming
  /// makes the two one station (decision 2).
  final String? mergesWith;

  /// The new contents of the `.th` files with [textEdits], by path.
  final Map<String, String> newContents;

  const THStationRenamePlan({
    required this.textEdits,
    required this.th2Edits,
    required this.newContents,
    this.problem,
    this.problemFilePath,
    this.mergesWith,
  });

  const THStationRenamePlan.failed(this.problem, {this.problemFilePath})
    : textEdits = const <THNameRenameTextEdit>[],
      th2Edits = const <TH2NameRenameEdit>[],
      newContents = const <String, String>{},
      mergesWith = null;

  bool get canRename => problem == null;
}

class THStationRenameResult {
  final THNameRenameStatus status;

  /// The `.th2` file that stopped the rename.
  final String? filePath;

  /// The plan's problem, when [status] is [THNameRenameStatus.failed].
  final THStationRenameProblem? problem;

  const THStationRenameResult(this.status, {this.filePath, this.problem});
}
