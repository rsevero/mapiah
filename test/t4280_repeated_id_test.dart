// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_problem.dart';

import 'th2_text_line_map_test_aux.dart';
import 'th_test_aux.dart';

const MPSettingID _setting = MPSettingID.TH2Edit_KeepJunkLines;

/// Elements with the ID `a`, by name. Mapiah takes the short lines and the
/// area without a border out of the drawing.
const Map<String, String> _elements = <String, String>{
  'a point': '  point 1 1 station -id a\n',
  'a line': '  line wall -id a\n    0 0\n    9 9\n  endline\n',
  'a short line': '  line wall -id a\n    5 5\n  endline\n',
  'a short line with its ID below':
      '  line wall\n    5 5\n    id a\n  endline\n',
  'an area without a border': '  area clay -id a\n  endarea\n',
  'a scrap': 'endscrap\nscrap a\n',
};

/// A file that repeats an ID is reported as a broken one, whatever has the ID:
/// reading it doesn't throw.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(_setting);
    mpLocator.mpGeneralController.reset();
  });

  /// Reads a scrap with [scrapText] and expects an error for [thID].
  Future<void> expectReported(String scrapText, {String thID = 'a'}) async {
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      'encoding utf-8\nscrap s1\n${scrapText}endscrap\n',
    );

    expect(parsed.isSuccessful, isFalse);
    expect(parsed.parser.problems.single.kind, TH2FileProblemKind.repeatedID);
    expect(parsed.parser.problems.single.detail, contains("'$thID'"));
  }

  for (final bool keeps in <bool>[false, true]) {
    final String mode = keeps ? 'kept' : 'deleted';

    for (final MapEntry<String, String> first in _elements.entries) {
      for (final MapEntry<String, String> second in _elements.entries) {
        test('${first.key}, then ${second.key}, junk lines $mode', () async {
          mpLocator.mpSettingsController.setBool(_setting, keeps);
          await expectReported('${first.value}${second.value}');
        });
      }
    }

    test('an ID Mapiah rewrites, junk lines $mode', () async {
      mpLocator.mpSettingsController.setBool(_setting, keeps);
      await expectReported(
        '  line wall -id b@1\n    0 0\n    9 9\n  endline\n'
        '  line wall -id b@1\n    5 5\n  endline\n',
        thID: 'b_1',
      );
    });

    test('two IDs in a short line, junk lines $mode', () async {
      mpLocator.mpSettingsController.setBool(_setting, keeps);

      final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
        'encoding utf-8\nscrap s1\n'
        '  line wall -id a\n    5 5\n    id b\n  endline\n'
        'endscrap\n',
      );

      expect(parsed.isSuccessful, isFalse);
      expect(parsed.file.hasElementByTHID('b'), isFalse);
    });
  }
}
