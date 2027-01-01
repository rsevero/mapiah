// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';

/// Why a scrap can't be renamed to the ID typed.
enum THScrapRenameProblem {
  /// No ID typed.
  empty,

  /// Characters Therion doesn't accept in a scrap's ID, such as a space or
  /// `@`.
  invalidID,

  /// The scrap's own ID.
  sameID,

  /// Another object of the same namespace has the ID
  /// ([THScrapRenamePlan.objectWithID]).
  idTaken,

  /// Nothing names the scrap, not even its `scrap` line: the files read
  /// don't have it.
  noReferences,

  /// A `.th2` file couldn't be read ([THScrapRenamePlan.filePath]), so not
  /// every reference is known.
  th2NotLoaded,
}

/// What renaming a scrap changes, or why it can't be done. See
/// `docs/plans/2026-12-25-rename-scrap.md`, step 5.
class THScrapRenamePlan {
  /// One per changed reference, in the order of the references.
  final List<THNameRenameTextEdit> textEdits;

  /// One per changed reference. The new word of an `endscrap` is empty when
  /// its ID is removed.
  final List<TH2NameRenameEdit> th2Edits;

  /// The new contents of the `.th` and thconfig files with [textEdits], by
  /// path.
  final Map<String, String> newContents;

  /// Whether an `endscrap` loses its ID, because Therion doesn't accept the
  /// new one there.
  final bool removesEndscrapID;

  final THScrapRenameProblem? problem;

  /// The object that has the ID, for [THScrapRenameProblem.idTaken].
  final THObjectWithID? objectWithID;

  /// The file not read, for [THScrapRenameProblem.th2NotLoaded].
  final String? filePath;

  const THScrapRenamePlan({
    required this.textEdits,
    required this.th2Edits,
    required this.newContents,
    required this.removesEndscrapID,
  }) : problem = null,
       objectWithID = null,
       filePath = null;

  const THScrapRenamePlan.failed(
    this.problem, {
    this.objectWithID,
    this.filePath,
  }) : textEdits = const <THNameRenameTextEdit>[],
       th2Edits = const <TH2NameRenameEdit>[],
       newContents = const <String, String>{},
       removesEndscrapID = false;

  bool get canRename => problem == null;
}

class THScrapRenameResult {
  final THNameRenameStatus status;

  /// The `.th2` file that stopped the rename.
  final String? filePath;

  /// The plan's problem, when [status] is [THNameRenameStatus.failed].
  final THScrapRenameProblem? problem;

  const THScrapRenameResult(this.status, {this.filePath, this.problem});
}
