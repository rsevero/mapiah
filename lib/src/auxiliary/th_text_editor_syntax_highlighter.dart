// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:mapiah/src/auxiliary/th2_text_editor_lexer.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_lexical_types.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

export 'package:mapiah/src/auxiliary/th_text_editor_lexical_types.dart';

const Set<String> _thTextEditorKeywords = <String>{
  'survey',
  'endsurvey',
  'centreline',
  'endcentreline',
  'map',
  'endmap',
  'scrap',
  'endscrap',
  'layout',
  'endlayout',
  'input',
  'source',
  'select',
  'unselect',
  'export',
  'join',
  'equate',
  'cs',
  'encoding',
};

/// A number, in the forms Therion's strtod reads, that ends its word: the
/// next character is whitespace, a `]`, a `#` or the end of the line.
final RegExp _thTextEditorNumberRegExp = RegExp(
  '^${GrammarUtils.numberRegExpSource}(?=\$|[\\s\\]#])',
);

/// The start of a word that looks like a number: a digit, with an optional
/// sign and decimal separator before it.
final RegExp _thTextEditorNumberStartRegExp = RegExp(r'^[+-]?\.?\d');

/// The rest of a word, up to whitespace, a bracket or a `#`.
final RegExp _thTextEditorWordRegExp = RegExp(r'^[^\s\[\]#]+');

final RegExp _thTextEditorStationReferenceRegExp = RegExp(
  r'^[A-Za-z0-9_.]+@[A-Za-z0-9_.]+',
);

final RegExp _thTextEditorIdentifierRegExp = RegExp(
  r'^[A-Za-z_][A-Za-z0-9_.]*',
);

const Set<String> _thTextEditorPunctuation = <String>{
  '(',
  ')',
  '[',
  ']',
  '{',
  '}',
  ',',
  ';',
  ':',
};

/// Tokenizes [text] for syntax highlighting, or only its lines from [start]
/// to [end]. Token offsets are absolute offsets in [text].
///
/// For [THTextEditorLanguage.therion], tokenizes line by line, recognizing,
/// in order of specificity: `#` comments, quoted strings, numbers,
/// `station@cave.passage`-style station references, known block/end
/// keywords, `-option` tokens, single-character punctuation, and otherwise
/// plain text. Whitespace is skipped rather than tokenized. No token depends
/// on another line, so the tokens of a range are those the whole text has
/// there: [start] must be the start of a line, and [end] the start of another
/// one or the end of the text, its default.
///
/// For [THTextEditorLanguage.th2], see [scanTH2EditorText]. A line depends on
/// those before it, as in a multi-line comment: there is no range. See
/// `TH2TextEditorLineStates` for that.
List<THTextEditorToken> tokenizeTherionText(
  String text, {
  THTextEditorLanguage language = THTextEditorLanguage.therion,
  int start = 0,
  int? end,
}) {
  final int rangeEnd = end ?? text.length;

  assert((start >= 0) && (start <= rangeEnd) && (rangeEnd <= text.length));

  if (language == THTextEditorLanguage.th2) {
    assert((start == 0) && (rangeEnd == text.length));

    return scanTH2EditorText(text).tokens;
  }

  final List<THTextEditorToken> tokens = <THTextEditorToken>[];

  assert(_isLineBoundary(text, start) && _isLineBoundary(text, rangeEnd));

  final List<String> lines = text.substring(start, rangeEnd).split('\n');
  int lineStartOffset = start;

  for (final String line in lines) {
    tokens.addAll(_tokenizeLine(line, lineStartOffset));
    lineStartOffset += line.length + 1;
  }

  return tokens;
}

/// Whether a line of [text] starts or the text ends at [offset].
bool _isLineBoundary(String text, int offset) =>
    (offset == 0) ||
    (offset == text.length) ||
    (text.codeUnitAt(offset - 1) == mpLineFeedByte);

List<THTextEditorToken> _tokenizeLine(String line, int lineStartOffset) {
  final List<THTextEditorToken> tokens = <THTextEditorToken>[];
  int index = 0;

  while (index < line.length) {
    final String char = line[index];

    if (char == ' ' || char == '\t') {
      index++;

      continue;
    }

    if (char == '#') {
      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + line.length,
          type: THTextEditorTokenType.comment,
        ),
      );

      break;
    }

    if (char == "'" || char == '"') {
      final int stringEnd = _findStringEnd(line, index, char);

      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + stringEnd,
          type: THTextEditorTokenType.string,
        ),
      );
      index = stringEnd;

      continue;
    }

    final String remaining = line.substring(index);
    final RegExpMatch? stationMatch = _thTextEditorStationReferenceRegExp
        .firstMatch(remaining);

    if (stationMatch != null) {
      final int matchLength = stationMatch.end;

      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + index + matchLength,
          type: THTextEditorTokenType.stationReference,
        ),
      );
      index += matchLength;

      continue;
    }

    /// Numbers are whole words, so the pieces of a date (`2024.01.02`) or
    /// of `x-1` aren't coloured. A word that starts like a number but isn't
    /// one is read whole, as plain text.
    if (_isWordStart(line, index) &&
        _thTextEditorNumberStartRegExp.hasMatch(remaining)) {
      final RegExpMatch? numberMatch = _thTextEditorNumberRegExp.firstMatch(
        remaining,
      );
      final bool isNumber = numberMatch != null;
      final int matchLength = isNumber
          ? numberMatch.end
          : _thTextEditorWordRegExp.firstMatch(remaining)!.end;

      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + index + matchLength,
          type: isNumber
              ? THTextEditorTokenType.number
              : THTextEditorTokenType.plain,
        ),
      );
      index += matchLength;

      continue;
    }

    if (char == '-' &&
        index + 1 < line.length &&
        RegExp(r'[A-Za-z_]').hasMatch(line[index + 1])) {
      final RegExpMatch? optionMatch = _thTextEditorIdentifierRegExp.firstMatch(
        line.substring(index + 1),
      );
      final int identifierLength = optionMatch?.end ?? 0;
      final int matchLength = 1 + identifierLength;

      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + index + matchLength,
          type: THTextEditorTokenType.option,
        ),
      );
      index += matchLength;

      continue;
    }

    final RegExpMatch? identifierMatch = _thTextEditorIdentifierRegExp
        .firstMatch(remaining);

    if (identifierMatch != null) {
      final int matchLength = identifierMatch.end;
      final String word = remaining.substring(0, matchLength);

      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + index + matchLength,
          type: _thTextEditorKeywords.contains(word.toLowerCase())
              ? THTextEditorTokenType.keyword
              : THTextEditorTokenType.plain,
        ),
      );
      index += matchLength;

      continue;
    }

    if (_thTextEditorPunctuation.contains(char)) {
      tokens.add(
        THTextEditorToken(
          start: lineStartOffset + index,
          end: lineStartOffset + index + 1,
          type: THTextEditorTokenType.punctuation,
        ),
      );
      index++;

      continue;
    }

    /// A whole character: one outside the Basic Multilingual Plane, such as
    /// an emoji, has two code units, and Flutter draws each half as �.
    final int charLength = String.fromCharCode(remaining.runes.first).length;

    tokens.add(
      THTextEditorToken(
        start: lineStartOffset + index,
        end: lineStartOffset + index + charLength,
        type: THTextEditorTokenType.plain,
      ),
    );
    index += charLength;
  }

  return tokens;
}

/// Whether `line[index]` starts a word: it is the line's first character or
/// follows whitespace or a `[`.
bool _isWordStart(String line, int index) {
  if (index == 0) {
    return true;
  }

  final String previous = line[index - 1];

  return (previous == ' ') || (previous == '\t') || (previous == '[');
}

/// Returns the exclusive end index of a quoted string starting at
/// `line[start]` (the opening [quote]). Unterminated strings run to the end
/// of the line.
int _findStringEnd(String line, int start, String quote) {
  int index = start + 1;

  while (index < line.length && line[index] != quote) {
    index++;
  }

  return index < line.length ? index + 1 : line.length;
}

/// The [tokens] and [findMatches] of the text from [startOffset] to
/// [endOffset], for a syntax overlay that lays out only that part of it:
/// those that overlap it, cut to it and shifted so it starts at 0, and the
/// index of the active match among them, or null when it is outside. Both
/// lists are sorted and non-overlapping, so the first one in the window is
/// found by binary search.
(List<THTextEditorToken>, List<TextRange>, int?) thTextEditorOverlayWindow({
  required int startOffset,
  required int endOffset,
  required List<THTextEditorToken> tokens,
  required List<TextRange> findMatches,
  required int? activeMatchIndex,
}) {
  final List<THTextEditorToken> windowTokens = <THTextEditorToken>[];

  for (
    int index = _firstEndingAfter(
      tokens.length,
      (int index) => tokens[index].end,
      startOffset,
    );
    (index < tokens.length) && (tokens[index].start < endOffset);
    index++
  ) {
    final THTextEditorToken token = tokens[index];

    windowTokens.add(
      THTextEditorToken(
        start: math.max(token.start, startOffset) - startOffset,
        end: math.min(token.end, endOffset) - startOffset,
        type: token.type,
      ),
    );
  }

  final List<TextRange> windowMatches = <TextRange>[];
  final int firstMatch = _firstEndingAfter(
    findMatches.length,
    (int index) => findMatches[index].end,
    startOffset,
  );
  int? windowActiveMatchIndex;

  for (
    int index = firstMatch;
    (index < findMatches.length) && (findMatches[index].start < endOffset);
    index++
  ) {
    final TextRange match = findMatches[index];

    if (index == activeMatchIndex) {
      windowActiveMatchIndex = windowMatches.length;
    }

    windowMatches.add(
      TextRange(
        start: math.max(match.start, startOffset) - startOffset,
        end: math.min(match.end, endOffset) - startOffset,
      ),
    );
  }

  return (windowTokens, windowMatches, windowActiveMatchIndex);
}

/// The first index from 0 to [count] whose end, from [endOf], is after
/// [offset]; [count] when there is none. The ends must be sorted.
int _firstEndingAfter(int count, int Function(int index) endOf, int offset) {
  int low = 0;
  int high = count;

  while (low < high) {
    final int middle = (low + high) ~/ 2;

    if (endOf(middle) <= offset) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }

  return low;
}

/// Builds the syntax overlay's spans of [content] in one merged pass over
/// [tokens] and [findMatches], both sorted and non-overlapping. Each span has
/// its token's color, or none outside tokens, and the find-match background
/// where a match covers it; the active match gets [activeFindMatchColor].
List<InlineSpan> buildTHTextEditorOverlaySpans({
  required String content,
  required List<THTextEditorToken> tokens,
  required Map<THTextEditorTokenType, Color> tokenColors,
  required List<TextRange> findMatches,
  required int? activeMatchIndex,
  required Color findMatchColor,
  required Color activeFindMatchColor,
}) {
  final List<InlineSpan> spans = <InlineSpan>[];
  final int contentLength = content.length;
  final int tokenCount = tokens.length;
  final int matchCount = findMatches.length;
  int tokenIndex = 0;
  int matchIndex = 0;
  int position = 0;

  while (position < contentLength) {
    while ((tokenIndex < tokenCount) && (tokens[tokenIndex].end <= position)) {
      tokenIndex++;
    }
    while ((matchIndex < matchCount) &&
        (findMatches[matchIndex].end <= position)) {
      matchIndex++;
    }

    int next = contentLength;
    Color? foregroundColor;
    Color? backgroundColor;

    if (tokenIndex < tokenCount) {
      final THTextEditorToken token = tokens[tokenIndex];

      if (token.start <= position) {
        foregroundColor = tokenColors[token.type];
        next = (token.end < next) ? token.end : next;
      } else {
        next = (token.start < next) ? token.start : next;
      }
    }

    if (matchIndex < matchCount) {
      final TextRange match = findMatches[matchIndex];

      if (match.start <= position) {
        backgroundColor = (matchIndex == activeMatchIndex)
            ? activeFindMatchColor
            : findMatchColor;
        next = (match.end < next) ? match.end : next;
      } else {
        next = (match.start < next) ? match.start : next;
      }
    }

    if (next > contentLength) {
      next = contentLength;
    }

    spans.add(
      TextSpan(
        text: content.substring(position, next),
        style: TextStyle(
          color: foregroundColor,
          backgroundColor: backgroundColor,
        ),
      ),
    );
    position = next;
  }

  return spans;
}
