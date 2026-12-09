// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:path/path.dart' as p;

/// What a file the user opens is, by its extension.
///
/// See `docs/plans/2026-12-09-open-loose-th-th2-files.md`, decision 1.
enum MPOpenFileKind {
  /// A `thconfig`, whatever its name: opened as a project.
  config,

  /// A `.th` file: opened as a project without a configuration file.
  data,

  /// A `.th2` file: opened as a canvas tab, not as a project.
  th2,
}

class MPOpenFileAux {
  MPOpenFileAux._();

  static const String th2Extension = '.th2';
  static const String thExtension = '.th';

  /// The kind of [path], by its extension, case-insensitively: `.th2` is
  /// [MPOpenFileKind.th2], `.th` is [MPOpenFileKind.data] and anything else,
  /// no extension included, is [MPOpenFileKind.config].
  static MPOpenFileKind kindOf(String path) {
    final String extension = p.extension(path).toLowerCase();

    switch (extension) {
      case th2Extension:
        return MPOpenFileKind.th2;
      case thExtension:
        return MPOpenFileKind.data;
      default:
        return MPOpenFileKind.config;
    }
  }

  /// The project root shape for a project of [kind]; `null` for
  /// [MPOpenFileKind.th2], which isn't opened as a project.
  static THProjectShape? shapeFor(MPOpenFileKind kind) {
    switch (kind) {
      case MPOpenFileKind.config:
        return THProjectShape.config;
      case MPOpenFileKind.data:
        return THProjectShape.data;
      case MPOpenFileKind.th2:
        return null;
    }
  }

  /// The project root shape for [path]: see [kindOf] and [shapeFor].
  static THProjectShape? shapeForPath(String path) => shapeFor(kindOf(path));
}
