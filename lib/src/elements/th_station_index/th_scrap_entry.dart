// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_renameable_entry.dart';

/// A scrap of the project, as a scrap field offers it, and where its `scrap`
/// line is.
class THScrapEntry implements THRenameableEntry {
  @override
  final String id;

  /// The ids of the surveys around the scrap, nearest first.
  final List<String> surveyPath;

  /// The full path of the survey whose namespace the scrap is in: as
  /// [surveyPath], without the nearest surveys with `-namespace off`.
  final List<String> namespace;

  @override
  final String filePath;

  @override
  final int? lineNumber;

  /// The scrap in its `.th2` file; null for one written in a `.th` file.
  final int? elementMPID;

  const THScrapEntry({
    required this.id,
    required this.surveyPath,
    required this.namespace,
    required this.filePath,
    required this.lineNumber,
    this.elementMPID,
  });

  @override
  String get fullName => namespace.isEmpty ? id : '$id@${namespace.join('.')}';
}
