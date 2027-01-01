// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:petitparser/petitparser.dart';

/// Shared grammar utilities and token parsers used by PetitParser grammars.
class GrammarUtils {
  /// Case-insensitive string matcher.
  static Parser stringIgnoreCase(String s) {
    return string(s, ignoreCase: true);
  }

  /// Whitespace parser matching one or more spaces and tabs.
  static Parser thWhitespace() {
    return anyOf(mpWhitespaceChars).plus();
  }

  /// Optional whitespace parser matching zero or more spaces and tabs.
  static Parser thWhitespaceOptional() {
    return anyOf(mpWhitespaceChars).star();
  }

  /// Quoted string parser matching "..." with each "" read as one ".
  ///
  /// As in Therion's `thsplit_args`, a quoted string left open runs to the
  /// end of the line, where Therion keeps its "" as read and, having trimmed
  /// the line, drops trailing whitespace.
  static Parser quotedString() {
    final Parser content =
        (string('$mpDoubleQuote$mpDoubleQuote') | noneOf('$mpDoubleQuote\n'))
            .star()
            .flatten();
    final Parser closed = (char(mpDoubleQuote) & content & char(mpDoubleQuote))
        .map(
          (dynamic value) => ((value as List<dynamic>)[1] as String).replaceAll(
            mpDoubleQuotePair,
            mpDoubleQuote,
          ),
        );
    final Parser unclosed =
        (char(mpDoubleQuote) & content & (char('\n') | endOfInput()).and()).map(
          (dynamic value) =>
              trimRightTherion((value as List<dynamic>)[1] as String),
        );

    return closed | unclosed;
  }

  /// Unquoted string parser matching a word of non-whitespace characters.
  ///
  /// As in Therion's `thsplit_args`, a word starting with a double quote or
  /// a bracket is quoted, and one starting with `#` starts a comment, but
  /// any of them inside a word is part of it.
  static Parser unquotedString() {
    return (noneOf('$mpWhitespaceChars$mpDoubleQuote[$mpCommentChar') &
            noneOf(mpWhitespaceChars).star())
        .flatten();
  }

  /// Bracket string parser with template content.
  static Parser bracketStringTemplate(Parser content) {
    return (char('[') & content & char(']')).pick(1);
  }

  /// General bracket string parser matching [...]. As in Therion's
  /// `thsplit_args`, brackets nest: `[a [b] c]` is `a [b] c`.
  static Parser bracketStringGeneral() {
    final SettableParser nested = undefined();

    nested.set(char('[') & (noneOf('[]\n') | nested).star() & char(']'));

    return bracketStringTemplate((noneOf('[]\n') | nested).star().flatten());
  }

  /// One argument word as written, with its quotes or brackets: quoted,
  /// bracketed or unquoted. As in Therion's `thsplit_args`, a bracket left
  /// open runs to the end of the line, and a word starting with `#` starts a
  /// comment, so it isn't a word.
  static Parser rawArgumentWord() {
    return (quotedString() |
            bracketStringGeneral() |
            (char('[') & noneOf('\n').star()) |
            unquotedString())
        .flatten();
  }

  /// The arguments of a command as written, up to a comment or the end of
  /// the line, without surrounding whitespace; empty when there are none.
  /// As in Therion's `thsplit_args`, a `#` starts a comment only at the
  /// start of a word, outside quotes and brackets.
  static Parser<String> rawArguments() {
    return (rawArgumentWord() &
            (thWhitespaceOptional() & rawArgumentWord()).star())
        .optional()
        .flatten();
  }

  static final Parser _rawArgumentWordsParser =
      (thWhitespaceOptional() & rawArgumentWord())
          .pick(1)
          .star()
          .skip(after: thWhitespaceOptional())
          .end();

  static final Parser _argumentValueParser =
      (quotedString() |
              bracketStringGeneral() |
              (char('[') & noneOf('\n').star().flatten()).pick(1) |
              any().star().flatten())
          .end();

  /// The words of [arguments], as [rawArguments] gives them, each as written
  /// with its quotes or brackets.
  static List<String> splitArguments(String arguments) {
    final Result<dynamic> result = _rawArgumentWordsParser.parse(arguments);

    if (result is! Success) {
      return arguments.isEmpty ? <String>[] : <String>[arguments];
    }

    return (result.value as List<dynamic>).cast<String>();
  }

  static final Parser _lineArgumentsParser =
      (thWhitespaceOptional() & rawArguments()).pick(1);

  /// The words of the whole [line], as [splitArguments] gives them, up to
  /// its comment: a command's keyword and its arguments, or the readings of
  /// a data line. Empty for an empty or comment-only line.
  static List<String> lineWords(String line) {
    final Result<dynamic> result = _lineArgumentsParser.parse(line);
    final String arguments = (result is Success) ? result.value as String : '';

    return splitArguments(arguments);
  }

  /// The value of [word], one of the words [splitArguments] gives: without
  /// its quotes, with each `""` read as `"`, or without its brackets.
  static String argumentValue(String word) {
    final Result<dynamic> result = _argumentValueParser.parse(word);

    return (result is Success) ? result.value as String : word;
  }

  /// Optional trailing whitespace and inline comment (`# ...`), as text:
  /// the whitespace and comment as written, empty when there is neither.
  /// Trailing whitespace is consumed even when no comment follows, so
  /// commands without a free-form argument tail (e.g. `input file.th   `)
  /// still match.
  static Parser trailingComment() {
    return (thWhitespaceOptional() &
            (char(mpCommentChar) &
                    any().starLazy(char('\n') | char('\r') | endOfInput()))
                .optional())
        .flatten();
  }

  /// The trailing comment in [trailingCommentText], a [trailingComment]
  /// result, with the whitespace before it, or empty when it holds no
  /// comment.
  static String commentWithSpacing(String trailingCommentText) {
    return trailingCommentText.contains(mpCommentChar)
        ? trailingCommentText
        : '';
  }

  /// The whitespace, as Therion counts it, at the start of [line].
  static String leadingWhitespace(String line) {
    int end = 0;

    while ((end < line.length) &&
        (line.codeUnitAt(end) <= mpMaxTherionWhitespaceCharCode) &&
        (line.codeUnitAt(end) != mpLineFeedByte)) {
      end++;
    }

    return line.substring(0, end);
  }

  /// A regular expression character class matching the characters Therion
  /// counts as whitespace in a line, the [mpWhitespaceChars]: every
  /// character up to the space but the line feed.
  static const String whitespaceRegExpClass = r'[\x00-\x09\x0B-\x20]';

  /// The class of the characters [whitespaceRegExpClass] doesn't match.
  static const String nonWhitespaceRegExpClass = r'[^\x00-\x09\x0B-\x20]';

  /// A regular expression matching a line whose command word, the first
  /// word as Therion's `thsplit_word` finds it, is [keywordPattern], case
  /// ignored, followed by [restPattern].
  static RegExp commandRegExp(
    String keywordPattern, [
    String restPattern = '',
  ]) {
    return RegExp(
      '^$whitespaceRegExpClass*(?:$keywordPattern)'
      '(?=$whitespaceRegExpClass|\$)$restPattern',
      caseSensitive: false,
    );
  }

  /// [text] without the characters Therion counts as whitespace at either
  /// end.
  static String trimTherion(String text) {
    int start = 0;

    while ((start < text.length) &&
        (text.codeUnitAt(start) <= mpMaxTherionWhitespaceCharCode)) {
      start++;
    }

    return trimRightTherion(text.substring(start));
  }

  /// [text] with the line continued on [nextLine] as Therion's
  /// `thinput::read_line` joins them: the trailing whitespace and backslash
  /// dropped, and nothing put in between.
  static String joinContinuedLine(String text, String nextLine) {
    final String trimmedText = trimRightTherion(text);

    return '${trimmedText.substring(0, trimmedText.length - 1)}$nextLine';
  }

  /// Whether [text], once its trailing whitespace is dropped as Therion
  /// does, ends with the backslash that continues it on the next line.
  static bool isContinuedLine(String text) =>
      trimRightTherion(text).endsWith(r'\');

  /// [text] without the characters Therion counts as whitespace at its end.
  static String trimRightTherion(String text) {
    int end = text.length;

    while ((end > 0) &&
        (text.codeUnitAt(end - 1) <= mpMaxTherionWhitespaceCharCode)) {
      end--;
    }

    return text.substring(0, end);
  }

  static final RegExp _lookupStartRegExp = commandRegExp('lookup');

  static final RegExp _lookupEndRegExp = commandRegExp('endlookup');

  /// Whether the line after the command [line] is inside a
  /// `lookup ... endlookup`, given whether [line] itself is, as
  /// [isInsideLookup] says.
  static bool isInsideLookupAfter(String line, {required bool isInsideLookup}) {
    return isInsideLookup
        ? !_lookupEndRegExp.hasMatch(line)
        : _lookupStartRegExp.hasMatch(line);
  }

  /// A row of a `lookup`: a value or a range of values, a color and a label,
  /// as `[400 420] [43 60 90] [Flooded]`. Unlike a command, its first word
  /// can be quoted or bracketed. Gives the same map as the fallback command
  /// of the grammars, with the first word as written.
  static Parser lookupRow() {
    return (thWhitespaceOptional() &
            rawArgumentWord() &
            thWhitespaceOptional() &
            rawArguments() &
            trailingComment() &
            endOfInput())
        .map((dynamic value) {
          final List<dynamic> list = value as List<dynamic>;

          return <String, dynamic>{
            'type': 'general',
            'keyword': list[1] as String,
            'rawArguments': list[3] as String,
          };
        });
  }

  /// Any string parser matching quoted, bracketed, or unquoted strings. As
  /// in Therion, a quoted or bracketed one can be followed by the next word
  /// without whitespace: follow it with [thWhitespaceOptional].
  static Parser anyString() {
    return quotedString() | bracketStringGeneral() | unquotedString();
  }

  /// A number without its sign, in the forms Therion's strtod reads: digits
  /// with an optional decimal separator and digits after it (`5`, `5.`,
  /// `5.25`) or a decimal separator and digits (`.25`), then an optional
  /// exponent (`1e3`, `1.5E-2`). As a regular expression source, for the
  /// parsers that read numbers with regular expressions.
  static const String unsignedNumberRegExpSource =
      r'(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?';

  /// [unsignedNumberRegExpSource] with an optional sign.
  static const String numberRegExpSource = '[+-]?$unsignedNumberRegExpSource';

  /// A number without its sign, as [unsignedNumberRegExpSource] describes.
  static Parser unsignedNumber() {
    return (((digit().plus() & (char('.') & digit().star()).optional()) |
                (char('.') & digit().plus())) &
            (pattern('eE') & pattern('-+').optional() & digit().plus())
                .optional())
        .flatten();
  }

  /// A number with an optional sign, in the forms Therion's strtod reads.
  static Parser number() {
    return (pattern('-+').optional() & unsignedNumber()).flatten();
  }

  /// A number with an explicit plus sign, as `+123` or `+.5`.
  static Parser plusNumber() {
    return (char('+') & unsignedNumber()).flatten();
  }

  /// A number with a minus sign, as `-123` or `-1e2`.
  static Parser minusNumber() {
    return (char('-') & unsignedNumber()).flatten();
  }

  /// Comment parser template.
  static Parser commentTemplate(String commentType) {
    return (char(mpCommentChar) & any().star()).flatten().trim().map(
      (dynamic value) => [commentType, (value as String).trim()],
    );
  }

  /// Full line comment parser.
  static Parser fullLineComment() {
    return commentTemplate('fulllinecomment').map((dynamic value) => [value]);
  }

  /// End-of-line comment parser.
  static Parser endLineComment() {
    return commentTemplate('samelinecomment');
  }
}
