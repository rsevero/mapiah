// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_renameable_entry.dart';

/// A survey of the project, as a survey field offers it: its full path,
/// nearest first, and where its `survey` line is.
class THSurveyEntry implements THRenameableEntry {
  final List<String> fullPath;

  @override
  final String filePath;

  @override
  final int lineNumber;

  const THSurveyEntry({
    required this.fullPath,
    required this.filePath,
    required this.lineNumber,
  });

  /// The survey's own id.
  @override
  String get id => fullPath.first;

  /// Therion's full name of the survey: `main.cave`.
  @override
  String get fullName => fullPath.join('.');
}
