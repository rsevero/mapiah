// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(TH2File, bool, List<String>)> parse(String contents) =>
      TH2FileParser().parse('quoted.th2', contents: contents);

  String inScrap(String body) =>
      'encoding utf-8\nscrap s1 -projection plan\n$body\nendscrap\n';

  String lineBlock(String opener, {String options = ''}) =>
      '$opener\n  0 0\n  5 5\n$options  10 10\nendline';

  String rewritten(TH2File file) =>
      TH2FileWriter().serialize(file, useOriginalRepresentation: false);

  /// Each body with quotes, and the same one without them.
  final Map<String, String> bodies = <String, String>{
    lineBlock('line wall -subtype "presumed"'): lineBlock(
      'line wall -subtype presumed',
    ),
    lineBlock('line wall -close "on"'): lineBlock('line wall -close on'),
    lineBlock('line wall -id "a1"'): lineBlock('line wall -id a1'),
    lineBlock('line wall -outline "out"'): lineBlock('line wall -outline out'),
    lineBlock('line wall -visibility "off"'): lineBlock(
      'line wall -visibility off',
    ),
    lineBlock('line "wall"'): lineBlock('line wall'),
    lineBlock('line section -direction "end"'): lineBlock(
      'line section -direction end',
    ),
    lineBlock('line wall', options: '  subtype "presumed"\n'): lineBlock(
      'line wall',
      options: '  subtype presumed\n',
    ),
    'point 1 1 "station" -name "1"': 'point 1 1 station -name 1',
    'point 1 1 label -text "a b" -align "r"':
        'point 1 1 label -text "a b" -align r',
    'point 1 1 u:x -scale "l"': 'point 1 1 u:x -scale l',
    'point 1 1 label -scale "xl"-text "a b"':
        'point 1 1 label -scale xl -text "a b"',
    'point 1 1 station -subtype "natural"':
        'point 1 1 station -subtype natural',
    'point 1 1 water-flow -orientation "185.2" -clip "off"':
        'point 1 1 water-flow -orientation 185.2 -clip off',
    'area "water" -clip "off"\n  a1\nendarea\n${lineBlock('line wall -id a1')}':
        'area water -clip off\n  a1\nendarea\n${lineBlock('line wall -id a1')}',
  };

  group('.th2 words in quotes they do not need', () {
    for (final MapEntry<String, String> body in bodies.entries) {
      test('reads ${body.key.split('\n').first}', () async {
        final String contents = inScrap(body.key);
        final (TH2File file, bool isSuccessful, List<String> errors) =
            await parse(contents);

        expect(errors, isEmpty);
        expect(isSuccessful, isTrue);
        expect(
          TH2FileWriter().serialize(file, useOriginalRepresentation: true),
          contents,
        );

        final String fromQuoted = rewritten(file);
        final (TH2File unquotedFile, _, _) = await parse(inScrap(body.value));

        expect(fromQuoted, rewritten(unquotedFile));
      });
    }

    test('reads a quoted scrap option', () async {
      final (_, bool isSuccessful, List<String> errors) = await parse(
        'encoding utf-8\nscrap "s1" -projection "plan" -walls "on"\nendscrap\n',
      );

      expect(errors, isEmpty);
      expect(isSuccessful, isTrue);
    });

    test('still refuses a wrong value', () async {
      for (final String body in <String>[
        lineBlock('line wall -close "maybe"'),
        'point 1 1 label -text "a b" -align "nowhere"',
      ]) {
        final (_, bool isSuccessful, List<String> errors) = await parse(
          inScrap(body),
        );

        expect(isSuccessful, isFalse, reason: body);
        expect(errors, hasLength(1), reason: body);
      }
    });
  });

  test('withoutNeedlessQuotes only changes the words that allow it', () {
    final Map<String, String> lines = <String, String>{
      'point 1 1 u:x -scale "l"': 'point 1 1 u:x -scale l',
      '"a"\t"-4.5"  "é1"': 'a\t-4.5  é1',
      '-text "a b" -align "r"': '-text "a b" -align r',
      '-text "" -align "r"': '-text "" -align r',
      '-text "-scale" x': '-text "-scale" x',
      '-text "say ""hi"" "l"" x"': '-text "say ""hi"" "l"" x"',
      '-text "#1" # see "this"': '-text "#1" # see "this"',
      '-scale ["l" "m"]': '-scale ["l" "m"]',
      '-text a"b" "open': '-text a"b" "open',
      '-scale "XL"-text "a b"': '-scale XL -text "a b"',
      '-text "a b"-scale "XL"': '-text "a b"-scale XL',
    };

    for (final MapEntry<String, String> line in lines.entries) {
      expect(GrammarUtils.withoutNeedlessQuotes(line.key), line.value);
    }
  });
}
