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
        'endsurvey\n',
      );
    });
  });

  test('projectName is the folder\'s name', () {
    expect(MPNewProjectAux.projectName(p.join('home', 'user', 'cave')), 'cave');
  });

  test('validateFolderName checks the folder\'s name as a project name', () {
    final String parent = p.join('home', 'user');

    expect(MPNewProjectAux.validateFolderName(p.join(parent, 'cave')), isNull);
    expect(
      MPNewProjectAux.validateFolderName(p.join(parent, 'my cave')),
      MPNewProjectNameProblem.invalidCharacters,
    );
    expect(
      MPNewProjectAux.validateFolderName(p.join(parent, ' cave')),
      MPNewProjectNameProblem.invalidCharacters,
    );
    expect(
      MPNewProjectAux.validateFolderName(p.join(parent, '-cave')),
      MPNewProjectNameProblem.startsWithDash,
    );
  });

  test('plannedPaths gives the configuration and data files in the folder, '
      'and no drawing', () {
    final String folder = p.join('home', 'user', 'cave');

    expect(MPNewProjectAux.plannedPaths(folder), <String>[
      p.join(folder, 'cave.thconfig'),
      p.join(folder, 'cave.th'),
    ]);
  });

  group('folderState', () {
    test('missing, usable and with clashes', () {
      final Directory directory = tempDirectory();
      final String empty = p.join(directory.path, 'empty');
      final String others = p.join(directory.path, 'others');
      final String clash = p.join(directory.path, 'clash');
      final String file = p.join(directory.path, 'file');

      Directory(empty).createSync();
      Directory(p.join(others, 'photos')).createSync(recursive: true);
      Directory(p.join(others, '.git')).createSync();
      File(p.join(others, 'notes.txt')).writeAsStringSync('x');
      File(p.join(others, 'others.xvi')).writeAsStringSync('x');
      File(p.join(others, 'other.th2')).writeAsStringSync('x');
      File(p.join(others, 'others.th2')).writeAsStringSync('x');
      Directory(clash).createSync();
      File(p.join(clash, 'clash.th')).writeAsStringSync('x');
      File(file).writeAsStringSync('x');

      expect(
        MPNewProjectAux.folderState(p.join(directory.path, 'missing')),
        MPNewProjectFolderState.missing,
      );
      expect(
        MPNewProjectAux.folderState(file),
        MPNewProjectFolderState.missing,
      );
      expect(
        MPNewProjectAux.folderState(empty),
        MPNewProjectFolderState.usable,
      );
      expect(
        MPNewProjectAux.folderState(others),
        MPNewProjectFolderState.usable,
      );
      expect(
        MPNewProjectAux.folderState(clash),
        MPNewProjectFolderState.clashes,
      );
    });

    test('clashingNames lists the starter names already taken, of any '
        'kind', () {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(p.join(folder, 'cave.thconfig')).createSync(recursive: true);
      File(p.join(folder, 'cave.th')).writeAsStringSync('x');
      File(p.join(folder, 'cave.th2')).writeAsStringSync('x');
      File(p.join(folder, 'notes.txt')).writeAsStringSync('x');

      expect(MPNewProjectAux.clashingNames(folder), <String>[
        'cave.thconfig',
        'cave.th',
      ]);
      expect(
        MPNewProjectAux.clashingNames(p.join(directory.path, 'missing')),
        isEmpty,
      );
      expect(
        MPNewProjectAux.folderState(folder),
        MPNewProjectFolderState.clashes,
      );
    });
  });

  group('createFolder', () {
    test('creates the folder inside the parent and returns its path', () {
      final Directory directory = tempDirectory();
      final String folder = MPNewProjectAux.createFolder(
        directory.path,
        ' cave ',
      );

      expect(folder, p.join(directory.path, 'cave'));
      expect(Directory(folder).existsSync(), isTrue);
    });

    test('refuses an invalid name and creates nothing', () {
      final Directory directory = tempDirectory();

      expect(
        () => MPNewProjectAux.createFolder(directory.path, 'my cave'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(entryNames(directory.path), isEmpty);
    });

    test('refuses a name already taken and leaves it untouched', () {
      final Directory directory = tempDirectory();
      final String file = p.join(directory.path, 'notes');

      Directory(p.join(directory.path, 'cave')).createSync();
      File(file).writeAsStringSync('mine');

      expect(
        () => MPNewProjectAux.createFolder(directory.path, 'cave'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(
        () => MPNewProjectAux.createFolder(directory.path, 'notes'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(File(file).readAsStringSync(), 'mine');
      expect(entryNames(directory.path), <String>['cave', 'notes']);
    });

    test('nameTaken says whether the parent already has the name', () {
      final Directory directory = tempDirectory();

      File(p.join(directory.path, 'notes')).writeAsStringSync('x');

      expect(MPNewProjectAux.nameTaken(directory.path, 'notes'), isTrue);
      expect(MPNewProjectAux.nameTaken(directory.path, ' notes '), isTrue);
      expect(MPNewProjectAux.nameTaken(directory.path, 'cave'), isFalse);
    });
  });

  group('createProject', () {
    test('writes the configuration and data files in the chosen folder, named '
        'after it, and no drawing', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(folder).createSync();

      final String configPath = await MPNewProjectAux.createProject(folder);

      expect(configPath, p.join(folder, 'cave.thconfig'));
      expect(entryNames(folder), <String>['cave.th', 'cave.thconfig']);
      expect(
        File(configPath).readAsStringSync(),
        MPNewProjectAux.thconfigContent('cave'),
      );
      expect(
        File(p.join(folder, 'cave.th')).readAsStringSync(),
        MPNewProjectAux.thContent('cave'),
      );
    });

    test('never creates a folder', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      await expectLater(
        MPNewProjectAux.createProject(folder),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(Directory(folder).existsSync(), isFalse);
      expect(entryNames(directory.path), isEmpty);
    });

    test(
      'uses a folder with other files and subfolders and keeps them',
      () async {
        final Directory directory = tempDirectory();
        final String folder = p.join(directory.path, 'cave');
        final String notes = p.join(folder, 'notes.txt');
        final String photo = p.join(folder, 'photos', 'p1.jpg');

        Directory(p.join(folder, 'photos')).createSync(recursive: true);
        File(notes).writeAsStringSync('mine');
        File(photo).writeAsStringSync('mine');

        await MPNewProjectAux.createProject(folder);

        expect(entryNames(folder), <String>[
          'cave.th',
          'cave.thconfig',
          'notes.txt',
          'photos',
        ]);
        expect(File(notes).readAsStringSync(), 'mine');
        expect(File(photo).readAsStringSync(), 'mine');
      },
    );

    test(
      'refuses a folder with a clashing entry and leaves it untouched',
      () async {
        final Directory directory = tempDirectory();
        final String folder = p.join(directory.path, 'cave');
        final String th = p.join(folder, 'cave.th');

        Directory(folder).createSync();
        File(th).writeAsStringSync('mine');
        Directory(p.join(folder, 'cave.th2')).createSync();

        await expectLater(
          MPNewProjectAux.createProject(folder),
          throwsA(isA<MPNewProjectException>()),
        );
        expect(entryNames(folder), <String>['cave.th', 'cave.th2']);
        expect(File(th).readAsStringSync(), 'mine');
      },
    );

    test('uses a folder that already has <name>.th2 and keeps it', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');
      final String th2 = p.join(folder, 'cave.th2');

      Directory(folder).createSync();
      File(th2).writeAsStringSync('mine');

      await MPNewProjectAux.createProject(folder);

      expect(entryNames(folder), <String>[
        'cave.th',
        'cave.th2',
        'cave.thconfig',
      ]);
      expect(File(th2).readAsStringSync(), 'mine');
    });

    test('refuses a folder whose name isn\'t a valid project name', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'my cave');

      Directory(folder).createSync();

      await expectLater(
        MPNewProjectAux.createProject(folder),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(entryNames(folder), isEmpty);
    });

    test('a failed write removes the files it wrote and keeps the folder and '
        'what was in it', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');

      Directory(folder).createSync();
      File(p.join(folder, 'notes.txt')).writeAsStringSync('mine');

      await expectLater(
        MPNewProjectAux.createProject(
          folder,
          beforeWriteForTesting: (String path) {
            if (path.endsWith('.th')) {
              throw const FileSystemException('disk full');
            }
          },
        ),
        throwsA(
          isA<MPNewProjectException>().having(
            (MPNewProjectException exception) => exception.path,
            'path',
            p.join(folder, 'cave.th'),
          ),
        ),
      );
      expect(entryNames(folder), <String>['notes.txt']);
    });

    test('a file that appeared meanwhile is never overwritten', () async {
      final Directory directory = tempDirectory();
      final String folder = p.join(directory.path, 'cave');
      final String th = p.join(folder, 'cave.th');

      Directory(folder).createSync();

      await expectLater(
        MPNewProjectAux.createProject(
          folder,
          beforeWriteForTesting: (String path) {
            if (path == th) {
              File(th).writeAsStringSync('theirs');
            }
          },
        ),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(File(th).readAsStringSync(), 'theirs');
      expect(entryNames(folder), <String>['cave.th']);
    });
  });
}
