// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_coordinate_system_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_station_index/th_coordinate_systems_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_line_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:path/path.dart' as p;

const String indexContent =
    'survey main\n'
    '  centreline\n'
    '    fix 1 0 0 0\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    '  centreline\n'
    '    cs UTM33 # here\n'
    '    fix a 0 0 0\n'
    '    a b 10 0 0\n'
    '  endcentreline\n'
    '  centreline -cs EPSG:3857\n'
    '    fix x 0 0 0\n'
    '    x y 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

/// The coordinate system logic of
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 6
/// and 7 and section 4.2, with the systems Therion's sources accept
/// (`thcsdata.tcl`, `thcs.cxx`, `thconfig.cxx`).
void main() {
  group('THCoordinateSystemAux.problemOf', () {
    test('accepts every family Therion knows, case ignored', () {
      for (final String system in <String>[
        'UTM33',
        'utm33s',
        'UTM1N',
        'UTM60',
        'lat-long',
        'Long-Lat',
        'EPSG:3857',
        'esri:102100',
        'OSGB:SK',
        'osgb:hz',
        'ETRS',
        'ETRS28',
        'etrs37',
        'JTSK',
        'iJTSK03',
        'S-MERC',
        'EUR79Z30',
        'local',
      ]) {
        expect(
          THCoordinateSystemAux.problemOf(system, isOutput: false),
          isNull,
          reason: system,
        );
      }
    });

    test('refuses what Therion doesn\'t know', () {
      for (final String system in <String>[
        'UTM0',
        'UTM61',
        'UTM33X',
        'OSGB:SI',
        'OSGB:AA',
        'OSGB:S',
        'EPSG:',
        'EPSG:x',
        'ETRS27',
        'ETRS38',
        'WGS84',
        'utm 33',
      ]) {
        expect(
          THCoordinateSystemAux.problemOf(system, isOutput: false),
          THCoordinateSystemProblem.unknown,
          reason: system,
        );
      }
    });

    test('refuses on output the systems Therion can\'t output', () {
      for (final String system in <String>[
        'lat-long',
        'long-lat',
        'ETRS',
        'JTSK',
        'jtsk03',
        'local',
      ]) {
        expect(
          THCoordinateSystemAux.problemOf(system, isOutput: true),
          THCoordinateSystemProblem.notForOutput,
          reason: system,
        );
      }

      for (final String system in <String>[
        'iJTSK',
        'iJTSK03',
        'UTM33S',
        'ETRS33',
        'EPSG:4326',
        'OSGB:SK',
        'S-MERC',
        'EUR79Z30',
      ]) {
        expect(
          THCoordinateSystemAux.problemOf(system, isOutput: true),
          isNull,
          reason: system,
        );
      }
    });
  });

  group('THCoordinateSystemAux.suggestions', () {
    test('lists names that start with the text first', () {
      expect(
        THCoordinateSystemAux.suggestions('jtsk', isOutput: false),
        <String>['JTSK', 'JTSK03', 'iJTSK', 'iJTSK03'],
      );
      expect(
        THCoordinateSystemAux.suggestions('jtsk', isOutput: true),
        <String>['iJTSK', 'iJTSK03'],
      );
      expect(THCoordinateSystemAux.suggestions('eps', isOutput: true), <String>[
        'EPSG:',
      ]);
    });

    test('names UTM zones, OSGB squares and caps the list', () {
      expect(
        THCoordinateSystemAux.suggestions('utm3', isOutput: true).take(3),
        <String>['UTM3N', 'UTM30N', 'UTM31N'],
      );
      expect(
        THCoordinateSystemAux.suggestions('osgb:t', isOutput: true),
        hasLength(25),
      );
      expect(
        THCoordinateSystemAux.suggestions('u', isOutput: true).length,
        lessThanOrEqualTo(50),
      );
      expect(THCoordinateSystemAux.suggestions('', isOutput: true), isEmpty);
    });
  });

  group('THProjectTextEditAux line edits', () {
    test('apply bottom-up, keeping CRLF', () {
      const String content = 'a\r\nb\r\nc\r\n';

      expect(
        THProjectTextEditAux.applyLineEdits(content, <THLineEdit>[
          const THLineEdit.insert(1, 'first'),
          const THLineEdit.replace(2, 'B'),
          const THLineEdit.remove(3),
          const THLineEdit.insert(4, 'last'),
        ]),
        'first\r\na\r\nB\r\nlast\r\n',
      );
      expect(THProjectTextEditAux.lineAt(content, 2), 'b');
      expect(THProjectTextEditAux.lineAt(content, 4), isNull);
    });

    test('an insert and a replace of the same line both apply', () {
      expect(
        THProjectTextEditAux.applyLineEdits('a\nb\n', <THLineEdit>[
          const THLineEdit.insert(2, 'x'),
          const THLineEdit.replace(2, 'B'),
        ]),
        'a\nx\nB\n',
      );
    });
  });

  group('THCoordinateSystemAux.inputCsEdits', () {
    late Directory dir;
    late THStationIndex index;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('mapiah_cs_aux_test_');
      File(p.join(dir.path, 'thconfig')).writeAsStringSync('source index.th\n');
      File(p.join(dir.path, 'index.th')).writeAsStringSync(indexContent);
      index = THStationIndexAux.build(
        THProjectParser.loadProject(p.join(dir.path, 'thconfig')).rootNode,
      );
    });

    tearDown(() => dir.deleteSync(recursive: true));

    THFixedStationGroup groupOf(String station) =>
        index.fixedStationGroups.firstWhere(
          (THFixedStationGroup group) =>
              group.fixedStations.first.name == station,
        );

    String edited(String station, String? system) =>
        THProjectTextEditAux.applyLineEdits(
          indexContent,
          THCoordinateSystemAux.inputCsEdits(
            group: groupOf(station),
            system: system,
            content: indexContent,
          )!,
        );

    test('adds a cs line before the first fix, at its indentation', () {
      expect(
        edited('1', 'UTM23S'),
        indexContent.replaceFirst(
          '    fix 1 0 0 0\n',
          '    cs UTM23S\n    fix 1 0 0 0\n',
        ),
      );
    });

    test('edits the cs line in place, keeping its comment', () {
      expect(
        edited('a', 'UTM34'),
        indexContent.replaceFirst('cs UTM33 # here', 'cs UTM34 # here'),
      );
    });

    test('local removes the cs line', () {
      expect(
        edited('a', null),
        indexContent.replaceFirst('    cs UTM33 # here\n', ''),
      );
      expect(
        edited('a', 'local'),
        indexContent.replaceFirst('    cs UTM33 # here\n', ''),
      );
    });

    test('edits or removes the -cs option of the centreline line', () {
      expect(
        edited('x', 'EPSG:5514'),
        indexContent.replaceFirst('-cs EPSG:3857', '-cs EPSG:5514'),
      );
      expect(edited('x', ''), indexContent.replaceFirst(' -cs EPSG:3857', ''));
    });

    test('changes nothing for the same system, or local on local', () {
      expect(
        THCoordinateSystemAux.inputCsEdits(
          group: groupOf('a'),
          system: 'UTM33',
          content: indexContent,
        ),
        isEmpty,
      );
      expect(
        THCoordinateSystemAux.inputCsEdits(
          group: groupOf('1'),
          system: null,
          content: indexContent,
        ),
        isEmpty,
      );
    });

    test('is null when the file no longer has the line', () {
      expect(
        THCoordinateSystemAux.inputCsEdits(
          group: groupOf('a'),
          system: 'UTM34',
          content: indexContent.replaceFirst('cs UTM33', 'units m'),
        ),
        isNull,
      );
    });
  });

  group('THCoordinateSystemAux.outputCsEdits', () {
    const String config =
        'encoding utf-8\n'
        'source index.th\n'
        '  cs UTM33 # out\n'
        'layout l\n'
        '  cs UTM34\n'
        'endlayout\n';

    const THLocationCs current = THLocationCs(
      kind: THLocationCsKind.output,
      system: 'UTM33',
      filePath: '/x/thconfig',
      lineNumber: 3,
    );

    String edited(String content, THLocationCs? current, String? system) =>
        THProjectTextEditAux.applyLineEdits(
          content,
          THCoordinateSystemAux.outputCsEdits(
            current: current,
            system: system,
            content: content,
          )!,
        );

    test('edits the top-level cs line in place', () {
      final String result = edited(config, current, 'UTM34S');

      expect(result, config.replaceFirst('cs UTM33 # out', 'cs UTM34S # out'));
      expect(
        THProjectTextEditAux.lineCount(result),
        THProjectTextEditAux.lineCount(config),
      );
    });

    test('an empty system comments the line out', () {
      expect(
        edited(config, current, ''),
        config.replaceFirst('  cs UTM33 # out', '  # cs UTM33 # out'),
      );
    });

    test('without a cs line, adds one after encoding, or first', () {
      const String noCs = 'encoding utf-8\nsource index.th\n';

      expect(
        edited(noCs, null, 'UTM33'),
        'encoding utf-8\ncs UTM33\nsource index.th\n',
      );
      expect(
        edited('# top\nsource index.th\n', null, 'UTM33'),
        'cs UTM33\n# top\nsource index.th\n',
      );
    });

    test('changes nothing for the same system, or none on none', () {
      expect(
        THCoordinateSystemAux.outputCsEdits(
          current: current,
          system: 'UTM33',
          content: config,
        ),
        isEmpty,
      );
      expect(
        THCoordinateSystemAux.outputCsEdits(
          current: null,
          system: ' ',
          content: config,
        ),
        isEmpty,
      );
    });
  });
}
