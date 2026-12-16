// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_fix_aux.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

const String _filePath = '/project/main.th';

/// The first centreline of [content], inside its first survey.
THCentreline firstCentreline(String content) {
  final THDataFile file = THFileParser().parseString(
    content,
    filename: _filePath,
  );

  return file.surveys.first.children.whereType<THCentreline>().first;
}

THFixPlan? plan(
  String content, {
  required String station,
  String x = '100',
  String y = '200',
  String z = '300',
  required String system,
}) => THFixAux.plan(
  centreline: firstCentreline(content),
  station: station,
  x: x,
  y: y,
  z: z,
  system: system,
  content: content,
  filePath: _filePath,
);

/// Fix station dialog, step 1
/// (`docs/plans/2026-12-16-fix-station-dialog.md`): the `cs` and `fix`
/// lines a station's `fix` gets in its centreline.
void main() {
  group('adding a fix', () {
    test('without fix lines: before the first data line, with a cs', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    date 2020.01.01\n'
          '    data normal from to length compass clino\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(content, station: '1', system: 'UTM23S')!;

      expect(result.isUpdate, isFalse);
      expect(result.lines, <String>['    cs UTM23S', '    fix 1 100 200 300']);
      expect(result.fixLineNumber, 5);
      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    date 2020.01.01\n'
        '    cs UTM23S\n'
        '    fix 1 100 200 300\n'
        '    data normal from to length compass clino\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
      expect(result.filePath, _filePath);
    });

    test('after the last fix, repeating the cs in effect', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    cs UTM23S\n'
          '    fix 1 1 2 3\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(content, station: '2', system: 'UTM23S')!;

      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    cs UTM23S\n'
        '    fix 1 1 2 3\n'
        '    cs UTM23S\n'
        '    fix 2 100 200 300\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
      expect(result.fixLineNumber, 6);
    });

    test('another system goes before the new fix only', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    cs UTM23S\n'
          '    fix 1 1 2 3\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(
        content,
        station: '2',
        system: 'EPSG:31983',
      )!;

      expect(result.lines, <String>[
        '    cs EPSG:31983',
        '    fix 2 100 200 300',
      ]);
      expect(result.newContent, contains('    fix 1 1 2 3\n    cs EPSG:31983'));
    });

    test('local is written as cs local', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(content, station: '2', system: 'local')!;

      expect(result.lines, <String>['    cs local', '    fix 2 100 200 300']);
    });

    test('a centreline without data: before endcentreline, at its '
        'children\'s indentation', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    station 1 "entrance"\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(content, station: '1', system: 'UTM23S')!;

      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    station 1 "entrance"\n'
        '    cs UTM23S\n'
        '    fix 1 100 200 300\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
    });

    test(
      'the station is named without the station-names prefix and suffix',
      () {
        const String content =
            'survey s\n'
            '  centreline\n'
            '    station-names p s\n'
            '    1 2 10 90 0\n'
            '  endcentreline\n'
            'endsurvey\n';
        final THFixPlan result = plan(
          content,
          station: 'p1s',
          system: 'local',
        )!;

        expect(result.lines.last, '    fix 1 100 200 300');
      },
    );

    test('a station the names in effect there can\'t name gives null', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    station-names p ""\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';

      expect(plan(content, station: '1', system: 'local'), isNull);
    });

    test('CRLF line breaks are kept', () {
      const String content =
          'survey s\r\n'
          '  centreline\r\n'
          '    1 2 10 90 0\r\n'
          '  endcentreline\r\n'
          'endsurvey\r\n';
      final THFixPlan result = plan(content, station: '1', system: 'local')!;

      expect(
        result.newContent,
        'survey s\r\n'
        '  centreline\r\n'
        '    cs local\r\n'
        '    fix 1 100 200 300\r\n'
        '    1 2 10 90 0\r\n'
        '  endcentreline\r\n'
        'endsurvey\r\n',
      );
    });
  });

  group('editing a fix', () {
    test('the values of an existing fix', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    cs UTM23S\n'
          '    fix 1 455300.5 7438500 820 0.1 0.1 0.2 # gps\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THCentreline centreline = firstCentreline(content);
      final THCentrelineFix fix = THFixAux.existingFix(centreline, '1')!;

      expect(fix.lineNumber, 4);
      expect(fix.cs, 'UTM23S');
      expect(THFixAux.values(content, fix), (
        x: '455300.5',
        y: '7438500',
        z: '820',
      ));
      expect(THFixAux.existingFix(centreline, '2'), isNull);
    });

    test('the line is replaced in place, keeping standard deviations and '
        'comment; the cs line before it is edited', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    cs UTM23S\n'
          '    fix 1 1 2 3 0.1 0.1 0.2 # gps\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(
        content,
        station: '1',
        x: '10',
        y: '20',
        z: '30',
        system: 'EPSG:31983',
      )!;

      expect(result.isUpdate, isTrue);
      expect(result.fixLineNumber, 4);
      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    cs EPSG:31983\n'
        '    fix 1 10 20 30 0.1 0.1 0.2 # gps\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
    });

    test('an unchanged system still has its cs line right before', () {
      const String withFix =
          'survey s\n'
          '  centreline -cs UTM23S\n'
          '    fix 1 1 2 3\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(withFix, station: '1', system: 'UTM23S')!;

      expect(
        result.newContent,
        'survey s\n'
        '  centreline -cs UTM23S\n'
        '    cs UTM23S\n'
        '    fix 1 100 200 300\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
      expect(result.fixLineNumber, 4);
    });

    test('a fix after the edited one keeps its system', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    cs UTM23S\n'
          '    fix 1 1 2 3\n'
          '    fix 2 4 5 6\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(
        content,
        station: '1',
        system: 'EPSG:31983',
      )!;

      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    cs EPSG:31983\n'
        '    fix 1 100 200 300\n'
        '    cs UTM23S\n'
        '    fix 2 4 5 6\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
    });

    test('a fix after the edited one without a cs gets cs local', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    fix 1 1 2 3\n'
          '    fix 2 4 5 6\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THFixPlan result = plan(content, station: '1', system: 'UTM23S')!;

      expect(
        result.newContent,
        'survey s\n'
        '  centreline\n'
        '    cs UTM23S\n'
        '    fix 1 100 200 300\n'
        '    cs local\n'
        '    fix 2 4 5 6\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
      expect(result.fixLineNumber, 4);
    });

    test('a file whose fix line changed since it was read gives null', () {
      const String content =
          'survey s\n'
          '  centreline\n'
          '    fix 1 1 2 3\n'
          '    1 2 10 90 0\n'
          '  endcentreline\n'
          'endsurvey\n';
      final THCentreline centreline = firstCentreline(content);

      expect(
        THFixAux.plan(
          centreline: centreline,
          station: '1',
          x: '1',
          y: '2',
          z: '3',
          system: 'local',
          content: content.replaceFirst('fix 1 1 2 3', '# moved'),
          filePath: _filePath,
        ),
        isNull,
      );
    });
  });
}
