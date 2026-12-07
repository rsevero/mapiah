// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// Why a new project's name can't be used.
enum MPNewProjectNameProblem {
  empty,
  startsWithDash,
  invalidCharacters,
  tooLong,
}

/// What is at a new project's folder path.
enum MPNewProjectFolderState { missing, empty, notEmpty, file }

/// Creating a new project failed at [path].
class MPNewProjectException implements Exception {
  final String path;
  final String message;

  const MPNewProjectException(this.path, this.message);

  @override
  String toString() => '$path: $message';
}

/// Creates the starter files of a new Therion project in a new or empty
/// folder. See `docs/plans/2026-12-07-new-project.md`.
class MPNewProjectAux {
  /// The name as it is used: without surrounding spaces.
  static String normalizeName(String name) => name.trim();

  /// Returns `null` when [name] can be a project name, otherwise why not.
  /// The name names the folder and the files and is the survey id and the
  /// base of the scrap id, so it must be a Therion keyword.
  static MPNewProjectNameProblem? validateName(String name) {
    final String normalized = normalizeName(name);

    if (normalized.isEmpty) {
      return MPNewProjectNameProblem.empty;
    }

    if (normalized.length > mpNewProjectNameMaxLength) {
      return MPNewProjectNameProblem.tooLong;
    }

    if (normalized.startsWith('-')) {
      return MPNewProjectNameProblem.startsWithDash;
    }

    if (!mpKeywordRegex.hasMatch(normalized)) {
      return MPNewProjectNameProblem.invalidCharacters;
    }

    return null;
  }

  static String thconfigContent(String name) =>
      'encoding UTF-8\n'
      'source $name$mpTherionDataFileExtension\n'
      'export map -output $name$mpNewProjectExportExtension\n';

  static String thContent(String name) =>
      'encoding UTF-8\n'
      'survey $name\n'
      '  input $name$mpTH2FileExtension\n'
      'endsurvey\n';

  static String th2Content(String name) =>
      'encoding UTF-8\n'
      'scrap $name$mpNewProjectScrapIDSuffix\n'
      'endscrap\n';

  /// The project folder, then the configuration, data and drawing files.
  static List<String> plannedPaths(String location, String name) {
    final String folder = p.join(location, name);

    return <String>[
      folder,
      p.join(folder, '$name$mpTherionConfigFileExtension'),
      p.join(folder, '$name$mpTherionDataFileExtension'),
      p.join(folder, '$name$mpTH2FileExtension'),
    ];
  }

  /// What is at [folderPath]. A folder holding only
  /// [mpNewProjectIgnoredFolderEntries] counts as empty.
  static MPNewProjectFolderState folderState(String folderPath) {
    switch (FileSystemEntity.typeSync(folderPath)) {
      case FileSystemEntityType.notFound:
        return MPNewProjectFolderState.missing;
      case FileSystemEntityType.directory:
        final bool hasOtherEntries = Directory(folderPath).listSync().any(
          (FileSystemEntity entity) => !mpNewProjectIgnoredFolderEntries
              .contains(p.basename(entity.path)),
        );

        return hasOtherEntries
            ? MPNewProjectFolderState.notEmpty
            : MPNewProjectFolderState.empty;
      default:
        return MPNewProjectFolderState.file;
    }
  }

  /// Creates `<location>/<name>` if it doesn't exist, or uses it if it is
  /// empty, writes the three starter files in it and returns the
  /// configuration file's path.
  ///
  /// Nothing that existed before is overwritten or removed. On failure the
  /// files written by this call are removed, and so is the folder if this
  /// call created it, and an [MPNewProjectException] is thrown.
  ///
  /// [beforeWriteForTesting] is called with each file's path just before it
  /// is created.
  static Future<String> createProject(
    String location,
    String name, {
    void Function(String path)? beforeWriteForTesting,
  }) async {
    final String normalized = normalizeName(name);
    final List<String> paths = plannedPaths(location, normalized);
    final String folder = paths[0];

    if (validateName(normalized) != null) {
      throw MPNewProjectException(folder, 'invalid project name');
    }

    final List<String> contents = <String>[
      thconfigContent(normalized),
      thContent(normalized),
      th2Content(normalized),
    ];
    final List<File> written = <File>[];
    bool createdFolder = false;
    String currentPath = folder;

    try {
      switch (folderState(folder)) {
        case MPNewProjectFolderState.missing:
          Directory(folder).createSync();
          createdFolder = true;
        case MPNewProjectFolderState.empty:
          break;
        case MPNewProjectFolderState.notEmpty:
          throw MPNewProjectException(folder, 'the folder is not empty');
        case MPNewProjectFolderState.file:
          throw MPNewProjectException(folder, 'a file has this name');
      }

      for (int index = 0; index < contents.length; index++) {
        currentPath = paths[index + 1];
        beforeWriteForTesting?.call(currentPath);

        final File file = File(currentPath);

        /// Exclusive: a file that appeared meanwhile makes this fail
        /// instead of being overwritten.
        file.createSync(exclusive: true);
        written.add(file);
        file.writeAsStringSync(contents[index], flush: true);
      }
    } on MPNewProjectException {
      _removeCreated(written, createdFolder ? folder : null);
      rethrow;
    } on FileSystemException catch (error) {
      _removeCreated(written, createdFolder ? folder : null);

      throw MPNewProjectException(currentPath, _describe(error));
    }

    return paths[1];
  }

  static String _describe(FileSystemException error) {
    final String? osMessage = error.osError?.message;

    return ((osMessage != null) && osMessage.isNotEmpty)
        ? osMessage
        : error.message;
  }

  /// Removes [files] and then [folder], if given and empty. Errors are
  /// ignored: the original failure is the one reported.
  static void _removeCreated(List<File> files, String? folder) {
    for (final File file in files) {
      try {
        if (file.existsSync()) {
          file.deleteSync();
        }
      } on FileSystemException {
        // Keep removing the others.
      }
    }

    if (folder == null) {
      return;
    }

    try {
      final Directory directory = Directory(folder);

      if (directory.existsSync() && directory.listSync().isEmpty) {
        directory.deleteSync();
      }
    } on FileSystemException {
      // The folder stays.
    }
  }
}
