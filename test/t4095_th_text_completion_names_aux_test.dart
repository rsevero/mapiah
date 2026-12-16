// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_disk_cache.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_names_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// The project names and the folder listings of
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 4.

const String _thconfigContent =
    'source index.th\n'
    'layout big\n'
    '  scale 1 200\n'
    'endlayout\n'
    'layout small\n'
    'endlayout\n';

const String _indexContent =
    'survey main\n'
    '  input first.th\n'
    '  survey hidden -namespace off\n'
    '    centreline\n'
    '      h1 h2 1 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    '  survey second\n'
    '    input drawing.th2\n'
    '    centreline\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    '  map m1\n'
    '    sd1@second\n'
    '  endmap\n'
    'endsurvey\n';

const String _firstContent =
    'survey first\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    '  survey deep\n'
    '    centreline\n'
    '      3 4 1 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    'endsurvey\n';

const String _drawingContent =
    'encoding utf-8\n'
    'scrap sd1\n'
    'endscrap\n'
    'scrap sd2\n'
    'endscrap\n';

String _canonical(String path) =>
    THProjectPathResolver.canonicalize(p.absolute(path));

/// The file node of [path] in the tree of [root].
THProjectNode? _fileNode(THProjectNode root, String path) {
  final String canonical = _canonical(path);
  final List<THProjectNode> pending = <THProjectNode>[root];

  while (pending.isNotEmpty) {
    final THProjectNode node = pending.removeLast();

    if ((node is THProjectFileNode) &&
        (_canonical(node.absolutePath) == canonical)) {
      return node;
    }

    pending.addAll(node.children);
  }

  return null;
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  group('THTextCompletionNamesAux.build', () {
    late Directory dir;
    late THProjectNode root;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('mapiah_completion_names_');
      File(p.join(dir.path, 'thconfig')).writeAsStringSync(_thconfigContent);
      File(p.join(dir.path, 'index.th')).writeAsStringSync(_indexContent);
      File(p.join(dir.path, 'first.th')).writeAsStringSync(_firstContent);
      File(p.join(dir.path, 'drawing.th2')).writeAsStringSync(_drawingContent);
      root = THProjectParser.loadProject(p.join(dir.path, 'thconfig')).rootNode;
    });

    tearDown(() {
      dir.deleteSync(recursive: true);
    });

    THTextCompletionNames namesOf(String fileName) {
      return THTextCompletionNamesAux.build(
        root: root,
        fileNode: _fileNode(root, p.join(dir.path, fileName)),
        stationIndex: () => THStationIndexAux.build(root),
        th2ScrapIds: (String path) =>
            THProjectNewFileAux.scrapIDsIn(path).toList(),
      );
    }

    test('the stations by their full names', () {
      expect(namesOf('index.th').stations, <String>[
        '1@first.main',
        '2@first.main',
        '3@deep.first.main',
        '4@deep.first.main',
        'h1@main',
        'h2@main',
        '1@second.main',
        '2@second.main',
      ]);
    });

    test('the surveys that make a namespace, by their full names', () {
      expect(namesOf('index.th').surveys, <String>[
        'main',
        'first.main',
        'deep.first.main',
        'second.main',
      ]);
    });

    test('the maps and the scraps, also those of .th2 files', () {
      final THTextCompletionNames names = namesOf('index.th');

      expect(names.maps, <String>['m1@main']);
      expect(names.scraps, <String>['sd1@second.main', 'sd2@second.main']);
    });

    test('the layouts of the configuration files', () {
      expect(namesOf('index.th').layouts, <String>['big', 'small']);
    });

    test('the surveys around each file, nearest first', () {
      expect(namesOf('thconfig').fileNamespace, isEmpty);
      expect(namesOf('index.th').fileNamespace, isEmpty);
      expect(namesOf('first.th').fileNamespace, <String>['main']);
      expect(namesOf('drawing.th2').fileNamespace, <String>['second', 'main']);
    });

    test('a .th2 file not read yet adds no scraps', () {
      final THTextCompletionNames names = THTextCompletionNamesAux.build(
        root: root,
        fileNode: null,
        stationIndex: () => THStationIndexAux.build(root),
        th2ScrapIds: (String path) => null,
      );

      expect(names.scraps, isEmpty);
    });

    test('a file outside the project, or no project: no names', () {
      final THTextCompletionNames outside = THTextCompletionNamesAux.build(
        root: root,
        fileNode: null,
        stationIndex: () => THStationIndexAux.build(root),
      );
      final THTextCompletionNames none = THTextCompletionNamesAux.build(
        root: null,
        fileNode: null,
        stationIndex: () => THStationIndexAux.build(null),
      );

      expect(outside.fileNamespace, isEmpty);
      expect(outside.stations, isNotEmpty);
      expect(none.stations, isEmpty);
      expect(none.surveys, isEmpty);
      expect(none.maps, isEmpty);
      expect(none.scraps, isEmpty);
      expect(none.layouts, isEmpty);
    });

    test('nothing is built before it is read', () {
      int builds = 0;
      final THTextCompletionNames names = THTextCompletionNamesAux.build(
        root: root,
        fileNode: null,
        stationIndex: () {
          builds++;

          return THStationIndexAux.build(root);
        },
      );

      expect(builds, 0);
      expect(names.stations, isNotEmpty);
      expect(names.stations, isNotEmpty);
      expect(builds, 1);
    });
  });

  group('THTextCompletionDiskCache of .th2 scrap IDs', () {
    late Directory dir;
    late String path;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('mapiah_completion_scraps_');
      path = p.join(dir.path, 'drawing.th2');
      File(path).writeAsStringSync(_drawingContent);
    });

    tearDown(() {
      dir.deleteSync(recursive: true);
    });

    test('reads a drawing\'s scrap IDs in the background', () async {
      final THTextCompletionDiskCache<List<String>> cache =
          THTextCompletionDiskCache.th2ScrapIds();

      addTearDown(cache.dispose);

      expect(cache.value(path), isNull);

      await cache.whenLoaded(path);

      expect(cache.value(path), <String>['sd1', 'sd2']);
    });

    test('an unreadable drawing has none', () async {
      final String missing = p.join(dir.path, 'missing.th2');
      final THTextCompletionDiskCache<List<String>> cache =
          THTextCompletionDiskCache.th2ScrapIds();

      addTearDown(cache.dispose);
      cache.value(missing);
      await cache.whenLoaded(missing);

      expect(cache.value(missing), isEmpty);
    });
  });

  group('THTextCompletionDiskCache of folders', () {
    late Directory dir;
    late DateTime now;
    late List<String> listed;
    late THTextCompletionDiskCache<List<THTextCompletionPathEntry>> cache;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('mapiah_completion_folder_');
      File(p.join(dir.path, 'cave.th')).writeAsStringSync('');
      Directory(p.join(dir.path, 'sub')).createSync();
      now = DateTime(2026, 12, 13, 10);
      listed = <String>[];
      cache = THTextCompletionDiskCache.folders(
        onLoaded: listed.add,
        now: () => now,
      );
    });

    tearDown(() {
      cache.dispose();

      if (dir.existsSync()) {
        dir.deleteSync(recursive: true);
      }
    });

    List<String> describe(List<THTextCompletionPathEntry>? entries) {
      return <String>[
        for (final THTextCompletionPathEntry entry in entries!)
          entry.isFolder ? '${entry.name}/' : entry.name,
      ]..sort();
    }

    test('lists a folder in the background, then answers from it', () async {
      expect(cache.value(dir.path), isNull);

      await cache.whenLoaded(dir.path);

      expect(listed, <String>[dir.path]);
      expect(describe(cache.value(dir.path)), <String>['cave.th', 'sub/']);
    });

    test('keeps a listing for a few seconds', () async {
      cache.value(dir.path);
      await cache.whenLoaded(dir.path);
      File(p.join(dir.path, 'new.th')).writeAsStringSync('');

      now = now.add(const Duration(seconds: 1));

      expect(describe(cache.value(dir.path)), <String>['cave.th', 'sub/']);
      expect(listed, hasLength(1));
    });

    test('then lists it again, answering from the old one meanwhile', () async {
      cache.value(dir.path);
      await cache.whenLoaded(dir.path);
      File(p.join(dir.path, 'new.th')).writeAsStringSync('');

      now = now.add(const Duration(minutes: 1));

      expect(describe(cache.value(dir.path)), <String>['cave.th', 'sub/']);

      await cache.whenLoaded(dir.path);

      expect(listed, hasLength(2));
      expect(describe(cache.value(dir.path)), <String>[
        'cave.th',
        'new.th',
        'sub/',
      ]);
    });

    test('a folder that does not exist lists as empty', () async {
      final String missing = p.join(dir.path, 'missing');

      expect(cache.value(missing), isNull);

      await cache.whenLoaded(missing);

      expect(cache.value(missing), isEmpty);
    });

    test('lists at most its maximum of entries', () async {
      final THTextCompletionDiskCache<List<THTextCompletionPathEntry>> small =
          THTextCompletionDiskCache.folders(maximumEntries: 1);

      addTearDown(small.dispose);
      small.value(dir.path);
      await small.whenLoaded(dir.path);

      expect(small.value(dir.path), hasLength(1));
    });

    test('no call back after dispose', () async {
      cache.value(dir.path);
      cache.dispose();
      await cache.whenLoaded(dir.path);

      expect(listed, isEmpty);
    });
  });
}
