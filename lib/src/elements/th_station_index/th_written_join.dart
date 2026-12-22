// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';

/// A `join` line of one of the project's `.th` or `.th2` files. See
/// `docs/plans/2026-12-22-join-command.md`, phases 5 and 6.
class THWrittenJoin {
  /// The line as it was read.
  final THJoin join;

  /// The canonical path of the file holding it.
  final String filePath;

  /// The survey its items are named from; null at the top level.
  final THSurveyNode? context;

  /// That survey's ids, nearest first; empty at the top level.
  final List<String> namespace;

  /// The element holding the line, when it is in a `.th2` file.
  final int? th2MPID;

  const THWrittenJoin({
    required this.join,
    required this.filePath,
    required this.context,
    required this.namespace,
    this.th2MPID,
  });

  /// Whether Mapiah only shows the line: those of `.th2` files.
  bool get isReadOnly => th2MPID != null;
}
