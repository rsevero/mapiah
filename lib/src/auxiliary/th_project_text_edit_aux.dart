// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_line_edit.dart';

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

  /// The 1-based line [lineNumber] of [content], without its line ending;
  /// null past the last line.
  static String? lineAt(String content, int lineNumber) {
    final List<String> lines = _splitLines(content);

    if ((lineNumber < 1) || (lineNumber > lines.length)) {
      return null;
    }

    return _withoutCarriageReturn(lines[lineNumber - 1]);
  }

  /// [content] with every one of [edits] applied, each by its line number in
  /// [content] as given. Lines are changed from the bottom up, and on the
  /// same line a replacement or removal comes before an insertion, so no
  /// edit moves another's line. The file's own line ending is used; an
  /// insertion past the last line goes at the end.
  static String applyLineEdits(String content, List<THLineEdit> edits) {
    if (edits.isEmpty) {
      return content;
    }

    final String lineEnding = lineEndingOf(content);
    final String carriageReturn = (lineEnding == '\r\n') ? '\r' : '';
    final List<String> lines = _splitLines(content);
    final List<THLineEdit> ordered = List<THLineEdit>.of(edits)
      ..sort(_bottomUp);

    for (final THLineEdit edit in ordered) {
      final int index = edit.lineNumber - 1;

      switch (edit.kind) {
        case THLineEditKind.insert:
          lines.insert(
            index.clamp(0, lines.length),
            '${edit.line}$carriageReturn',
          );
        case THLineEditKind.replace:
          if ((index >= 0) && (index < lines.length)) {
            final String ending = lines[index].endsWith('\r') ? '\r' : '';

            lines[index] = '${edit.line}$ending';
          }
        case THLineEditKind.remove:
          if ((index >= 0) && (index < lines.length)) {
            lines.removeAt(index);
          }
      }
    }

    if (lines.isEmpty) {
      return '';
    }

    final String tail =
        (carriageReturn.isNotEmpty && !lines.last.endsWith('\r'))
        ? lineEnding
        : '\n';

    return '${lines.join('\n')}$tail';
  }

  /// Orders edits by line, the last first; on the same line, an insertion
  /// after the replacement or removal.
  static int _bottomUp(THLineEdit a, THLineEdit b) {
    if (a.lineNumber != b.lineNumber) {
      return b.lineNumber.compareTo(a.lineNumber);
    }

    final int aInsert = (a.kind == THLineEditKind.insert) ? 1 : 0;
    final int bInsert = (b.kind == THLineEditKind.insert) ? 1 : 0;

    return aInsert.compareTo(bInsert);
  }

  /// The lines of [content], each with its `\r` if it had one; a final
  /// newline doesn't start a line. A last line without a newline gets one
  /// when [applyLineEdits] joins them again.
  static List<String> _splitLines(String content) {
    if (content.isEmpty) {
      return <String>[];
    }

    final List<String> lines = content.split('\n');

    if (content.endsWith('\n')) {
      lines.removeLast();
    }

    return lines;
  }

  static String _withoutCarriageReturn(String line) =>
      line.endsWith('\r') ? line.substring(0, line.length - 1) : line;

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
