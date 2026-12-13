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

/// What the running Mapiah does with a file it is asked to open. See
/// `docs/plans/2026-12-13-file-associations.md`, section 6.2.
enum MPOpenFileAction {
  /// A `.th2`: opens in a canvas tab, or brings its tab to the front.
  th2Tab,

  /// A `.th` or `thconfig` of the open project: opens in a text tab, or
  /// brings its tab to the front.
  projectFileTab,

  /// The open project's own root: nothing changes.
  projectRoot,

  /// No project is open: the file opens as the project.
  openProject,

  /// A `.th` or `thconfig` outside the open project: the user is asked.
  askOtherProject,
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

  /// What to do with [canonicalPath], given the open project's root
  /// [rootConfigPath] (empty when no project is open) and
  /// [isProjectFile], which says whether a path is a file of the open
  /// project. See `docs/plans/2026-12-13-file-associations.md`, section 6.2.
  static MPOpenFileAction actionFor(
    String canonicalPath, {
    required String rootConfigPath,
    required bool Function(String canonicalPath) isProjectFile,
  }) {
    if (kindOf(canonicalPath) == MPOpenFileKind.th2) {
      return MPOpenFileAction.th2Tab;
    }

    if (rootConfigPath.isEmpty) {
      return MPOpenFileAction.openProject;
    }

    if (canonicalPath == rootConfigPath) {
      return MPOpenFileAction.projectRoot;
    }

    if (isProjectFile(canonicalPath)) {
      return MPOpenFileAction.projectFileTab;
    }

    return MPOpenFileAction.askOtherProject;
  }

  /// Splits the files Mapiah was started with: every `.th2` opens as a tab
  /// and the first file of any other kind as the project; only one project
  /// can be open, so later ones are skipped. See
  /// `docs/plans/2026-12-13-file-associations.md`, decision 5.
  static MPStartupFiles startupFilesFrom(List<String> paths) {
    final List<String> th2Paths = <String>[];
    final List<String> skippedProjectPaths = <String>[];
    String? projectPath;

    for (final String path in paths) {
      if (kindOf(path) == MPOpenFileKind.th2) {
        th2Paths.add(path);
      } else if (projectPath == null) {
        projectPath = path;
      } else {
        skippedProjectPaths.add(path);
      }
    }

    return MPStartupFiles(
      th2Paths: th2Paths,
      projectPath: projectPath,
      skippedProjectPaths: skippedProjectPaths,
    );
  }
}

/// The files Mapiah was started with, as [MPOpenFileAux.startupFilesFrom]
/// splits them.
class MPStartupFiles {
  /// The `.th2` files, each opened as a canvas tab.
  final List<String> th2Paths;

  /// The file opened as the project, if any.
  final String? projectPath;

  /// Project files left unopened, since [projectPath] is the project.
  final List<String> skippedProjectPaths;

  const MPStartupFiles({
    required this.th2Paths,
    required this.projectPath,
    required this.skippedProjectPaths,
  });
}
