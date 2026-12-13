// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// Reads the first centreline of [content], at the top level or inside its
/// first survey.
THCentrelineContent readFirstCentreline(String content) {
  final THDataFile file = THFileParser().parseString(content);
  final THCentreline centreline = file.centrelines.isNotEmpty
      ? file.centrelines.first
      : file.surveys.first.children.whereType<THCentreline>().first;

  return THCentrelineAux.read(centreline);
}

List<String> stationNames(THCentrelineContent content) =>
    content.stations.map((THCentrelineStation s) => s.name).toList();

void main() {
  group('THCentrelineAux.read: stations', () {
    test('default order reads from and to of each shot', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2 10 90 0\n'
        '  2 3 5 180 -10\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2', '3']);
      expect(
        content.stations.map((THCentrelineStation s) => s.lineNumber),
        <int>[2, 2, 3],
      );
    });

    test('data normal with readings in another order', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data normal length compass clino to from\n'
        '  10 90 0 b a\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['b', 'a']);
    });

    test('reading aliases and ignore do not count as stations', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data normal ignore from tape bearing gradient to\n'
        '  x a 10 90 0 b\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['a', 'b']);
    });

    test('ignoreall ends the line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data normal from to length compass clino ignoreall\n'
        '  a b 10 90 0 some notes here\n'
        '  b c 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['a', 'b', 'c']);
    });

    test('diving data', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data diving from to length compass fromdepth todepth\n'
        '  a1 a2 10 90 3 5\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['a1', 'a2']);
    });

    test('interleaved data names one station per station line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data normal station newline length compass clino\n'
        '  1\n'
        '  10 90 0\n'
        '  2\n'
        '  5 180 -10\n'
        '  3\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2', '3']);
      expect(
        content.stations.map((THCentrelineStation s) => s.lineNumber),
        <int>[3, 5, 7],
      );
    });

    test('break restarts interleaved data at its first reading', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data normal station newline length compass clino\n'
        '  1\n'
        '  break\n'
        '  7\n'
        '  10 90 0\n'
        '  8\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '7', '8']);
    });

    test('dimensions data names its stations', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  data dimensions station left right up down\n'
        '  1 1 1 2 0.5\n'
        '  2 1 1 2 0.5\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2']);
    });

    test('splay stations and placeholders are skipped', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2 10 90 0\n'
        '  2 . 1.5 10 0\n'
        '  2 - 1.2 200 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2']);
    });

    test('stations of other surveys are not this centreline\'s', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2@side 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1']);
    });

    test('a station named twice is listed once, at its first line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2 10 90 0\n'
        '  2 1 10 270 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2']);
    });

    test('station-names adds its prefix and suffix to later stations', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2 10 90 0\n'
        '  station-names a. ""\n'
        '  2 3 10 90 0\n'
        '  station-names "" -x\n'
        '  3 4 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>[
        '1',
        '2',
        'a.2',
        'a.3',
        '3-x',
        '4-x',
      ]);
    });

    test('station-names on the centreline line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline -station-names p ""\n'
        '  1 2 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['p1', 'p2']);
    });

    test('station and fix commands name stations', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  fix 0 100 200 300\n'
        '  station 9 "pit" continuation\n'
        '  0 1 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['0', '9', '1']);
    });

    test('comments, empty lines and other commands are not data', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  date 2024.01.01\n'
        '  team "John Doe"\n'
        '  # 5 6 10 90 0\n'
        '\n'
        '  units compass grad\n'
        '  1 2 10 90 0 # 7 8\n'
        '  comment\n'
        '  3 4 10 90 0\n'
        '  endcomment\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2']);
    });

    test('shape is a command, not data', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  shape tunnel\n'
        '  1 2 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2']);
    });

    test('group and endgroup restore the data order', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  group\n'
        '  data normal to from length compass clino\n'
        '  b a 10 90 0\n'
        '  endgroup\n'
        '  c d 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['b', 'a', 'c', 'd']);
    });

    test('a continued data line counts from its first line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  1 2 \\\n'
        '  10 90 0\n'
        '  2 3 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['1', '2', '3']);
      expect(
        content.stations.map((THCentrelineStation s) => s.lineNumber),
        <int>[2, 2, 4],
      );
    });

    test('CRLF files give the same line numbers', () {
      final THCentrelineContent content = readFirstCentreline(
        'survey s\r\n'
        '  centreline\r\n'
        '    1 2 10 90 0\r\n'
        '    2 3 10 90 0\r\n'
        '  endcentreline\r\n'
        'endsurvey\r\n',
      );

      expect(
        content.stations.map((THCentrelineStation s) => s.lineNumber),
        <int>[3, 3, 4],
      );
    });

    test('a continued centreline line moves the first data line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline \\\n'
        '  -station-names p ""\n'
        '  1 2 10 90 0\n'
        'endcentreline\n',
      );

      expect(stationNames(content), <String>['p1', 'p2']);
      expect(content.stations.first.lineNumber, 3);
    });
  });

  group('THCentrelineAux.read: location data', () {
    test('fix without cs', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  fix 1 100 200 300\n'
        '  1 2 10 90 0\n'
        'endcentreline\n',
      );

      expect(content.fixes, hasLength(1));
      expect(content.fixes.single.station, '1');
      expect(content.fixes.single.lineNumber, 2);
      expect(content.fixes.single.cs, isNull);
      expect(content.fixes.single.csLineNumber, isNull);
      expect(content.csLines, isEmpty);
    });

    test('fix after cs, and a later cs for a later fix', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  cs UTM33N\n'
        '  fix 1 100 200 300\n'
        '  fix 2 110 210 310\n'
        '  cs EPSG:5514\n'
        '  fix 3 -1 -2 3\n'
        'endcentreline\n',
      );

      expect(
        content.fixes.map(
          (THCentrelineFix f) => (f.station, f.cs, f.csLineNumber),
        ),
        <(String, String?, int?)>[
          ('1', 'UTM33N', 2),
          ('2', 'UTM33N', 2),
          ('3', 'EPSG:5514', 5),
        ],
      );
      expect(
        content.csLines.map((THCentrelineCs c) => (c.system, c.lineNumber)),
        <(String, int)>[('UTM33N', 2), ('EPSG:5514', 5)],
      );
    });

    test('cs on the centreline line', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline -cs UTM23S\n'
        '  fix 1 100 200 300\n'
        'endcentreline\n',
      );

      expect(content.fixes.single.cs, 'UTM23S');
      expect(content.fixes.single.csLineNumber, 1);
    });

    test('a cs inside a group ends with it', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  group\n'
        '  cs UTM33N\n'
        '  fix 1 100 200 300\n'
        '  endgroup\n'
        '  fix 2 100 200 300\n'
        'endcentreline\n',
      );

      expect(content.fixes.map((THCentrelineFix f) => f.cs), <String?>[
        'UTM33N',
        null,
      ]);
    });

    test('fix and equate get the station-names prefix', () {
      final THCentrelineContent content = readFirstCentreline(
        'centreline\n'
        '  station-names p ""\n'
        '  fix 1 0 0 0\n'
        '  equate 1 2@other\n'
        'endcentreline\n',
      );

      expect(content.fixes.single.station, 'p1');
      expect(content.equates.single.stations, <String>['p1', 'p2@other']);
    });

    test('equate lines', () {
      final THCentrelineContent content = readFirstCentreline(
        'survey main\n'
        '  centreline\n'
        '    equate 2@first 1@second\n'
        '  endcentreline\n'
        'endsurvey\n',
      );

      expect(content.equates.single.stations, <String>['2@first', '1@second']);
      expect(content.equates.single.lineNumber, 3);
      expect(content.stations, isEmpty);
    });
  });

  group('THFileParser: what the index needs', () {
    test('a centreline records its first data line', () {
      final THDataFile file = THFileParser().parseString(
        'survey s\n'
        '  centreline\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n',
      );
      final THCentreline centreline = file.surveys.first.children
          .whereType<THCentreline>()
          .single;

      expect(centreline.firstDataLineNumber, 3);
    });

    test('-namespace off is read', () {
      final THDataFile file = THFileParser().parseString(
        'survey a -title "A" -namespace off\n'
        'endsurvey\n'
        'survey b -namespace on\n'
        'endsurvey\n'
        'survey c\n'
        'endsurvey\n',
      );

      expect(file.surveys.map((THSurvey s) => s.createsNamespace), <bool>[
        false,
        true,
        true,
      ]);
    });
  });
}
