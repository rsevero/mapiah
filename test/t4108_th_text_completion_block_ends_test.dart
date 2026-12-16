// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';

import 'th_test_aux.dart';

/// Block ends added when a block opener is inserted from the autocomplete
/// list, from `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 5.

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

/// [value]'s text with [_caret] at its caret.
String _withCaret(TextEditingValue value) {
  final int caret = value.selection.baseOffset;

  return value.text.replaceRange(caret, caret, _caret);
}

/// [textWithCaret] after inserting the suggestion [label], with block ends
/// on unless [addsBlockEnd] is false.
String _insert(
  String textWithCaret,
  String label, {
  THTextCompletionDialect dialect = THTextCompletionDialect.thData,
  bool addsBlockEnd = true,
  String lineEnding = '\n',
}) {
  final TextEditingValue value = _valueOf(textWithCaret);
  final THTextCompletionResult? result = THTextCompletionAux.complete(
    value: value,
    dialect: dialect,
    isExplicit: true,
  );

  expect(result, isNotNull, reason: 'no suggestions at "$textWithCaret"');

  final THTextCompletionItem item = result!.items.firstWhere(
    (THTextCompletionItem item) => item.label == label,
    orElse: () => fail('"$label" is not suggested at "$textWithCaret"'),
  );

  return _withCaret(
    THTextCompletionAux.apply(
      value,
      result,
      item,
      addsBlockEnd: addsBlockEnd,
      lineEnding: lineEnding,
    ),
  );
}

void main() {
  THTestAux.ensureTestEnvironment();

  group('.th openers', () {
    test('each top level opener gets its end below', () {
      for (final (String opener, String end) in <(String, String)>[
        ('survey', 'endsurvey'),
        ('map', 'endmap'),
        ('scrap', 'endscrap'),
      ]) {
        expect(
          _insert('${opener.substring(0, 3)}|', opener),
          '$opener |\n  \n$end',
          reason: opener,
        );
      }
    });

    test('a word that takes no arguments gets no space', () {
      expect(_insert('cent|', 'centreline'), 'centreline|\n  \nendcentreline');
      expect(_insert('surf|', 'surface'), 'surface|\n  \nendsurface');
    });

    test('an indented opener keeps its indentation', () {
      expect(
        _insert('survey a\n  cent|\nendsurvey', 'centreline'),
        'survey a\n  centreline|\n    \n  endcentreline\nendsurvey',
      );
    });

    test('line and area inside a scrap', () {
      expect(
        _insert('scrap s\n  li|\nendscrap', 'line'),
        'scrap s\n  line |\n    \n  endline\nendscrap',
      );
      expect(
        _insert('scrap s\n  ar|\nendscrap', 'area'),
        'scrap s\n  area |\n    \n  endarea\nendscrap',
      );
    });

    test('other words get no end', () {
      expect(_insert('inp|', 'input'), 'input |');
      expect(
        _insert('survey a\n  ends|', 'endsurvey'),
        'survey a\n  endsurvey|',
      );
    });
  });

  group('thconfig openers', () {
    test('layout and code get their ends; source does not', () {
      expect(
        _insert('lay|', 'layout', dialect: THTextCompletionDialect.thConfig),
        'layout |\n  \nendlayout',
      );
      expect(
        _insert(
          'layout l\n  cod|\nendlayout',
          'code',
          dialect: THTextCompletionDialect.thConfig,
        ),
        'layout l\n  code |\n    \n  endcode\nendlayout',
      );
      expect(
        _insert('sou|', 'source', dialect: THTextCompletionDialect.thConfig),
        'source |',
      );
    });
  });

  group('.th2 openers', () {
    test('scrap, line and area get their ends', () {
      expect(
        _insert('scr|', 'scrap', dialect: THTextCompletionDialect.th2),
        'scrap |\n  \nendscrap',
      );
      expect(
        _insert(
          'scrap s\nli|\nendscrap',
          'line',
          dialect: THTextCompletionDialect.th2,
        ),
        'scrap s\nline |\n  \nendline\nendscrap',
      );
      expect(
        _insert(
          'scrap s\nar|\nendscrap',
          'area',
          dialect: THTextCompletionDialect.th2,
        ),
        'scrap s\narea |\n  \nendarea\nendscrap',
      );
    });

    test('CRLF text gets CRLF line breaks, after the line', () {
      expect(
        _insert(
          'scrap s\r\nar|\r\nendscrap\r\n',
          'area',
          dialect: THTextCompletionDialect.th2,
          lineEnding: '\r\n',
        ),
        'scrap s\r\narea |\r\n  \r\nendarea\r\nendscrap\r\n',
      );
    });
  });

  group('existing ends', () {
    test('an opener already closed below gets no second end', () {
      expect(
        _insert('surv|\n  centreline\n  endcentreline\nendsurvey', 'survey'),
        'survey |\n  centreline\n  endcentreline\nendsurvey',
      );
      expect(
        _insert(
          'scrap s\nli|\n  1 2\n  3 4\nendline\nendscrap',
          'line',
          dialect: THTextCompletionDialect.th2,
        ),
        'scrap s\nline |\n  1 2\n  3 4\nendline\nendscrap',
      );
    });

    test('an end that closes a later block of the same kind is not ours', () {
      expect(
        _insert('surv|\nsurvey b\nendsurvey', 'survey'),
        'survey |\n  \nendsurvey\nsurvey b\nendsurvey',
      );
    });

    test('the end of the enclosing block is not ours', () {
      expect(
        _insert('survey a\n  surv|\nendsurvey', 'survey'),
        'survey a\n  survey |\n    \n  endsurvey\nendsurvey',
      );
    });

    test('ends are matched ignoring case and comments', () {
      expect(
        _insert('surv|\n  # endsurvey\nENDSURVEY', 'survey'),
        'survey |\n  # endsurvey\nENDSURVEY',
      );
    });
  });

  test('with block ends off, only the word is inserted', () {
    expect(_insert('surv|', 'survey', addsBlockEnd: false), 'survey |');
  });
}
