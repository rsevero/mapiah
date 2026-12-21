// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_file_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/xvi_file_parser.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// The parsers read through the file system they are given: here an
/// [MPMemoryFileSystem], whose files are not on the disk.
void main() {
  THTestAux.ensureTestEnvironment();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  // A folder that doesn't exist on the disk: a parser that read the disk
  // instead of the given file system would not find the files.
  final String root = p.absolute('t4134_project_only_in_memory');

  String inRoot(String name) => p.join(root, name);

  MPMemoryFileSystem projectFileSystem() {
    final MPMemoryFileSystem fileSystem = MPMemoryFileSystem();

    fileSystem.createDirectorySync(root, recursive: true);
    fileSystem.writeAsStringSync(
      inRoot('thconfig'),
      'encoding UTF-8\nsource cave.th\nsource missing.th\n',
    );
    fileSystem.writeAsStringSync(
      inRoot('cave.th'),
      'survey cave\n  input passage.th2\nendsurvey\n',
    );
    fileSystem.writeAsStringSync(
      inRoot('passage.th2'),
      '# Linked canvas data for the passage survey.\n',
    );

    return fileSystem;
  }

  test('the test folder is not on the disk', () {
    expect(Directory(root).existsSync(), isFalse);
  });

  group('THConfigFileParser.parseFile', () {
    test('reads a thconfig from the file system', () async {
      final THConfigFile configFile = await THConfigFileParser(
        fileSystem: projectFileSystem(),
      ).parseFile(inRoot('thconfig'));

      expect(configFile.parseErrors, isEmpty);
      expect(configFile.filename, inRoot('thconfig'));
      expect(configFile.lineEnding, '\n');
    });

    test('reports a file the file system doesn\'t have', () async {
      final THConfigFile configFile = await THConfigFileParser(
        fileSystem: projectFileSystem(),
      ).parseFile(inRoot('absent'));

      expect(
        configFile.parseErrors.single.kind,
        THFileParseErrorKind.fileNotFound,
      );
    });
  });

  group('THFileParser.parseFile', () {
    test('reads a .th file from the file system', () async {
      final THDataFile dataFile = await THFileParser(
        fileSystem: projectFileSystem(),
      ).parseFile(inRoot('cave.th'));

      expect(dataFile.parseErrors, isEmpty);
      expect(dataFile.filename, inRoot('cave.th'));
    });

    test('reports a file the file system doesn\'t have', () async {
      final THDataFile dataFile = await THFileParser(
        fileSystem: projectFileSystem(),
      ).parseFile(inRoot('absent.th'));

      expect(
        dataFile.parseErrors.single.kind,
        THFileParseErrorKind.fileNotFound,
      );
    });
  });

  group('THProjectParser', () {
    test('loads a project from the file system', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        inRoot('thconfig'),
        defaultSearchFolders: const <String>[],
        fileSystem: projectFileSystem(),
      );

      expect(result.rootNode, isA<THConfigFileNode>());

      final THDataFileNode dataNode = result.rootNode.children
          .whereType<THDataFileNode>()
          .single;
      final TH2FileNode th2Node = dataNode.children
          .whereType<THSurveyNode>()
          .single
          .children
          .whereType<TH2FileNode>()
          .single;

      expect(th2Node.isLoaded, isTrue);

      final THMissingFileNode missingNode = result.rootNode.children
          .whereType<THMissingFileNode>()
          .single;

      expect(missingNode.requestedPath, 'missing.th');
      expect(
        result.projectErrors.where(
          (THProjectParseError error) =>
              error.severity == THProjectParseErrorSeverity.error,
        ),
        hasLength(1),
      );
    });

    test('reads a file\'s content from the file system', () {
      final ({String content, String encoding}) read =
          THProjectParser.readFileContent(
            inRoot('cave.th'),
            fileSystem: projectFileSystem(),
          );

      expect(read.content, startsWith('survey cave'));
    });
  });

  group('TH2FileParser.parse', () {
    test('reads a .th2 file from the file system', () async {
      final MPMemoryFileSystem fileSystem = projectFileSystem();
      final String path = inRoot('drawing.th2');

      fileSystem.writeAsStringSync(
        path,
        'encoding utf-8\r\nscrap first_scrap\r\n'
        '  point 10 20 station -name A1\r\nendscrap\r\n',
      );

      final (TH2File th2File, bool isSuccessful, List<String> errors) =
          await TH2FileParser().parse(path, fileSystem: fileSystem);

      expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');
      expect(th2File.encoding, 'UTF-8');
      expect(th2File.lineEnding, '\r\n');
    });
  });

  group('XVIFileParser', () {
    final String xviOnDisk = THTestAux.testPath(
      'xvi/2025-07-10-005-xvi-complete_file.xvi',
    );

    MPMemoryFileSystem xviFileSystem() {
      final MPMemoryFileSystem fileSystem = projectFileSystem();

      fileSystem.writeAsBytesSync(
        inRoot('sketch.xvi'),
        File(xviOnDisk).readAsBytesSync(),
      );

      return fileSystem;
    }

    test('parse reads a .xvi file from the file system', () {
      final (XVIFile? expected, bool _, List<String> _) = XVIFileParser().parse(
        xviOnDisk,
      );
      final (
        XVIFile? xviFile,
        bool isSuccessful,
        List<String> errors,
      ) = XVIFileParser().parse(
        inRoot('sketch.xvi'),
        fileSystem: xviFileSystem(),
      );

      expect(isSuccessful, isTrue, reason: 'Errors: $errors');
      expect(xviFile!.filename, inRoot('sketch.xvi'));
      expect(xviFile.grid, expected!.grid);
      expect(xviFile.stations, expected.stations);
    });

    test('parse reports a file the file system doesn\'t have', () {
      final (
        XVIFile? xviFile,
        bool isSuccessful,
        List<String> errors,
      ) = XVIFileParser().parse(
        inRoot('absent.xvi'),
        fileSystem: xviFileSystem(),
      );

      expect(xviFile, isNull);
      expect(isSuccessful, isFalse);
      expect(errors.single, contains('not found'));
    });

    test('parseInBackground reads a .xvi file from the file system', () async {
      final (XVIFile? expected, bool _, List<String> _) = XVIFileParser().parse(
        inRoot('sketch.xvi'),
        fileSystem: xviFileSystem(),
      );
      final (
        XVIFile? xviFile,
        bool isSuccessful,
        List<String> errors,
      ) = await XVIFileParser.parseInBackground(
        inRoot('sketch.xvi'),
        fileSystem: xviFileSystem(),
      );

      expect(isSuccessful, isTrue, reason: 'Errors: $errors');
      expect(xviFile, expected);
    });

    test(
      'parseInBackground reports a file the file system doesn\'t have',
      () async {
        final (
          XVIFile? xviFile,
          bool isSuccessful,
          List<String> errors,
        ) = await XVIFileParser.parseInBackground(
          inRoot('absent.xvi'),
          fileSystem: xviFileSystem(),
        );

        expect(xviFile, isNull);
        expect(isSuccessful, isFalse);
        expect(errors.single, contains('not found'));
      },
    );

    test('parseInBackground parses the bytes it is given', () async {
      // The file system doesn't have this file: only the given bytes can make
      // the parse succeed.
      final Uint8List bytes = File(xviOnDisk).readAsBytesSync();
      final (XVIFile? expected, bool _, List<String> _) = XVIFileParser().parse(
        xviOnDisk,
      );
      final (
        XVIFile? xviFile,
        bool isSuccessful,
        List<String> errors,
      ) = await XVIFileParser.parseInBackground(
        inRoot('absent.xvi'),
        fileBytes: bytes,
        fileSystem: xviFileSystem(),
      );

      expect(isSuccessful, isTrue, reason: 'Errors: $errors');
      expect(xviFile!.filename, inRoot('absent.xvi'));
      expect(xviFile.grid, expected!.grid);
      expect(xviFile.stations, expected.stations);
    });
  });
}
