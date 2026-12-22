// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_comment.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_surface.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

void main() {
  group('THFileParser', () {
    late THFileParser parser;

    setUp(() {
      parser = THFileParser();
    });

    test('parses nested surveys with hierarchy', () {
      const String content = '''
survey cave_system -title "Mammoth Cave System"
  survey entrance_section
    survey passage_a
      input passage_a.th2
    endsurvey
  endsurvey
endsurvey
''';

      final THDataFile result = parser.parseString(content);

      expect(result.surveys.length, 1);
      final THSurvey rootSurvey = result.surveys.first;
      expect(rootSurvey.surveyId, 'cave_system');
      expect(rootSurvey.children.length, 1);

      final THSurvey subSurvey = rootSurvey.children.first as THSurvey;
      expect(subSurvey.surveyId, 'entrance_section');
      expect(subSurvey.children.length, 1);

      final THSurvey subSubSurvey = subSurvey.children.first as THSurvey;
      expect(subSubSurvey.surveyId, 'passage_a');
      expect(subSubSurvey.children.length, 1);
      expect(subSubSurvey.children.first, isA<THDataInput>());
      expect(
        (subSubSurvey.children.first as THDataInput).rawPath,
        'passage_a.th2',
      );
      expect(result.parseErrors, isEmpty);
    });

    test('parses input directives and resolves .th default extension', () {
      const String content = '''
input passage_one
input "subfolder/passage_two.th"
input passage_three.th2
''';

      final THDataFile result = parser.parseString(content);

      expect(result.inputs.length, 3);
      expect(result.inputs[0].rawPath, 'passage_one');
      expect(result.inputs[0].resolvedPath, 'passage_one.th');

      expect(result.inputs[1].rawPath, 'subfolder/passage_two.th');
      expect(result.inputs[1].resolvedPath, 'subfolder/passage_two.th');

      expect(result.inputs[2].rawPath, 'passage_three.th2');
      expect(result.inputs[2].resolvedPath, 'passage_three.th2');
      expect(result.parseErrors, isEmpty);
    });

    test('keeps a double quote inside a word, as Therion does', () {
      const String content =
          'input a"b.th\n'
          'import plan"1".th2 -surveys use\n'
          'input "c""d.th"\n';

      final THDataFile result = parser.parseString(content);

      expect(result.inputs.length, 2);
      expect(result.inputs[0].rawPath, 'a"b.th');
      expect(result.inputs[1].rawPath, 'c"d.th');
      expect((result.elements[1] as THImport).filePath, 'plan"1".th2');
      expect((result.elements[1] as THImport).rawOptions, <String>[
        '-surveys',
        'use',
      ]);
      expect(result.parseErrors, isEmpty);
    });

    // Therion's thsplit_args: a quoted word left open runs to the end of
    // the line, with its "" kept as read; a word can follow a closing quote
    // or bracket right away; brackets nest; a word starting with # starts a
    // comment.
    test('splits quoted and bracketed words as Therion does', () {
      const String content =
          'input "open # no comment\n'
          'input "un""closed\n'
          'input [a [b] c]\n'
          'import "plan.th2"-surveys use\n'
          'input "x.th"# comment\n';

      final THDataFile result = parser.parseString(content);

      expect(result.inputs.map((THDataInput input) => input.rawPath), <String>[
        'open # no comment',
        'un""closed',
        'a [b] c',
        'x.th',
      ]);
      expect((result.elements[3] as THImport).filePath, 'plan.th2');
      expect((result.elements[3] as THImport).rawOptions, <String>[
        '-surveys',
        'use',
      ]);
      expect(result.parseErrors, isEmpty);
    });

    test('takes no path from a comment or an unclosed bracket', () {
      const String content =
          'survey s\n'
          'input #x.th\n'
          'input [x.th\n'
          'endsurvey #s\n';

      final THDataFile result = parser.parseString(content);

      expect(result.inputs, isEmpty);
      expect(result.elements.whereType<THSurvey>().single.surveyId, 's');
    });

    test('keeps a # inside quoted, bracketed or plain option words', () {
      const String content =
          'import plan.th2 -title "Cave #2" -x a#b [c #d] # comment\n'
          'equate 1@a "2@b"#comment\n';

      final THDataFile result = parser.parseString(content);

      expect((result.elements[0] as THImport).rawOptions, <String>[
        '-title',
        '"Cave #2"',
        '-x',
        'a#b',
        '[c #d]',
      ]);
      expect((result.elements[1] as THEquate).stations, <String>['1@a', '2@b']);
      expect(result.parseErrors, isEmpty);
    });

    // Therion's thinput::read_line and thsplit_word: whitespace is every
    // character up to the space, a line holding only such characters is
    // empty, the command word runs to the next whitespace, and a trailing
    // backslash joins the next line on with nothing in between.
    test('scans lines with Therion whitespace', () {
      const String content =
          '\x01centreline\x01\n'
          '  1 2 10.0 0 0\n'
          '\x01endcentreline\x01\n'
          '\x01\n'
          'map\x01m1#x\n'
          'endmap\n';

      final THDataFile result = parser.parseString(content);

      expect(result.elements[0], isA<THCentreline>());
      expect((result.elements[0] as THCentreline).rawDataLines, <String>[
        '  1 2 10.0 0 0',
      ]);
      expect(result.elements[1], isA<THDataComment>());
      expect((result.elements[1] as THDataComment).isEmptyLine, isTrue);
      expect((result.elements[2] as THMap).mapId, 'm1#x');
    });

    test('takes no NBSP for whitespace and a keyword only as a whole word', () {
      const String content =
          ' centreline\n'
          'centreline-x\n'
          ' \n';

      final THDataFile result = parser.parseString(content);

      expect(result.elements.whereType<THCentreline>(), isEmpty);
      expect(
        result.elements.whereType<THDataComment>().where(
          (THDataComment comment) => comment.isEmptyLine,
        ),
        hasLength(1),
      );
    });

    test('joins a continued line with nothing in between, as Therion does', () {
      const String content =
          'survey long\\\n'
          'name\n'
          'input cave\\\x01\n'
          '.th\n'
          'endsurvey\n';

      final THDataFile result = parser.parseString(content);

      final THSurvey survey = result.elements.whereType<THSurvey>().single;
      expect(survey.surveyId, 'longname');
      expect((survey.children.single as THDataInput).rawPath, 'cave.th');
    });

    test('treats control characters as whitespace, as Therion does', () {
      // A form feed, a vertical tab and a stray carriage return (from a
      // "\r\r\n" line ending) after the file name, and a form feed between
      // words.
      const String content =
          'survey\x0Ccave\n'
          'input one.th\x0C\n'
          'input two.th\x0B\x09 \n'
          'input three.th\r\r\n'
          'endsurvey\x0Ccave\x0C\n';

      final THDataFile result = parser.parseString(content);

      final THSurvey survey = result.surveys.single;
      expect(survey.surveyId, 'cave');
      expect(
        survey.children
            .whereType<THDataInput>()
            .map((THDataInput input) => input.rawPath)
            .toList(),
        <String>['one.th', 'two.th', 'three.th'],
      );
      expect(result.parseErrors, isEmpty);
    });

    test('parses centreline blocks and shot readings', () {
      const String content = '''
centreline
  date 2026.08.24
  team "Rodrigo Severo"
  data normal from to length bearing gradient
  1 2 10.50 045.0 +02.5
  2 3 15.20 090.0 -05.0
  3 4 08.75 180.0 +00.0
endcentreline
''';

      final THDataFile result = parser.parseString(content);

      expect(result.centrelines.length, 1);
      final THCentreline centreline = result.centrelines.first;
      expect(centreline.shots.length, 3);
      expect(centreline.shots[0].fromStation, '1');
      expect(centreline.shots[0].toStation, '2');
      expect(centreline.shots[0].length, 10.50);
      expect(centreline.shots[1].fromStation, '2');
      expect(centreline.shots[1].toStation, '3');
      expect(centreline.shots[1].length, 15.20);
      expect(result.parseErrors, isEmpty);
    });

    test('reads shot lengths in the forms Therion\'s strtod reads', () {
      const String content = '''
centreline
  data normal from to length bearing gradient
  1 2 .5 045.0 +02.5
  2 3 5. 090.0 -05.0
  3 4 1.25e1 180.0 +00.0
  4 5 +2E-1 180.0 +00.0
endcentreline
''';

      final THDataFile result = parser.parseString(content);

      final THCentreline centreline = result.centrelines.first;
      expect(
        centreline.shots.map((THCentrelineShot shot) => shot.length).toList(),
        <double>[0.5, 5.0, 12.5, 0.2],
      );
      expect(result.parseErrors, isEmpty);
    });

    test('parses map blocks with projection and items', () {
      const String content = '''
map cave_plan_map -projection plan
  scrap_1@passage_a
  scrap_2@passage_a
  sub_map_b
endmap
''';

      final THDataFile result = parser.parseString(content);

      expect(result.maps.length, 1);
      final THMap map = result.maps.first;
      expect(map.mapId, 'cave_plan_map');
      expect(map.items.length, 3);
      expect(map.items[0], 'scrap_1@passage_a');
      expect(map.items[1], 'scrap_2@passage_a');
      expect(map.items[2], 'sub_map_b');
      expect(result.parseErrors, isEmpty);
    });

    test('lines inside blocks are joined at a trailing backslash', () {
      const String content =
          'map m1\n'
          '  cave_\\\n'
          'plan # main plan\n'
          'end\\\n'
          'map\n'
          'scrap s1\n'
          '  point 1 1 station\n'
          'end\\\n'
          'scrap\n'
          'surface\n'
          'end\\\n'
          'surface\n'
          'centreline\n'
          '  1 2 \\\n'
          '  10.5\n'
          'endcentreline\n'
          'survey after\n'
          'endsurvey\n';

      final THDataFile result = parser.parseString(content);

      expect(result.maps.length, 1);
      expect(result.maps.first.items, <String>['cave_plan']);
      expect(
        result.maps.first.originalLine,
        'map m1\n  cave_\\\nplan # main plan\nend\\\nmap',
      );

      final List<THInlineScrap> scraps = result.elements
          .whereType<THInlineScrap>()
          .toList();
      expect(scraps.length, 1);
      expect(scraps.first.rawLines, <String>['  point 1 1 station']);

      expect(result.elements.whereType<THSurface>().length, 1);

      final List<THCentreline> centrelines = result.elements
          .whereType<THCentreline>()
          .toList();
      expect(centrelines.length, 1);
      expect(centrelines.first.shots.length, 1);
      expect(centrelines.first.shots.first.toStation, '2');
      expect(centrelines.first.shots.first.length, 10.5);

      expect(result.surveys.map((THSurvey survey) => survey.surveyId), <String>[
        'after',
      ]);
      expect(result.parseErrors, isEmpty);
    });

    test('map items are read as words, as Therion does', () {
      const String content = '''
map m1
  cave_plan # main plan
  # only a comment
  "quoted_item"
  scrap_2 [10 20 m] below
endmap
''';

      final THDataFile result = parser.parseString(content);

      expect(result.maps.length, 1);
      expect(result.maps.first.items, <String>[
        'cave_plan',
        'quoted_item',
        'scrap_2',
      ]);
      expect(result.parseErrors, isEmpty);
    });

    test('parses equate and join directives', () {
      const String content = '''
equate 1@cave 2@passage 3@chamber
join line1@scrap1 line2@scrap2 -count 2
''';

      final THDataFile result = parser.parseString(content);

      expect(result.equates.length, 1);
      expect(result.equates.first.stations, [
        '1@cave',
        '2@passage',
        '3@chamber',
      ]);

      expect(result.joins.length, 1);
      expect(
        result.joins.first.items.map((THJoinItem item) => item.text),
        <String>['line1@scrap1', 'line2@scrap2'],
      );
      expect(result.joins.first.rawOptions, <String>['-count', '2']);
      expect(result.parseErrors, isEmpty);
    });

    test('parses import directives', () {
      const String content = '''
import "survey_data.3d" -surveys create
''';

      final THDataFile result = parser.parseString(content);

      expect(result.imports.length, 1);
      expect(result.imports.first.filePath, 'survey_data.3d');
      expect(result.parseErrors, isEmpty);
    });

    test('parses complete realistic .th file', () {
      const String content = '''
# Cave Survey Data
encoding UTF-8

survey main_cave
  input passage_1.th
  input passage_2.th
  input passage_1_plan.th2

  centreline
    date 2026.08.24
    team "Rodrigo Severo"
    1 2 12.45 090 0
    2 3 08.20 180 -10
  endcentreline

  equate 1@passage_1 2@passage_2

  map main_plan -projection plan
    scrap1@passage_1_plan
    scrap2@passage_1_plan
  endmap
endsurvey
''';

      final THDataFile result = parser.parseString(content);

      expect(result.encoding, 'UTF-8');
      expect(result.surveys.length, 1);

      final THSurvey survey = result.surveys.first;
      expect(survey.surveyId, 'main_cave');
      expect(survey.children.whereType<THDataInput>().length, 3);
      expect(survey.children.whereType<THCentreline>().length, 1);
      expect(survey.children.whereType<THEquate>().length, 1);
      expect(survey.children.whereType<THMap>().length, 1);
      expect(result.parseErrors, isEmpty);
    });
  });
}
