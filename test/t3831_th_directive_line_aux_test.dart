// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';

void main() {
  group('THDirectiveLineAux.argument', () {
    test('leaves a plain path unquoted', () {
      expect(
        THDirectiveLineAux.argument('../caves/mammoth.th'),
        '../caves/mammoth.th',
      );
      expect(THDirectiveLineAux.argument('a#b.th'), 'a#b.th');
      expect(THDirectiveLineAux.argument('a[1].th'), 'a[1].th');
    });

    test('quotes paths Therion would read differently', () {
      expect(
        THDirectiveLineAux.argument('sub folder/cave.th'),
        '"sub folder/cave.th"',
      );
      expect(THDirectiveLineAux.argument('tab\there.th'), '"tab\there.th"');
      expect(THDirectiveLineAux.argument('#cave.th'), '"#cave.th"');
      expect(THDirectiveLineAux.argument('[cave].th'), '"[cave].th"');
      expect(THDirectiveLineAux.argument(''), '""');
    });

    test(
      'leaves a double quote inside a word unquoted, as Therion reads it',
      () {
        expect(THDirectiveLineAux.argument('say"hi".th'), 'say"hi".th');
      },
    );

    test('quotes a path starting with a double quote and doubles it', () {
      expect(THDirectiveLineAux.argument('"hi".th'), '"""hi"".th"');
      expect(THDirectiveLineAux.argument('"a b".th'), '"""a b"".th"');
    });
  });

  group('THDirectiveLineAux.replaceFirstArgument', () {
    String? replace(String line, String keyword, String newPath) =>
        THDirectiveLineAux.replaceFirstArgument(
          line: line,
          keyword: keyword,
          newPath: newPath,
        );

    test('keeps indentation, spacing and a trailing comment', () {
      expect(
        replace('    input   cave.th   # main passage', 'input', '../cave.th'),
        '    input   ../cave.th   # main passage',
      );
    });

    test('keeps further arguments', () {
      expect(
        replace('\timport  plan.th2  -surveys  use', 'import', '../plan.th2'),
        '\timport  ../plan.th2  -surveys  use',
      );
    });

    test('replaces a quoted or bracketed path whole', () {
      expect(
        replace('source "old ""x"" dir/cave.th" # c', 'source', 'new/cave.th'),
        'source new/cave.th # c',
      );
      expect(
        replace('input [old dir/cave.th]', 'input', 'new dir/cave.th'),
        'input "new dir/cave.th"',
      );
    });

    test('replaces a path with a double quote inside it whole', () {
      expect(
        replace('input a"b.th # c', 'input', '../a"b.th'),
        'input ../a"b.th # c',
      );
    });

    test('replaces a nested bracketed path whole', () {
      expect(
        replace('input [a [b] c] # c', 'input', 'new.th'),
        'input new.th # c',
      );
    });

    test('quotes a new path that needs it', () {
      expect(
        replace('input cave.th', 'input', '../sub folder/cave.th'),
        'input "../sub folder/cave.th"',
      );
    });

    test('matches the keyword case-insensitively', () {
      expect(replace('INPUT cave.th', 'input', 'x.th'), 'INPUT x.th');
    });

    test('follows line continuations', () {
      expect(
        replace('input \\\n    cave.th  # c', 'input', '../cave.th'),
        'input \\\n    ../cave.th  # c',
      );
      expect(
        replace(
          'import \\  \r\n  plan.th2 \\\r\n  -surveys use',
          'import',
          'x.th2',
        ),
        'import \\  \r\n  x.th2 \\\r\n  -surveys use',
      );
    });

    test('returns null when a continuation splits the path', () {
      // Therion joins a continued line with nothing in between: the path is
      // "cave.th", on two lines.
      expect(replace('input cave\\\n.th', 'input', 'x.th'), isNull);
    });

    test('returns null when the line is not that command with an argument', () {
      expect(replace('input', 'input', 'x.th'), isNull);
      expect(replace('input   ', 'input', 'x.th'), isNull);
      expect(replace('inputcave.th', 'input', 'x.th'), isNull);
      expect(replace('source cave.th', 'input', 'x.th'), isNull);
      expect(replace('input [cave.th', 'input', 'x.th'), isNull);
    });
  });
}
