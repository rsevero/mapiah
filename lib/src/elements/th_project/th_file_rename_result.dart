// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';

/// How renaming a file of the project ended. Nothing changed, unless it is
/// [renamed] or [notRenamedBack].
enum THFileRenameStatus {
  renamed,

  /// The plan had a problem ([THFileRenameResult.plan]).
  refused,

  /// The project is being parsed, or a file read, saved or renamed.
  busy,

  /// The file couldn't be renamed on disk
  /// ([THFileRenameResult.errorMessage]).
  notRenamedOnDisk,

  /// The project changed meanwhile.
  projectChanged,

  /// The project couldn't be parsed with the new name.
  notParsed,

  /// The rename had to be given up, as in [projectChanged] and
  /// [notParsed], but the file couldn't get its old name back: on disk it
  /// has the new one, and the project still reads the old one.
  notRenamedBack,
}

class THFileRenameResult {
  final THFileRenameStatus status;

  /// What was to change; null when [status] is [THFileRenameStatus.busy].
  final THFileRenamePlan? plan;

  /// What the system says, for [THFileRenameStatus.notRenamedOnDisk].
  final String? errorMessage;

  const THFileRenameResult(this.status, {this.plan, this.errorMessage});
}
