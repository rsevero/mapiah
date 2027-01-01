// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// Which file each `source` and `input` line of a project reads, by the rules
/// Therion opens them (`thinput::open_file`). [THProjectParser] builds the
/// project tree with it, and `THIncludeLinesAux` finds the lines that read a
/// file.
///
/// Resolving a line also records whether the file it reads has a name with a
/// directory part (see [namesWithDirectory]), which the lines of that file
/// depend on: resolve the lines of a file before those of the files it reads.
class THIncludePathResolver {
  /// The folder Therion runs in: the root configuration file's.
  final String projectRootDirectory;

  /// Whether a file exists, on disk or as unsaved content.
  final bool Function(String path) _fileExists;

  final List<String> _searchFolders;

  final Set<String> _namesWithDirectory;

  THIncludePathResolver({
    required this.projectRootDirectory,
    required bool Function(String path) fileExists,
    Iterable<String> searchFolders = const <String>[],
    Iterable<String> namesWithDirectory = const <String>[],
  }) : _fileExists = fileExists,
       _searchFolders = List<String>.of(searchFolders),
       _namesWithDirectory = Set<String>.of(namesWithDirectory);

  /// Therion's search path (see `THProjectSearchPath`): the folders a data
  /// file's `input` line, or a `source` line, is looked for in, in order,
  /// when its file isn't where Therion looks first. The default folders come
  /// first, then the folder of each configuration file whose name has a
  /// directory part and that has a single-line `source` line, as Therion's
  /// `thconfig::load` adds `cfg_file.get_cif_path()`; an empty one is
  /// dropped, as `thsplit_paths` does. Therion reads the data files only
  /// once the whole configuration is loaded, so all of them apply to every
  /// data file.
  List<String> get searchFolders => List<String>.unmodifiable(_searchFolders);

  /// The files whose name, as Therion knows it, has a directory part, by
  /// canonical path. Therion's `thinput::open_file` puts that directory part
  /// in front of every `input` path of the file, absolute ones too. The
  /// configuration file is given to Therion by name (see
  /// `MPTherionRunner.therionFileArgument`), a `source` file by its path as
  /// written, and an included file by the including file's directory part
  /// followed by its path as written.
  Set<String> get namesWithDirectory =>
      Set<String>.unmodifiable(_namesWithDirectory);

  /// This resolver as it is once the file at [oldPath] is renamed to
  /// [newPath], in the same folder. Both are canonical paths.
  THIncludePathResolver afterRename({
    required String oldPath,
    required String newPath,
  }) => THIncludePathResolver(
    projectRootDirectory: projectRootDirectory,
    fileExists: (String path) {
      final String canonicalPath = THProjectPathResolver.canonicalize(
        p.absolute(path),
      );

      return (canonicalPath == newPath) ||
          ((canonicalPath != oldPath) && _fileExists(path));
    },
    searchFolders: _searchFolders,
    namesWithDirectory: <String>{
      for (final String path in _namesWithDirectory)
        (path == oldPath) ? newPath : path,
    },
  );

  /// This resolver as it is once a copy of the file at [oldPath], a
  /// configuration one when [isConfig], takes its place in the project at
  /// [newPath], in whatever folder. The file at [oldPath] stays on disk.
  /// [newProjectRootDirectory] is the folder of the root file by then.
  THIncludePathResolver afterMove({
    required String oldPath,
    required String newPath,
    required bool isConfig,
    required String newProjectRootDirectory,
  }) => THIncludePathResolver(
    projectRootDirectory: newProjectRootDirectory,
    fileExists: (String path) =>
        (THProjectPathResolver.canonicalize(p.absolute(path)) == newPath) ||
        _fileExists(path),

    /// The folder of a configuration file moves with it: a file found there
    /// needs another path from then on.
    searchFolders: <String>[
      for (final String folder in _searchFolders)
        (isConfig && (folder == p.dirname(oldPath)))
            ? p.dirname(newPath)
            : folder,
    ],
    namesWithDirectory: <String>{
      for (final String path in _namesWithDirectory)
        (path == oldPath) ? newPath : path,
    },
  );

  /// Adds to [searchFolders] the folder of the configuration file at
  /// [canonicalPath], which has a single-line `source` line, when its name
  /// has a directory part.
  void addSourceLineFolder(String canonicalPath) {
    if (!_namesWithDirectory.contains(canonicalPath)) {
      return;
    }

    final String folder = p.dirname(canonicalPath);

    if (!_searchFolders.contains(folder)) {
      _searchFolders.add(folder);
    }
  }

  /// The path a `source` line with [rawPath] names. Therion opens a source
  /// file by its path as written, from the folder it runs in, then from the
  /// search path.
  String resolveSource(String rawPath) {
    final String localPath = THProjectPathResolver.resolveInDirectory(
      rawPath: rawPath,
      directory: projectRootDirectory,
      defaultExtension: mpTherionDataFileExtension,
    );
    final String? searchedPath = _fileExists(localPath)
        ? null
        : _findInSearchFolders(rawPath);
    final String resolvedPath = searchedPath ?? localPath;

    if ((searchedPath != null) || rawPath.contains('/')) {
      _namesWithDirectory.add(THProjectPathResolver.canonicalize(resolvedPath));
    }

    return resolvedPath;
  }

  /// The path an `input` line with [rawPath] of the configuration file at
  /// [includingFilePath] names: next to that file. These lines have no
  /// default extension and don't use the search path.
  String resolveConfigInput({
    required String rawPath,
    required String includingFilePath,
  }) => _resolveInput(rawPath: rawPath, includingFilePath: includingFilePath);

  /// The path an `input` line with [rawPath] of the data file at
  /// [includingFilePath] names: next to that file, or else in the search
  /// path. The lines of a `source` block are data of its configuration file.
  String resolveDataInput({
    required String rawPath,
    required String includingFilePath,
  }) => _resolveInput(
    rawPath: rawPath,
    includingFilePath: includingFilePath,
    defaultExtension: mpTherionDataFileExtension,
    useSearchPath: true,
  );

  /// When the including file's name has a directory part, Therion puts it in
  /// front of an absolute [rawPath] too.
  String _resolveInput({
    required String rawPath,
    required String includingFilePath,
    String? defaultExtension,
    bool useSearchPath = false,
  }) {
    final bool includingNameHasDirectory = _namesWithDirectory.contains(
      includingFilePath,
    );
    final String resolvedPath = THProjectPathResolver.resolve(
      rawPath: (includingNameHasDirectory && p.isAbsolute(rawPath))
          ? '.${p.separator}$rawPath'
          : rawPath,
      includingFileAbsolutePath: includingFilePath,
      defaultExtension: defaultExtension,
    );

    if (useSearchPath && !_fileExists(resolvedPath)) {
      final String? searchedPath = _findInSearchFolders(rawPath);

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

  /// The first file [rawPath] names in a folder of [searchFolders], or
  /// `null` when there is none. Therion puts each folder in front of the
  /// path as written, an absolute one too. A relative folder is taken from
  /// [projectRootDirectory].
  String? _findInSearchFolders(String rawPath) {
    final String pathInFolder = p.isAbsolute(rawPath)
        ? '.${p.separator}$rawPath'
        : rawPath;

    for (final String folder in _searchFolders) {
      final String candidate = THProjectPathResolver.resolveInDirectory(
        rawPath: pathInFolder,
        directory: p.join(projectRootDirectory, folder),
        defaultExtension: mpTherionDataFileExtension,
      );

      if (_fileExists(candidate)) {
        return candidate;
      }
    }

    return null;
  }
}
