// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_survey_references_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

const String thContent =
    'survey cave -entrance 1@main\n'
    '  survey main\n'
    '    centreline\n'
    '      data normal from to length compass clino\n'
    '      1 2 5 0 0\n'
    '      2 3@side 5 0 0\n'
    '    endcentreline\n'
    '    equate 3 1@side\n'
    '  endsurvey main\n'
    '  survey side -namespace off\n'
    '  endsurvey\n'
    '  equate 2@main "1@side.main"\n'
    '  centreline\n'
    '    station-names "" "@main"\n'
    '    fix 1 0 0 0\n'
    '    extend left 1@main\n'
    '  endcentreline\n'
    '  map m1 -survey main -preview above m2@main\n'
    '    xs@main\n'
    '    break\n'
    '    s1@side.main 0 0 above\n'
    '    s2\n'
    '  endmap\n'
    '  join l1@main:0 \\\n'
    '    l2@side.main:end -smooth off\n'
    'endsurvey cave\n'
    'survey main\n'
    'endsurvey\n';

const String thconfigContent =
    'source cave.th\n'
    'select main.cave\n'
    'unselect side.main.cave -map-level 0\n'
    'select m1@cave\n'
    'select main\n'
    'export map\n';

const String th2Content =
    'encoding utf-8\n'
    'scrap s1 -station-names "" "@main" -stations [1 2@side.main 3]\n'
    '  point 10 10 station -name 1@main\n'
    '  point 20 20 extra -from 2@side.main\n'
    '  point 30 30 section -scrap xs@main\n'
    '  point 40 40 station -name 4\n'
    'endscrap\n';

/// _Rename survey…_, step 1 (`docs/plans/2026-12-21-rename-survey.md`):
/// where `.th`, thconfig and `.th2` files name a survey.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  /// Each reference as `line:kind:word:the survey's id as found by its
  /// columns`.
  List<String> findIn(
    String content,
    List<String> surveyFullPath, {
    List<String> surveyPath = const <String>[],
    bool isConfig = false,
  }) {
    final THNameReferenceFile file = THNameReferenceFile(
      filePath: isConfig ? '/p/cave.thconfig' : '/p/cave.th',
      content: content,
      surveyPath: surveyPath,
    );
    final List<String> lines = content.split('\n');
    final List<THNameReference> references = isConfig
        ? THSurveyReferencesAux.findInConfig(
            surveyFullPath: surveyFullPath,
            files: <THNameReferenceFile>[file],
          )
        : THSurveyReferencesAux.find(
            surveyFullPath: surveyFullPath,
            files: <THNameReferenceFile>[file],
          );

    return references
        .map(
          (THNameReference r) =>
              '${r.lineNumber}:${r.kind.name}:${r.word}:'
              '${lines[r.lineNumber - 1].substring(r.start, r.end)}',
        )
        .toList();
  }

  group('.th files', () {
    test('a scrap written in the file', () {
      const String content = '''
survey cave
  survey main
  endsurvey
  scrap xs -station-names "" @main -stations 1@main,2,3@main
    point 0 0 station -name 1@main
    point 0 0 section -scrap s1@main
    join l1@main:0 l2
  endscrap
endsurvey
''';

      expect(findIn(content, <String>['main', 'cave']), <String>[
        '2:survey:main:main',
        '4:stationNames:@main:main',
        '4:station:1@main,2,3@main:main',
        '4:station:1@main,2,3@main:main',
        '5:station:1@main:main',
        '6:section:s1@main:main',
        '7:join:l1@main:0:main',
      ]);
    });

    test('a subsurvey: its lines and every reference through it', () {
      expect(findIn(thContent, <String>['main', 'cave']), <String>[
        '1:entrance:1@main:main',
        '2:survey:main:main',
        '9:endsurvey:main:main',
        '12:station:2@main:main',
        '12:station:"1@side.main":main',
        '14:stationNames:"@main":main',
        '16:station:1@main:main',
        '18:mapSurvey:main:main',
        '18:mapPreview:m2@main:main',
        '19:mapItem:xs@main:main',
        '21:mapItem:s1@side.main:main',
        '24:join:l1@main:0:main',
        '25:join:l2@side.main:end:main',
      ]);
    });

    test('references written inside the survey don\'t name it', () {
      // `3@side` and `1@side`, inside `main`, name `side.main`, not `main`.
      expect(
        findIn(thContent, <String>['main', 'cave']),
        isNot(contains(startsWith('6:'))),
      );
      expect(
        findIn(thContent, <String>['main', 'cave']),
        isNot(contains(startsWith('8:'))),
      );
    });

    test('a survey with the same name elsewhere is left alone', () {
      expect(findIn(thContent, <String>['main']), <String>[
        '27:survey:main:main',
      ]);
    });

    test('a survey inside the renamed one', () {
      expect(findIn(thContent, <String>['side', 'main', 'cave']), <String>[
        '6:station:3@side:side',
        '8:station:1@side:side',
        '12:station:"1@side.main":side',
        '21:mapItem:s1@side.main:side',
        '25:join:l2@side.main:end:side',
      ]);
    });

    test('a survey with -namespace off is still named by its path', () {
      expect(findIn(thContent, <String>['side', 'cave']), <String>[
        '10:survey:side:side',
      ]);
    });

    test('the top survey: paths are read from where they are written', () {
      expect(findIn(thContent, <String>['cave']), <String>[
        '1:survey:cave:cave',
        '26:endsurvey:cave:cave',
      ]);
    });

    test('revise: the object, a survey itself, and the lines of a block', () {
      const String content =
          'survey cave\n'
          '  survey main\n'
          '    revise main -title "main"\n'
          '  endsurvey\n'
          '  revise main -title "1@main"\n'
          '  REVISE xs@main -title "x"\n'
          '  revise main.cave\n'
          '  equate 1@main 2@main\n'
          '  revise m1 -survey main\n'
          '    xs@main [1 2 m] above\n'
          '    -preview above m2@main\n'
          '    s2\n'
          '  endrevise\n'
          '  equate 1 3@main\n'
          'endsurvey\n';

      expect(findIn(content, <String>['main', 'cave']), <String>[
        '2:survey:main:main',
        '5:revise:main:main',
        '6:revise:xs@main:main',
        '8:station:1@main:main',
        '8:station:2@main:main',
        '9:mapSurvey:main:main',
        '10:revise:xs@main:main',
        '11:mapPreview:m2@main:main',
        '14:station:3@main:main',
      ]);
    });

    test('revise of a centreline: every station its block names', () {
      const String content =
          'survey cave\n'
          '  survey main\n'
          '  endsurvey\n'
          '  revise c1\n'
          '    1 2@main 5 0 0\n'
          '    fix "3@main" 0 0 0\n'
          '    station 4@main "see 5@main" entrance\n'
          '    station-names "" "@main"\n'
          '    extend left 6@main 7@main \\\n'
          '      8@main\n'
          '  endrevise\n'
          'endsurvey\n';

      expect(findIn(content, <String>['main', 'cave']), <String>[
        '2:survey:main:main',
        '5:revise:2@main:main',
        '6:revise:"3@main":main',
        '7:revise:4@main:main',
        '8:revise:"@main":main',
        '9:revise:6@main:main',
        '9:revise:7@main:main',
        '10:revise:8@main:main',
      ]);
    });

    test('revise of a survey: its -entrance is read inside that survey', () {
      const String content =
          'survey cave\n'
          '  survey main\n'
          '    survey side\n'
          '    endsurvey\n'
          '  endsurvey\n'
          '  revise main -entrance 1@side\n'
          '  revise side@main -entrance 1@side\n'
          'endsurvey\n'
          'revise cave -title "x" -entrance 1@side.main\n';

      expect(findIn(content, <String>['side', 'main', 'cave']), <String>[
        '3:survey:side:side',
        '6:entrance:1@side:side',
        '7:revise:side@main:side',
        '9:entrance:1@side.main:side',
      ]);
    });

    test('lookup rows are read from the top, wherever they are', () {
      const String content =
          'survey cave\n'
          '  survey main\n'
          '  endsurvey\n'
          '  lookup scrap\n'
          '    xs@main.cave [100 0 0]\n'
          '    xs@main [100 0 0]\n'
          '  endlookup\n'
          'endsurvey\n';

      expect(findIn(content, <String>['main', 'cave']), <String>[
        '2:survey:main:main',
        '5:lookup:xs@main.cave:main',
      ]);
    });

    test('a file input inside a survey reads its paths from there', () {
      const String content =
          'survey main\n'
          'endsurvey\n'
          'equate 1@main 1@main.cave\n';

      expect(
        findIn(content, <String>['main', 'cave'], surveyPath: <String>['cave']),
        <String>['1:survey:main:main', '3:station:1@main:main'],
      );
    });
  });

  group('thconfig files', () {
    test('select and unselect', () {
      expect(
        findIn(thconfigContent, <String>['main', 'cave'], isConfig: true),
        <String>['2:select:main.cave:main', '3:select:side.main.cave:main'],
      );
      expect(
        findIn(thconfigContent, <String>['cave'], isConfig: true),
        <String>[
          '2:select:main.cave:cave',
          '3:select:side.main.cave:cave',
          '4:select:m1@cave:cave',
        ],
      );
      expect(
        findIn(thconfigContent, <String>['main'], isConfig: true),
        <String>['5:select:main:main'],
      );
    });
  });

  group('thconfig lookup tables', () {
    test('the rows of scrap, map and survey tables', () {
      const String content =
          'source cave.th\n'
          'lookup scrap:mine -title "xs@main.cave"\n'
          '  xs@main.cave [100 0 0] "xs@main.cave"\n'
          '  # s3@main.cave\n'
          '  "s2@side.main.cave" \\\n'
          '    [0 0 100]\n'
          'endlookup\n'
          'lookup map\n'
          '  m1@main.cave [100 0 0]\n'
          'endlookup\n'
          'lookup survey\n'
          '  main.cave [100 0 0]\n'
          'endlookup\n'
          'lookup altitude\n'
          '  main.cave [100 0 0]\n'
          'endlookup\n'
          'select main.cave\n';

      expect(
        findIn(content, <String>['main', 'cave'], isConfig: true),
        <String>[
          '3:lookup:xs@main.cave:main',
          '5:lookup:"s2@side.main.cave":main',
          '9:lookup:m1@main.cave:main',
          '12:lookup:main.cave:main',
          '17:select:main.cave:main',
        ],
      );
    });

    test('a table without its endlookup is left alone', () {
      const String content =
          'lookup scrap\n'
          '  xs@main.cave [100 0 0]\n'
          'select main.cave\n';

      expect(
        findIn(content, <String>['main', 'cave'], isConfig: true),
        <String>['3:select:main.cave:main'],
      );
    });
  });

  group('.th2 files', () {
    late TH2File th2File;

    setUp(() async {
      MPLocator().mpGeneralController.reset();
      final (TH2File file, bool isSuccessful, List<String> errors) =
          await TH2FileParser().parse('/p/cave.th2', contents: th2Content);

      expect(isSuccessful, isTrue, reason: errors.join('\n'));
      th2File = file;
    });

    List<String> find(List<String> surveyFullPath) =>
        THSurveyReferencesAux.findInTH2(
          surveyFullPath: surveyFullPath,
          filePath: '/p/cave.th2',
          th2File: th2File,
          surveyPath: <String>['cave'],
        ).map((TH2NameReference r) {
          final THElement element = th2File.elements[r.elementMPID]!;
          final String owner = (element is THScrap)
              ? 'scrap ${element.thID}'
              : 'point';

          return '$owner ${r.optionType?.name}[${r.index}] ${r.word} '
              '${r.word.substring(r.start, r.end)}';
        }).toList();

    test('-station-names, -stations, -name, -from and -scrap', () {
      expect(find(<String>['main', 'cave']), <String>[
        'scrap s1 stationNames[1] "@main" main',
        'scrap s1 stations[1] 2@side.main main',
        'point station[0] 1@main main',
        'point from[0] 2@side.main main',
        'point scrap[0] xs@main main',
      ]);
    });

    test('a survey inside another', () {
      expect(find(<String>['side', 'main', 'cave']), <String>[
        'scrap s1 stations[1] 2@side.main side',
        'point from[0] 2@side.main side',
      ]);
    });

    test('another survey path finds nothing', () {
      expect(find(<String>['main']), isEmpty);
    });

    test('findAll gives every kind of file together', () {
      final THNameReferences references = THSurveyReferencesAux.findAll(
        surveyFullPath: <String>['main', 'cave'],
        thFiles: const <THNameReferenceFile>[
          THNameReferenceFile(filePath: '/p/cave.th', content: thContent),
        ],
        configFiles: const <THNameReferenceFile>[
          THNameReferenceFile(
            filePath: '/p/thconfig',
            content: thconfigContent,
          ),
        ],
        th2Files: <TH2NameReferenceFile>[
          TH2NameReferenceFile(
            filePath: '/p/cave.th2',
            th2File: th2File,
            surveyPath: const <String>['cave'],
          ),
        ],
      );

      expect(references.th.length, 15);
      expect(references.th2.length, 5);
      expect(references.count, 20);
    });
  });
}
