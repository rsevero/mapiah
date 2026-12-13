// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// Comments and uncomments the lines a text editor selection touches.
///
/// A line is commented when its first character, column 0, is
/// [mpCommentChar]. Commenting inserts it there; uncommenting removes it.
/// Lines that are empty or hold only whitespace (a CRLF line's `\r`
/// included) are never changed and never count when deciding.
class THTextToggleCommentAux {
  static const String _lineBreak = '\n';

  /// The text and selection after toggling the comment of every non-blank
  /// line the selection of [value] touches: all are uncommented when all
  /// are commented, otherwise all are commented. Returns [value] itself
  /// when nothing would change.
  static TextEditingValue toggle(TextEditingValue value) {
    final List<int> lineStarts = _nonBlankLineStarts(value);

    if (lineStarts.isEmpty) {
      return value;
    }

    final String text = value.text;
    final bool isUncommenting = lineStarts.every(
      (int lineStart) => text.startsWith(mpCommentChar, lineStart),
    );
    final StringBuffer newText = StringBuffer();
    int copiedUpTo = 0;

    for (final int lineStart in lineStarts) {
      newText.write(text.substring(copiedUpTo, lineStart));

      if (isUncommenting) {
        copiedUpTo = lineStart + mpCommentChar.length;
      } else {
        newText.write(mpCommentChar);
        copiedUpTo = lineStart;
      }
    }

    newText.write(text.substring(copiedUpTo));

    final TextSelection selection = value.selection;
    final bool isCaret = selection.isCollapsed;

    int mapOffset(int offset) {
      int delta = 0;

      for (final int lineStart in lineStarts) {
        if (isUncommenting) {
          if (lineStart < offset) {
            delta -= mpCommentChar.length;
          }
        } else if ((lineStart < offset) || (isCaret && (lineStart == offset))) {
          /// A caret stays before the same character; a selection end at
          /// column 0 stays there, so the selection includes the new `#`.
          delta += mpCommentChar.length;
        }
      }

      return offset + delta;
    }

    return TextEditingValue(
      text: newText.toString(),
      selection: selection.copyWith(
        baseOffset: mapOffset(selection.baseOffset),
        extentOffset: mapOffset(selection.extentOffset),
      ),
    );
  }

  /// Whether [toggle] would change anything: the selection is valid and at
  /// least one line it touches isn't empty or blank.
  static bool canToggle(TextEditingValue value) =>
      _nonBlankLineStarts(value).isNotEmpty;

  /// The start offsets of the non-blank lines the selection of [value]
  /// touches, in order. A non-empty selection ending at column 0 doesn't
  /// touch the line it ends on.
  static List<int> _nonBlankLineStarts(TextEditingValue value) {
    final String text = value.text;
    final TextSelection selection = value.selection;

    if (!selection.isValid ||
        (selection.start > text.length) ||
        (selection.end > text.length)) {
      return const <int>[];
    }

    final int start = selection.start;
    int end = selection.end;

    if ((end > start) && (_lineStartOf(text, end) == end)) {
      end--;
    }

    final int lastLineStart = _lineStartOf(text, end);
    final List<int> lineStarts = <int>[];
    int lineStart = _lineStartOf(text, start);

    while (true) {
      int lineEnd = text.indexOf(_lineBreak, lineStart);

      if (lineEnd == -1) {
        lineEnd = text.length;
      }

      if (text.substring(lineStart, lineEnd).trim().isNotEmpty) {
        lineStarts.add(lineStart);
      }

      if ((lineStart >= lastLineStart) || (lineEnd >= text.length)) {
        break;
      }

      lineStart = lineEnd + _lineBreak.length;
    }

    return lineStarts;
  }

  static int _lineStartOf(String text, int offset) =>
      (offset == 0) ? 0 : text.lastIndexOf(_lineBreak, offset - 1) + 1;

  /// [text] with lines [firstLine] to [lastLine] (1-based, inclusive)
  /// commented the way [toggle] comments them: [mpCommentChar] at column 0
  /// of each non-blank line, nothing else changed, so [toggle] gives them
  /// back.
  static String commentLines(String text, int firstLine, int lastLine) {
    final List<String> lines = text.split(_lineBreak);

    for (
      int index = firstLine - 1;
      (index < lastLine) && (index < lines.length);
      index++
    ) {
      if ((index >= 0) && lines[index].trim().isNotEmpty) {
        lines[index] = '$mpCommentChar${lines[index]}';
      }
    }

    return lines.join(_lineBreak);
  }
}
