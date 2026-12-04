// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

/// The `.th2` grammar accepts the values of multiple-choice options in any
/// case, so building the option from a value not in lowercase must not
/// fail: `-align TOP` made the whole file fail to load.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  Future<(TH2File, bool, List<String>)> parse(String content) async {
    mpLocator.mpGeneralController.reset();

    return TH2FileParser().parse(
      '/tmp/t4008.th2',
      fileBytes: utf8.encode('encoding UTF-8\n$content'),
    );
  }

  /// Each element's options, as `type=value` texts, in element order.
  List<String> optionsOf(TH2File file) {
    final List<String> options = <String>[];

    for (final THElement element in file.elements.values) {
      if (element is THHasOptionsMixin) {
        for (final MapEntry<dynamic, dynamic> entry
            in element.optionsMap.entries) {
          options.add('${entry.key}=${entry.value.specToFile()}');
        }
      }
    }

    return options;
  }

  const Map<String, String> contents = <String, String>{
    'scrap': 'scrap s1 -flip horizontal -walls on\nendscrap\n',
    'point':
        'scrap s1\n'
        '  point 1 2 label -text "a" -align top -place top -clip on '
        '-visibility off\n'
        'endscrap\n',
    'line':
        'scrap s1\n'
        '  line wall -close on -outline in -reverse on -anchors on '
        '-rebelays on\n'
        '    1 1\n'
        '    2 2\n'
        '  endline\n'
        'endscrap\n',
    'arrow': 'scrap s1\n  line arrow -head end\n    1 1\n    2 2\n  endline\nendscrap\n',
    'slope': 'scrap s1\n  line slope -border on\n    1 1\n    2 2\n  endline\nendscrap\n',
    'line points':
        'scrap s1\n'
        '  line wall\n'
        '    1 1\n'
        '    smooth on\n'
        '    adjust horizontal\n'
        '    direction begin\n'
        '    direction point\n'
        '    2 2\n'
        '  endline\n'
        'endscrap\n',
  };

  /// [content] with the values of its multiple-choice options in uppercase.
  String uppercaseValues(String content) => content
      .replaceAllMapped(
        RegExp(
          r'\b(horizontal|on|off|top|in|end|center|begin)\b(?=\s|$)',
          multiLine: true,
        ),
        (Match match) => match[1]!.toUpperCase(),
      )
      .replaceAll('direction point', 'direction POINT');

  group('multiple-choice option values not in lowercase', () {
    for (final MapEntry<String, String> entry in contents.entries) {
      test('are read as in lowercase: ${entry.key}', () async {
        final (TH2File lowercaseFile, bool lowercaseOk, List<String> errors) =
            await parse(entry.value);

        expect(lowercaseOk, isTrue, reason: errors.join('\n'));

        final List<String> lowercaseOptions = optionsOf(lowercaseFile);
        final String uppercaseContent = uppercaseValues(entry.value);

        expect(uppercaseContent, isNot(entry.value));

        final (TH2File uppercaseFile, bool uppercaseOk, List<String> upErrors) =
            await parse(uppercaseContent);

        expect(uppercaseOk, isTrue, reason: upErrors.join('\n'));
        expect(optionsOf(uppercaseFile), lowercaseOptions);
      });
    }
  });
}
