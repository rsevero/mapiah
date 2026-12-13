// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
// ignore_for_file: file_names

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_therion_generated_files_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// See `docs/plans/2026-12-13-open-generated-files.md`.
void main() {
  group('MPTherionGeneratedFilesAux.defaultOutputFileName', () {
    String? name(String type, [String? format, bool isWindows = false]) =>
        MPTherionGeneratedFilesAux.defaultOutputFileName(
          exportType: type,
          format: format,
          isWindows: isWindows,
        );

    test('follows the defaults of Therion\'s exporters', () {
      expect(name('map'), 'cave.pdf');
      expect(name('map', 'svg'), 'cave.svg');
      expect(name('map', 'survex'), 'cave.3d');
      expect(name('atlas'), 'cave.pdf');
      expect(name('atlas', 'pdf'), 'cave.pdf');
      expect(name('model'), 'cave.lox');
      expect(name('model', 'compass'), 'cave.plt');
      expect(name('model', 'vrml'), 'cave.vrml');
      expect(name('model', 'vrml', true), 'cave.wrl');
      expect(name('database', 'csv'), 'cave.csv');
      expect(name('cave-list'), 'table.html');
      expect(name('continuation-list', 'text'), 'table.txt');
      expect(name('survey-list', 'dbf'), 'table.dbf');
    });

    test('gives nothing where Therion writes nothing', () {
      // Therion stops with an error: no format for a database without -o, an
      // atlas is only a PDF, unknown types and formats, matched
      // case-sensitively.
      expect(name('database'), isNull);
      expect(name('atlas', 'svg'), isNull);
      expect(name('map', 'png'), isNull);
      expect(name('map', 'SVG'), isNull);
      expect(name('Map'), isNull);
      expect(name('unknown'), isNull);
    });
  });

  group('MPTherionGeneratedFilesAux.candidatePaths', () {
    final String root = p.join(p.current, 'project');
    final String configPath = p.join(root, 'thconfig');

    List<String> candidates(Map<String, String> files) =>
        MPTherionGeneratedFilesAux.candidatePaths(
          thConfigFilePath: configPath,
          readContent: (String path) =>
              files[THProjectPathResolver.canonicalize(path)],
          isWindows: false,
        );

    String inRoot(String relativePath) =>
        THProjectPathResolver.canonicalize(p.join(root, relativePath));

    test('reads -o, -output and default names, in file order', () {
      final String absoluteOutput = p.join(p.current, 'elsewhere', 'abs.pdf');

      expect(
        candidates(<String, String>{
          configPath:
              'source main.th\n'
              'export map -o out/plan.pdf -layout l\n'
              'export model\n'
              'export map -output first.svg -o "second map.svg"\n'
              'export map -o "$absoluteOutput"\n'
              'export database\n',
        }),
        <String>[
          inRoot(p.join('out', 'plan.pdf')),
          inRoot('cave.lox'),
          inRoot('second map.svg'),
          THProjectPathResolver.canonicalize(absoluteOutput),
        ],
      );
    });

    test('follows input, resolving outputs against each file\'s folder', () {
      expect(
        candidates(<String, String>{
          configPath:
              'export map -o a.pdf\n'
              'input sub/more.thcfg\n'
              'export model -o b.lox\n',
          inRoot(p.join('sub', 'more.thcfg')):
              'export map -fmt svg\n'
              'input ../thconfig\n',
        }),
        <String>[
          inRoot('a.pdf'),
          inRoot(p.join('sub', 'cave.svg')),
          inRoot('b.lox'),
        ],
      );
    });

    test('leaves out logs and repeated outputs', () {
      expect(
        candidates(<String, String>{
          configPath:
              'export map -o therion.log\n'
              'export map -o Out.LOG\n'
              'export map\n'
              'export map -o cave.pdf\n'
              'export map -o ./cave.pdf\n',
        }),
        <String>[inRoot('cave.pdf')],
      );
    });

    test('a configuration file that can\'t be read adds nothing', () {
      expect(candidates(<String, String>{}), isEmpty);
      expect(
        candidates(<String, String>{
          configPath: 'input missing.thcfg\nexport map\n',
        }),
        <String>[inRoot('cave.pdf')],
      );
    });
  });

  group('MPTherionGeneratedFilesAux.isLogFile', () {
    test('matches therion.log and .log files, case-insensitively', () {
      expect(MPTherionGeneratedFilesAux.isLogFile('therion.log'), isTrue);
      expect(MPTherionGeneratedFilesAux.isLogFile('THERION.LOG'), isTrue);
      expect(
        MPTherionGeneratedFilesAux.isLogFile(p.join('a', 'x.Log')),
        isTrue,
      );
      expect(MPTherionGeneratedFilesAux.isLogFile('cave.pdf'), isFalse);
      expect(MPTherionGeneratedFilesAux.isLogFile('log.pdf'), isFalse);
    });
  });

  group('MPTherionGeneratedFilesAux on disk', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('mapiah_t4078_');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    String writeFile(String relativePath, String contents, DateTime time) {
      final File file = File(p.join(tempDir.path, relativePath));

      file.parent.createSync(recursive: true);
      file.writeAsStringSync(contents);
      file.setLastModifiedSync(time);

      return file.path;
    }

    test('keeps only regular files changed after the run started', () async {
      final DateTime since = DateTime(2026, 12, 13, 10);
      final String fresh = writeFile(
        'fresh.pdf',
        'x',
        since.add(const Duration(seconds: 5)),
      );
      final String stale = writeFile(
        'stale.pdf',
        'x',
        since.subtract(const Duration(seconds: 5)),
      );
      final String folder = p.join(tempDir.path, 'cave.shp');

      Directory(folder).createSync();

      final List<String> files =
          await MPTherionGeneratedFilesAux.generatedFiles(
            candidates: <String>[
              stale,
              p.join(tempDir.path, 'missing.pdf'),
              folder,
              fresh,
            ],
            since: since,
          );

      expect(files, <String>[fresh]);
    });

    test('detect reads the configuration file from disk', () async {
      final DateTime since = DateTime.now().subtract(
        const Duration(minutes: 1),
      );
      final String configPath = writeFile(
        'thconfig',
        'encoding UTF-8\n'
            'export map -o plan.pdf\n'
            'export model\n'
            'export map -o other.svg\n',
        since,
      );

      writeFile('plan.pdf', 'x', DateTime.now());
      writeFile('cave.lox', 'x', DateTime.now());
      writeFile('therion.log', 'x', DateTime.now());

      final List<String> files = await MPTherionGeneratedFilesAux.detect(
        thConfigFilePath: configPath,
        since: since,
      );

      expect(files.map(p.basename).toList(), <String>['plan.pdf', 'cave.lox']);
    });

    test('detect gives nothing for a missing configuration file', () async {
      final List<String> files = await MPTherionGeneratedFilesAux.detect(
        thConfigFilePath: p.join(tempDir.path, 'missing.thconfig'),
        since: DateTime(2000),
      );

      expect(files, isEmpty);
    });
  });
}
