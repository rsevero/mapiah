// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';

/// Line edits on the text of a project file, shared by the commands that
/// write Therion lines into `.th` and configuration files: _Include new
/// file_, _Equate stations…_ and _Coordinate systems…_. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, section 4.2.
class THProjectTextEditAux {
  const THProjectTextEditAux._();

  /// The line ending [content] uses: CRLF when it has one, else LF.
  static String lineEndingOf(String content) =>
      content.contains('\r\n') ? '\r\n' : '\n';

  /// [content] with [line] inserted before its 1-based [beforeLine], or at
  /// its end when [beforeLine] is null or past its last line. The file's own
  /// line ending is used, and a missing final newline is added first.
  static String insertLine({
    required String content,
    required String line,
    int? beforeLine,
  }) {
    final String lineEnding = lineEndingOf(content);

    if (beforeLine != null) {
      final int? offset = _lineStartOffset(content, beforeLine);

      if ((offset != null) && (offset < content.length)) {
        return '${content.substring(0, offset)}$line$lineEnding'
            '${content.substring(offset)}';
      }
    }

    final bool needsNewline = content.isNotEmpty && !content.endsWith('\n');

    return '$content${needsNewline ? lineEnding : ''}$line$lineEnding';
  }

  /// The number of lines of [content]: a final newline doesn't start one.
  static int lineCount(String content) {
    if (content.isEmpty) {
      return 0;
    }

    final int newlines = '\n'.allMatches(content).length;

    return content.endsWith('\n') ? newlines : (newlines + 1);
  }

  /// The 1-based number the line inserted before [beforeLine] gets, as
  /// [insertLine] places it: [beforeLine] itself, or the line after the last
  /// one when it is null or past the end.
  static int insertedLineNumber(String content, int? beforeLine) {
    final int count = lineCount(content);

    if ((beforeLine != null) && (beforeLine <= count)) {
      return beforeLine;
    }

    return count + 1;
  }

  /// The offset where the 1-based [lineNumber] starts in [content], or null
  /// when [content] has fewer lines.
  static int? _lineStartOffset(String content, int lineNumber) {
    if (lineNumber <= 1) {
      return 0;
    }

    int found = 1;

    for (int index = 0; index < content.length; index++) {
      if (content.codeUnitAt(index) == mpLineFeedByte) {
        found++;

        if (found == lineNumber) {
          return index + 1;
        }
      }
    }

    return null;
  }
}
