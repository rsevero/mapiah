// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// New project plan (`docs/plans/2026-12-07-new-project.md`), §4.1: name
/// rules, starter contents, folder states and creating the files.
void main() {
  Directory tempDirectory() {
    final Directory directory = Directory.systemTemp.createTempSync(
      'mapiah_new_project_',
    );

    addTearDown(() {
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });

    return directory;
  }

  List<String> entryNames(String folder) {
    final List<String> names = Directory(folder)
        .listSync()
        .map((FileSystemEntity entity) => p.basename(entity.path))
        .toList();

    names.sort();

    return names;
  }

  group('validateName', () {
    test('accepts valid Therion ids', () {
      for (final String name in <String>[
        'cave',
        'Cave_2',
        'a-b',
        '_x',
        '9',
        'a' * mpNewProjectNameMaxLength,
      ]) {
        expect(MPNewProjectAux.validateName(name), isNull, reason: name);
      }
    });

    test('trims surrounding spaces', () {
      expect(MPNewProjectAux.validateName('  cave  '), isNull);
      expect(MPNewProjectAux.normalizeName('  cave  '), 'cave');
    });

    test('refuses empty names', () {
      expect(MPNewProjectAux.validateName(''), MPNewProjectNameProblem.empty);
      expect(
        MPNewProjectAux.validateName('   '),
        MPNewProjectNameProblem.empty,
      );
    });

    test('refuses a name starting with a dash', () {
      expect(
        MPNewProjectAux.validateName('-cave'),
        MPNewProjectNameProblem.startsWithDash,
      );
    });

    test('refuses other characters', () {
      for (final String name in <String>[
        'my cave',
        'caverna-ã',
        'a.b',
        '.',
        '..',
        'a/b',
        r'a\b',
      ]) {
        expect(
          MPNewProjectAux.validateName(name),
          MPNewProjectNameProblem.invalidCharacters,
          reason: name,
        );
      }
    });

    test('refuses names that are too long', () {
      expect(
        MPNewProjectAux.validateName('a' * (mpNewProjectNameMaxLength + 1)),
        MPNewProjectNameProblem.tooLong,
      );
    });
  });

  group('contents', () {
    test('the thconfig file', () {
      expect(
        MPNewProjectAux.thconfigContent('cave'),
        'encoding UTF-8\n'
        'source cave.th\n'
        'export map -output cave.pdf\n',
      );
    });

    test('the th file', () {
      expect(
        MPNewProjectAux.thContent('cave'),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input cave.th2\n'
        'endsurvey\n',
      );
    });

    test('the th2 file', () {
      expect(
        MPNewProjectAux.th2Content('cave'),
        'encoding UTF-8\n'
        'scrap cave-s1\n'
        'endscrap\n',
      );
    });
  });

  test('plannedPaths gives the folder and the three files', () {
    final String location = p.join('home', 'user');

    expect(MPNewProjectAux.plannedPaths(location, 'cave'), <String>[
      p.join(location, 'cave'),
      p.join(location, 'cave', 'cave.thconfig'),
      p.join(location, 'cave', 'cave.th'),
      p.join(location, 'cave', 'cave.th2'),
    ]);
  });

  group('folderState', () {
    test('missing, empty, not empty and file', () {
      final Directory directory = tempDirectory();
      final String missing = p.join(directory.path, 'missing');
      final String empty = p.join(directory.path, 'empty');
      final String full = p.join(directory.path, 'full');
      final String hidden = p.join(directory.path, 'hidden');
      final String subfolder = p.join(directory.path, 'subfolder');
      final String file = p.join(directory.path, 'file');

      Directory(empty).createSync();
      Directory(full).createSync();
      File(p.join(full, 'notes.txt')).writeAsStringSync('x');
      Directory(hidden).createSync();
      Directory(p.join(hidden, '.git')).createSync();
      Directory(subfolder).createSync();
      Directory(p.join(subfolder, 'inner')).createSync();
      File(file).writeAsStringSync('x');

      expect(
        MPNewProjectAux.folderState(missing),
        MPNewProjectFolderState.missing,
      );
      expect(MPNewProjectAux.folderState(empty), MPNewProjectFolderState.empty);
      expect(
        MPNewProjectAux.folderState(full),
        MPNewProjectFolderState.notEmpty,
      );
      expect(
        MPNewProjectAux.folderState(hidden),
        MPNewProjectFolderState.notEmpty,
      );
      expect(
        MPNewProjectAux.folderState(subfolder),
        MPNewProjectFolderState.notEmpty,
      );
      expect(MPNewProjectAux.folderState(file), MPNewProjectFolderState.file);
    });

    test('the systems\' own entries are ignored', () {
      final Directory directory = tempDirectory();

      for (final String name in mpNewProjectIgnoredFolderEntries) {
        File(p.join(directory.path, name)).writeAsStringSync('x');
      }

      expect(
        MPNewProjectAux.folderState(directory.path),
        MPNewProjectFolderState.empty,
      );
    });
  });

  group('createProject', () {
    test('creates the folder and the three files', () async {
      final Directory directory = tempDirectory();
      final String configPath = await MPNewProjectAux.createProject(
        directory.path,
        'cave',
      );
      final String folder = p.join(directory.path, 'cave');

      expect(configPath, p.join(folder, 'cave.thconfig'));
      expect(entryNames(folder), <String>[
        'cave.th',
        'cave.th2',
        'cave.thconfig',
      ]);
      expect(
        File(configPath).readAsStringSync(),
        MPNewProjectAux.thconfigContent('cave'),
      );
      expect(
        File(p.join(folder, 'cave.th')).readAsStringSync(),
        MPNewProjectAux.thContent('cave'),
      );
      expect(
        File(p.join(folder, 'cave.th2')).readAsStringSync(),
        MPNewProjectAux.th2Content('cave'),
      );
    });

    test('trims the name', () async {
      final Directory directory = tempDirectory();
      final String configPath = await MPNewProjectAux.createProject(
        directory.path,
        ' cave ',
      );

      expect(configPath, p.join(directory.path, 'cave', 'cave.thconfig'));
    });

    test('uses an existing empty folder and keeps it', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(folder).createSync();

      await MPNewProjectAux.createProject(directory.path, 'cave');

      expect(entryNames(folder), <String>[
        'cave.th',
        'cave.th2',
        'cave.thconfig',
      ]);
    });

    test('keeps the systems\' own entries in an empty folder', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(folder).createSync();
      File(p.join(folder, '.DS_Store')).writeAsStringSync('x');

      await MPNewProjectAux.createProject(directory.path, 'cave');

      expect(entryNames(folder), <String>[
        '.DS_Store',
        'cave.th',
        'cave.th2',
        'cave.thconfig',
      ]);
    });

    test(
      'refuses a folder that is not empty and leaves it untouched',
      () async {
        final Directory directory = tempDirectory();
        final String folder = p.join(directory.path, 'cave');
        final String notes = p.join(folder, 'notes.txt');

        Directory(folder).createSync();
        File(notes).writeAsStringSync('mine');

        await expectLater(
          MPNewProjectAux.createProject(directory.path, 'cave'),
          throwsA(isA<MPNewProjectException>()),
        );
        expect(entryNames(folder), <String>['notes.txt']);
        expect(File(notes).readAsStringSync(), 'mine');
      },
    );

    test('refuses a file with the folder\'s name', () async {
      final Directory directory = tempDirectory();
      final String file = p.join(directory.path, 'cave');

      File(file).writeAsStringSync('mine');

      await expectLater(
        MPNewProjectAux.createProject(directory.path, 'cave'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(File(file).readAsStringSync(), 'mine');
    });

    test('refuses an invalid name and writes nothing', () async {
      final Directory directory = tempDirectory();

      await expectLater(
        MPNewProjectAux.createProject(directory.path, 'my cave'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(entryNames(directory.path), isEmpty);
    });

    test('a failed write in a created folder removes the files and the '
        'folder', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      await expectLater(
        MPNewProjectAux.createProject(
          directory.path,
          'cave',
          beforeWriteForTesting: (String path) {
            if (path.endsWith('.th2')) {
              throw const FileSystemException('disk full');
            }
          },
        ),
        throwsA(
          isA<MPNewProjectException>().having(
            (MPNewProjectException exception) => exception.path,
            'path',
            p.join(folder, 'cave.th2'),
          ),
        ),
      );
      expect(Directory(folder).existsSync(), isFalse);
      expect(entryNames(directory.path), isEmpty);
    });

    test('a failed write in an existing empty folder removes the files and '
        'keeps the folder', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(folder).createSync();

      await expectLater(
        MPNewProjectAux.createProject(
          directory.path,
          'cave',
          beforeWriteForTesting: (String path) {
            if (path.endsWith('.th2')) {
              throw const FileSystemException('disk full');
            }
          },
        ),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(Directory(folder).existsSync(), isTrue);
      expect(entryNames(folder), isEmpty);
    });

    test('a file that appeared meanwhile is never overwritten', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');
      final String th2 = p.join(folder, 'cave.th2');

      await expectLater(
        MPNewProjectAux.createProject(
          directory.path,
          'cave',
          beforeWriteForTesting: (String path) {
            if (path == th2) {
              File(th2).writeAsStringSync('theirs');
            }
          },
        ),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(File(th2).readAsStringSync(), 'theirs');
      expect(entryNames(folder), <String>['cave.th2']);
    });
  });
}
