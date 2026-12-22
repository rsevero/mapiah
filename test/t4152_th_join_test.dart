// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_writer.dart';

THJoin _parseJoin(String line) {
  final THDataFile file = THFileParser().parseString('$line\n');

  expect(file.parseErrors, isEmpty);

  return file.joins.single;
}

List<String> _itemTexts(THJoin join) =>
    join.items.map((THJoinItem item) => item.text).toList();

void main() {
  group('THJoinItem', () {
    // As Therion's thdb2dji::parse_item and thparse_objectname.
    test('splits the name, the survey and the mark', () {
      const Map<String, (String, String?, String?)> expected =
          <String, (String, String?, String?)>{
            'l1': ('l1', null, null),
            'l1:0': ('l1', null, '0'),
            'l1:end': ('l1', null, 'end'),
            'l1@podangl:mark1': ('l1', 'podangl', 'mark1'),
            's1@sub.main': ('s1', 'sub.main', null),
            'l1:': ('l1', null, null),
            'l1:a:b': ('l1', null, null),
            '': ('', null, null),
          };

      expected.forEach((String text, (String, String?, String?) parts) {
        final THJoinItem item = THJoinItem.parse(text);

        expect((item.name, item.survey, item.mark), parts, reason: text);
        expect(item.text, text);
      });
    });
  });

  group('THJoin', () {
    test('reads more than two items', () {
      final THJoin join = _parseJoin('join a:end b:0 c@side:0');

      expect(_itemTexts(join), <String>['a:end', 'b:0', 'c@side:0']);
      expect(join.rawOptions, isEmpty);
    });

    test('reads options before, between and after items', () {
      final THJoin join = _parseJoin(
        'join a b -smooth off c -author 2026 "Ana Lima" d -count 2',
      );

      expect(_itemTexts(join), <String>['a', 'b', 'c', 'd']);
      expect(join.rawOptions, <String>[
        '-smooth',
        'off',
        '-author',
        '2026',
        '"Ana Lima"',
        '-count',
        '2',
      ]);
    });

    test('reads a word Therion knows no option for as an item', () {
      expect(_itemTexts(_parseJoin('join a b -foo c')), <String>[
        'a',
        'b',
        '-foo',
        'c',
      ]);
    });

    test('keeps an option without its value', () {
      final THJoin join = _parseJoin('join a b -smooth');

      expect(_itemTexts(join), <String>['a', 'b']);
      expect(join.rawOptions, <String>['-smooth']);
    });

    test('reads quoted items and continued lines', () {
      final THJoin join = _parseJoin('join "a@side" \\\n  b:0 # the walls');

      expect(_itemTexts(join), <String>['a@side', 'b:0']);
      expect(join.lineNumber, 1);
      expect(join.endLineNumber, 2);
    });

    test('written anew keeps its items, options, indentation and comment', () {
      const String content =
          'survey main\n'
          '    join a:end b:0 c -smooth off # east walls\n'
          'endsurvey\n';
      final THDataFile file = THFileParser().parseString(content);
      final THSurvey survey = file.elements.whereType<THSurvey>().single;

      survey.children.whereType<THJoin>().single.isModified = true;

      expect(THFileWriter().serialize(file), content);
    });
  });
}
