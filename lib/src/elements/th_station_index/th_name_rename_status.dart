// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// How applying the rename of a survey, a scrap or a station ended.
enum THNameRenameStatus {
  renamed,

  /// The plan had a problem.
  failed,

  projectChanged,

  /// A `.th2` file in text mode has text with problems, so it can't leave
  /// text mode to be renamed (the result's `filePath`).
  th2TextHasProblems,

  /// A `.th2` file couldn't be read (the result's `filePath`).
  th2NotLoaded,
}
