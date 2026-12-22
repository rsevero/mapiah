// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_text_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

/// Lines Mapiah reads differently from Therion, but accepts, are warned
/// about: Therion's `thsplit_args` starts a comment only at a `#` that
/// begins a word, outside quotes and brackets.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  Future<TH2File> parseScrap(String scrapContent) async {
    mpLocator.mpGeneralController.reset();

    final (
      TH2File file,
      bool isSuccessful,
      List<String> errors,
    ) = await TH2FileParser().parse(
      '/tmp/t4003.th2',
      fileBytes: utf8.encode(
        'encoding UTF-8\nscrap s1\n${scrapContent}endscrap\n',
      ),
    );

    expect(isSuccessful, isTrue, reason: errors.join('\n'));

    return file;
  }

  Future<List<TH2FileWarning>> warningsOf(String scrapContent) async {
    return TH2FileWarningAux.warningsOf(await parseScrap(scrapContent));
  }

  group('comment start', () {
    test('a # inside a word starts no comment in Therion', () async {
      final TH2File file = await parseScrap('  point 1 2 station#x\n');
      final List<TH2FileWarning> warnings = TH2FileWarningAux.warningsOf(file);

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.commentStart);
      expect(warnings.single.mpID, file.getPoints().single.mpID);
      expect(warnings.single.sourceLine, 'point 1 2 station#x');
    });

    test('a # starting an option value starts a comment in Therion', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 label -text #b\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.commentStart);
      expect(warnings.single.sourceLine, 'point 1 2 label -text #b');
    });

    test('a comment both read alike is no warning', () async {
      expect(
        await warningsOf(
          '  point 1 2 station # a note\n'
          '  point 3 4 station #note\n'
          '  point 5 6 label -text a # c\n'
          '  point 7 8 label -text "a # b"\n'
          '  point 9 9 label -text [a # b]\n'
          '  point 1 1 label -text a#b\n'
          '  # a full-line comment\n'
          '  line wall # wall\n'
          '    1 1\n'
          '    2 2 # last\n'
          '  endline # end\n',
        ),
        isEmpty,
      );
    });

    test('a comment Mapiah moves from a line option is no warning', () async {
      expect(
        await warningsOf(
          '  line slope\n'
          '    355.0 1065.0 # on data\n'
          '    450.0 600.0 589.72 521.11 650.0 600.0\n'
          '  border on # moved to the data line above\n'
          '    291.0 499.0\n'
          '  endline\n',
        ),
        isEmpty,
      );
    });

    test('a line Therion reads whole as a comment is no warning', () async {
      mpLocator.mpGeneralController.reset();

      final (
        TH2File file,
        bool isSuccessful,
        List<String> errors,
      ) = await TH2FileParser().parse(
        THTestAux.testPath('2026-04-07-001-mapiah_image_insert_only.th2'),
      );

      expect(isSuccessful, isTrue, reason: errors.join('\n'));
      expect(TH2FileWarningAux.warningsOf(file), isEmpty);
    });

    test('a continued line is read as one', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 label \\\n'
        '    -text #b\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.commentStart);
    });
  });

  // Therion matches command words and option names with thmatch_token,
  // which is case-sensitive; Mapiah reads them in any case.
  // Therion matches the values of multiple-choice options with
  // thmatch_token too; Mapiah reads them in any case.
  group('value case', () {
    test('a choice value not in lowercase is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 label -text "a" -align TOP\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.valueCase);
    });

    test('a line option value on its own line is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  line wall -close ON\n'
        '    1 1\n'
        '    smooth OFF\n'
        '    2 2\n'
        '  endline\n',
      );

      expect(
        warnings.map((TH2FileWarning warning) => warning.sourceLine),
        unorderedEquals(<String>['line wall -close ON', 'smooth OFF']),
      );
      expect(
        warnings.every(
          (TH2FileWarning warning) =>
              warning.kind == TH2FileWarningKind.valueCase,
        ),
        isTrue,
      );
    });

    test('lowercase values and other options are no warning', () async {
      expect(
        await warningsOf(
          '  point 1 2 label -text "TOP" -align top -id P1\n'
          '  point 3 4 station -name A1 -visibility off\n',
        ),
        isEmpty,
      );
    });

    test('has a localized message', () {
      expect(
        TH2FileWarningTextAux.userMessage(
          TH2FileWarningKind.valueCase,
          AppLocalizationsEn(),
        ),
        AppLocalizationsEn().th2FileWarningValueCase,
      );
    });
  });

  group('name case', () {
    test('a command word not in lowercase is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  POINT 1 2 station\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.nameCase);
      expect(warnings.single.sourceLine, 'POINT 1 2 station');
    });

    test('an option name not in lowercase is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 label -Text "A b"\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.nameCase);
    });

    test(
      'line options and block ends not in lowercase are warned about',
      () async {
        final List<TH2FileWarning> warnings = await warningsOf(
          '  line wall\n'
          '    1 1\n'
          '    Smooth off\n'
          '    2 2\n'
          '  ENDLINE\n',
        );

        expect(
          warnings.map((TH2FileWarning warning) => warning.sourceLine),
          <String>['Smooth off', 'ENDLINE'],
        );
        expect(
          warnings.every(
            (TH2FileWarning warning) =>
                warning.kind == TH2FileWarningKind.nameCase,
          ),
          isTrue,
        );
      },
    );

    test('lowercase names, values and quoted text are no warning', () async {
      expect(
        await warningsOf(
          '  point 1 2 label -text "POINT -Text" -align top\n'
          '  point 3 4 station -name A1\n',
        ),
        isEmpty,
      );
    });

    test('has a localized message', () {
      expect(
        TH2FileWarningTextAux.userMessage(
          TH2FileWarningKind.nameCase,
          AppLocalizationsEn(),
        ),
        AppLocalizationsEn().th2FileWarningNameCase,
      );
    });
  });

  group('non-ASCII space', () {
    test(
      'a non-breaking space inside the command word is warned about',
      () async {
        final List<TH2FileWarning> warnings = await warningsOf(
          '  point\u00A01 2 station\n',
        );

        expect(warnings, hasLength(1));
        expect(warnings.single.kind, TH2FileWarningKind.nonAsciiSpace);
        expect(warnings.single.sourceLine, 'point\u00A01 2 station');
      },
    );

    test('another non-ASCII space between words is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 station -id\u2003p1\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.nonAsciiSpace);
    });

    test(
      'a non-ASCII space in a quoted value or a comment is no warning',
      () async {
        expect(
          await warningsOf(
            '  point 1 2 label -text "a\u00A0b"\n'
            '  point 3 4 label -text [a\u00A0b]\n'
            '  point 5 6 station # a\u00A0note\n',
          ),
          isEmpty,
        );
      },
    );
  });

  group('double quote in a name', () {
    test('a station name with a double quote is warned about', () async {
      final TH2File file = await parseScrap(
        '  point 1 2 station -name "c""d"\n',
      );
      final List<TH2FileWarning> warnings = TH2FileWarningAux.warningsOf(file);

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.quoteInName);
      expect(warnings.single.mpID, file.getPoints().single.mpID);
    });

    test('a scrap reference with a double quote is warned about', () async {
      final List<TH2FileWarning> warnings = await warningsOf(
        '  point 1 2 section -scrap "c""d"\n',
      );

      expect(warnings, hasLength(1));
      expect(warnings.single.kind, TH2FileWarningKind.quoteInName);
    });

    test('names without a double quote are no warning', () async {
      expect(
        await warningsOf(
          '  point 1 2 station -name "A1"\n'
          '  point 3 4 station -name A2@cave\n'
          '  point 5 6 section -scrap s2\n',
        ),
        isEmpty,
      );
    });

    test('a name Mapiah writes anew is warned about too', () async {
      final TH2File file = await parseScrap(
        '  point 1 2 station -name "c""d"\n',
      );
      final THPoint point = file.getPoints().single;
      final THPoint rewritten = point.copyWith(originalLineInTH2File: '');

      expect(
        TH2FileWarningAux.warningsOfElement(rewritten)
            .map((TH2FileWarning warning) => warning.kind),
        <TH2FileWarningKind>[TH2FileWarningKind.quoteInName],
      );
    });
  });

  group('text editor', () {
    test('text validation marks a line Therion reads differently', () async {
      mpLocator.mpGeneralController.reset();

      final TH2TextValidationResult result = await TH2TextValidator.validate(
        content:
            'encoding utf-8\n'
            'scrap s1\n'
            '  point 1 1 station\n'
            '  point 1 2 station#x\n'
            'endscrap\n',
        filename: '/tmp/t4003_never_opened.th2',
        th2FileMPID: -1000,
        lineEnding: mpUnixLineBreak,
      );

      expect(result.isValid, isTrue);

      final List<TH2TextDiagnostic> warnings = result.diagnostics
          .where(
            (TH2TextDiagnostic diagnostic) =>
                diagnostic.severity == TH2TextDiagnosticSeverity.warning,
          )
          .toList();

      expect(warnings, hasLength(1));
      expect(warnings.single.line, 3);
      expect(warnings.single.kind, TH2TextDiagnosticKind.therionWarning);
      expect(warnings.single.warningKind, TH2FileWarningKind.commentStart);
    });

    test('a warning is an editor warning with its message', () {
      final THTextEditorDiagnostic diagnostic = thTextEditorDiagnosticFromTH2(
        const TH2TextDiagnostic.warning(
          line: 3,
          warningKind: TH2FileWarningKind.commentStart,
        ),
        AppLocalizationsEn(),
      );

      expect(diagnostic.line, 3);
      expect(diagnostic.severity, THTextEditorDiagnosticSeverity.warning);
      expect(
        diagnostic.message,
        AppLocalizationsEn().th2FileWarningCommentStart,
      );
    });
  });
}
