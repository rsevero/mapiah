// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Why a coordinate system typed in the _Coordinate systems_ dialog is
/// refused.
enum THCoordinateSystemProblem {
  /// Not a system Therion knows.
  unknown,

  /// A system Therion knows but can't write its output in.
  notForOutput,
}

/// What _Coordinate systems…_ writes: the new content of each changed file,
/// by canonical path, in the order the files are changed.
class THCoordinateSystemsPlan {
  final Map<String, String> newContents;

  /// How many lines change, over all files.
  final int changedLineCount;

  const THCoordinateSystemsPlan({
    required this.newContents,
    required this.changedLineCount,
  });

  bool get isEmpty => newContents.isEmpty;
}

enum THCoordinateSystemsStatus {
  /// Every file got its changes.
  applied,

  /// A file no longer has the lines the dialog showed; nothing changed.
  failed,

  /// The project was closed or replaced meanwhile; files already changed
  /// keep their changes.
  projectChanged,
}
