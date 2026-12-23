// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Parsing from text leaves the file with the platform's line ending, so it
  /// gets the one of these texts, for the rewritten lines on Windows.
  Future<(TH2File, bool, List<String>)> parse(String contents) async {
    final (TH2File, bool, List<String>) result = await TH2FileParser().parse(
      'quoted.th2',
      contents: contents,
    );

    result.$1.lineEnding = mpUnixLineBreak;

    return result;
  }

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
    'area water\n  "a1"\nendarea\n${lineBlock('line wall -id a1')}':
        'area water\n  a1\nendarea\n${lineBlock('line wall -id a1')}',
    lineBlock('line wall', options: '  "smooth" "off"\n'): lineBlock(
      'line wall',
      options: '  smooth off\n',
    ),
    'line wall\n  "0" "0"\n  1 "1" "2" 2 3 3\nendline':
        'line wall\n  0 0\n  1 1 2 2 3 3\nendline',
    'point "1" "-2" station': 'point 1 -2 station',
    'point 1 1 station -name "a:b" -clip "off"':
        'point 1 1 station -name "a:b" -clip off',
    'point 1 1 station -name "é1" -clip "off"':
        'point 1 1 station -name "é1" -clip off',
    'point 1 1 extra -from "é1" -clip "off"':
        'point 1 1 extra -from "é1" -clip off',
    'point 1 1 label -text [a [b] "c"] -align "r"':
        'point 1 1 label -text [a [b] "c"] -align r',
    'point 1 1 label "-align" r': 'point 1 1 label -align r',
    'point 1 1 label -id a1 "-align" "r"': 'point 1 1 label -id a1 -align r',
    'point 1 1 extra -dist "10 m"': 'point 1 1 extra -dist [10 m]',
    'point 1 1 continuation -explored "10 m"':
        'point 1 1 continuation -explored [10 m]',
    'point 1 1 continuation -explored "10m"':
        'point 1 1 continuation -explored 10m',
    'point 1 1 continuation -explored "-"':
        'point 1 1 continuation -explored -',
    'point 1 1 section -context "point" "wall"':
        'point 1 1 section -context point wall',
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

    /// Mapiah joins these options to the `area` line, with or without quotes.
    for (final String option in <String>[
      'clip "off"',
      'visibility "off"',
      'place "top"',
      'id "x1"',
      '"clip" "off"',
    ]) {
      test('reads $option inside an area', () async {
        String area(String areaOption) => inScrap(
          '${lineBlock('line wall -id a1')}\n'
          'area water\n  $areaOption\n  a1\nendarea',
        );
        final (TH2File file, bool isSuccessful, List<String> errors) =
            await parse(area(option));
        final (TH2File unquotedFile, _, _) = await parse(
          area(option.replaceAll('"', '')),
        );

        expect(errors, isEmpty);
        expect(isSuccessful, isTrue);
        expect(rewritten(file), rewritten(unquotedFile));
      });
    }

    /// Scrap options with quotes, and the same ones without them.
    const Map<String, String> scrapOptions = <String, String>{
      '-projection "plan" -walls "on"': '-projection plan -walls on',
      '-projection "elevation 10 deg"': '-projection [elevation 10 deg]',
      '-scale "1 10 m"': '-scale [1 10 m]',
      '-scale "10"': '-scale 10',
      '-flip "horizontal" -cs "UTM33N"': '-flip horizontal -cs UTM33N',
      '-author "2020.01.02" "A B"': '-author 2020.01.02 "A B"',
    };

    for (final MapEntry<String, String> option in scrapOptions.entries) {
      test('reads scrap "s1" ${option.key}', () async {
        final (TH2File file, bool isSuccessful, List<String> errors) =
            await parse('encoding utf-8\nscrap "s1" ${option.key}\nendscrap\n');

        expect(errors, isEmpty);
        expect(isSuccessful, isTrue);

        final (TH2File unquotedFile, _, _) = await parse(
          'encoding utf-8\nscrap s1 ${option.value}\nendscrap\n',
        );

        expect(rewritten(file), rewritten(unquotedFile));
      });
    }

    test('still refuses a wrong value', () async {
      for (final String body in <String>[
        lineBlock('line wall -close "maybe"'),
        'point 1 1 label -text "a b" -align "nowhere"',
        lineBlock('line wall -id "a b"'),
      ]) {
        final (_, bool isSuccessful, List<String> errors) = await parse(
          inScrap(body),
        );

        expect(isSuccessful, isFalse, reason: body);
        expect(errors, hasLength(1), reason: body);
      }
    });
  });

  test('refuses a quote that only closes the name of an option', () async {
    final (_, bool isSuccessful, _) = await parse(
      inScrap('point 1 1 label -align" r'),
    );

    expect(isSuccessful, isFalse);
  });

  test('keeps a comment after an ID or a reference out of it', () async {
    const String contents =
        'encoding UTF-8\n'
        'scrap s1 # a b\n'
        '  point 1 1 station -name A2 # a b\n'
        '  point 1 1 extra -from "A2" # a b\n'
        '  line wall -id a1 # a b\n'
        '    0 0\n'
        '    5 5\n'
        '  endline\n'
        '  area water\n'
        '    a1 # a b\n'
        '  endarea\n'
        'endscrap\n';
    final (TH2File file, bool isSuccessful, List<String> errors) = await parse(
      contents,
    );

    expect(errors, isEmpty);
    expect(isSuccessful, isTrue);
    expect(
      TH2FileWriter().serialize(file, useOriginalRepresentation: true),
      contents,
    );
    expect(rewritten(file).trim(), contents.replaceAll('"', '').trim());
  });

  test('normalizes an unquoted reference with other characters', () async {
    for (final String option in <String>['-name', '-from']) {
      final String type = (option == '-name') ? 'station' : 'extra';
      final (TH2File file, bool isSuccessful, List<String> errors) =
          await parse(inScrap('point 1 1 $type $option a:b'));

      expect(errors, isEmpty);
      expect(isSuccessful, isTrue);
      expect(
        TH2FileWriter().serialize(file, useOriginalRepresentation: true),
        inScrap('  point 1 1 $type $option a_b'),
      );
    }
  });
}
