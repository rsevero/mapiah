// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io' show FileSystemException;

import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_toggle_comment_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_project_content_snapshot.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_map_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// How adding a new file to the project ended.
enum THProjectAddFileStatus {
  added,

  /// Nothing was changed: no place for the line, or the file couldn't be
  /// written.
  failed,

  /// The project changed while the file was being added; the new file was
  /// removed again.
  projectChanged,

  /// An existing file to include is already read by the including file.
  alreadyIncluded,

  /// An existing file to include is no longer on disk.
  fileMissing,
}

class THProjectAddFileResult {
  final THProjectAddFileStatus status;

  /// The new file's canonical path, when [status] is
  /// [THProjectAddFileStatus.added].
  final String? newFilePath;

  /// Why it failed, for the user.
  final String? message;

  const THProjectAddFileResult(this.status, {this.newFilePath, this.message});
}

/// How including several existing files at one place ended: which were
/// included and which were left out, and why. See
/// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
class THProjectIncludeFilesResult {
  /// [THProjectAddFileStatus.added] when [includedPaths] got their lines;
  /// [THProjectAddFileStatus.alreadyIncluded] or
  /// [THProjectAddFileStatus.fileMissing] when every file was left out for
  /// that reason; otherwise why nothing was included.
  final THProjectAddFileStatus status;

  /// The canonical paths that got a line, in the order of their lines.
  final List<String> includedPaths;

  /// The canonical paths the including file already reads.
  final List<String> alreadyIncludedPaths;

  /// The canonical paths whose files no longer exist.
  final List<String> missingPaths;

  const THProjectIncludeFilesResult(
    this.status, {
    this.includedPaths = const <String>[],
    this.alreadyIncludedPaths = const <String>[],
    this.missingPaths = const <String>[],
  });
}

/// The include line of a new project file, ready to be added.
class THProjectIncludePlan {
  /// The canonical path of the file the line goes into.
  final String includingFilePath;

  /// The line, indentation included, without its line ending. For several
  /// files ([THProjectNewFileAux.planSeveral]), their lines joined by the
  /// including file's line ending.
  final String line;

  /// The 1-based number the line has in [newContent].
  final int lineNumber;

  /// The including file's content with the line added.
  final String newContent;

  /// The canonical paths the including file already reads.
  final Set<String> includedCanonicalPaths;

  /// The scrap ids of the survey (or file) the line lands in.
  final Set<String> takenScrapIDs;

  const THProjectIncludePlan({
    required this.includingFilePath,
    required this.line,
    required this.lineNumber,
    required this.newContent,
    required this.includedCanonicalPaths,
    required this.takenScrapIDs,
  });
}

/// How removing a file from the project ended. See
/// `docs/plans/2026-12-13-remove-from-project.md`.
enum THProjectRemoveFileStatus {
  /// The include line was commented out and the file left the project.
  removed,

  /// The include line was commented out, but another line still reads the
  /// file.
  stillIncluded,

  /// Nothing was changed: the row has no include line of its own.
  failed,

  /// The project changed meanwhile; nothing was changed.
  projectChanged,
}

class THProjectRemoveFileResult {
  final THProjectRemoveFileStatus status;

  /// The canonical path of the file whose line was commented out.
  final String? includingFilePath;

  /// When [status] is [THProjectRemoveFileStatus.stillIncluded]: a file
  /// that still reads it, and the line there.
  final String? stillReadBy;
  final int? stillReadAtLine;

  const THProjectRemoveFileResult(
    this.status, {
    this.includingFilePath,
    this.stillReadBy,
    this.stillReadAtLine,
  });
}

/// The include line of a project file, ready to be commented out.
class THProjectRemovalPlan {
  /// The canonical path of the file holding the line.
  final String includingFilePath;

  /// The 1-based first and last line of the directive, continuation lines
  /// included.
  final int firstLine;
  final int lastLine;

  /// The including file's content with those lines commented out.
  final String newContent;

  /// Whether some other line, in this file or another, reads the file too.
  final bool hasOtherReaders;

  const THProjectRemovalPlan({
    required this.includingFilePath,
    required this.firstLine,
    required this.lastLine,
    required this.newContent,
    required this.hasOtherReaders,
  });
}

/// The lines of one include directive.
typedef THProjectIncludeSite = ({int firstLine, int lastLine});

/// Where the include line of a new file goes for a project tree row and an
/// anchor. See `docs/plans/2026-12-11-new-files-in-project.md`, decisions 1
/// and 2.
class THProjectNewFileAux {
  static final RegExp _scrapLineRegExp = RegExp(
    r'^[ \t]*scrap[ \t]+([^\s#]+)',
    multiLine: true,
  );

  /// The anchors [node]'s row offers: those with a place for the line of
  /// a `.th` or a `.th2` file.
  static Set<MPIncludeAnchor> anchorsFor(
    THProjectController controller,
    THProjectNode node,
  ) => <MPIncludeAnchor>{
    for (final MPNewProjectFileType type in MPNewProjectFileType.values)
      ...anchorsForType(controller, node, type),
  };

  /// The anchors [node]'s row offers for a file of [type]: those with a
  /// place for its line. A `.th2` file has none whose line would go into a
  /// configuration file.
  static Set<MPIncludeAnchor> anchorsForType(
    THProjectController controller,
    THProjectNode node,
    MPNewProjectFileType type,
  ) {
    final String probe = p.join(
      _probeFolder(node),
      'new${MPNewProjectFileAux.extensionOf(type)}',
    );

    return MPIncludeAnchor.values
        .where(
          (MPIncludeAnchor anchor) =>
              plan(
                controller: controller,
                node: node,
                anchor: anchor,
                newFilePath: probe,
              ) !=
              null,
        )
        .toSet();
  }

  /// The folder a new file for [node] starts in: the including file's.
  static String startFolder(
    THProjectController controller,
    THProjectNode node,
    MPIncludeAnchor anchor,
  ) {
    final String? including = _includingFilePath(controller, node, anchor);

    return p.dirname(including ?? controller.rootConfigPath);
  }

  /// The include line for a new file at [newFilePath], next to or inside
  /// [node] as [anchor] says, or null when there is no place for it.
  static THProjectIncludePlan? plan({
    required THProjectController controller,
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required String newFilePath,
  }) => planSeveral(
    controller: controller,
    node: node,
    anchor: anchor,
    newFilePaths: <String>[newFilePath],
  );

  /// The include lines for the files at [newFilePaths], one each, in that
  /// order, at the place [plan] gives one of them: [THProjectIncludePlan.line]
  /// holds them all, joined by the including file's line ending. Null when
  /// [newFilePaths] is empty or there is no place for any of them, as for a
  /// `.th2` file in a configuration file.
  static THProjectIncludePlan? planSeveral({
    required THProjectController controller,
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required List<String> newFilePaths,
  }) {
    if (newFilePaths.isEmpty) {
      return null;
    }

    if (node.parent is THMapNode) {
      // A map listed inside another map: its own row is elsewhere.
      return null;
    }

    final String? includingPath = _includingFilePath(controller, node, anchor);

    if (includingPath == null) {
      return null;
    }

    final THProjectFileNode? includingNode = controller.nodeByCanonicalPath(
      includingPath,
    );
    final THTextProjectContentSnapshot snapshot = controller
        .textContentSnapshot(includingPath);

    if (!snapshot.isProjectTracked) {
      return null;
    }

    final String content = snapshot.content;

    if ((anchor != MPIncludeAnchor.inside) && (node.lineNumber < 1)) {
      return null;
    }

    final bool isConfig = includingNode is THConfigFileNode;

    if (isConfig &&
        newFilePaths.any(
          (String path) =>
              MPNewProjectFileAux.typeOfPath(path) == MPNewProjectFileType.th2,
        )) {
      /// A `.th2` file is read through a `.th` file, never sourced straight
      /// from the configuration file.
      return null;
    }
    final THConfigFile? configFile = isConfig
        ? THConfigFileParser().parseString(content, filename: includingPath)
        : null;
    final THDataFile? dataFile = isConfig
        ? null
        : THFileParser().parseString(content, filename: includingPath);
    final int? elementLineNumber;

    if (anchor == MPIncludeAnchor.inside) {
      elementLineNumber = (node is THSurveyNode) ? node.lineNumber : null;
    } else if (node is THProjectFileNode) {
      /// A reused file node may keep the line number of an earlier version
      /// of the including file: find its include line by path instead.
      elementLineNumber = _includeLineNumber(
        node: node,
        includingPath: includingPath,
        rootConfigPath: controller.rootConfigPath,
        configFile: configFile,
        dataFile: dataFile,
      );
    } else {
      elementLineNumber = node.lineNumber;
    }

    final MPIncludePlacement? placement = isConfig
        ? MPNewProjectFileAux.placementInConfigFile(
            configFile!,
            content,
            anchor: anchor,
            elementLineNumber: elementLineNumber,
          )
        : MPNewProjectFileAux.placementInDataFile(
            dataFile!,
            content,
            anchor: anchor,
            elementLineNumber: elementLineNumber,
          );

    if (placement == null) {
      return null;
    }

    /// Therion reads `source` paths from the root configuration file's
    /// folder and `input` paths from the including file's.
    final String keyword = isConfig
        ? mpTherionSourceCommand
        : mpTherionInputCommand;
    final String lineEnding = THProjectTextEditAux.lineEndingOf(content);
    final String referencePath = isConfig
        ? controller.rootConfigPath
        : includingPath;
    final String line = newFilePaths
        .map((String newFilePath) {
          final String argument = MPNewProjectFileAux.includeArgument(
            referencePath: referencePath,
            newFilePath: newFilePath,
          );

          return '${placement.indentation}$keyword $argument';
        })
        .join(lineEnding);
    final int? beforeLine = placement.beforeLine;
    final int lineNumber = THProjectTextEditAux.insertedLineNumber(
      content,
      beforeLine,
    );

    return THProjectIncludePlan(
      includingFilePath: includingPath,
      line: line,
      lineNumber: lineNumber,
      newContent: THProjectTextEditAux.insertLine(
        content: content,
        line: line,
        beforeLine: beforeLine,
      ),
      includedCanonicalPaths: controller.dependenciesOf(includingPath),
      takenScrapIDs: _takenScrapIDs(
        _scrapContainer(node, anchor),
        fileSystem: controller.fileSystem,
      ),
    );
  }

  /// The line of the include that reads [node] in the including file: the
  /// one at [node]'s line number when several read it, otherwise the first.
  /// [node]'s line number when none is found.
  static int _includeLineNumber({
    required THProjectFileNode node,
    required String includingPath,
    required String rootConfigPath,
    THConfigFile? configFile,
    THDataFile? dataFile,
  }) {
    final THProjectIncludeSite? site = _preferredSite(
      node,
      _includeSites(
        targetPath: node.absolutePath,
        includingPath: includingPath,
        rootConfigPath: rootConfigPath,
        configFile: configFile,
        dataFile: dataFile,
      ),
    );

    return site?.firstLine ?? node.lineNumber;
  }

  /// The site at [node]'s line number, otherwise the first one.
  static THProjectIncludeSite? _preferredSite(
    THProjectNode node,
    List<THProjectIncludeSite> sites,
  ) {
    for (final THProjectIncludeSite site in sites) {
      if (site.firstLine == node.lineNumber) {
        return site;
      }
    }

    return sites.isEmpty ? null : sites.first;
  }

  /// Every one-line or continued `source`/`input` directive of the including
  /// file that reads [targetPath], in order. Lines of a multi-line `source`
  /// block are not include lines and are left out.
  static List<THProjectIncludeSite> _includeSites({
    required String targetPath,
    required String includingPath,
    required String rootConfigPath,
    THConfigFile? configFile,
    THDataFile? dataFile,
  }) {
    final String target = THProjectPathResolver.canonicalize(targetPath);
    final List<THProjectIncludeSite> found = <THProjectIncludeSite>[];

    void check(
      String rawPath,
      String directory,
      String? defaultExtension,
      int line,
      int endLine,
    ) {
      final String resolved = THProjectPathResolver.canonicalize(
        THProjectPathResolver.resolveInDirectory(
          rawPath: GrammarUtils.argumentValue(rawPath),
          directory: directory,
          defaultExtension: defaultExtension,
        ),
      );

      if (resolved == target) {
        found.add((
          firstLine: line,
          lastLine: (endLine < line) ? line : endLine,
        ));
      }
    }

    if (configFile != null) {
      for (final THConfigElement element in configFile.elements) {
        if ((element is THConfigSource) && !element.isMultiLine) {
          check(
            element.filePath,
            p.dirname(rootConfigPath),
            mpTherionDataFileExtension,
            element.lineNumber,
            element.endLineNumber,
          );
        } else if (element is THConfigInput) {
          check(
            element.filePath,
            p.dirname(includingPath),
            null,
            element.lineNumber,
            element.endLineNumber,
          );
        }
      }
    }

    void visit(List<THDataElement> elements) {
      for (final THDataElement element in elements) {
        if (element is THDataInput) {
          check(
            element.rawPath,
            p.dirname(includingPath),
            mpTherionDataFileExtension,
            element.lineNumber,
            element.endLineNumber,
          );
        } else if (element is THSurvey) {
          visit(element.children);
        }
      }
    }

    if (dataFile != null) {
      visit(dataFile.elements);
    }

    return found;
  }

  /// The include sites of [targetPath] in the project file [includingPath],
  /// parsed from its current content, unsaved edits included. Empty when
  /// the file isn't a configuration or `.th` file of the project.
  static List<THProjectIncludeSite> includeSitesIn(
    THProjectController controller, {
    required String includingPath,
    required String targetPath,
  }) {
    final String canonical = THProjectPathResolver.canonicalize(includingPath);
    final THProjectFileNode? includingNode = controller.nodeByCanonicalPath(
      canonical,
    );

    if ((includingNode is! THConfigFileNode) &&
        (includingNode is! THDataFileNode)) {
      return const <THProjectIncludeSite>[];
    }

    final THTextProjectContentSnapshot snapshot = controller
        .textContentSnapshot(canonical);

    if (!snapshot.isProjectTracked) {
      return const <THProjectIncludeSite>[];
    }

    final bool isConfig = includingNode is THConfigFileNode;

    return _includeSites(
      targetPath: targetPath,
      includingPath: canonical,
      rootConfigPath: controller.rootConfigPath,
      configFile: isConfig
          ? THConfigFileParser().parseString(
              snapshot.content,
              filename: canonical,
            )
          : null,
      dataFile: isConfig
          ? null
          : THFileParser().parseString(snapshot.content, filename: canonical),
    );
  }

  /// The include line of [node]'s row, ready to be commented out, or null
  /// when the row has none: the root file, a block such as a survey, or a
  /// file read inside a multi-line `source` block. See
  /// `docs/plans/2026-12-13-remove-from-project.md`, decisions 1 to 3.
  static THProjectRemovalPlan? removalPlan(
    THProjectController controller,
    THProjectNode node,
  ) {
    if (node is! THProjectFileNode) {
      return null;
    }

    final String includingPath = THProjectPathResolver.canonicalize(
      node.sourceFilePath,
    );
    final THProjectFileNode? includingNode = controller.nodeByCanonicalPath(
      includingPath,
    );

    if (identical(includingNode, node) ||
        (THProjectPathResolver.canonicalize(node.absolutePath) ==
            includingPath)) {
      // The root file: no line of its own.
      return null;
    }

    final List<THProjectIncludeSite> sites = includeSitesIn(
      controller,
      includingPath: includingPath,
      targetPath: node.absolutePath,
    );
    final THProjectIncludeSite? site = _preferredSite(node, sites);

    if (site == null) {
      return null;
    }

    final String targetPath = THProjectPathResolver.canonicalize(
      node.absolutePath,
    );

    return THProjectRemovalPlan(
      includingFilePath: includingPath,
      firstLine: site.firstLine,
      lastLine: site.lastLine,
      newContent: THTextToggleCommentAux.commentLines(
        controller.textContentSnapshot(includingPath).content,
        site.firstLine,
        site.lastLine,
      ),
      hasOtherReaders:
          (sites.length > 1) ||
          controller
              .dependentsOf(targetPath)
              .any((String reader) => reader != includingPath),
    );
  }

  /// The canonical path of the file the include line goes into, or null
  /// when [node] has no such file for [anchor].
  static String? _includingFilePath(
    THProjectController controller,
    THProjectNode node,
    MPIncludeAnchor anchor,
  ) {
    final String path;

    if (anchor == MPIncludeAnchor.inside) {
      if ((node is THConfigFileNode) || (node is THDataFileNode)) {
        path = (node as THProjectFileNode).absolutePath;
      } else if (node is THSurveyNode) {
        path = node.sourceFilePath;
      } else {
        return null;
      }
    } else {
      path = node.sourceFilePath;
    }

    final String canonical = THProjectPathResolver.canonicalize(path);
    final THProjectFileNode? includingNode = controller.nodeByCanonicalPath(
      canonical,
    );

    if ((includingNode is! THConfigFileNode) &&
        (includingNode is! THDataFileNode)) {
      return null;
    }

    if ((node is THSurveyNode) && (includingNode is! THDataFileNode)) {
      // A survey written inline in a configuration file's source block.
      return null;
    }

    if ((anchor != MPIncludeAnchor.inside) && (includingNode == node)) {
      // The root file: no line of its own.
      return null;
    }

    return canonical;
  }

  static String _probeFolder(THProjectNode node) => p.dirname(
    (node is THProjectFileNode) ? node.absolutePath : node.sourceFilePath,
  );

  /// The tree node whose children share a survey with the new file.
  static THProjectNode? _scrapContainer(
    THProjectNode node,
    MPIncludeAnchor anchor,
  ) {
    if (anchor != MPIncludeAnchor.inside) {
      return node.parent;
    }

    if (node is THDataFileNode) {
      final List<THSurveyNode> surveys = node.children
          .whereType<THSurveyNode>()
          .toList();

      if (surveys.length == 1) {
        return surveys.single;
      }
    }

    return node;
  }

  static Set<String> _takenScrapIDs(
    THProjectNode? container, {
    required MPFileSystem fileSystem,
  }) {
    final Set<String> taken = <String>{};

    if (container == null) {
      return taken;
    }

    for (final THProjectNode child in container.children) {
      if (child is THScrapNode) {
        taken.add(child.scrapId);
      } else if (child is TH2FileNode) {
        taken.addAll(scrapIDsIn(child.absolutePath, fileSystem: fileSystem));
      }
    }

    return taken;
  }

  /// The scrap ids of the `.th2` file at [path], as its `scrap` lines name
  /// them; none when it can't be read as UTF-8. [fileSystem] defaults to
  /// `MPLocator().mpFileSystem`.
  static Set<String> scrapIDsIn(String path, {MPFileSystem? fileSystem}) {
    try {
      return scrapIDsInContent(
        (fileSystem ?? MPLocator().mpFileSystem).readAsStringSync(path),
      );
    } on FileSystemException {
      // An unreadable drawing has no ids to avoid.
    } on FormatException {
      // Neither has one in another encoding than UTF-8.
    }

    return <String>{};
  }

  /// The scrap ids the `scrap` lines of the `.th2` [content] name.
  static Set<String> scrapIDsInContent(String content) {
    return <String>{
      for (final RegExpMatch match in _scrapLineRegExp.allMatches(content))
        match.group(1)!,
    };
  }
}
