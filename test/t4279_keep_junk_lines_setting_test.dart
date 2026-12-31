// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'auxiliary/th2_text_test_session.dart';
import 'th2_text_apply_test_aux.dart';
import 'th2_text_line_map_test_aux.dart';
import 'th_test_aux.dart';

const MPSettingID _setting = MPSettingID.TH2Edit_KeepJunkLines;

/// Name, text of the scrap, and the same text without its junk lines.
const List<(String, String, String)> _cases = <(String, String, String)>[
  ('a line without points', '  line wall\n  endline\n', ''),
  ('a line with one point', '  line wall -id a\n    5 5\n  endline\n', ''),
  (
    'a line with one point, twice',
    '  line wall\n    5 5\n    5 5\n  endline\n',
    '',
  ),
  ('an area without a border', '  area clay\n  endarea\n', ''),
  (
    'a repeated line point',
    '  line wall\n    0 0\n    9 9\n    9 9\n    20 0\n  endline\n',
    '  line wall\n    0 0\n    9 9\n    20 0\n  endline\n',
  ),
  (
    'a repeated line point after a comment',
    '  line wall\n    0 0\n    9 9\n    # c\n    9 9\n  endline\n',
    '  line wall\n    0 0\n    9 9\n    # c\n  endline\n',
  ),
  (
    'a short line that borders two areas',
    '  line border -id short\n    5 5\n  endline\n'
        '  line border -id good -close on\n    0 0\n    20 0\n    20 20\n'
        '  endline\n'
        '  area water\n    short\n    good\n  endarea\n'
        '  area clay\n    short\n  endarea\n',
    '  line border -id good -close on\n    0 0\n    20 0\n    20 20\n'
        '  endline\n'
        '  area water\n    good\n  endarea\n',
  ),
];

String _fileOf(String scrapText) =>
    'encoding utf-8\nscrap s1\n${scrapText}endscrap\n';

/// The setting that chooses whether Mapiah keeps or deletes the junk lines of
/// a file: lines with fewer than two points, areas without a border and
/// repeated line points.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.resetBool(_setting);
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(_setting);
    mpLocator.mpGeneralController.reset();
  });

  String saved(TH2FileEditController controller) =>
      TH2TextLineMapTestAux.asSaved(controller.th2File);

  /// The information markers the text mode shows for [text].
  Future<List<TH2TextDiagnosticKind>> markersOf(String text) async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _fileOf(''),
    );
    final TH2TextValidationResult result =
        await TH2TextTestSession.of(controller).validationCache.validate(
          text,
          filename: controller.th2File.filename,
          th2FileMPID: controller.th2File.mpID,
          lineEnding: controller.th2File.lineEnding,
        );

    expect(result.isValid, isTrue, reason: result.diagnostics.join('\n'));

    return <TH2TextDiagnosticKind>[
      for (final TH2TextDiagnostic diagnostic in result.diagnostics)
        diagnostic.kind,
    ];
  }

  test('by default they are deleted', () {
    expect(
      mpLocator.mpSettingsController.getBoolWithDefault(_setting),
      isFalse,
    );
  });

  for (final (String name, String junk, String clean) in _cases) {
    for (final bool keeps in <bool>[false, true]) {
      test('$name: ${keeps ? 'kept' : 'deleted'}', () async {
        mpLocator.mpSettingsController.setBool(_setting, keeps);

        final String text = _fileOf(junk);
        final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
          text,
        );

        expect(parsed.isSuccessful, isTrue, reason: parsed.errors.join('\n'));
        expect(
          TH2TextLineMapTestAux.asSaved(parsed.file),
          keeps ? text : _fileOf(clean),
        );
        expect(
          parsed.file.elements.values.whereType<THUnrecognizedCommand>(),
          (keeps && !name.startsWith('a repeated')) ? isNotEmpty : isEmpty,
        );
        expect(await markersOf(text), keeps ? isEmpty : isNotEmpty);
      });
    }
  }

  test('the ID of a deleted line is free again, a kept one is not', () async {
    final String text = _fileOf('  line wall -id a\n    5 5\n  endline\n');

    for (final bool keeps in <bool>[false, true]) {
      mpLocator.mpSettingsController.setBool(_setting, keeps);

      final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(text);

      expect(parsed.file.isTHIDTaken('a'), keeps);
    }
  });

  test('changing it leaves an open file as it is', () async {
    final String text = _fileOf(_cases[1].$2);

    mpLocator.mpSettingsController.setBool(_setting, true);

    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      text,
    );

    mpLocator.mpSettingsController.setBool(_setting, false);
    expect(saved(controller), text);

    mpLocator.mpGeneralController.reset();
    expect(saved(await TH2TextApplyTestAux.load(text)), _fileOf(''));
  });
}
