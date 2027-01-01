// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';

/// Why a file of the project can't be renamed to the name typed.
enum THFileRenameProblem {
  /// The file isn't a configuration, `.th` or `.th2` file of the project, or
  /// it is missing.
  notRenameable,

  /// No name typed.
  empty,

  /// The file's own name.
  sameName,

  /// Characters, or a whole name, a file can't have.
  invalidName,

  /// The name of a configuration file ends in `.th` or `.th2`, with which
  /// Mapiah would take it for another kind of file.
  otherKindOfFile,

  /// A file on disk, an open tab or a missing file of the project has the
  /// name.
  nameTaken,

  /// The encoding of a file that reads this one
  /// ([THFileRenamePlan.includeLine]) can't write the name.
  notInEncoding,

  /// With the new name, a line ([THFileRenamePlan.includeLine]) would read
  /// another file than it should, as Therion finds it through its search
  /// path.
  readsAnotherFile,

  /// The path couldn't be found in a line that reads the file
  /// ([THFileRenamePlan.includeLine]).
  lineNotUnderstood,
}

/// A line that reads the renamed file: [oldText] becomes [newText]. Both
/// have more than one line when the line is continued on others.
class THFileRenameEdit {
  final THIncludeLine includeLine;

  final String oldText;

  final String newText;

  const THFileRenameEdit({
    required this.includeLine,
    required this.oldText,
    required this.newText,
  });
}

/// What renaming a file of the project changes, or why it can't be done. See
/// `docs/plans/2026-12-27-rename-project-file.md`, step 2.
class THFileRenamePlan {
  /// The canonical path the file gets; empty when it can't be renamed.
  final String newPath;

  /// One per line that reads the file.
  final List<THFileRenameEdit> edits;

  /// The new contents of the files with [edits], by path.
  final Map<String, String> newContents;

  final THFileRenameProblem? problem;

  /// The line [problem] is about, if any.
  final THIncludeLine? includeLine;

  const THFileRenamePlan({
    required this.newPath,
    required this.edits,
    required this.newContents,
  }) : problem = null,
       includeLine = null;

  const THFileRenamePlan.failed(this.problem, {this.includeLine})
    : newPath = '',
      edits = const <THFileRenameEdit>[],
      newContents = const <String, String>{};

  bool get canRename => problem == null;
}
