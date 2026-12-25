// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What an object with an ID in a survey's namespace is.
enum THObjectWithIDKind {
  area,
  centreline,
  line,
  map,
  point,
  scrap,
  station,
  survey,
}

/// An object of the project with an ID, and where it is written.
class THObjectWithID {
  final THObjectWithIDKind kind;

  final String id;

  final String filePath;

  /// Null for an object of a `.th2` file.
  final int? lineNumber;

  const THObjectWithID({
    required this.kind,
    required this.id,
    required this.filePath,
    this.lineNumber,
  });
}
