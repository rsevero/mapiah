// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_project_controller_test_aux.dart';
import 'th_test_aux.dart';

const String thconfigContent =
    'encoding UTF-8\n'
    'cs UTM33N\n'
    'source index.th\n'
    'layout l\n'
    '  cs UTM33N\n'
    'endlayout\n'
    'cs EPSG:3857\n';

const String indexContent =
    'survey main\n'
    '  input first.th\n'
    '  survey hidden -namespace off\n'
    '    centreline\n'
    '      h1 h2 1 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    '  centreline\n'
    '    equate 2@first 1@second\n'
    '  endcentreline\n'
    '  survey second\n'
    '    centreline\n'
    '      fix 1 0 0 0\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    '  surface\n'
    '    cs UTM33N\n'
    '  endsurface\n'
    '  import model.3d -cs UTM33N\n'
    'endsurvey\n';

const String firstContent =
    'survey first\n'
    '  centreline\n'
    '    cs UTM33N\n'
    '    fix 1 1000 2000 300\n'
    '    1 2 10 0 0\n'
    '    2 3@deep 5 0 0\n'
    '  endcentreline\n'
    '  survey deep\n'
    '    centreline\n'
    '      3 4 1 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    'endsurvey\n';

String canonicalPath(String path) =>
    THProjectPathResolver.canonicalize(p.absolute(path));

/// Writes the sample project into a new temporary folder.
Directory writeSampleProject() {
  final Directory dir = Directory.systemTemp.createTempSync(
    'mapiah_station_index_test_',
  );

  File(p.join(dir.path, 'thconfig')).writeAsStringSync(thconfigContent);
  File(p.join(dir.path, 'index.th')).writeAsStringSync(indexContent);
  File(p.join(dir.path, 'first.th')).writeAsStringSync(firstContent);

  return dir;
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  group('THStationIndexAux.build', () {
    late Directory dir;
    late THStationIndex index;

    setUp(() {
      dir = writeSampleProject();

      final THProjectLoadResult result = THProjectParser.loadProject(
        p.join(dir.path, 'thconfig'),
      );

      index = THStationIndexAux.build(result.rootNode);
    });

    tearDown(() {
      dir.deleteSync(recursive: true);
    });

    test('stations get their full names, in project order', () {
      expect(
        index.stations.map((THStationIndexEntry s) => s.fullName),
        <String>[
          '1@first.main',
          '2@first.main',
          '3@deep.first.main',
          '4@deep.first.main',
          'h1@main',
          'h2@main',
          '1@second.main',
          '2@second.main',
        ],
      );
    });

    test('a station keeps its survey, file and line', () {
      final THStationIndexEntry deep = index.stationByFullName(
        '4@deep.first.main',
      )!;
      final THStationIndexEntry hidden = index.stationByFullName('h1@main')!;

      expect(deep.name, '4');
      expect(deep.survey!.survey.surveyId, 'deep');
      expect(deep.filePath, canonicalPath(p.join(dir.path, 'first.th')));
      expect(deep.lineNumber, 10);
      expect(hidden.survey!.survey.surveyId, 'main');
      expect(hidden.filePath, canonicalPath(p.join(dir.path, 'index.th')));
    });

    test('unknown full names give null', () {
      expect(index.stationByFullName('9@first.main'), isNull);
    });

    test('fixed stations are grouped by centreline and cs', () {
      expect(index.fixedStationGroups, hasLength(2));

      final THFixedStationGroup first = index.fixedStationGroups[0];
      final THFixedStationGroup second = index.fixedStationGroups[1];

      expect(first.cs, 'UTM33N');
      expect(first.csLineNumber, 3);
      expect(
        first.fixedStations.map((THStationIndexEntry s) => s.fullName),
        <String>['1@first.main'],
      );
      expect(first.firstFixLineNumber, 4);
      expect(
        first.centreline.sourceFilePath,
        canonicalPath(p.join(dir.path, 'first.th')),
      );
      expect(second.cs, isNull);
      expect(second.csLineNumber, isNull);
      expect(
        second.fixedStations.map((THStationIndexEntry s) => s.fullName),
        <String>['1@second.main'],
      );
    });

    test('output cs lines are the configuration file\'s top-level ones', () {
      expect(
        index.outputCsLines.map((THLocationCs c) => (c.system, c.lineNumber)),
        <(String, int)>[('UTM33N', 2), ('EPSG:3857', 7)],
      );
      expect(
        index.outputCsLines.first.filePath,
        canonicalPath(p.join(dir.path, 'thconfig')),
      );
    });

    test('layouts, surfaces and imports are other location data', () {
      expect(
        index.otherLocationCs.map(
          (THLocationCs c) => (c.kind, c.system, c.lineNumber),
        ),
        unorderedEquals(<(THLocationCsKind, String, int)>[
          (THLocationCsKind.layout, 'UTM33N', 5),
          (THLocationCsKind.surface, 'UTM33N', 18),
          (THLocationCsKind.import, 'UTM33N', 20),
        ]),
      );
    });

    test('a null root gives an empty index', () {
      final THStationIndex empty = THStationIndexAux.build(null);

      expect(empty.stations, isEmpty);
      expect(empty.fixedStationGroups, isEmpty);
      expect(empty.outputCsLines, isEmpty);
      expect(empty.otherLocationCs, isEmpty);
    });
  });

  group('THStationIndexAux.fullName', () {
    test('joins a station with its survey path, leaf first', () {
      expect(
        THStationIndexAux.fullName('1', <String>['a', 'cave']),
        '1@a.cave',
      );
      expect(
        THStationIndexAux.fullName('1@b', <String>['a', 'cave']),
        '1@b.a.cave',
      );
      expect(THStationIndexAux.fullName('1', <String>[]), '1');
      expect(THStationIndexAux.fullName('1@b', <String>[]), '1@b');
    });
  });

  group('THProjectController.stationIndex', () {
    final THProjectController controller = MPLocator().thProjectController;
    Directory? dir;

    tearDown(() {
      controller.closeProject();
      dir?.deleteSync(recursive: true);
      dir = null;
    });

    test('follows the project and its edits', () async {
      dir = writeSampleProject();
      await controller.openProject(p.join(dir!.path, 'thconfig'));

      expect(
        controller.stationIndex.stationByFullName('4@deep.first.main'),
        isNotNull,
      );

      await THProjectControllerTestAux.editAndFlush(
        controller,
        filePath: p.join(dir!.path, 'first.th'),
        content: firstContent.replaceFirst('3 4 1 0 0', '3 5 1 0 0'),
      );

      expect(
        controller.stationIndex.stationByFullName('4@deep.first.main'),
        isNull,
      );
      expect(
        controller.stationIndex.stationByFullName('5@deep.first.main'),
        isNotNull,
      );

      controller.closeProject();

      expect(controller.stationIndex.stations, isEmpty);
    });
  });
}
