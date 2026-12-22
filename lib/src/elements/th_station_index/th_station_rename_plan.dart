// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_station_reference.dart';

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
}

/// How applying a rename ended.
enum THStationRenameStatus {
  renamed,

  /// The plan had a problem, or a file no longer has the lines read.
  failed,

  projectChanged,

  /// A `.th2` file in text mode has text with problems, so it can't leave
  /// text mode to be renamed ([THStationRenameResult.filePath]).
  th2TextHasProblems,

  /// A `.th2` file couldn't be read ([THStationRenameResult.filePath]).
  th2NotLoaded,
}

class THStationRenameResult {
  final THStationRenameStatus status;

  final String? filePath;

  const THStationRenameResult(this.status, {this.filePath});
}

/// A word of a `.th` file to rewrite: [oldWord] at [start]–[end] of line
/// [lineNumber] becomes [newWord]; [newLine] is the line after every edit
/// on it.
class THStationRenameTextEdit {
  final THStationReference reference;

  final String newWord;

  final String oldLine;

  final String newLine;

  const THStationRenameTextEdit({
    required this.reference,
    required this.newWord,
    required this.oldLine,
    required this.newLine,
  });
}

/// An option of a `.th2` file to rewrite with [newWord].
class TH2StationRenameEdit {
  final TH2StationReference reference;

  final String newWord;

  const TH2StationRenameEdit({required this.reference, required this.newWord});
}

/// What renaming a station changes, or why it can't be done. See
/// `docs/plans/2026-12-16-rename-station.md`, step 2.
class THStationRenamePlan {
  final List<THStationRenameTextEdit> textEdits;

  final List<TH2StationRenameEdit> th2Edits;

  final THStationRenameProblem? problem;

  /// The file whose `station-names` prefix or suffix the new name lacks,
  /// for [THStationRenameProblem.prefixMismatch].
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
    : textEdits = const <THStationRenameTextEdit>[],
      th2Edits = const <TH2StationRenameEdit>[],
      newContents = const <String, String>{},
      mergesWith = null;

  bool get canRename => problem == null;
}
