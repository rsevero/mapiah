// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

import 'th_test_aux.dart';

/// Therion reads every number in a `.th2` file with strtod, which also
/// takes numbers without a digit before or after the decimal separator
/// (`.5`, `5.`) and with an exponent (`1e3`, `1.5E-2`). Mapiah must read
/// them wherever it reads a number, and write them back without losing
/// their value.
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
      '/tmp/t4010.th2',
      fileBytes: utf8.encode('encoding UTF-8\n$content'),
    );
  }

  /// Each case: the file's lines after `encoding`, as read and as written.
  const Map<String, (String, String)> cases = <String, (String, String)>{
    'point coordinates': (
      'scrap s\npoint .5 5. station\nendscrap\n',
      'scrap s\n  point 0.5 5 station\nendscrap\n',
    ),
    'point coordinates with exponents': (
      'scrap s\npoint 1e1 -2.5E-1 station\nendscrap\n',
      'scrap s\n  point 10 -0.25 station\nendscrap\n',
    ),
    'line points and control points': (
      'scrap s\nline wall\n  1e1 .5\n  .5 1. 1.5e0 2. 3e0 4.\nendline\n'
          'endscrap\n',
      'scrap s\n  line wall\n    10 0.5\n    0.5 1 1.5 2 3 4\n  endline\n'
          'endscrap\n',
    ),
    'point -orientation and -scale': (
      'scrap s\npoint 1 2 label -orientation 1.5e1 -scale 2. -text a\n'
          'endscrap\n',
      'scrap s\n  point 1 2 label -orientation 15 -scale 2 -text a\n'
          'endscrap\n',
    ),
    'point -dist': (
      'scrap s\npoint 1 2 extra -dist [.5 m]\nendscrap\n',
      'scrap s\n  point 1 2 extra -dist [ 0.5 m ]\nendscrap\n',
    ),
    'point -explored': (
      'scrap s\npoint 1 2 continuation -explored 1e1\nendscrap\n',
      'scrap s\n  point 1 2 continuation -explored 10\nendscrap\n',
    ),
    'point altitude -value': (
      'scrap s\npoint 1 2 altitude -value [fix 1e2 m]\nendscrap\n',
      'scrap s\n  point 1 2 altitude -value [ fix 100 m ]\nendscrap\n',
    ),
    'point height -value': (
      'scrap s\npoint 1 2 height -value [.5? m]\nendscrap\n',
      'scrap s\n  point 1 2 height -value [ 0.5? m ]\nendscrap\n',
    ),
    'point passage-height -value': (
      'scrap s\npoint 1 2 passage-height -value [+.5 -1e0 m]\nendscrap\n',
      'scrap s\n  point 1 2 passage-height -value [ +0.5 -1 m ]\nendscrap\n',
    ),
    'point dimensions -value': (
      'scrap s\npoint 1 2 dimensions -value [.5 1. m]\nendscrap\n',
      'scrap s\n  point 1 2 dimensions -value [ 0.5 1 m ]\nendscrap\n',
    ),
    'line -height': (
      'scrap s\nline pit -height .5\n  1 2\n  3 4\nendline\nendscrap\n',
      'scrap s\n  line pit -height 0.5\n    1 2\n    3 4\n  endline\n'
          'endscrap\n',
    ),
    'line point l-size and altitude': (
      'scrap s\nline slope\n  1 2\n  l-size .5\n  3 4\nendline\n'
          'line wall\n  1 2\n  altitude [fix .5]\n  3 4\nendline\n'
          'endscrap\n',
      'scrap s\n  line slope\n    1 2\n      l-size 0.5\n    3 4\n'
          '  endline\n  line wall\n    1 2\n      altitude [ fix 0.5 ]\n'
          '    3 4\n  endline\nendscrap\n',
    ),
    'scrap -scale and -projection': (
      'scrap s -projection [elevation 1.5e1 deg] '
          '-scale [0 0 1e2 0 0 0 .5e1 0 m]\nendscrap\n',
      'scrap s -projection [ elevation 15 deg ] '
          '-scale [ 0 0 100 0 0 0 5 0 m ]\nendscrap\n',
    ),
  };

  group('reads and writes back numbers in strtod forms', () {
    for (final MapEntry<String, (String, String)> entry in cases.entries) {
      test(entry.key, () async {
        final (TH2File file, bool isSuccessful, List<String> errors) =
            await parse(entry.value.$1);

        expect(isSuccessful, true, reason: errors.join('\n'));
        expect(
          TH2FileWriter().serialize(file),
          'encoding UTF-8\n${entry.value.$2}',
        );
      });
    }
  });

  group('still rejects what strtod does not read', () {
    const Map<String, String> failures = <String, String>{
      'a lone decimal separator in a coordinate': 'point . 5 station',
      'an exponent without digits': 'point 1e 5 station',
      'a doubled decimal separator': 'point 1..5 5 station',
    };

    for (final MapEntry<String, String> entry in failures.entries) {
      test(entry.key, () async {
        final (TH2File _, bool isSuccessful, List<String> _) = await parse(
          'scrap s\n${entry.value}\nendscrap\n',
        );

        expect(isSuccessful, false);
      });
    }
  });
}
