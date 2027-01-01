// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// The lines of a text as written in its file, and where the words of a line
/// continued on others are.
class THPhysicalLinesAux {
  const THPhysicalLinesAux._();

  /// The lines of [content], without their line endings.
  static List<String> splitLines(String content) =>
      content.split('\n').map(withoutCarriageReturn).toList();

  /// [line] without the `\r` a CRLF line ending leaves on it.
  static String withoutCarriageReturn(String line) =>
      line.endsWith('\r') ? line.substring(0, line.length - 1) : line;

  /// The line starting at [lineNumber] with the lines that continue it.
  static String joinedLine(List<String> lines, int lineNumber) {
    if ((lineNumber < 1) || (lineNumber > lines.length)) {
      return '';
    }

    int index = lineNumber - 1;
    String line = lines[index];

    while (GrammarUtils.isContinuedLine(line) && ((index + 1) < lines.length)) {
      index++;
      line = GrammarUtils.joinContinuedLine(line, lines[index]);
    }

    return line;
  }

  /// Where the [wordIndex]-th word of the line starting at [lineNumber]
  /// (continued lines joined) is written: its physical line and columns.
  /// Null when it can't be found there, such as a word split by a
  /// continuation.
  static ({int lineNumber, int start, int end})? locateWord(
    List<String> lines,
    int lineNumber,
    int wordIndex,
  ) {
    final List<String> words = GrammarUtils.lineWords(
      joinedLine(lines, lineNumber),
    );

    if ((wordIndex < 0) || (wordIndex >= words.length)) {
      return null;
    }

    int lineIndex = lineNumber - 1;
    int column = 0;

    for (int index = 0; index <= wordIndex; index++) {
      final String word = words[index];

      while (true) {
        if (lineIndex >= lines.length) {
          return null;
        }

        final int found = lines[lineIndex].indexOf(word, column);

        if (found >= 0) {
          if (index == wordIndex) {
            return (
              lineNumber: lineIndex + 1,
              start: found,
              end: found + word.length,
            );
          }

          column = found + word.length;
          break;
        }

        if (!GrammarUtils.isContinuedLine(lines[lineIndex])) {
          return null;
        }

        lineIndex++;
        column = 0;
      }
    }

    return null;
  }
}
