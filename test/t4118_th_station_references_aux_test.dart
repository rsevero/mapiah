// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';

/// The references to [fullName] in [content], a file read inside the surveys
/// [surveyPath], as `line:start-end word` strings: the columns are those of
/// the station's own name.
List<String> find(
  String fullName,
  String content, {
  List<String> surveyPath = const <String>[],
  Set<String> surveysWithoutNamespace = const <String>{},
}) =>
    THStationReferencesAux(
          fullName: fullName,
          surveysWithoutNamespace: surveysWithoutNamespace,
        )
        .find(<THNameReferenceFile>[
          THNameReferenceFile(
            filePath: '/p/cave.th',
            content: content,
            surveyPath: surveyPath,
          ),
        ])
        .map((THNameReference r) {
          return '${r.lineNumber}:${r.start}-${r.end} ${r.word}';
        })
        .toList();

/// _Rename station…_, step 1 (`docs/plans/2026-12-16-rename-station.md`):
/// the words of `.th` files that name a station.
void main() {
  test('data lines in the default order, as from and as to', () {
    expect(
      find(
        '2@cave',
        'survey cave\n'
            '  centreline\n'
            '    1 2 10 90 0\n'
            '    2 3 5 180 -10\n'
            '  endcentreline\n'
            'endsurvey\n',
      ),
      <String>['3:6-7 2', '4:4-5 2'],
    );
  });

  test('a data order with the stations last, and splay ends left out', () {
    expect(
      find(
        'b@cave',
        'survey cave\n'
            '  centreline\n'
            '    data normal length compass clino to from\n'
            '    10 90 0 b a\n'
            '    3 0 0 . b\n'
            '  endcentreline\n'
            'endsurvey\n',
      ),
      <String>['4:12-13 b', '5:12-13 b'],
    );
  });

  test('fix, station, equate, extend and mark lines of the centreline', () {
    expect(
      find(
        '1@cave',
        'survey cave\n'
            '  centreline\n'
            '    fix 1 0 0 0\n'
            '    station 1 "entrance"\n'
            '    equate 1 5\n'
            '    extend left 1\n'
            '    mark 1 2 painted\n'
            '    1 2 10 90 0\n'
            '  endcentreline\n'
            'endsurvey\n',
      ),
      <String>[
        '3:8-9 1',
        '4:12-13 1',
        '5:11-12 1',
        '6:16-17 1',
        '7:9-10 1',
        '8:4-5 1',
      ],
    );
  });

  test('a station-names prefix: the word without it', () {
    expect(
      find(
        'p1@cave',
        'survey cave\n'
            '  centreline\n'
            '    station-names p ""\n'
            '    1 2 10 90 0\n'
            '  endcentreline\n'
            'endsurvey\n',
      ),
      <String>['4:4-5 1'],
    );
  });

  test('equate lines of a parent survey and of the top level, with @', () {
    expect(
      find(
        '1@cave.main',
        'survey main\n'
            '  survey cave\n'
            '    centreline\n'
            '      1 2 10 90 0\n'
            '    endcentreline\n'
            '  endsurvey\n'
            '  survey other\n'
            '    centreline\n'
            '      1 2 10 90 0\n'
            '    endcentreline\n'
            '  endsurvey\n'
            '  equate 1@cave 1@other\n'
            'endsurvey\n'
            'equate 1@cave.main 2@other.main\n',
      ),
      <String>['4:6-7 1', '12:9-10 1@cave', '14:7-8 1@cave.main'],
    );
  });

  test('a station of the same name in another survey is left alone', () {
    expect(
      find(
        '1@other.main',
        'survey main\n'
            '  survey cave\n'
            '    centreline\n'
            '      1 2 10 90 0\n'
            '    endcentreline\n'
            '  endsurvey\n'
            '  survey other\n'
            '    centreline\n'
            '      1 2 10 90 0\n'
            '    endcentreline\n'
            '  endsurvey\n'
            'endsurvey\n',
      ),
      <String>['9:6-7 1'],
    );
  });

  test('the file\'s namespace comes from where it is input', () {
    expect(
      find(
        '2@cave.main',
        'survey cave\n'
            '  centreline\n'
            '    1 2 10 90 0\n'
            '  endcentreline\n'
            'endsurvey\n',
        surveyPath: <String>['main'],
      ),
      <String>['3:6-7 2'],
    );
  });

  test('a word on a continued line is found on its own line', () {
    expect(
      find(
        '2@cave',
        'survey cave\n'
            '  centreline\n'
            '    1 \\\n'
            '      2 10 90 0\n'
            '  endcentreline\n'
            'endsurvey\n',
      ),
      <String>['4:6-7 2'],
    );
  });

  test('CRLF line breaks', () {
    expect(
      find(
        '2@cave',
        'survey cave\r\n'
            '  centreline\r\n'
            '    1 2 10 90 0\r\n'
            '  endcentreline\r\n'
            'endsurvey\r\n',
      ),
      <String>['3:6-7 2'],
    );
  });

  test('the -entrance of a survey, read inside it', () {
    expect(
      find(
        '1@cave.main',
        'survey main -entrance 1@cave\n'
            '  survey cave -entrance 1\n'
            '  endsurvey\n'
            'endsurvey\n',
      ),
      <String>['1:22-23 1@cave', '2:24-25 1'],
    );
  });

  test('a scrap written in the file, with its -station-names', () {
    const String content =
        'survey cave\n'
        '  scrap s1 -stations 1,2\n'
        '    point 0 0 station -name 1\n'
        '    point 0 0 extra -from "1"\n'
        '    point 0 0 section -scrap 1\n'
        '  endscrap\n'
        '  scrap s2 -station-names p "" -stations 2,1\n'
        '    point 0 0 station -name 1\n'
        '  endscrap\n'
        '  join 1 2\n'
        'endsurvey\n';

    expect(find('1@cave', content), <String>[
      '2:21-22 1,2',
      '3:28-29 1',
      '4:27-28 "1"',
    ]);
    expect(find('p1@cave', content), <String>['7:43-44 2,1', '8:28-29 1']);
  });

  test('revise of a centreline: its commands, and data after a data line, '
      'but no reading taken for a station', () {
    const String content =
        'survey cave\n'
        '  revise c1\n'
        '    10 2 5 0 0\n'
        '    5 10@side 2 0 0\n'
        '    fix 10 0 0 10\n'
        '    station 10 "see 10"\n'
        '    data normal length from to compass clino\n'
        '    10 10 2 \\\n'
        '      0 10\n'
        '  endrevise\n'
        'endsurvey\n';

    expect(find('10@cave', content), <String>[
      '5:8-10 10',
      '6:12-14 10',
      '8:7-9 10',
    ]);
    expect(find('10@side.cave', content), <String>['4:6-8 10@side']);
  });

  test('revise of a map or a survey, and lines naming other objects', () {
    expect(
      find(
        '1@cave',
        'survey cave\n'
            '  revise 1\n'
            '  revise m1\n'
            '    1\n'
            '    1 [0 5 m] below\n'
            '  endrevise\n'
            '  map 1\n'
            '    1\n'
            '  endmap\n'
            'endsurvey\n'
            'revise cave -entrance 1\n',
      ),
      <String>['11:22-23 1'],
    );
  });

  test('surveys with -namespace off are left out of the full name', () {
    const String content =
        'survey main\n'
        '  survey off -namespace off\n'
        '    centreline\n'
        '      1 2 10 90 0\n'
        '    endcentreline\n'
        '  endsurvey\n'
        'endsurvey\n';

    expect(
      find(
        '1@main',
        content,
        surveysWithoutNamespace: const <String>{'off.main'},
      ),
      <String>['4:6-7 1'],
    );
  });
}
