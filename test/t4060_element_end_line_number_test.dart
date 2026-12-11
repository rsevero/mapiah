// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_layout.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// `endLineNumber` of parsed `.th` and configuration file elements: the last
/// physical line of a directive, or the closing line of a block (0 when the
/// block isn't closed). See `docs/plans/2026-12-11-new-files-in-project.md`.
void main() {
  THDataFile parseData(String content) =>
      THFileParser().parseString(content, filename: 'cave.th');

  THConfigFile parseConfig(String content) =>
      THConfigFileParser().parseString(content, filename: 'thconfig');

  group('THFileParser endLineNumber', () {
    test('one-line directives end on their own line', () {
      final THDataFile file = parseData(
        'encoding UTF-8\n'
        'input a.th2\n'
        '# comment\n',
      );

      expect(file.elements[0].lineNumber, 1);
      expect(file.elements[0].endLineNumber, 1);
      expect(file.elements[1], isA<THDataInput>());
      expect(file.elements[1].endLineNumber, 2);
      expect(file.elements[2].endLineNumber, 3);
    });

    test('a continued directive ends on its last physical line', () {
      final THDataFile file = parseData(
        'input \\\n'
        '  a.th2\n'
        'input b.th2\n',
      );

      expect(file.elements[0], isA<THDataInput>());
      expect(file.elements[0].lineNumber, 1);
      expect(file.elements[0].endLineNumber, 2);
      expect(file.elements[1].lineNumber, 3);
      expect(file.elements[1].endLineNumber, 3);
    });

    test('surveys end on their endsurvey line, nested ones too', () {
      final THDataFile file = parseData(
        'survey cave\n'
        '  input a.th2\n'
        '  survey north\n'
        '    input north.th2\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
      final THSurvey cave = file.elements.whereType<THSurvey>().single;
      final THSurvey north = cave.children.whereType<THSurvey>().single;

      expect(cave.lineNumber, 1);
      expect(cave.endLineNumber, 6);
      expect(north.lineNumber, 3);
      expect(north.endLineNumber, 5);
      expect(north.children.first.endLineNumber, 4);
    });

    test('a survey without endsurvey keeps 0', () {
      final THDataFile file = parseData(
        'survey cave\n'
        '  input a.th2\n',
      );
      final THSurvey cave = file.elements.whereType<THSurvey>().single;

      expect(cave.endLineNumber, 0);
      expect(cave.children.first.endLineNumber, 2);
    });

    test('centreline, map and inline scrap blocks end on their end line', () {
      final THDataFile file = parseData(
        'centreline\n'
        '  data normal from to length compass clino\n'
        '  1 2 10 0 0\n'
        'endcentreline\n'
        'map m1\n'
        '  s1\n'
        'endmap\n'
        'scrap s1\n'
        'endscrap\n',
      );
      final List<THDataElement> blocks = file.elements
          .where(
            (THDataElement element) =>
                (element is THCentreline) ||
                (element is THMap) ||
                (element is THInlineScrap),
          )
          .toList();

      expect(blocks.length, 3);
      expect(blocks[0].lineNumber, 1);
      expect(blocks[0].endLineNumber, 4);
      expect(blocks[1].lineNumber, 5);
      expect(blocks[1].endLineNumber, 7);
      expect(blocks[2].lineNumber, 8);
      expect(blocks[2].endLineNumber, 9);
    });

    test('an unclosed map keeps 0', () {
      final THDataFile file = parseData(
        'map m1\n'
        '  s1\n',
      );

      expect(file.elements.whereType<THMap>().single.endLineNumber, 0);
    });

    test('CRLF files count lines the same way', () {
      final THDataFile file = parseData(
        'survey cave\r\n'
        '  input a.th2\r\n'
        'endsurvey\r\n',
      );
      final THSurvey cave = file.elements.whereType<THSurvey>().single;

      expect(cave.endLineNumber, 3);
      expect(cave.children.first.endLineNumber, 2);
    });
  });

  group('THConfigFileParser endLineNumber', () {
    test('source lines, continued or not', () {
      final THConfigFile file = parseConfig(
        'encoding UTF-8\n'
        'source a.th\n'
        'source \\\n'
        '  b.th\n',
      );
      final List<THConfigElement> elements = file.elements;

      expect(elements[0], isA<THConfigSetting>());
      expect(elements[0].endLineNumber, 1);
      expect(elements[1], isA<THConfigSource>());
      expect(elements[1].endLineNumber, 2);
      expect(elements[2], isA<THConfigSource>());
      expect(elements[2].lineNumber, 3);
      expect(elements[2].endLineNumber, 4);
    });

    test('source and layout blocks end on their end line, or keep 0', () {
      final THConfigFile file = parseConfig(
        'source\n'
        '  survey s\n'
        '  endsurvey\n'
        'endsource\n'
        'layout l1\n'
        '  scale 1 500\n'
        'endlayout\n'
        'layout l2\n'
        '  scale 1 200\n',
      );
      final List<THConfigLayout> layouts = file.elements
          .whereType<THConfigLayout>()
          .toList();

      expect(file.elements.whereType<THConfigSource>().single.endLineNumber, 4);
      expect(layouts[0].endLineNumber, 7);
      expect(layouts[1].endLineNumber, 0);
    });
  });
}
