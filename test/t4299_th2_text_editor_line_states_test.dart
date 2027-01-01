// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_editor_line_states.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// A drawing with [lineCount] lines, in blocks of 50.
String _drawing(int lineCount) {
  final StringBuffer buffer = StringBuffer('encoding utf-8\nscrap s1\n');

  for (int line = 0; line < lineCount; line += 50) {
    buffer.write('  line wall -id w$line\n');
    for (int point = 0; point < 48; point++) {
      buffer.write('    $point.5 -$line 3 4 5 6\n');
    }
    buffer.write('  endline\n');
  }
  buffer.write('endscrap\n');

  return buffer.toString();
}

List<int> _lineStartsOf(String text) => <int>[
  0,
  for (int offset = 0; offset < text.length; offset++)
    if (text[offset] == '\n') offset + 1,
];

List<THTextEditorToken> _overlapping(
  List<THTextEditorToken> tokens,
  int start,
  int end,
) => tokens
    .where(
      (THTextEditorToken token) => (token.start < end) && (token.end > start),
    )
    .toList();

/// The tokens from [start] to [end] are those of a scan of the whole text.
void _expectTokensAsWhole(
  TH2TextEditorLineStates states,
  List<THTextEditorToken> allTokens,
  int start,
  int end, {
  required String reason,
}) {
  expect(
    _overlapping(states.tokensIn(start, end), start, end),
    _overlapping(allTokens, start, end),
    reason: reason,
  );
}

List<THTextEditorToken> _allTokensOf(String text) =>
    tokenizeTherionText(text, language: THTextEditorLanguage.th2);

/// How many logical lines are read for the edit of [text] to [newText].
int _linesReadBy(String text, String newText) {
  final TH2TextEditorLineStates states = TH2TextEditorLineStates.of(text);

  TH2TextEditorLineStates.scannedLineCount = 0;

  final TH2TextEditorLineStates newStates = states.afterEdit(newText);
  final int scannedLineCount = TH2TextEditorLineStates.scannedLineCount;

  _expectTokensAsWhole(
    newStates,
    _allTokensOf(newText),
    0,
    newText.length,
    reason: 'after the edit',
  );

  return scannedLineCount;
}

void main() {
  THTestAux.ensureTestEnvironment();

  setUp(() {
    MPLocator().appLocalizations = AppLocalizationsEn();
  });

  test('any lines get the tokens a scan of the whole text gives them', () {
    const String text =
        '\n'
        'encoding utf-8\r\n'
        '##XTHERION## xth_me_area_adjust 0 0 1 1\n'
        'scrap s1 -scale [0 0 \\\n'
        '  1 1 m]\n'
        'comment # why\n'
        '  line wall\n'
        'endcomment\n'
        '  line wall -id w \\\n'
        '    -close on\n'
        '    smooth off\n'
        '  endline\n'
        '  smooth off\n'
        'endscrap';
    final TH2TextEditorLineStates states = TH2TextEditorLineStates.of(text);
    final List<THTextEditorToken> allTokens = _allTokensOf(text);
    final List<int> boundaries = <int>[..._lineStartsOf(text), text.length];

    for (final int start in boundaries) {
      for (final int end in boundaries) {
        if (start <= end) {
          _expectTokensAsWhole(
            states,
            allTokens,
            start,
            end,
            reason: '$start to $end',
          );
        }
      }
    }
  });

  test('after each of many edits, the tokens are those of a whole scan', () {
    const List<String> pieces = <String>[
      '',
      'a',
      ' ',
      '\n',
      '\r\n',
      '\\\n',
      '\\',
      '\ncomment\n',
      '\nendcomment\n',
      '\nscrap s\n',
      '\nendscrap\n',
      '\nline wall\n',
      '\nendline\n',
      '\narea water\n',
      '\nendarea\n',
      '\nsmooth off\n',
      '\nencoding utf-8\n',
      '\n##XTHERION## a b\n',
      '# x',
      '"',
      '[1 2',
      '😀',
      'line wall\n  1 2\n  smooth off\nendline\n',
    ];

    for (int seed = 0; seed < 20; seed++) {
      final math.Random random = math.Random(seed);
      String text = (seed.isEven) ? '' : _drawing(100);
      TH2TextEditorLineStates states = TH2TextEditorLineStates.of(text);

      for (int step = 0; step < 150; step++) {
        final int start = random.nextInt(text.length + 1);
        final int removed = random.nextBool()
            ? 0
            : random.nextInt(math.min(60, text.length - start) + 1);

        text = text.replaceRange(
          start,
          start + removed,
          pieces[random.nextInt(pieces.length)],
        );
        states = states.afterEdit(text);

        final String reason = 'seed $seed, step $step';
        final List<THTextEditorToken> allTokens = _allTokensOf(text);
        final List<int> lineStarts = _lineStartsOf(text);
        final int line = random.nextInt(lineStarts.length);
        final int endLine = line + random.nextInt(lineStarts.length - line);

        _expectTokensAsWhole(states, allTokens, 0, text.length, reason: reason);
        _expectTokensAsWhole(
          states,
          allTokens,
          lineStarts[line],
          lineStarts[endLine],
          reason: reason,
        );
      }
    }
  });

  group('a key reads only the lines it can change:', () {
    final String text = _drawing(5000);
    final int middle = text.indexOf('\n', text.length ~/ 2);

    test('a character', () {
      expect(_linesReadBy(text, text.replaceRange(middle, middle, '1')), 1);
    });

    test('a line break, and its removal', () {
      final String longer = text.replaceRange(middle, middle, '\n');

      expect(_linesReadBy(text, longer), lessThanOrEqualTo(2));
      expect(_linesReadBy(longer, text), lessThanOrEqualTo(2));
    });

    test('a whole block', () {
      final int offset = text.indexOf('  line wall', middle);

      expect(
        _linesReadBy(
          text,
          text.replaceRange(
            offset,
            offset,
            '  line wall\n    1 2\n  endline\n',
          ),
        ),
        lessThanOrEqualTo(4),
      );
    });

    test('a block opened and not closed, up to the end of its scrap', () {
      final String first = text.replaceRange(middle, middle, '\nline wall');

      expect(_linesReadBy(text, first), greaterThan(1000));

      /// The next keys in it read only their lines again.
      final int offset = middle + '\nline wall'.length;

      expect(_linesReadBy(first, first.replaceRange(offset, offset, ' ')), 1);
    });
  });

  test('a new session forgets the lines of the one before', () {
    final TH2TextEditController controller = th2TextEditControllerWithSession(
      TH2TextEditFakeOwner(),
      'comment\na\n',
    );

    expect(controller.tokensIn(8, 10).last.type, THTextEditorTokenType.comment);

    controller.endSession();
    expect(controller.tokensIn(0, 0), isEmpty);
    controller.dispose();
  });
}
