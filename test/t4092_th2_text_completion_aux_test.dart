// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

/// The `.th2` completions of
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 3.

/// The caret of a test text.
const String _caret = '|';

/// [textWithCaret] without its [_caret], with the caret where it was.
TextEditingValue _valueOf(String textWithCaret) {
  final int offset = textWithCaret.indexOf(_caret);

  expect(offset, isNot(-1), reason: 'the test text has no caret');

  return TextEditingValue(
    text: textWithCaret.replaceFirst(_caret, ''),
    selection: TextSelection.collapsed(offset: offset),
  );
}

THTextCompletionResult? _complete(
  String textWithCaret, {
  bool isExplicit = true,
}) {
  return THTextCompletionAux.complete(
    value: _valueOf(textWithCaret),
    dialect: THTextCompletionDialect.th2,
    isExplicit: isExplicit,
  );
}

List<THTextCompletionItem> _items(String textWithCaret) {
  return _complete(textWithCaret)?.items ?? const <THTextCompletionItem>[];
}

List<String> _labels(String textWithCaret) {
  return _items(textWithCaret)
      .map((THTextCompletionItem item) => item.label)
      .toList();
}

THTextCompletionItem _item(String textWithCaret, String label) {
  return _items(textWithCaret)
      .firstWhere((THTextCompletionItem item) => item.label == label);
}

/// `-option` for each of [types].
Set<String> _optionLabels(Iterable<THCommandOptionType> types) {
  return <String>{
    for (final THCommandOptionType type in types) '-${type.thName}',
  };
}

/// A value Therion reads for each option whose values the list doesn't
/// offer, by its spelling; `value` depends on the point type.
const Map<String, String> _freeValueSamples = <String, String>{
  'altitude': '10',
  'attr': 'name value',
  'author': '2020.01.01 "A B"',
  'context': 'point station',
  'copyright': '2020.01.01 "A B"',
  'cs': 'EPSG:3857',
  'dist': '3',
  'explored': '18',
  'from': 'a18',
  'height': '4',
  'id': 'id_',
  'l-size': '20',
  'mark': 'm1',
  'name': '1@a',
  'orientation': '30',
  'scale': '[0 0 1 0 0 0 1 0 m]',
  'scrap': 's2',
  'sketch': './a.png 0 0',
  'station-names': '[] .s',
  'stations': '"A1 A2"',
  'subtype': 'x',
  'text': '"x"',
  'title': '"T"',
};

const Map<String, String> _pointValueSamples = <String, String>{
  'altitude': '46',
  'date': '2024.06.08',
  'dimensions': '[7 3.3]',
  'height': '4',
  'passage-height': '4',
};

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  group('first word', () {
    test('inside a scrap: point, line, area, endscrap first', () {
      expect(_labels('scrap s1\n  |'), <String>[
        'endscrap',
        'area',
        'join',
        'line',
        'point',
      ]);
    });

    test('outside a scrap: scrap, and encoding before any command', () {
      expect(_labels('|'), <String>['encoding', 'join', 'scrap']);
      expect(_labels('##XTHERION## xth_me_area_adjust 0 0 1 1\n|'), <String>[
        'encoding',
        'join',
        'scrap',
      ]);
      expect(_labels('encoding UTF-8\n|'), <String>['join', 'scrap']);
      expect(_labels('scrap s1\nendscrap\n|'), <String>['join', 'scrap']);
    });

    test('point adds a space; line and area also reopen with the types', () {
      final THTextCompletionItem point = _item('scrap s1\n  po|', 'point');
      final THTextCompletionItem line = _item('scrap s1\n  li|', 'line');
      final THTextCompletionItem area = _item('scrap s1\n  ar|', 'area');

      expect(point.addsSpace, isTrue);
      expect(point.reopensCompletion, isFalse);
      expect(line.addsSpace, isTrue);
      expect(line.reopensCompletion, isTrue);
      expect(area.reopensCompletion, isTrue);
    });

    test('end inside a line block in a scrap ranks endline first', () {
      expect(
        _labels('scrap s1\n  line wall\n    0 0\n    en|').first,
        'endline',
      );
      expect(
        _labels('scrap s1\n  area water\n    l1\n    en|').first,
        'endarea',
      );
      expect(
        _labels('scrap s1\n  line wall\n    0 0\n  endline\n  en|').first,
        'endscrap',
      );
    });

    test('inside a line block: the line point options of its type', () {
      final Set<String> expected = <String>{
        'endline',
        for (final THCommandOptionType type
            in MPCommandOptionAux.getSupportedOptionsForLineSegment(
              THLineType.wall,
            ))
          type.thName,
      };

      expect(
        _labels('scrap s1\n  line wall -id w1\n    0 0\n    |').toSet(),
        expected,
      );
      expect(
        _labels('scrap s1\n  line slope\n    0 0\n    l-|'),
        contains('l-size'),
      );
      expect(
        _labels('scrap s1\n  line wall\n    0 0\n    l-|'),
        isNot(contains('l-size')),
      );
    });

    test('a line point option takes its values', () {
      expect(_labels('scrap s1\n  line wall\n    0 0\n    smooth |'), <String>[
        'auto',
        'off',
        'on',
      ]);
      expect(
        _labels('scrap s1\n  line wall\n    0 0\n    subtype |'),
        contains('bedrock'),
      );
      expect(
        _labels('scrap s1\n  line section\n    0 0\n    direction |'),
        <String>['begin', 'both', 'end', 'none', 'point'],
      );
      expect(
        _labels('scrap s1\n  line contour\n    0 0\n    gradient |'),
        <String>['center', 'none', 'point'],
      );
      expect(
        _item(
          'scrap s1\n  line wall\n    0 0\n    smo|',
          'smooth',
        ).reopensCompletion,
        isTrue,
      );
      expect(
        _item(
          'scrap s1\n  line wall\n    0 0\n    ma|',
          'mark',
        ).reopensCompletion,
        isFalse,
      );
    });

    test('inside an area block only endarea, until phase 4', () {
      expect(_labels('scrap s1\n  area water\n    |'), <String>['endarea']);
    });
  });

  group('types', () {
    test('point 10 20 st offers point types only', () {
      final List<THTextCompletionItem> items = _items(
        'scrap s1\n  point 10 20 st|',
      );
      final Set<String> pointTypes = <String>{
        for (final THPointType type in THPointType.values)
          if (type != THPointType.unknown) type.toFileString(),
      };

      expect(
        items.map((THTextCompletionItem item) => item.label),
        containsAll(<String>['station', 'stalactite', 'stalagmite']),
      );

      for (final THTextCompletionItem item in items) {
        expect(pointTypes, contains(item.label));
        expect(item.kind, THTextCompletionKind.pointType);
        expect(item.addsSpace, isFalse);
      }
    });

    test('nothing at the coordinates of a point', () {
      expect(_complete('scrap s1\n  point |'), isNull);
      expect(_complete('scrap s1\n  point 10 |'), isNull);
    });

    test('line and area types', () {
      expect(_labels('scrap s1\n  line |').toSet(), <String>{
        for (final THLineType type in THLineType.values)
          if (type != THLineType.unknown) type.toFileString(),
      });
      expect(
        _items('scrap s1\n  line wa|').first.kind,
        THTextCompletionKind.lineType,
      );
      expect(_labels('scrap s1\n  area |').toSet(), <String>{
        for (final THAreaType type in THAreaType.values)
          if (type != THAreaType.unknown) type.toFileString(),
      });
      expect(
        _items('scrap s1\n  area wa|').first.kind,
        THTextCompletionKind.areaType,
      );
    });

    test('type: offers the subtypes of that type', () {
      expect(_labels('scrap s1\n  line wall:bl|'), <String>['wall:blocks']);
      expect(_labels('scrap s1\n  point 1 2 station:|').toSet(), <String>{
        'station:fixed',
        'station:natural',
        'station:painted',
        'station:temporary',
      });
    });
  });

  group('options', () {
    test('- after a station point offers exactly its options', () {
      expect(
        _labels('scrap s1\n  point 10 20 station -|').toSet(),
        _optionLabels(
          MPCommandOptionAux.getSupportedOptionsForPointType(
            THPointType.station,
          ),
        ),
      );
    });

    test('- after line wall offers exactly its options', () {
      /// A wall's altitude goes on a line point.
      final Set<String> expected = _optionLabels(
        MPCommandOptionAux.getSupportedOptionsForLineType(THLineType.wall),
      ).difference(<String>{'-altitude'});

      expect(_labels('scrap s1\n  line wall -|').toSet(), expected);
      expect(_labels('scrap s1\n  line wall:blocks -|').toSet(), expected);
    });

    test('- after an area or a scrap', () {
      /// An area's subtype is written as `u:subtype`.
      expect(
        _labels('scrap s1\n  area u -|').toSet(),
        _optionLabels(
          MPCommandOptionAux.getSupportedOptionsForArea(THAreaType.u),
        ).difference(<String>{'-subtype'}),
      );
      expect(
        _labels('scrap s1 -|').toSet(),
        _optionLabels(MPCommandOptionAux.getSupportedOptionsForScrap()),
      );
    });

    test('no options before the type', () {
      expect(_complete('scrap s1\n  point 10 20 -|'), isNull);
      expect(_complete('scrap s1\n  line -|'), isNull);
    });

    test('options already on the line are left out, unless they repeat', () {
      final List<String> labels = _labels(
        'scrap s1\n  point 10 20 station -align top -attr a b -|',
      );

      expect(labels, isNot(contains('-align')));
      expect(labels, contains('-attr'));
      expect(_labels('scrap s1 -sketch ./a.png 0 0 -|'), contains('-sketch'));
    });

    test('an option with values adds a space and reopens', () {
      final THTextCompletionItem align = _item(
        'scrap s1\n  point 1 2 label -al|',
        '-align',
      );
      final THTextCompletionItem text = _item(
        'scrap s1\n  point 1 2 label -te|',
        '-text',
      );

      expect(align.kind, THTextCompletionKind.option);
      expect(align.addsSpace, isTrue);
      expect(align.reopensCompletion, isTrue);
      expect(text.addsSpace, isTrue);
      expect(text.reopensCompletion, isFalse);
    });

    test('a \\-continued line keeps the element of its first line', () {
      expect(
        _labels('scrap s1\n  point 10 20 station \\\n    -|').toSet(),
        _optionLabels(
          MPCommandOptionAux.getSupportedOptionsForPointType(
            THPointType.station,
          ),
        ),
      );
    });

    test('nothing in a comment or a quoted value', () {
      expect(_complete('scrap s1\n  point 1 2 label # -|'), isNull);
      expect(_complete('scrap s1\n  point 1 2 label -text "a -|'), isNull);
    });
  });

  group('values', () {
    test('-visibility offers on and off; -align its values', () {
      expect(_labels('scrap s1\n  point 1 2 label -visibility |'), <String>[
        'off',
        'on',
      ]);
      expect(_labels('scrap s1\n  point 1 2 label -align |').toSet(), <String>{
        'bottom',
        'bottom-left',
        'bottom-right',
        'center',
        'left',
        'right',
        'top',
        'top-left',
        'top-right',
      });
      expect(
        _items('scrap s1\n  point 1 2 label -align t|').first.addsSpace,
        isFalse,
      );
    });

    test('the values that depend on the element', () {
      expect(_labels('scrap s1\n  line section -direction |'), <String>[
        'begin',
        'both',
        'end',
        'none',
      ]);
      expect(_labels('scrap s1\n  line wall -outline |'), <String>[
        'in',
        'none',
        'out',
      ]);
      expect(_labels('scrap s1\n  point 1 2 label -place |'), <String>[
        'bottom',
        'default',
        'top',
      ]);
      expect(_labels('scrap s1 -projection |'), <String>[
        'elevation',
        'extended',
        'none',
        'plan',
      ]);
      expect(
        _labels('scrap s1\n  point 1 2 station -subtype |').toSet(),
        <String>{'fixed', 'natural', 'painted', 'temporary'},
      );
      expect(_complete('scrap s1\n  point 1 2 station -name |'), isNull);
    });

    test('encoding', () {
      expect(_labels('encoding |'), contains('utf-8'));
    });
  });

  group('text details', () {
    test('a CRLF text keeps the CR out of the word', () {
      final THTextCompletionResult result = _complete(
        'scrap s1\r\n  po|\r\nendscrap\r\n',
        isExplicit: false,
      )!;

      expect(result.replaceRange, const TextRange(start: 12, end: 14));
      expect(result.items.first.label, 'point');
      expect(
        _labels('scrap s1\r\n  line wall\r\n    0 0\r\n    en|\r\n').first,
        'endline',
      );
    });

    test('a typed word opens the list by itself', () {
      expect(_complete('scrap s1\n  po|', isExplicit: false), isNotNull);
      expect(_complete('scrap s1\n  |', isExplicit: false), isNull);
    });
  });

  group('the parser reads what is suggested', () {
    final Set<THCommandOptionType> seen = <THCommandOptionType>{};
    int idCount = 0;

    /// `-option value` for each option suggested at [prefix], with the first
    /// suggested value or a sample.
    String optionsOf(String prefix, {String pointType = ''}) {
      final StringBuffer line = StringBuffer();

      for (final String option in _labels('$prefix -|')) {
        final String spelling = option.substring(1);
        final List<String> values = _labels('$prefix $option |');
        String value;

        if (values.isNotEmpty) {
          value = values.first;
        } else if ((spelling == 'value') &&
            _pointValueSamples.containsKey(pointType)) {
          value = _pointValueSamples[pointType]!;
        } else {
          value = _freeValueSamples[spelling]!;
        }

        if (spelling == 'id') {
          value = '$value${idCount++}';
        }

        line.write(' $option $value');
      }

      return line.toString();
    }

    /// The spellings of the options [element] holds after parsing, checking
    /// each against [THCommandOptionType.thName].
    Set<String> parsedSpellings(THHasOptionsMixin element) {
      final Set<String> spellings = <String>{};

      for (final THCommandOption option in element.optionsMap.values) {
        expect(
          option.type,
          isNot(THCommandOptionType.unrecognizedCommandOption),
        );
        expect(option.typeToFile(), option.type.thName);
        spellings.add(option.type.thName);
        seen.add(option.type);
      }

      if (element.attrOptionsMap.isNotEmpty) {
        spellings.add('attr');
        seen.add(THCommandOptionType.attr);
      }

      return spellings;
    }

    Future<TH2File> parse(String contents) async {
      mpLocator.mpGeneralController.reset();

      final (TH2File file, bool isSuccessful, List<String> errors) =
          await TH2FileParser().parse('t4092.th2', contents: contents);

      expect(errors, isEmpty, reason: contents);
      expect(isSuccessful, isTrue, reason: contents);

      return file;
    }

    Set<String> expectedSpellings(String options) {
      return RegExp(r'(?:^| )-([a-z-]+) ')
          .allMatches(options)
          .map((Match match) => match[1]!)
          .toSet();
    }

    test('every scrap option', () async {
      final String options = optionsOf('scrap s1');
      final TH2File file = await parse('scrap s1$options\nendscrap\n');
      final THScrap scrap = file.elements.values.whereType<THScrap>().single;

      expect(parsedSpellings(scrap), expectedSpellings(options));
    });

    test('every point type with its options', () async {
      for (final String type in _labels('scrap s1\n  point 1 2 |')) {
        final String options = optionsOf(
          'scrap s1\n  point 1 2 $type',
          pointType: type,
        );
        final TH2File file = await parse(
          'scrap s1\n  point 1 2 $type$options\nendscrap\n',
        );
        final THPoint point = file.elements.values.whereType<THPoint>().single;

        expect(point.pointType.toFileString(), type);
        expect(
          parsedSpellings(point),
          expectedSpellings(options),
          reason: type,
        );
      }
    });

    test('every line type with its options and line point options', () async {
      for (final String type in _labels('scrap s1\n  line |')) {
        final String options = optionsOf('scrap s1\n  line $type');
        final String block =
            'scrap s1\n  line $type$options\n    0 0\n    10 10\n';
        final StringBuffer pointOptions = StringBuffer();
        final Set<String> pointSpellings = <String>{};

        for (final String option in _labels('$block    |')) {
          if (option == 'endline') {
            continue;
          }

          final List<String> values = _labels('$block    $option |');

          /// Other values of `direction` and `gradient` set the line's own
          /// option.
          final String value = values.isEmpty
              ? _freeValueSamples[option]!
              : (values.contains('point') ? 'point' : values.first);

          pointSpellings.add(option);
          pointOptions.write('    $option $value\n');
        }

        final TH2File file = await parse(
          '$block$pointOptions    20 20\n  endline\nendscrap\n',
        );
        final THLine line = file.elements.values.whereType<THLine>().single;
        final Set<String> segmentSpellings = <String>{
          for (final THLineSegment segment
              in file.elements.values.whereType<THLineSegment>())
            ...parsedSpellings(segment),
        };

        expect(line.lineType.toFileString(), type);
        expect(parsedSpellings(line), expectedSpellings(options), reason: type);
        expect(segmentSpellings, pointSpellings, reason: type);
      }
    });

    test('every area type with its options', () async {
      for (final String type in _labels('scrap s1\n  area |')) {
        final String options = optionsOf('scrap s1\n  area $type');
        final TH2File file = await parse(
          'scrap s1\n  line border -id b1\n    0 0\n    10 10\n  endline\n'
          '  area $type$options\n    b1\n  endarea\nendscrap\n',
        );
        final THArea area = file.elements.values.whereType<THArea>().single;

        expect(area.areaType.toFileString(), type);
        expect(parsedSpellings(area), expectedSpellings(options), reason: type);
      }
    });

    test('a line point gradient reads none, center and point', () async {
      for (final String value in <String>['none', 'center', 'point']) {
        final TH2File file = await parse(
          'scrap s1\n  line contour\n    0 0\n    10 10\n'
          '    gradient $value\n    20 20\n  endline\nendscrap\n',
        );

        /// `point` goes on the line point, the others on the line.
        expect(
          file.elements.values.whereType<THHasOptionsMixin>().any(
            (THHasOptionsMixin element) =>
                element.hasOption(THCommandOptionType.linePointGradient),
          ),
          isTrue,
          reason: value,
        );
      }
    });

    test('every option type was suggested and read', () {
      expect(seen, <THCommandOptionType>{
        for (final THCommandOptionType type in THCommandOptionType.values)
          if (type != THCommandOptionType.unrecognizedCommandOption) type,
      });
    });
  });
}
