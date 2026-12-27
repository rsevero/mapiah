// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';

/// Writes file paths into Therion directive lines (`source`, `input`,
/// `import`) the way Therion reads them back.
class THDirectiveLineAux {
  const THDirectiveLineAux._();

  /// [path] written as a Therion command argument.
  ///
  /// Therion splits arguments at every character up to the space, a word
  /// that starts with `#` starts a comment, and one that starts with `"` or
  /// `[` is quoted. A `"` inside a word is part of it. Paths that would be
  /// read differently are quoted, with each `"` written as `""`.
  /// With [isQuoted] the path is quoted even when it doesn't need it.
  static String argument(String path, {bool isQuoted = false}) {
    final bool needsQuotes =
        isQuoted ||
        path.isEmpty ||
        path.startsWith(mpCommentChar) ||
        path.startsWith('[') ||
        path.startsWith(mpDoubleQuote) ||
        path.codeUnits.any(
          (int codeUnit) => codeUnit <= mpMaxTherionWhitespaceCharCode,
        );

    if (!needsQuotes) {
      return path;
    }

    return '$mpDoubleQuote'
        '${path.replaceAll(mpDoubleQuote, mpDoubleQuotePair)}'
        '$mpDoubleQuote';
  }

  /// [line] with the first argument of its [keyword] command replaced by
  /// [newPath], written with [argument].
  ///
  /// Everything else in [line] is kept: indentation, spacing, further
  /// arguments, a trailing comment and line continuations. With [keepQuotes]
  /// an argument in quotes stays in quotes, also when [newPath] doesn't need
  /// them. Returns null when [line] isn't [keyword] followed by an argument.
  static String? replaceFirstArgument({
    required String line,
    required String keyword,
    required String newPath,
    bool keepQuotes = false,
  }) {
    int index = _skipSeparators(line, 0);

    if (((index + keyword.length) > line.length) ||
        (line.substring(index, index + keyword.length).toLowerCase() !=
            keyword.toLowerCase())) {
      return null;
    }

    index += keyword.length;

    final int argumentStart = _skipSeparators(line, index);

    if ((argumentStart == index) || (argumentStart >= line.length)) {
      return null;
    }

    final int? argumentEnd = _argumentEnd(line, argumentStart);

    if (argumentEnd == null) {
      return null;
    }

    final bool wasQuoted =
        line.codeUnitAt(argumentStart) == mpDoubleQuoteCharCode;

    return line.replaceRange(
      argumentStart,
      argumentEnd,
      argument(newPath, isQuoted: keepQuotes && wasQuoted),
    );
  }

  /// The index of the first character at or after [start] that is neither
  /// whitespace nor part of a line continuation (a backslash, optional
  /// whitespace and a line break).
  static int _skipSeparators(String line, int start) {
    int index = start;

    while (index < line.length) {
      final int codeUnit = line.codeUnitAt(index);

      if (_isWhitespace(codeUnit)) {
        index++;
        continue;
      }

      if (codeUnit == mpBackslashCharCode) {
        final int? afterContinuation = _continuationEnd(line, index + 1);

        if (afterContinuation != null) {
          index = afterContinuation;
          continue;
        }
      }

      break;
    }

    return index;
  }

  /// The index after the line feed ending a continuation whose backslash is
  /// right before [start], or null when no line feed follows it.
  static int? _continuationEnd(String line, int start) {
    int index = start;

    while ((index < line.length) && _isWhitespace(line.codeUnitAt(index))) {
      index++;
    }

    if ((index < line.length) && (line.codeUnitAt(index) == mpLineFeedByte)) {
      return index + 1;
    }

    return null;
  }

  /// The index after the argument starting at [start], read as Mapiah's
  /// grammar reads it, or null when a bracketed argument isn't closed.
  static int? _argumentEnd(String line, int start) {
    final int firstCodeUnit = line.codeUnitAt(start);

    if (firstCodeUnit == mpDoubleQuoteCharCode) {
      int index = start + 1;

      while (index < line.length) {
        final int codeUnit = line.codeUnitAt(index);

        if (codeUnit == mpDoubleQuoteCharCode) {
          if (((index + 1) < line.length) &&
              (line.codeUnitAt(index + 1) == mpDoubleQuoteCharCode)) {
            index += 2;
            continue;
          }

          return index + 1;
        }

        // As in Therion, a quoted string left open runs to the end of the
        // line. A line continued with a trailing backslash is joined on
        // first, so the string goes on there: its end isn't on this line.
        if ((codeUnit == mpLineFeedByte) ||
            (codeUnit == mpCarriageReturnByte)) {
          return _isContinued(line, index) ? null : index;
        }

        index++;
      }

      return index;
    }

    if (firstCodeUnit == mpOpenBracketCharCode) {
      // As in Therion, brackets nest.
      int level = 0;

      for (int index = start; index < line.length; index++) {
        final int codeUnit = line.codeUnitAt(index);

        if (codeUnit == mpOpenBracketCharCode) {
          level++;
        } else if (codeUnit == mpCloseBracketCharCode) {
          level--;

          if (level == 0) {
            return index + 1;
          }
        } else if (codeUnit == mpLineFeedByte) {
          break;
        }
      }

      return null;
    }

    int index = start;

    while ((index < line.length) &&
        (line.codeUnitAt(index) > mpMaxTherionWhitespaceCharCode)) {
      index++;
    }

    // A word ending in the backslash of a continued line goes on at the
    // start of the next line, as Therion joins them with nothing in between.
    if ((line.codeUnitAt(index - 1) == mpBackslashCharCode) &&
        (_continuationEnd(line, index) != null)) {
      return null;
    }

    return index;
  }

  /// Whether the line break at [lineBreakIndex] ends a line continued with
  /// a trailing backslash, once the whitespace before it is dropped.
  static bool _isContinued(String line, int lineBreakIndex) {
    int index = lineBreakIndex - 1;

    while ((index >= 0) && _isWhitespace(line.codeUnitAt(index))) {
      index--;
    }

    return (index >= 0) && (line.codeUnitAt(index) == mpBackslashCharCode);
  }

  static bool _isWhitespace(int codeUnit) =>
      (codeUnit <= mpMaxTherionWhitespaceCharCode) &&
      (codeUnit != mpLineFeedByte);
}
