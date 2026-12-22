// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_command_case_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_general.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_surface.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_file_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_map_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_search_path.dart';
import 'package:path/path.dart' as p;
import 'package:petitparser/petitparser.dart';

/// Where the exact text used to build a writable file node came from during a
/// project load / full re-parse.
enum THProjectContentProvenance { disk, override }

/// An immutable pending-content override for one canonical path, consulted by
/// the recursive loader before it reads that path from disk. Carries the
/// revision [THProjectController] allocated for the content so the rebuilt
/// node can be tagged with it.
class THProjectContentOverride {
  final String content;

  final int revision;

  const THProjectContentOverride({
    required this.content,
    required this.revision,
  });
}

/// The exact decoded text, effective encoding, provenance, and (for overrides)
/// revision used to construct one writable config/data node during a load.
/// Recorded in the same `_loadFileNode` invocation that builds the node so it
/// can never be reconstructed from the tree or a second disk read.
class THProjectParsedContentSnapshot {
  final String canonicalPath;

  final String content;

  final String encoding;

  final THProjectContentProvenance provenance;

  final int? overrideRevision;

  const THProjectParsedContentSnapshot({
    required this.canonicalPath,
    required this.content,
    required this.encoding,
    required this.provenance,
    required this.overrideRevision,
  });
}

/// Result of loading a whole Therion project from a root file.
class THProjectLoadResult {
  final THProjectFileNode rootNode;

  final Map<String, Set<String>> fileDependencies;

  final Map<String, Set<String>> reverseDependencies;

  final List<THProjectParseError> projectErrors;

  /// One authoritative content snapshot per writable config/data node reached
  /// by this load, keyed by canonical path. Missing and `.th2` nodes are not
  /// represented.
  final Map<String, THProjectParsedContentSnapshot>
  contentSnapshotsByCanonicalPath;

  /// Therion's search path for this project, in order: the default folders,
  /// then the folders the configuration files' `source` lines add. Give it
  /// to [THProjectParser.spliceFileNodeChildren].
  final List<String> searchFolders;

  THProjectLoadResult({
    required this.rootNode,
    required this.fileDependencies,
    required this.reverseDependencies,
    required this.projectErrors,
    this.contentSnapshotsByCanonicalPath =
        const <String, THProjectParsedContentSnapshot>{},
    this.searchFolders = const <String>[],
  });
}

/// Result of splicing a single edited file's children back into an existing
/// project tree via [THProjectParser.spliceFileNodeChildren].
class THProjectSpliceResult {
  final THProjectFileNode node;

  final Map<String, Set<String>> fileDependencies;

  final Map<String, Set<String>> reverseDependencies;

  final List<THProjectParseError> projectErrors;

  /// Canonical path of the first reusable child whose already-parsed runtime
  /// type conflicts with the reference role its parent now gives it
  /// (`source` requires a data node, `input` requires a config node). Non-null
  /// means the caller must discard this provisional splice and run a
  /// dirty-preserving full-project re-parse instead.
  final String? shapeConflictPath;

  THProjectSpliceResult({
    required this.node,
    required this.fileDependencies,
    required this.reverseDependencies,
    required this.projectErrors,
    this.shapeConflictPath,
  });
}

/// Recursive project tree loader and dependency-graph builder.
class THProjectParser {
  final THConfigFileParser _configParser = THConfigFileParser();

  final THFileParser _fileParser = THFileParser();

  final Map<String, THProjectFileNode> _visited = <String, THProjectFileNode>{};

  /// Canonical path -> already-built node to reuse instead of re-reading and
  /// re-parsing from disk. Populated only when splicing an incremental
  /// re-parse; empty for a normal full project load.
  final Map<String, THProjectFileNode> _reuseCache =
      <String, THProjectFileNode>{};

  final Map<String, Set<String>> _forwardDependencies = <String, Set<String>>{};

  final Map<String, Set<String>> _reverseDependencies = <String, Set<String>>{};

  final List<THProjectParseError> _projectErrors = <THProjectParseError>[];

  /// Canonical path -> pending content to parse instead of reading that path
  /// from disk. Empty for a normal full project open/reload.
  final Map<String, THProjectContentOverride> _contentOverrides =
      <String, THProjectContentOverride>{};

  /// Canonical path -> the authoritative snapshot of the text used to build
  /// that writable config/data node, recorded as each node is constructed.
  final Map<String, THProjectParsedContentSnapshot> _contentSnapshots =
      <String, THProjectParsedContentSnapshot>{};

  /// First reusable child whose runtime type conflicts with the reference role
  /// its parent now assigns it during a splice, if any.
  String? _shapeConflictPath;

  /// Absolute paths whose bytes were not valid UTF-8 (declared or default)
  /// and were decoded keeping each invalid byte as an escape character.
  final Set<String> _malformedEncodingPaths = <String>{};

  String _projectRootCanonical = '';

  String _projectRootDirectory = '';

  final RegExp _encodingDirectiveRegex = RegExp(
    r'^encoding\s+([a-zA-Z0-9-]+)',
    caseSensitive: false,
  );

  final RegExp _configOnlyDirectiveRegex = RegExp(
    r'^\s*(layout|export|select|unselect|source)\b',
    caseSensitive: false,
  );

  /// The files whose name, as Therion knows it, has a directory part, by
  /// canonical path. Therion's `thinput::open_file` puts that directory part
  /// in front of every `input` path of the file, absolute ones too. The
  /// configuration file is given to Therion by name (see
  /// `MPTherionRunner.therionFileArgument`), a `source` file by its path as
  /// written, and an included file by the including file's directory part
  /// followed by its path as written.
  final Set<String> _namesWithDirectory = <String>{};

  /// Therion's search path (see [THProjectSearchPath]): the folders a data
  /// file's `input` line, or a `source` line, is looked for in, in order,
  /// when its file isn't where Therion looks first. The default folders come
  /// first, then the folder of each configuration file whose name has a
  /// directory part and that has a single-line `source` line, as Therion's
  /// `thconfig::load` adds `cfg_file.get_cif_path()`; an empty one is
  /// dropped, as `thsplit_paths` does. Therion reads the data files only
  /// once the whole configuration is loaded, so all of them apply to every
  /// data file.
  final List<String> _searchFolders = <String>[];

  /// The file system given to the entry point, if any.
  final MPFileSystem? _fileSystemOverride;

  /// The file system the project's files are read from: the one given to
  /// the entry point, or `MPLocator().mpFileSystem`.
  MPFileSystem get _fileSystem =>
      _fileSystemOverride ?? MPLocator().mpFileSystem;

  THProjectParser._({MPFileSystem? fileSystem})
    : _fileSystemOverride = fileSystem;

  /// Loads a project starting from [rootFilePath].
  ///
  /// The root may be a `thconfig` file with any filename, or a `.th` file
  /// when the project has no configuration file.
  ///
  /// [defaultSearchFolders] replaces Therion's default search folders
  /// ([THProjectSearchPath.systemDefaultFolders]).
  ///
  /// The files are read from [fileSystem], which defaults to
  /// `MPLocator().mpFileSystem`. The other entry points take it too.
  static THProjectLoadResult loadProject(
    String rootFilePath, {
    THProjectShape? expectedShape,
    Map<String, THProjectContentOverride> contentOverrides =
        const <String, THProjectContentOverride>{},
    List<String>? defaultSearchFolders,
    MPFileSystem? fileSystem,
  }) {
    return loadFileNode(
      rootFilePath,
      expectedShape: expectedShape,
      contentOverrides: contentOverrides,
      defaultSearchFolders: defaultSearchFolders,
      fileSystem: fileSystem,
    );
  }

  /// Loads a file and its whole subtree, as if [filePath] were a project
  /// root. Used both for [loadProject] and for loading a newly added include
  /// during an incremental re-parse splice.
  ///
  /// [projectRootDirectory] controls how descendant
  /// [THProjectFileNode.relativePathToProjectRoot] values are computed; when
  /// omitted, [filePath]'s own directory is used, matching a genuine project
  /// root load.
  ///
  /// [defaultSearchFolders] replaces Therion's default search folders
  /// ([THProjectSearchPath.systemDefaultFolders]).
  static THProjectLoadResult loadFileNode(
    String filePath, {
    THProjectShape? expectedShape,
    String? projectRootDirectory,
    Map<String, THProjectContentOverride> contentOverrides =
        const <String, THProjectContentOverride>{},
    List<String>? defaultSearchFolders,
    MPFileSystem? fileSystem,
  }) {
    final THProjectParser parser = THProjectParser._(fileSystem: fileSystem);
    final String absoluteRootPath = p.absolute(filePath);

    parser._projectRootCanonical = THProjectPathResolver.canonicalize(
      absoluteRootPath,
    );
    parser._projectRootDirectory =
        projectRootDirectory ?? p.dirname(parser._projectRootCanonical);
    parser._contentOverrides.addAll(contentOverrides);
    parser._searchFolders.addAll(
      defaultSearchFolders ?? THProjectSearchPath.systemDefaultFolders(),
    );

    final THProjectFileNode rootNode = parser._loadFileNode(
      absoluteRootPath,
      rawPath: filePath,
      expectedShape: expectedShape,
    );

    return THProjectLoadResult(
      rootNode: rootNode,
      fileDependencies: parser._forwardDependencies,
      reverseDependencies: parser._reverseDependencies,
      projectErrors: parser._projectErrors,
      contentSnapshotsByCanonicalPath:
          Map<String, THProjectParsedContentSnapshot>.unmodifiable(
            parser._contentSnapshots,
          ),
      searchFolders: List<String>.unmodifiable(parser._searchFolders),
    );
  }

  /// Parses [content] into a shallow [THProjectFileNode]: the file's own
  /// directives/parse errors are populated, but its children (includes and
  /// logical nodes) are not built. Used to inspect a freshly edited file's
  /// shape/content before deciding how to splice it into an existing tree.
  /// Reads and decodes [absolutePath], detecting its declared Therion
  /// `encoding` directive the same way a full project load does.
  static ({String content, String encoding}) readFileContent(
    String absolutePath, {
    MPFileSystem? fileSystem,
  }) {
    final THProjectParser parser = THProjectParser._(fileSystem: fileSystem);

    return parser._readContent(absolutePath);
  }

  static THProjectFileNode parseFileContent({
    required String canonicalPath,
    required String content,
    required THProjectShape shape,
    required String sourceFilePath,
    required int lineNumber,
    MPFileSystem? fileSystem,
  }) {
    final THProjectParser parser = THProjectParser._(fileSystem: fileSystem);
    parser._projectRootCanonical = canonicalPath;
    parser._projectRootDirectory = p.dirname(canonicalPath);

    final THProjectFileNode node = shape == THProjectShape.config
        ? parser._createConfigFileNode(
            content: content,
            absolutePath: canonicalPath,
            canonicalPath: canonicalPath,
            lineNumber: lineNumber,
            sourceFilePath: sourceFilePath,
          )
        : parser._createDataFileNode(
            content: content,
            absolutePath: canonicalPath,
            canonicalPath: canonicalPath,
            lineNumber: lineNumber,
            sourceFilePath: sourceFilePath,
          );

    final List<THFileParseError> parseErrors = shape == THProjectShape.config
        ? (node as THConfigFileNode).configFile.parseErrors
        : (node as THDataFileNode).dataFile.parseErrors;
    parser._attachParseErrors(node, parseErrors, canonicalPath);
    parser._warnAboutCommandCase(node, content, canonicalPath);

    return node;
  }

  /// Rebuilds [targetNode]'s children (includes and logical nodes) from its
  /// already-parsed content, reusing subtrees found in
  /// [reuseByCanonicalPath] instead of reading/parsing them again, and
  /// loading only newly referenced includes from disk.
  ///
  /// Includes no longer referenced by [targetNode]'s content are simply not
  /// visited and therefore do not appear in the returned subtree.
  ///
  /// [searchFolders] is the project's search path, from
  /// [THProjectLoadResult.searchFolders]. A splice doesn't change it, so a
  /// configuration file whose `source` lines may have changed needs a full
  /// load instead.
  static THProjectSpliceResult spliceFileNodeChildren({
    required THProjectFileNode targetNode,
    required String canonicalPath,
    required String projectRootDirectory,
    Map<String, THProjectFileNode> reuseByCanonicalPath =
        const <String, THProjectFileNode>{},
    List<String> searchFolders = const <String>[],
    MPFileSystem? fileSystem,
  }) {
    final THProjectParser parser = THProjectParser._(fileSystem: fileSystem);

    parser._projectRootCanonical = canonicalPath;
    parser._projectRootDirectory = projectRootDirectory;
    // A missing file is never reused: it may exist by now, and when it
    // doesn't, loading it again puts its "file not found" error back on
    // the including file's fresh node.
    for (final MapEntry<String, THProjectFileNode> entry
        in reuseByCanonicalPath.entries) {
      if (entry.value is! THMissingFileNode) {
        parser._reuseCache[entry.key] = entry.value;
      }
    }
    parser._searchFolders.addAll(searchFolders);
    parser._visited[canonicalPath] = targetNode;
    parser._forwardDependencies[canonicalPath] = <String>{};

    if (targetNode is THConfigFileNode) {
      parser._buildConfigChildren(targetNode, canonicalPath);
    } else if (targetNode is THDataFileNode) {
      parser._buildDataChildren(targetNode, canonicalPath);
    }

    return THProjectSpliceResult(
      node: targetNode,
      fileDependencies: parser._forwardDependencies,
      reverseDependencies: parser._reverseDependencies,
      projectErrors: parser._projectErrors,
      shapeConflictPath: parser._shapeConflictPath,
    );
  }

  /// Whether [reusedNode]'s already-parsed runtime type is incompatible with
  /// the [expectedShape] its new reference context demands. Only writable
  /// config/data nodes can conflict; `.th2` and missing nodes are never
  /// role-checked here.
  static bool _reuseShapeConflicts(
    THProjectFileNode reusedNode,
    THProjectShape expectedShape,
  ) {
    if (reusedNode is THConfigFileNode) {
      return expectedShape != THProjectShape.config;
    }

    if (reusedNode is THDataFileNode) {
      return expectedShape != THProjectShape.data;
    }

    return false;
  }

  THProjectFileNode _loadFileNode(
    String filePath, {
    String? rawPath,
    THProjectShape? expectedShape,
    _THIncludeSite? includeSite,
  }) {
    final String absolutePath = p.absolute(filePath);
    final String canonicalPath = THProjectPathResolver.canonicalize(
      absolutePath,
    );

    final THProjectFileNode? reusedNode = _reuseCache[canonicalPath];
    if (reusedNode != null) {
      if ((expectedShape != null) &&
          _reuseShapeConflicts(reusedNode, expectedShape)) {
        _shapeConflictPath ??= canonicalPath;
      }

      _visited[canonicalPath] = reusedNode;

      return reusedNode;
    }

    final THProjectFileNode? existingNode = _visited[canonicalPath];
    if (existingNode != null) {
      _addProjectError(
        kind: THProjectParseErrorKind.cycleDetected,
        arguments: <String>[p.basename(canonicalPath)],
        severity: THProjectParseErrorSeverity.warning,
        filePath: includeSite?.filePath ?? canonicalPath,
        lineNumber: includeSite?.lineNumber ?? 0,
      );

      return existingNode;
    }

    final String displayPath = rawPath ?? filePath;
    final String errorFilePath = includeSite?.filePath ?? canonicalPath;
    final int errorLineNumber = includeSite?.lineNumber ?? 0;

    if (!_fileSystem.fileExistsSync(absolutePath)) {
      return _loadMissingFileNode(
        absolutePath: absolutePath,
        requestedPath: displayPath,
        includeSite: includeSite,
      );
    }

    final THProjectContentOverride? override = _contentOverrides[canonicalPath];
    final ({String content, String encoding}) readContent = override == null
        ? _readContent(absolutePath)
        : (
            content: override.content,
            encoding: _encodingNameFromString(override.content),
          );

    final THProjectShape shape =
        expectedShape ?? _detectRootShape(readContent.content, absolutePath);

    final bool isConfigShape = shape == THProjectShape.config;
    final THProjectFileNode node = isConfigShape
        ? _createConfigFileNode(
            content: readContent.content,
            absolutePath: absolutePath,
            canonicalPath: canonicalPath,
            lineNumber: errorLineNumber,
            sourceFilePath: errorFilePath,
          )
        : _createDataFileNode(
            content: readContent.content,
            absolutePath: absolutePath,
            canonicalPath: canonicalPath,
            lineNumber: errorLineNumber,
            sourceFilePath: errorFilePath,
          );

    _contentSnapshots[canonicalPath] = THProjectParsedContentSnapshot(
      canonicalPath: canonicalPath,
      content: readContent.content,
      encoding: node.encoding,
      provenance: override == null
          ? THProjectContentProvenance.disk
          : THProjectContentProvenance.override,
      overrideRevision: override?.revision,
    );

    _visited[canonicalPath] = node;
    _forwardDependencies[canonicalPath] = <String>{};

    if ((override == null) && _malformedEncodingPaths.contains(absolutePath)) {
      _addErrorToNode(
        node,
        kind: THProjectParseErrorKind.invalidEncoding,
        arguments: <String>[node.encoding],
        severity: THProjectParseErrorSeverity.warning,
        filePath: canonicalPath,
        lineNumber: 0,
      );
    }

    final List<THFileParseError> parseErrors = isConfigShape
        ? (node as THConfigFileNode).configFile.parseErrors
        : (node as THDataFileNode).dataFile.parseErrors;
    _attachParseErrors(node, parseErrors, canonicalPath);
    _warnAboutCommandCase(node, readContent.content, canonicalPath);

    if (isConfigShape) {
      if (includeSite == null) {
        _collectConfigSearchFolders(
          (node as THConfigFileNode).configFile,
          canonicalPath,
          <String>{},
        );
      }
      _buildConfigChildren(node as THConfigFileNode, canonicalPath);
    } else {
      _buildDataChildren(node as THDataFileNode, canonicalPath);
    }

    return node;
  }

  THProjectShape _detectRootShape(String content, String rootPath) {
    if ((p.basename(rootPath).toLowerCase() == 'thconfig') ||
        (p.extension(rootPath).toLowerCase() == mpTherionConfigFileExtension)) {
      return THProjectShape.config;
    }

    final List<String> lines = content.split(RegExp(r'\r?\n'));

    for (final String line in lines) {
      final String trimmedLine = line.trim();

      if (trimmedLine.isEmpty || trimmedLine.startsWith('#')) {
        continue;
      }

      if (_configOnlyDirectiveRegex.hasMatch(line)) {
        return THProjectShape.config;
      }

      return THProjectShape.data;
    }

    return THProjectShape.data;
  }

  THConfigFileNode _createConfigFileNode({
    required String content,
    required String absolutePath,
    required String canonicalPath,
    required int lineNumber,
    required String sourceFilePath,
  }) {
    final THConfigFile configFile = _configParser.parseString(
      content,
      filename: absolutePath,
    );

    return THConfigFileNode(
      configFile: configFile,
      id: 'file:$canonicalPath',
      label: p.basename(absolutePath),
      sourceFilePath: sourceFilePath,
      lineNumber: lineNumber,
      absolutePath: canonicalPath,
      relativePathToProjectRoot: _relativePathToProjectRoot(absolutePath),
      encoding: configFile.encoding,
      isLoaded: true,
    );
  }

  THDataFileNode _createDataFileNode({
    required String content,
    required String absolutePath,
    required String canonicalPath,
    required int lineNumber,
    required String sourceFilePath,
  }) {
    final THDataFile dataFile = _fileParser.parseString(
      content,
      filename: absolutePath,
    );

    return THDataFileNode(
      dataFile: dataFile,
      id: 'file:$canonicalPath',
      label: p.basename(absolutePath),
      sourceFilePath: sourceFilePath,
      lineNumber: lineNumber,
      absolutePath: canonicalPath,
      relativePathToProjectRoot: _relativePathToProjectRoot(absolutePath),
      encoding: dataFile.encoding,
      isLoaded: true,
    );
  }

  /// The node of [absolutePath], a file that does not exist, named as
  /// [requestedPath] at [includeSite]. Its "file not found" error belongs to
  /// the file holding the `source` or `input` line, where it can be
  /// fixed, so it goes on that file's node; only a missing project root,
  /// which has no such file, carries its own error.
  THMissingFileNode _loadMissingFileNode({
    required String absolutePath,
    required String requestedPath,
    required _THIncludeSite? includeSite,
  }) {
    final String canonicalPath = THProjectPathResolver.canonicalize(
      absolutePath,
    );
    final String errorFilePath = includeSite?.filePath ?? canonicalPath;
    final int errorLineNumber = includeSite?.lineNumber ?? 0;
    final THMissingFileNode missingNode = _createMissingFileNode(
      absolutePath: absolutePath,
      canonicalPath: canonicalPath,
      requestedPath: requestedPath,
      sourceFilePath: errorFilePath,
      lineNumber: errorLineNumber,
    );
    final THProjectNode errorNode = (includeSite == null)
        ? missingNode
        : (_visited[errorFilePath] ?? missingNode);

    _addErrorToNode(
      errorNode,
      kind: THProjectParseErrorKind.fileNotFound,
      arguments: <String>[requestedPath],
      severity: THProjectParseErrorSeverity.error,
      filePath: errorFilePath,
      lineNumber: errorLineNumber,
    );

    return missingNode;
  }

  THMissingFileNode _createMissingFileNode({
    required String absolutePath,
    required String canonicalPath,
    required String requestedPath,
    required String sourceFilePath,
    required int lineNumber,
  }) {
    return THMissingFileNode(
      requestedPath: requestedPath,
      id: 'file:$canonicalPath',
      label: p.basename(absolutePath),
      sourceFilePath: sourceFilePath,
      lineNumber: lineNumber,
      absolutePath: canonicalPath,
      relativePathToProjectRoot: _relativePathToProjectRoot(absolutePath),
      encoding: mpDefaultEncoding,
    );
  }

  void _buildConfigChildren(THConfigFileNode node, String canonicalPath) {
    for (final THConfigSource source
        in node.configFile.elements.whereType<THConfigSource>()) {
      if (source.isMultiLine) {
        _buildInlineSourceChildren(node, source, canonicalPath);
        continue;
      }

      if (source.filePath.isEmpty) {
        continue;
      }

      _warnIfLineEndDropsPathEnd(
        node: node,
        rawPath: source.filePath,
        originalLine: source.originalLine,
        trailingComment: source.trailingComment,
        filePath: canonicalPath,
        lineNumber: source.lineNumber,
      );

      // Therion opens a source file by its path as written, from the folder
      // it runs in, the root configuration file's, then from the search path.
      final String localPath = THProjectPathResolver.resolveInDirectory(
        rawPath: source.filePath,
        directory: _projectRootDirectory,
        defaultExtension: '.th',
      );
      final String? searchedPath = _fileExists(localPath)
          ? null
          : _findInSearchFolders(
              rawPath: source.filePath,
              defaultExtension: '.th',
            );
      final String resolvedPath = searchedPath ?? localPath;

      if ((searchedPath != null) || source.filePath.contains('/')) {
        _namesWithDirectory.add(
          THProjectPathResolver.canonicalize(resolvedPath),
        );
      }

      final THProjectFileNode childNode = _loadFileNode(
        resolvedPath,
        rawPath: source.filePath,
        expectedShape: THProjectShape.data,
        includeSite: _THIncludeSite(
          filePath: canonicalPath,
          lineNumber: source.lineNumber,
        ),
      );

      node.addChild(childNode);
      _addDependency(
        canonicalPath,
        THProjectPathResolver.canonicalize(resolvedPath),
      );
    }

    for (final THConfigInput input
        in node.configFile.elements.whereType<THConfigInput>()) {
      _warnIfLineEndDropsPathEnd(
        node: node,
        rawPath: input.filePath,
        originalLine: input.originalLine,
        trailingComment: input.trailingComment,
        filePath: canonicalPath,
        lineNumber: input.lineNumber,
      );

      final String resolvedPath = _resolveInputPath(
        rawPath: input.filePath,
        includingFilePath: canonicalPath,
      );

      final THProjectFileNode childNode = _loadFileNode(
        resolvedPath,
        rawPath: input.filePath,
        expectedShape: THProjectShape.config,
        includeSite: _THIncludeSite(
          filePath: canonicalPath,
          lineNumber: input.lineNumber,
        ),
      );

      node.addChild(childNode);
      _addDependency(
        canonicalPath,
        THProjectPathResolver.canonicalize(resolvedPath),
      );
    }

    // Lines no `source` or `input` rule matched, as `input a b` or `input`
    // alone, are kept as settings.
    for (final THConfigSetting setting
        in node.configFile.elements.whereType<THConfigSetting>()) {
      _warnIfFileCommandWithoutFileName(
        node: node,
        command: setting.keyword,
        commands: const <String>{'input', 'source'},
        filePath: canonicalPath,
        lineNumber: setting.lineNumber,
      );
    }
  }

  /// Adds the contents of a multi-line `source ... endsource` block of a
  /// configuration file to [node]. As in Therion, the block's lines are .th
  /// data written inline, so they are parsed as a .th file whose `input`
  /// paths are relative to the configuration file. Their parse errors are
  /// reported on the configuration file, at their lines in it.
  void _buildInlineSourceChildren(
    THConfigFileNode node,
    THConfigSource source,
    String canonicalPath,
  ) {
    if (source.inlineCommands.isEmpty) {
      return;
    }

    // The block's first line follows the `source` line: leading empty lines
    // make the parsed elements carry their line numbers in the configuration
    // file.
    final String content =
        '${'\n' * source.lineNumber}${source.inlineCommands.join('\n')}';
    final THDataFile blockDataFile = _fileParser.parseString(
      content,
      filename: canonicalPath,
    );

    _attachParseErrors(node, blockDataFile.parseErrors, canonicalPath);
    _buildDataElements(
      elements: blockDataFile.elements,
      parent: node,
      canonicalPath: canonicalPath,
      surveyIds: <String>[],
      mapsById: _collectMaps(blockDataFile.elements),
    );
  }

  void _buildDataChildren(THDataFileNode node, String canonicalPath) {
    final Map<String, THMap> mapsById = _collectMaps(node.dataFile.elements);

    _buildDataElements(
      elements: node.dataFile.elements,
      parent: node,
      canonicalPath: canonicalPath,
      surveyIds: <String>[],
      mapsById: mapsById,
    );
  }

  void _buildDataElements({
    required List<THDataElement> elements,
    required THProjectNode parent,
    required String canonicalPath,
    required List<String> surveyIds,
    required Map<String, THMap> mapsById,
  }) {
    for (final THDataElement element in elements) {
      _warnIfExtraArguments(
        element: element,
        node: parent,
        filePath: canonicalPath,
      );

      if (element is THSurvey) {
        final List<String> currentSurveyIds = <String>[
          ...surveyIds,
          element.surveyId,
        ];

        final THSurveyNode surveyNode = THSurveyNode(
          survey: element,
          fullNamespace: currentSurveyIds.reversed.join('.'),
          id: 'survey:$canonicalPath:${element.lineNumber}',
          label: element.surveyId,
          sourceFilePath: canonicalPath,
          lineNumber: element.lineNumber,
        );

        parent.addChild(surveyNode);
        _buildDataElements(
          elements: element.children,
          parent: surveyNode,
          canonicalPath: canonicalPath,
          surveyIds: currentSurveyIds,
          mapsById: mapsById,
        );
      } else if (element is THCentreline) {
        final THCentrelineNode centrelineNode = THCentrelineNode(
          centreline: element,
          id: 'centreline:$canonicalPath:${element.lineNumber}',
          label: 'centreline',
          sourceFilePath: canonicalPath,
          lineNumber: element.lineNumber,
        );

        parent.addChild(centrelineNode);
      } else if (element is THMap) {
        final THMapNode mapNode = THMapNode(
          map: element,
          id: 'map:$canonicalPath:${element.lineNumber}',
          label: element.mapId,
          sourceFilePath: canonicalPath,
          lineNumber: element.lineNumber,
        );

        parent.addChild(mapNode);
        _addNestedMapChildren(
          map: element,
          mapNode: mapNode,
          canonicalPath: canonicalPath,
          mapsById: mapsById,
        );
      } else if (element is THInlineScrap) {
        final THScrapNode scrapNode = THScrapNode(
          scrapId: element.scrapId,
          isFromTH2File: false,
          id: 'scrap:$canonicalPath:${element.lineNumber}',
          label: element.scrapId,
          sourceFilePath: canonicalPath,
          lineNumber: element.lineNumber,
        );

        parent.addChild(scrapNode);
      } else if (element is THDataInput) {
        _addDataInput(
          input: element,
          parent: parent,
          canonicalPath: canonicalPath,
        );
      } else if (element is THImport) {
        // Therion reads one file name, then options: a word after the file
        // name that isn't an option is a second file name.
        if (element.rawOptions.isNotEmpty &&
            !element.rawOptions.first.startsWith('-')) {
          _addWrongArgumentCountWarning(
            node: parent,
            command: 'import',
            filePath: canonicalPath,
            lineNumber: element.lineNumber,
          );
        }
        _diagnoseImport(element, parent, canonicalPath);
      } else if (element is THEquate) {
        _warnIfMissingArguments(
          node: parent,
          command: 'equate',
          argumentCount: element.stations.length,
          filePath: canonicalPath,
          lineNumber: element.lineNumber,
        );
      } else if (element is THJoin) {
        _warnIfMissingArguments(
          node: parent,
          command: 'join',
          argumentCount: element.items.length,
          filePath: canonicalPath,
          lineNumber: element.lineNumber,
        );
      } else if (element is THDataGeneral) {
        // Lines no specific rule matched, as `input a b`, `input` or
        // `survey` alone, are kept as general statements.
        _warnIfFileCommandWithoutFileName(
          node: parent,
          command: element.keyword,
          commands: const <String>{'input', 'import'},
          filePath: canonicalPath,
          lineNumber: element.lineNumber,
        );
        _warnIfMissingArguments(
          node: parent,
          command: element.keyword,
          argumentCount: GrammarUtils.splitArguments(element.rawArguments)
              .length,
          filePath: canonicalPath,
          lineNumber: element.lineNumber,
        );
        _warnIfEndsurveyWithExtraArguments(
          element: element,
          node: parent,
          filePath: canonicalPath,
        );
      }
    }
  }

  Map<String, THMap> _collectMaps(List<THDataElement> elements) {
    final Map<String, THMap> mapsById = <String, THMap>{};

    void visit(List<THDataElement> list) {
      for (final THDataElement element in list) {
        if (element is THMap) {
          mapsById.putIfAbsent(element.mapId, () => element);
        } else if (element is THSurvey) {
          visit(element.children);
        }
      }
    }

    visit(elements);

    return mapsById;
  }

  void _addNestedMapChildren({
    required THMap map,
    required THMapNode mapNode,
    required String canonicalPath,
    required Map<String, THMap> mapsById,
  }) {
    final Set<String> addedMapIds = <String>{};

    for (final String item in map.items) {
      final THMap? referencedMap = mapsById[item];

      if ((referencedMap == null) ||
          addedMapIds.contains(item) ||
          (item == map.mapId)) {
        continue;
      }

      final THMapNode childMapNode = THMapNode(
        map: referencedMap,
        id: 'map:$canonicalPath:${referencedMap.lineNumber}',
        label: referencedMap.mapId,
        sourceFilePath: canonicalPath,
        lineNumber: referencedMap.lineNumber,
      );

      mapNode.addChild(childMapNode);
      addedMapIds.add(item);
    }
  }

  void _addDataInput({
    required THDataInput input,
    required THProjectNode parent,
    required String canonicalPath,
  }) {
    final String resolvedPath = _resolveInputPath(
      rawPath: input.rawPath,
      includingFilePath: canonicalPath,
      defaultExtension: '.th',
      useSearchPath: true,
    );

    final _THIncludeSite includeSite = _THIncludeSite(
      filePath: canonicalPath,
      lineNumber: input.lineNumber,
    );

    _warnIfLineEndDropsPathEnd(
      node: parent,
      rawPath: input.rawPath,
      originalLine: input.originalLine,
      trailingComment: input.trailingComment,
      filePath: canonicalPath,
      lineNumber: input.lineNumber,
    );

    final THProjectFileNode childNode;
    if (_isTH2Path(resolvedPath)) {
      final String th2CanonicalPath = THProjectPathResolver.canonicalize(
        resolvedPath,
      );
      final THProjectFileNode? reusedTH2Node = _reuseCache[th2CanonicalPath];

      if (reusedTH2Node != null) {
        childNode = reusedTH2Node;
      } else if (_fileSystem.fileExistsSync(resolvedPath)) {
        childNode = _createTH2FileNode(
          resolvedPath: resolvedPath,
          includeSite: includeSite,
        );
      } else {
        childNode = _loadMissingFileNode(
          absolutePath: p.absolute(resolvedPath),
          requestedPath: input.rawPath,
          includeSite: includeSite,
        );
      }
    } else {
      childNode = _loadFileNode(
        resolvedPath,
        rawPath: input.rawPath,
        expectedShape: THProjectShape.data,
        includeSite: includeSite,
      );
    }

    parent.addChild(childNode);
    _addDependency(
      canonicalPath,
      THProjectPathResolver.canonicalize(resolvedPath),
    );
  }

  bool _isTH2Path(String path) {
    return p.extension(path).toLowerCase() == '.th2';
  }

  TH2FileNode _createTH2FileNode({
    required String resolvedPath,
    required _THIncludeSite includeSite,
  }) {
    final String canonicalPath = THProjectPathResolver.canonicalize(
      resolvedPath,
    );

    return TH2FileNode(
      id: 'file:$canonicalPath',
      label: p.basename(resolvedPath),
      sourceFilePath: includeSite.filePath,
      lineNumber: includeSite.lineNumber,
      absolutePath: canonicalPath,
      relativePathToProjectRoot: _relativePathToProjectRoot(resolvedPath),
      encoding: mpDefaultEncoding,
      isLoaded: true,
    );
  }

  void _diagnoseImport(
    THImport imp,
    THProjectNode parent,
    String canonicalPath,
  ) {
    final String resolvedPath = THProjectPathResolver.resolve(
      rawPath: imp.filePath,
      includingFileAbsolutePath: canonicalPath,
    );

    _warnIfLineEndDropsPathEnd(
      node: parent,
      rawPath: imp.filePath,
      originalLine: imp.originalLine,
      trailingComment: imp.trailingComment,
      filePath: canonicalPath,
      lineNumber: imp.lineNumber,
    );

    if (!_fileSystem.fileExistsSync(resolvedPath)) {
      _addErrorToNode(
        parent,
        kind: THProjectParseErrorKind.importFileNotFound,
        arguments: <String>[imp.filePath],
        severity: THProjectParseErrorSeverity.error,
        filePath: canonicalPath,
        lineNumber: imp.lineNumber,
      );
    }
  }

  /// Warns on [node] when [rawPath], the path of a `source`, `input` or
  /// `import` line, is the end of its [originalLine] and ends in a non-ASCII
  /// character. Therion's `thinput::read_line` strips the characters below
  /// 33 at the end of a line comparing them as `char`, which is signed on
  /// x86-64 Linux, Windows and macOS, where it then also drops any non-ASCII
  /// character there, and unsigned on ARM Linux, where it doesn't. Such a
  /// path names a different file depending on the platform. Mapiah keeps
  /// the character, as Therion does where `char` is unsigned. A quoted path,
  /// or a comment or option after it, isn't at the end of the line.
  void _warnIfLineEndDropsPathEnd({
    required THProjectNode node,
    required String rawPath,
    required String originalLine,
    required String trailingComment,
    required String filePath,
    required int lineNumber,
  }) {
    if (rawPath.isEmpty ||
        trailingComment.isNotEmpty ||
        (rawPath.codeUnitAt(rawPath.length - 1) <= mpMaxAsciiCharCode) ||
        !GrammarUtils.trimRightTherion(originalLine).endsWith(rawPath)) {
      return;
    }

    _addErrorToNode(
      node,
      kind: THProjectParseErrorKind.pathEndsInNonAscii,
      arguments: <String>[rawPath],
      severity: THProjectParseErrorSeverity.warning,
      filePath: filePath,
      lineNumber: lineNumber,
    );
  }

  /// Warns on [node] when [command], the command of a line Mapiah kept as
  /// an unknown one, is one of [commands]: a line of a command that takes a
  /// file name, without exactly the one Therion expects, as `input a b` or
  /// `input` alone. Therion stops with an error on it, while Mapiah only
  /// leaves the file out of the tree.
  void _warnIfFileCommandWithoutFileName({
    required THProjectNode node,
    required String command,
    required Set<String> commands,
    required String filePath,
    required int lineNumber,
  }) {
    if (!commands.contains(command.toLowerCase())) {
      return;
    }

    _addWrongArgumentCountWarning(
      node: node,
      command: command,
      filePath: filePath,
      lineNumber: lineNumber,
    );
  }

  /// The least number of arguments Therion requires after each command
  /// Mapiah reads from `.th` files whose lines may lack them: the id of
  /// `survey`, `map` and `scrap` (their `get_cmd_nargs`), and the stations
  /// or items of `equate` and `join`.
  static const Map<String, int> _minimumArgumentCounts = <String, int>{
    'equate': 2,
    'join': 2,
    'map': 1,
    'scrap': 1,
    'survey': 1,
  };

  /// Warns on [node] when [command], with [argumentCount] arguments, has
  /// fewer than Therion requires (see [_minimumArgumentCounts]). Therion
  /// stops with an error on such a line, while Mapiah keeps it as an unknown
  /// command or, for `equate` and `join`, as one with a single station or
  /// item.
  void _warnIfMissingArguments({
    required THProjectNode node,
    required String command,
    required int argumentCount,
    required String filePath,
    required int lineNumber,
  }) {
    final int? minimum = _minimumArgumentCounts[command.toLowerCase()];

    if ((minimum == null) || (argumentCount >= minimum)) {
      return;
    }

    _addErrorToNode(
      node,
      kind: THProjectParseErrorKind.missingArguments,
      arguments: <String>[command, minimum.toString()],
      severity: THProjectParseErrorSeverity.warning,
      filePath: filePath,
      lineNumber: lineNumber,
    );
  }

  /// A command line: its words as written, without the surrounding
  /// whitespace and the trailing comment.
  static final Parser _commandLineWordsParser =
      (GrammarUtils.thWhitespaceOptional() & GrammarUtils.rawArguments()).pick(
        1,
      );

  /// Warns on [node] when [element] is a `survey`, `map`, `scrap`,
  /// `surface` or `centreline` whose command line has a word that isn't an
  /// option after the arguments Therion takes (the id, or none). Therion's
  /// `thdatareader` passes such a word to the command as one more argument,
  /// and these commands reject it as an unknown option. Only the words
  /// before the first option are checked, as an option's values can be any
  /// word.
  void _warnIfExtraArguments({
    required THDataElement element,
    required THProjectNode node,
    required String filePath,
  }) {
    final int? argumentCount = switch (element) {
      THSurvey() || THMap() || THInlineScrap() => 1,
      THSurface() || THCentreline() => 0,
      _ => null,
    };

    if (argumentCount == null) {
      return;
    }

    final List<String> words = _commandLineWords(element.originalLine);

    if (words.isEmpty) {
      return;
    }

    final List<String> arguments = words
        .skip(1)
        .takeWhile((String word) => !word.startsWith('-'))
        .toList();

    if (arguments.length <= argumentCount) {
      return;
    }

    _addErrorToNode(
      node,
      kind: THProjectParseErrorKind.extraArguments,
      arguments: <String>[words.first, arguments[argumentCount]],
      severity: THProjectParseErrorSeverity.warning,
      filePath: filePath,
      lineNumber: element.lineNumber,
    );
  }

  /// Warns on [node] when [element], a line Mapiah kept as an unknown
  /// command, is an `endsurvey` with more than an id. Therion's
  /// `thendsurvey` takes an optional id and rejects a further word as an
  /// unknown option. Mapiah keeps such a line as an unknown command, so the
  /// survey it was meant to close stays open.
  void _warnIfEndsurveyWithExtraArguments({
    required THDataGeneral element,
    required THProjectNode node,
    required String filePath,
  }) {
    if (element.keyword.toLowerCase() != 'endsurvey') {
      return;
    }

    final List<String> arguments = GrammarUtils.splitArguments(
      element.rawArguments,
    );

    if (arguments.length <= 1) {
      return;
    }

    _addErrorToNode(
      node,
      kind: THProjectParseErrorKind.extraArguments,
      arguments: <String>[element.keyword, arguments[1]],
      severity: THProjectParseErrorSeverity.warning,
      filePath: filePath,
      lineNumber: element.lineNumber,
    );
  }

  /// The words of the command line [originalLine] starts with, joined with
  /// its continuation lines, as [GrammarUtils.splitArguments] gives them.
  List<String> _commandLineWords(String originalLine) {
    final List<String> lines = originalLine.split(RegExp(r'\r?\n'));
    String line = lines.first;
    int lineIndex = 0;

    while (GrammarUtils.isContinuedLine(line) &&
        ((lineIndex + 1) < lines.length)) {
      lineIndex++;
      line = GrammarUtils.joinContinuedLine(line, lines[lineIndex]);
    }

    return GrammarUtils.splitArguments(
      _commandLineWordsParser.parse(line).value as String,
    );
  }

  void _addWrongArgumentCountWarning({
    required THProjectNode node,
    required String command,
    required String filePath,
    required int lineNumber,
  }) {
    _addErrorToNode(
      node,
      kind: THProjectParseErrorKind.wrongArgumentCount,
      arguments: <String>[command],
      severity: THProjectParseErrorSeverity.warning,
      filePath: filePath,
      lineNumber: lineNumber,
    );
  }

  /// Warns on [node] about each line of [content], the text of the `.th` or
  /// configuration file at [filePath], whose command word Therion won't
  /// know because it isn't in lowercase (see [THCommandCaseAux]).
  void _warnAboutCommandCase(
    THProjectNode node,
    String content,
    String filePath,
  ) {
    for (final THCommandCaseFinding finding in THCommandCaseAux.find(content)) {
      _addErrorToNode(
        node,
        kind: THProjectParseErrorKind.commandCase,
        arguments: <String>[finding.command, finding.command.toLowerCase()],
        severity: THProjectParseErrorSeverity.warning,
        filePath: filePath,
        lineNumber: finding.lineNumber,
      );
    }
  }

  /// The path an `input` line with [rawPath] of the file at
  /// [includingFilePath] names, as Therion opens it: next to the including
  /// file, and, when the including file's name has a directory part (see
  /// [_namesWithDirectory]), an absolute [rawPath] too, as Therion puts that
  /// directory part in front of it. With [useSearchPath], for the `input`
  /// lines of data files, a file that isn't there is looked for in the
  /// search path ([_searchFolders]); the `input` lines of configuration files
  /// don't use it. Records whether the included file's name has a directory
  /// part.
  String _resolveInputPath({
    required String rawPath,
    required String includingFilePath,
    String? defaultExtension,
    bool useSearchPath = false,
  }) {
    final bool includingNameHasDirectory = _namesWithDirectory.contains(
      includingFilePath,
    );
    final String resolvedPath =
        (includingNameHasDirectory && p.isAbsolute(rawPath))
        ? THProjectPathResolver.resolve(
            rawPath: '.${p.separator}$rawPath',
            includingFileAbsolutePath: includingFilePath,
            defaultExtension: defaultExtension,
          )
        : THProjectPathResolver.resolve(
            rawPath: rawPath,
            includingFileAbsolutePath: includingFilePath,
            defaultExtension: defaultExtension,
          );

    if (useSearchPath && !_fileExists(resolvedPath)) {
      final String? searchedPath = _findInSearchFolders(
        rawPath: rawPath,
        defaultExtension: defaultExtension,
      );

      if (searchedPath != null) {
        _namesWithDirectory.add(
          THProjectPathResolver.canonicalize(searchedPath),
        );

        return searchedPath;
      }
    }

    if (includingNameHasDirectory || rawPath.contains('/')) {
      _namesWithDirectory.add(THProjectPathResolver.canonicalize(resolvedPath));
    }

    return resolvedPath;
  }

  /// The first file [rawPath] names in a folder of [_searchFolders], or
  /// `null` when there is none. Therion's `thinput::open_file` puts each
  /// folder in front of the path as written, an absolute one too. A relative
  /// folder is taken from the folder Therion runs in, the root configuration
  /// file's.
  String? _findInSearchFolders({
    required String rawPath,
    String? defaultExtension,
  }) {
    final String pathInFolder = p.isAbsolute(rawPath)
        ? '.${p.separator}$rawPath'
        : rawPath;

    for (final String folder in _searchFolders) {
      final String candidate = THProjectPathResolver.resolveInDirectory(
        rawPath: pathInFolder,
        directory: p.join(_projectRootDirectory, folder),
        defaultExtension: defaultExtension,
      );

      if (_fileExists(candidate)) {
        return candidate;
      }
    }

    return null;
  }

  /// Whether the file at [path] exists, on disk or as content this parse
  /// was given.
  bool _fileExists(String path) {
    final String canonicalPath = THProjectPathResolver.canonicalize(
      p.absolute(path),
    );

    return _contentOverrides.containsKey(canonicalPath) ||
        _reuseCache.containsKey(canonicalPath) ||
        _fileSystem.fileExistsSync(path);
  }

  /// Adds to [_searchFolders] the folders the single-line `source` lines of
  /// [configFile], at [canonicalPath], and of the configuration files it
  /// includes add, in the order Therion reads them: line by line, each
  /// included file at its `input` line. [visited] guards against cycles.
  void _collectConfigSearchFolders(
    THConfigFile configFile,
    String canonicalPath,
    Set<String> visited,
  ) {
    if (!visited.add(canonicalPath)) {
      return;
    }

    for (final THConfigElement element in configFile.elements) {
      if (element is THConfigSource) {
        if (element.isMultiLine ||
            element.filePath.isEmpty ||
            !_namesWithDirectory.contains(canonicalPath)) {
          continue;
        }

        final String folder = p.dirname(canonicalPath);

        if (!_searchFolders.contains(folder)) {
          _searchFolders.add(folder);
        }
      } else if (element is THConfigInput) {
        final String includedCanonicalPath = THProjectPathResolver.canonicalize(
          p.absolute(
            _resolveInputPath(
              rawPath: element.filePath,
              includingFilePath: canonicalPath,
            ),
          ),
        );
        final THProjectContentOverride? override =
            _contentOverrides[includedCanonicalPath];

        if ((override == null) &&
            !_fileSystem.fileExistsSync(includedCanonicalPath)) {
          continue;
        }

        final String content =
            override?.content ?? _readContent(includedCanonicalPath).content;

        _collectConfigSearchFolders(
          _configParser.parseString(content, filename: includedCanonicalPath),
          includedCanonicalPath,
          visited,
        );
      }
    }
  }

  void _addDependency(String includingFilePath, String includedFilePath) {
    _forwardDependencies
        .putIfAbsent(includingFilePath, () => <String>{})
        .add(includedFilePath);
    _reverseDependencies
        .putIfAbsent(includedFilePath, () => <String>{})
        .add(includingFilePath);
  }

  String _relativePathToProjectRoot(String absolutePath) {
    final String canonicalPath = THProjectPathResolver.canonicalize(
      absolutePath,
    );

    if (canonicalPath == _projectRootCanonical) {
      return p.basename(absolutePath);
    }

    return p.relative(absolutePath, from: _projectRootDirectory);
  }

  ({String content, String encoding}) _readContent(String absolutePath) {
    final List<int> bytes = _fileSystem.readAsBytesSync(absolutePath);
    final String encoding = _encodingNameFromBytes(bytes);

    return (
      content: _decodeBytes(bytes, encoding, absolutePath),
      encoding: encoding,
    );
  }

  /// Detects the declared Therion `encoding` directive from already-decoded
  /// [content], mirroring [_encodingNameFromBytes] for the override path where
  /// the pending text is held in memory rather than on disk.
  String _encodingNameFromString(String content) {
    final List<String> lines = content.split(RegExp(r'\r?\n'));

    for (final String line in lines) {
      final String trimmedLine = line.trim();

      if (trimmedLine.isEmpty || trimmedLine.startsWith('#')) {
        continue;
      }

      final RegExpMatch? match = _encodingDirectiveRegex.firstMatch(
        trimmedLine,
      );
      if (match != null) {
        return match.group(1)!.toUpperCase();
      }

      break;
    }

    return mpDefaultEncoding;
  }

  String _encodingNameFromBytes(List<int> bytes) {
    final String latin1Text = latin1.decode(bytes);
    final List<String> lines = latin1Text.split(RegExp(r'\r?\n'));

    for (final String line in lines) {
      final String trimmedLine = line.trim();

      if (trimmedLine.isEmpty || trimmedLine.startsWith('#')) {
        continue;
      }

      final RegExpMatch? match = _encodingDirectiveRegex.firstMatch(
        trimmedLine,
      );
      if (match != null) {
        return match.group(1)!.toUpperCase();
      }

      break;
    }

    return mpDefaultEncoding;
  }

  /// Decodes [bytes] with [encoding]. Files commonly carry stray bytes in
  /// another encoding (e.g. cp1251 comments in a file with no `encoding`
  /// line, which Therion reads as UTF-8). Therion tolerates them, so instead
  /// of failing the whole project load, each invalid byte is kept as an
  /// escape character that [MPEncodingAux.encode] writes back unchanged, and
  /// [absolutePath] is recorded so a warning can be attached to its node.
  String _decodeBytes(List<int> bytes, String encoding, String absolutePath) {
    try {
      return MPEncodingAux.decode(bytes, encoding);
    } on FormatException {
      _malformedEncodingPaths.add(absolutePath);

      return MPEncodingAux.decode(bytes, encoding, escapeInvalidBytes: true);
    }
  }

  void _attachParseErrors(
    THProjectFileNode node,
    List<THFileParseError> parseErrors,
    String canonicalPath,
  ) {
    for (final THFileParseError parseError in parseErrors) {
      final (
        THProjectParseErrorKind kind,
        List<String> arguments,
      ) = switch (parseError.kind) {
        THFileParseErrorKind.fileNotFound => (
          THProjectParseErrorKind.fileNotFound,
          <String>[parseError.detail],
        ),
        THFileParseErrorKind.syntaxError => (
          THProjectParseErrorKind.syntaxError,
          <String>['${parseError.lineNumber}', parseError.detail],
        ),
      };

      _addErrorToNode(
        node,
        kind: kind,
        arguments: arguments,
        severity: THProjectParseErrorSeverity.error,
        filePath: canonicalPath,
        lineNumber: parseError.lineNumber,
      );
    }
  }

  void _addErrorToNode(
    THProjectNode node, {
    required THProjectParseErrorKind kind,
    required List<String> arguments,
    required THProjectParseErrorSeverity severity,
    required String filePath,
    required int lineNumber,
  }) {
    final THProjectParseError error = THProjectParseError.ofKind(
      kind: kind,
      arguments: arguments,
      severity: severity,
      filePath: filePath,
      lineNumber: lineNumber,
    );

    node.parseErrors.add(error);
    _projectErrors.add(error);
  }

  void _addProjectError({
    required THProjectParseErrorKind kind,
    required List<String> arguments,
    required THProjectParseErrorSeverity severity,
    required String filePath,
    required int lineNumber,
  }) {
    _projectErrors.add(
      THProjectParseError.ofKind(
        kind: kind,
        arguments: arguments,
        severity: severity,
        filePath: filePath,
        lineNumber: lineNumber,
      ),
    );
  }
}

enum THProjectShape { config, data }

class _THIncludeSite {
  final String filePath;

  final int lineNumber;

  const _THIncludeSite({required this.filePath, required this.lineNumber});
}
