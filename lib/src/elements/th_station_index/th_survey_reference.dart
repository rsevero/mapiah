// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
/// A survey of the project, as a survey field offers it: its full path,
/// nearest first, and where its `survey` line is.
class THSurveyEntry {
  final List<String> fullPath;

  final String filePath;

  final int lineNumber;

  const THSurveyEntry({
    required this.fullPath,
    required this.filePath,
    required this.lineNumber,
  });

  /// The survey's own id.
  String get id => fullPath.first;

  /// Therion's full name of the survey: `main.cave`.
  String get fullName => fullPath.join('.');
}
