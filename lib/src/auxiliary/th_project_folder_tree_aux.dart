// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:path/path.dart' as p;

/// A folder of the project tree shown by folder: a row of the tree.
class THProjectFolder {
  /// The folder on disk. When the row joins several folders, the last one.
  final String path;

  /// The name of the folder or, when the row joins several, their names
  /// separated by `/`.
  final String label;

  /// In the order of the tree.
  final List<THProjectFolder> folders;

  /// The project's files in this folder, in the order of the tree.
  final List<THProjectFileNode> files;

  const THProjectFolder({
    required this.path,
    required this.label,
    required this.folders,
    required this.files,
  });
}

/// A folder while its contents are being collected.
class _THFolderBuilder {
  final String path;

  final String name;

  final Map<String, _THFolderBuilder> foldersByKey =
      <String, _THFolderBuilder>{};

  final List<THProjectFileNode> files = <THProjectFileNode>[];

  _THFolderBuilder({required this.path, required this.name});
}

/// Puts the files of a project in their folders. See
/// `docs/plans/2027-01-01-project-file-locations.md`, decisions 5, 7 and 8.
class THProjectFolderTreeAux {
  const THProjectFolderTreeAux._();

  /// The top folders with the project's [files], each file once: the deepest
  /// folder that holds them all or, on Windows, one for each drive. Names
  /// that differ only in case are the same folder when [ignoresCase].
  static List<THProjectFolder> build(
    Iterable<THProjectFileNode> files, {
    required bool ignoresCase,
    p.Context? pathContext,
  }) {
    final p.Context context = pathContext ?? p.context;
    final Map<String, _THFolderBuilder> drives = <String, _THFolderBuilder>{};
    final Set<String> seenPaths = <String>{};

    String keyOf(String name) => ignoresCase ? name.toLowerCase() : name;

    for (final THProjectFileNode file in files) {
      if (!seenPaths.add(keyOf(file.absolutePath))) {
        continue;
      }

      final List<String> names = context.split(
        context.dirname(file.absolutePath),
      );
      _THFolderBuilder folder = drives.putIfAbsent(
        keyOf(names.first),
        () => _THFolderBuilder(path: names.first, name: names.first),
      );

      for (final String name in names.skip(1)) {
        final String path = context.join(folder.path, name);

        folder = folder.foldersByKey.putIfAbsent(
          keyOf(name),
          () => _THFolderBuilder(path: path, name: name),
        );
      }

      folder.files.add(file);
    }

    return <THProjectFolder>[
      for (final _THFolderBuilder drive in drives.values)
        _finish(_skipSingleFolders(drive).last),
    ]..sort(_compareFolders);
  }

  /// [folder] and the ones below it, while each holds only another folder.
  static List<_THFolderBuilder> _skipSingleFolders(_THFolderBuilder folder) {
    final List<_THFolderBuilder> chain = <_THFolderBuilder>[folder];

    while (chain.last.files.isEmpty && (chain.last.foldersByKey.length == 1)) {
      chain.add(chain.last.foldersByKey.values.single);
    }

    return chain;
  }

  static THProjectFolder _finish(_THFolderBuilder builder, {String? label}) {
    final List<THProjectFolder> folders = <THProjectFolder>[];

    for (final _THFolderBuilder child in builder.foldersByKey.values) {
      final List<_THFolderBuilder> chain = _skipSingleFolders(child);

      folders.add(
        _finish(
          chain.last,
          label: chain.map((_THFolderBuilder part) => part.name).join('/'),
        ),
      );
    }

    return THProjectFolder(
      path: builder.path,
      label: label ?? builder.name,
      folders: folders..sort(_compareFolders),
      files: builder.files.toList()
        ..sort(
          (THProjectFileNode a, THProjectFileNode b) =>
              _compareLabels(a.label, b.label),
        ),
    );
  }

  static int _compareFolders(THProjectFolder a, THProjectFolder b) =>
      _compareLabels(a.label, b.label);

  static int _compareLabels(String a, String b) {
    final int comparison = a.toLowerCase().compareTo(b.toLowerCase());

    return (comparison == 0) ? a.compareTo(b) : comparison;
  }

  /// The folders above [file], from the top one; empty when it isn't in
  /// [folders].
  static List<THProjectFolder> foldersAbove(
    List<THProjectFolder> folders,
    THProjectFileNode file,
  ) {
    for (final THProjectFolder folder in folders) {
      if (folder.files.any(
        (THProjectFileNode other) => other.absolutePath == file.absolutePath,
      )) {
        return <THProjectFolder>[folder];
      }

      final List<THProjectFolder> below = foldersAbove(folder.folders, file);

      if (below.isNotEmpty) {
        return <THProjectFolder>[folder, ...below];
      }
    }

    return const <THProjectFolder>[];
  }
}
