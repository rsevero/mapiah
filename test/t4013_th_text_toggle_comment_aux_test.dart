// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_text_toggle_comment_aux.dart';

void main() {
  TextEditingValue caret(String text, int offset) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: offset),
  );

  TextEditingValue selected(String text, int base, int extent) =>
      TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: base, extentOffset: extent),
      );

  TextEditingValue toggle(TextEditingValue value) =>
      THTextToggleCommentAux.toggle(value);

  group('THTextToggleCommentAux.toggle', () {
    test('a caret comments or uncomments its own line only', () {
      final TextEditingValue commented = toggle(caret('ab\ncd\nef', 4));

      expect(commented.text, 'ab\n#cd\nef');
      expect(commented.selection, const TextSelection.collapsed(offset: 5));

      final TextEditingValue uncommented = toggle(caret('ab\n#cd\nef', 5));

      expect(uncommented.text, 'ab\ncd\nef');
      expect(uncommented.selection, const TextSelection.collapsed(offset: 4));
    });

    test('a caret at column 0 stays before the same character', () {
      final TextEditingValue commented = toggle(caret('ab\ncd', 3));

      expect(commented.text, 'ab\n#cd');
      expect(commented.selection, const TextSelection.collapsed(offset: 4));

      final TextEditingValue uncommented = toggle(caret('ab\n#cd', 3));

      expect(uncommented.text, 'ab\ncd');
      expect(uncommented.selection, const TextSelection.collapsed(offset: 3));
    });

    test('a partial selection toggles the whole line', () {
      final TextEditingValue result = toggle(selected('point a\nline b', 2, 5));

      expect(result.text, '#point a\nline b');
      expect(
        result.selection,
        const TextSelection(baseOffset: 3, extentOffset: 6),
      );
    });

    test('uncommented lines all get #', () {
      final TextEditingValue result = toggle(selected('a\nb\nc\nd', 1, 5));

      expect(result.text, '#a\n#b\n#c\nd');
      expect(
        result.selection,
        const TextSelection(baseOffset: 2, extentOffset: 8),
      );
    });

    test('commented lines all lose one #', () {
      final TextEditingValue result = toggle(selected('#a\n##b\n#c\nd', 0, 9));

      expect(result.text, 'a\n#b\nc\nd');
      expect(
        result.selection,
        const TextSelection(baseOffset: 0, extentOffset: 6),
      );
    });

    test('mixed lines all get #, commented ones end up with ##', () {
      final TextEditingValue result = toggle(selected('#a\nb\n#c', 0, 7));

      expect(result.text, '##a\n#b\n##c');
    });

    test('a selection ending at column 0 leaves that line out', () {
      final TextEditingValue result = toggle(selected('a\nb\nc', 0, 4));

      expect(result.text, '#a\n#b\nc');
      expect(
        result.selection,
        const TextSelection(baseOffset: 0, extentOffset: 6),
      );
    });

    test(
      'a selection from column 0 to column 0 of the same line toggles it',
      () {
        final TextEditingValue result = toggle(selected('a\nb', 2, 2));

        expect(result.text, 'a\n#b');
      },
    );

    test('a reversed selection keeps its direction', () {
      final TextEditingValue result = toggle(selected('ab\ncd', 4, 1));

      expect(result.text, '#ab\n#cd');
      expect(
        result.selection,
        const TextSelection(baseOffset: 6, extentOffset: 2),
      );
    });

    test('indented lines get # in column 0; an indented # is no comment', () {
      expect(toggle(caret('  point a', 4)).text, '#  point a');
      expect(toggle(caret('  # note', 4)).text, '#  # note');
      expect(toggle(selected('#a\n  # note', 0, 11)).text, '##a\n#  # note');
    });

    test('empty and blank lines are skipped and never decide', () {
      final TextEditingValue uncommented = toggle(
        selected('#a\n\n  \t\n#b', 0, 10),
      );

      expect(uncommented.text, 'a\n\n  \t\nb');

      final TextEditingValue commented = toggle(selected('a\n\nb', 0, 4));

      expect(commented.text, '#a\n\n#b');
    });

    test('CRLF line endings are kept; a line with only CR is empty', () {
      final TextEditingValue commented = toggle(
        selected('a\r\n\r\nb\r\nc', 0, 7),
      );

      expect(commented.text, '#a\r\n\r\n#b\r\nc');

      final TextEditingValue uncommented = toggle(
        selected('#a\r\n\r\n#b\r\nc', 0, 9),
      );

      expect(uncommented.text, 'a\r\n\r\nb\r\nc');
    });

    test('the first and last lines, no trailing break, empty text', () {
      expect(toggle(caret('a\nb', 0)).text, '#a\nb');
      expect(toggle(caret('a\nb', 3)).text, 'a\n#b');
      expect(toggle(caret('a\nb\n', 3)).text, 'a\n#b\n');
      expect(toggle(caret('', 0)).text, '');
    });

    test('toggling twice gives back the original text and selection', () {
      final List<TextEditingValue> values = <TextEditingValue>[
        caret('ab\ncd\nef', 4),
        caret('ab\ncd', 3),
        selected('point a\nline b', 2, 5),
        selected('a\nb\nc\nd', 1, 5),
        selected('a\nb\nc', 0, 4),
        selected('ab\ncd', 4, 1),
        selected('#a\n\n  \t\n#b', 0, 10),
        selected('a\r\n\r\nb\r\nc', 0, 7),
      ];

      for (final TextEditingValue value in values) {
        final TextEditingValue twice = toggle(toggle(value));

        expect(twice.text, value.text, reason: value.text);
        expect(twice.selection, value.selection, reason: value.text);
      }
    });

    test('only empty or blank lines change nothing', () {
      final TextEditingValue value = selected('a\n\n  \n\tb', 2, 5);

      expect(toggle(value), value);
      expect(toggle(caret('a\n\nb', 2)), caret('a\n\nb', 2));
    });

    test('an invalid selection changes nothing', () {
      const TextEditingValue value = TextEditingValue(text: 'a\nb');

      expect(toggle(value), value);
    });
  });

  group('THTextToggleCommentAux.canToggle', () {
    test('false when every touched line is empty or blank', () {
      expect(
        THTextToggleCommentAux.canToggle(selected('a\n\n  \n\tb', 2, 5)),
        isFalse,
      );
      expect(THTextToggleCommentAux.canToggle(caret('', 0)), isFalse);
      expect(
        THTextToggleCommentAux.canToggle(const TextEditingValue(text: 'a')),
        isFalse,
      );
    });

    test('true as soon as one touched line has text', () {
      expect(THTextToggleCommentAux.canToggle(caret('a\nb', 0)), isTrue);
      expect(
        THTextToggleCommentAux.canToggle(selected('\n\n#c', 0, 4)),
        isTrue,
      );
    });
  });
}
