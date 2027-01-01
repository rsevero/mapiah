// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:isolate';

import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// What a scan of the project folder found.
class THProjectUnincludedScanResult {
  /// The canonical paths of every `.th` and `.th2` file found, sorted.
  final List<String> paths;

  /// Whether the scan stopped at its entry limit before the end.
  final bool truncated;

  const THProjectUnincludedScanResult({
    required this.paths,
    required this.truncated,
  });
}

/// The `.th` and `.th2` files in the project folder that the project doesn't
/// read. See `docs/plans/2026-12-13-unincluded-project-files.md`.
class THProjectUnincludedFilesAux {
  /// Scans [rootFolder] off the UI thread; see [scanSync].
  static Future<THProjectUnincludedScanResult> scan(
    String rootFolder, {
    int maxEntries = mpProjectUnincludedScanMaxEntries,
  }) {
    return Isolate.run(() => scanSync(rootFolder, maxEntries: maxEntries));
  }

  /// Every `.th` and `.th2` file (extension in any case) under [rootFolder],
  /// at any depth. Folders whose name starts with `.` and links to folders
  /// are not entered; unreadable folders are skipped. Stops after
  /// [maxEntries] folder entries (decisions 1 and 3).
  static THProjectUnincludedScanResult scanSync(
    String rootFolder, {
    int maxEntries = mpProjectUnincludedScanMaxEntries,
  }) {
    final List<String> found = <String>[];
    final List<String> pending = <String>[
      THProjectPathResolver.canonicalize(p.absolute(rootFolder)),
    ];
    int visited = 0;

    while (pending.isNotEmpty) {
      final String folder = pending.removeLast();
      final List<FileSystemEntity> entries;

      try {
        entries = Directory(folder).listSync(followLinks: false);
      } on FileSystemException {
        continue;
      }

      for (final FileSystemEntity entry in entries) {
        visited++;

        if (visited > maxEntries) {
          found.sort();

          return THProjectUnincludedScanResult(paths: found, truncated: true);
        }

        final String path = THProjectPathResolver.canonicalize(entry.path);

        if (entry is Directory) {
          if (!p.basename(path).startsWith('.')) {
            pending.add(path);
          }
        } else if (isTherionFile(path) &&
            ((entry is File) ||
                ((entry is Link) &&
                    (FileSystemEntity.typeSync(path) ==
                        FileSystemEntityType.file)))) {
          found.add(path);
        }
      }
    }

    found.sort();

    return THProjectUnincludedScanResult(paths: found, truncated: false);
  }

  /// Whether [path] ends in `.th` or `.th2`, in any case.
  static bool isTherionFile(String path) =>
      MPNewProjectFileAux.typeOfPath(path) != null;

  /// The key two paths are compared by: the path itself, or in lower case
  /// where the file system ignores case (macOS, Windows).
  static String comparisonKey(String path) =>
      ignoresCase ? path.toLowerCase() : path;

  /// Whether the file system usually ignores case (macOS, Windows).
  static bool get ignoresCase => MPPlatform.isWindows || MPPlatform.isMacOS;

  /// [path] relative to [rootFolder], with `/` separators (decision 4).
  static String relativeLabel(String rootFolder, String path) {
    return p.split(p.relative(path, from: rootFolder)).join('/');
  }

  /// How a place to include a file in is named in menus: a file by its
  /// path relative to [projectFolder], a survey by its name and file.
  static String targetLabel(
    THProjectNode node,
    String projectFolder,
    AppLocalizations appLocalizations,
  ) {
    if (node is THProjectFileNode) {
      return relativeLabel(projectFolder, node.absolutePath);
    }

    return appLocalizations.projectTreeIncludeTargetSurvey(
      node.label,
      relativeLabel(projectFolder, node.sourceFilePath),
    );
  }

  /// The project rows a line reading [path] can go inside, in tree order:
  /// configuration and `.th` files and surveys (decision 7).
  static List<THProjectNode> insideTargets(
    THProjectController controller,
    String path,
  ) {
    final List<THProjectNode> targets = <THProjectNode>[];
    final THProjectNode? root = controller.projectRootNode;

    if (root == null) {
      return targets;
    }

    void visit(THProjectNode node) {
      if (((node is THConfigFileNode) ||
              (node is THDataFileNode) ||
              (node is THSurveyNode)) &&
          (THProjectNewFileAux.plan(
                controller: controller,
                node: node,
                anchor: MPIncludeAnchor.inside,
                newFilePath: path,
              ) !=
              null)) {
        targets.add(node);
      }

      node.children.forEach(visit);
    }

    visit(root);

    return targets;
  }

  /// The row the one-click _Include_ puts [path]'s line inside (decision
  /// 6), or null when there is none.
  ///
  /// A `.th2` goes into a project `.th` file in its own folder, else in the
  /// nearest parent folder; a `.th` starts looking one folder up. Among
  /// several in one folder, the one whose name shares the longest start
  /// with [path]'s wins, the first in tree order on a tie. Without any, the
  /// root file.
  static THProjectNode? defaultIncludeTarget(
    THProjectController controller,
    String path,
  ) {
    final THProjectFileNode? root = controller.projectRootNode;

    if (root == null) {
      return null;
    }

    final List<THProjectNode> targets = insideTargets(controller, path);
    final List<THDataFileNode> dataFiles = targets
        .whereType<THDataFileNode>()
        .toList();
    final String rootFolder = p.dirname(controller.rootConfigPath);
    final String name = p.basenameWithoutExtension(path).toLowerCase();
    String folder = p.dirname(path);

    if (MPNewProjectFileAux.typeOfPath(path) == MPNewProjectFileType.th) {
      folder = p.dirname(folder);
    }

    while (p.equals(folder, rootFolder) || p.isWithin(rootFolder, folder)) {
      THDataFileNode? best;
      int bestLength = -1;

      for (final THDataFileNode candidate in dataFiles) {
        if (!p.equals(p.dirname(candidate.absolutePath), folder)) {
          continue;
        }

        final int length = _commonStartLength(
          name,
          p.basenameWithoutExtension(candidate.absolutePath).toLowerCase(),
        );

        if (length > bestLength) {
          best = candidate;
          bestLength = length;
        }
      }

      if (best != null) {
        return best;
      }

      final String parent = p.dirname(folder);

      if (parent == folder) {
        break;
      }

      folder = parent;
    }

    return targets.contains(root) ? root : null;
  }

  static int _commonStartLength(String a, String b) {
    final int max = (a.length < b.length) ? a.length : b.length;
    int i = 0;

    while ((i < max) && (a.codeUnitAt(i) == b.codeUnitAt(i))) {
      i++;
    }

    return i;
  }
}
