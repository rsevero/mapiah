// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_scrap_references_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

/// _Rename scrap…_, step 4 (`docs/plans/2026-12-25-rename-scrap.md`): where
/// `.th`, thconfig and `.th2` files name a scrap.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  THScrapReferencesAux finder(
    List<String> surveyPath, {
    String id = 'xs',
    Set<String> off = const <String>{},
  }) => THScrapReferencesAux(
    scrapID: id,
    surveyPath: surveyPath,
    surveysWithoutNamespace: off,
  );

  /// Each reference as `line:kind:word`, once its columns are checked.
  List<String> findIn(
    String content,
    THScrapReferencesAux scrap, {
    List<String> surveyPath = const <String>[],
    bool isConfig = false,
  }) {
    final List<THNameReferenceFile> files = <THNameReferenceFile>[
      THNameReferenceFile(
        filePath: isConfig ? '/p/cave.thconfig' : '/p/cave.th',
        content: content,
        surveyPath: surveyPath,
      ),
    ];
    final List<String> lines = content.split('\n');

    return (isConfig ? scrap.findInConfig(files) : scrap.find(files)).map((
      THNameReference r,
    ) {
      expect(
        lines[r.lineNumber - 1].substring(r.start, r.end),
        r.word.isEmpty ? '' : scrap.scrapID,
      );

      return '${r.lineNumber}:${r.kind.name}:${r.word}';
    }).toList();
  }

  group('.th files', () {
    test('maps, joins and revise, inside and outside the survey', () {
      const String content = '''
survey cave
  survey main
    map m1
      xs
      "xs" [0 5 m] below
      other
      break
    endmap
    join xs xs2
    revise xs -title "xs"
  endsurvey
  map m2
    xs@main
    xs
    xs@side
  endmap
  join "xs@main" l1@main:0 -count 2
  revise xs@main -title "x"
  revise m2
    xs@main [0 5 m] below
    -title "xs"
  endrevise
endsurvey
''';

      expect(findIn(content, finder(<String>['main', 'cave'])), <String>[
        '4:mapItem:xs',
        '5:mapItem:"xs"',
        '9:join:xs',
        '10:revise:xs',
        '13:mapItem:xs@main',
        '17:join:"xs@main"',
        '18:revise:xs@main',
        '20:revise:xs@main',
      ]);
      expect(findIn(content, finder(<String>['cave'])), <String>[
        '14:mapItem:xs',
      ]);
    });

    test('a scrap written in the file, with its joins and sections', () {
      const String content = '''
survey main
  scrap xs -projection plan
    point 0 0 section -scrap xs
    point 0 0 station -name xs
    join xs xs2
  endscrap xs
  scrap xs2
  endscrap
endsurvey
''';

      expect(findIn(content, finder(<String>['main'])), <String>[
        '2:scrap:xs',
        '3:section:xs',
        '5:join:xs',
        '6:endscrap:xs',
      ]);
    });

    test('an endscrap without an ID: an empty word after it', () {
      expect(findIn('scrap xs\nendscrap # c\n', finder(<String>[])), <String>[
        '1:scrap:xs',
        '2:endscrap:',
      ]);
      expect(findIn('scrap xs\nendscrap xt\n', finder(<String>[])), <String>[
        '1:scrap:xs',
      ]);
    });

    test('numbers and stations are not the scrap', () {
      const String content = '''
survey main
  centreline
    data normal from to length compass clino
    1 2 2 0 0
  endcentreline
  equate 2 2@other
  join a b -count 2
  revise c1
    data normal from to length compass clino
    2 3 2 0 0
  endrevise
endsurvey
''';

      expect(findIn(content, finder(<String>['main'], id: '2')), isEmpty);
    });

    test('-namespace off: with and without the survey, the same scrap', () {
      const String content = '''
survey cave
  survey off -namespace off
    map m1
      xs
    endmap
  endsurvey
  map m2
    xs
    xs@off
  endmap
endsurvey
''';
      const Set<String> off = <String>{'off.cave'};
      const List<String> all = <String>[
        '4:mapItem:xs',
        '8:mapItem:xs',
        '9:mapItem:xs@off',
      ];

      expect(findIn(content, finder(<String>['off', 'cave'], off: off)), all);
      expect(findIn(content, finder(<String>['cave'], off: off)), all);
    });

    test('a file input inside a survey', () {
      expect(
        findIn(
          'map m1\n  xs\nendmap\n',
          finder(<String>['main', 'cave']),
          surveyPath: <String>['main', 'cave'],
        ),
        <String>['2:mapItem:xs'],
      );
    });
  });

  test('thconfig files: select, unselect and lookup', () {
    const String content = '''
source cave.th
select xs@main.cave
unselect "xs@main.cave"
select xs@cave
select main.cave
lookup scrap
  xs@main.cave [100 0 0] "xs"
endlookup
''';

    expect(
      findIn(content, finder(<String>['main', 'cave']), isConfig: true),
      <String>[
        '2:select:xs@main.cave',
        '3:select:"xs@main.cave"',
        '7:lookup:xs@main.cave',
      ],
    );
  });

  test('.th2 files: the scrap, its endscrap, sections and joins', () async {
    Future<TH2File> parse(String content) async {
      final (
        TH2File file,
        bool isSuccessful,
        List<String> errors,
      ) = await TH2FileParser().parse(
        '/p/a.th2',
        fileBytes: Uint8List.fromList(utf8.encode(content)),
        forceNewController: true,
      );

      expect(isSuccessful, isTrue, reason: errors.join('\n'));

      return file;
    }

    const String content = '''
encoding UTF-8
scrap xs
  point 0 0 section -scrap xs2
endscrap xs
scrap xs2
  point 0 0 section -scrap xs
  point 0 0 section -scrap xs@main
  point 0 0 station -name xs
endscrap
join xs xs2
''';
    final TH2File file = await parse(content);

    List<String> found(List<String> scrapSurvey) => finder(scrapSurvey)
        .findInTH2(
          TH2NameReferenceFile(
            filePath: '/p/a.th2',
            th2File: file,
            surveyPath: const <String>['cave'],
          ),
        )
        .map((TH2NameReference r) {
          expect(r.word.substring(r.start, r.end), 'xs');

          return '${file.elements[r.elementMPID]!.elementType.name}:'
              '${r.optionType?.name}:${r.word}:${r.index}';
        })
        .toList();

    expect(
      found(<String>['cave']),
      unorderedEquals(<String>[
        'scrap:null:xs:0',
        'endscrap:null:xs:0',
        'point:scrap:xs:0',
        'join:null:xs:0',
      ]),
    );
    expect(found(<String>['main', 'cave']), <String>['point:scrap:xs@main:0']);
  });
}
