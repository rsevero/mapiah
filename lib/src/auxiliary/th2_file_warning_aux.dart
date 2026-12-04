// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th2_grammar.dart';
import 'package:petitparser/petitparser.dart';

/// What a [TH2FileWarning] is about.
enum TH2FileWarningKind {
  /// Mapiah and Therion read the line's comment differently: Therion starts
  /// a comment only at a `#` that begins a word, outside quotes and
  /// brackets, so it reads no comment in `station#x` and one in `-text #b`.
  commentStart,
}

/// A line of a `.th2` file that Mapiah accepts but Therion reads
/// differently, usually reporting an error.
class TH2FileWarning {
  final TH2FileWarningKind kind;

  /// The element whose line it is.
  final int mpID;

  /// The element's line as Therion reads it: continued lines joined, without
  /// the whitespace around it.
  final String sourceLine;

  const TH2FileWarning({
    required this.kind,
    required this.mpID,
    required this.sourceLine,
  });

  @override
  String toString() =>
      'TH2FileWarning(kind: $kind, mpID: $mpID, sourceLine: $sourceLine)';
}

class TH2FileWarningAux {
  const TH2FileWarningAux._();

  /// After the command word, as Therion's `thsplit_args` reads it: the
  /// arguments, then the comment's text, or null when there is none.
  static final Parser<String?> _therionCommentParser =
      (GrammarUtils.thWhitespaceOptional() &
              GrammarUtils.rawArguments() &
              GrammarUtils.thWhitespaceOptional() &
              (char(mpCommentChar) & any().star().flatten()).pick(1).optional())
          .map((List<dynamic> values) => values[3] as String?);

  /// The parsers of [TH2Grammar] a line of a `.th2` file can be read with,
  /// as `TH2FileParser` reads it in each context.
  static final List<Parser> _mapiahLineParsers = () {
    final TH2Grammar grammar = TH2Grammar();

    return <Parser>[
      grammar.buildFrom(grammar.th2FileFirstLineStart()),
      grammar.buildFrom(grammar.th2FileStart()),
      grammar.buildFrom(grammar.scrapStart()),
      grammar.buildFrom(grammar.lineStart()),
      grammar.buildFrom(grammar.areaStart()),
    ];
  }();

  /// The warnings on the lines of [th2File]'s elements, in the order of the
  /// elements' MPIDs. Derived from the elements as they are, so they follow
  /// every edit; an element written anew by Mapiah has no line to warn on.
  static List<TH2FileWarning> warningsOf(TH2File th2File) {
    final List<TH2FileWarning> warnings = <TH2FileWarning>[];

    for (final THElement element in th2File.elements.values) {
      warnings.addAll(warningsOfElement(element));
    }

    return warnings;
  }

  /// The warnings on [element]'s line.
  static List<TH2FileWarning> warningsOfElement(THElement element) {
    if ((element is TH2File) ||
        (element is THComment) ||
        (element is THEmptyLine) ||
        (element is THMultilineCommentContent) ||
        (element is THXTherionConfig) ||
        (element is THXTherionImageInsertConfig) ||
        element.originalLineInTH2File.isEmpty) {
      return const <TH2FileWarning>[];
    }

    final String line = therionLine(element.originalLineInTH2File);
    final List<TH2FileWarning> warnings = <TH2FileWarning>[];

    if (_readsCommentDifferently(line)) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.commentStart,
          mpID: element.mpID,
          sourceLine: line,
        ),
      );
    }

    return warnings;
  }

  /// [originalLine], one or more physical lines, as Therion's
  /// `thinput::read_line` gives it: a line ending in a backslash joined with
  /// the next, then the whitespace around it dropped.
  static String therionLine(String originalLine) {
    final List<String> physicalLines = originalLine
        .replaceAll('\r\n', '\n')
        .split('\n');
    String line = '';
    bool continues = true;

    for (final String physicalLine in physicalLines) {
      if (!continues) {
        break;
      }

      continues = GrammarUtils.isContinuedLine(physicalLine);
      line = continues
          ? GrammarUtils.joinContinuedLine('$line$physicalLine', '')
          : '$line$physicalLine';
    }

    return GrammarUtils.trimTherion(line);
  }

  /// The text of [line]'s comment as Therion reads it, without the `#` and
  /// the whitespace around it, or null when it has none.
  static String? therionComment(String line) {
    final String trimmed = GrammarUtils.trimTherion(line);
    int commandEnd = 0;

    while ((commandEnd < trimmed.length) &&
        (trimmed.codeUnitAt(commandEnd) > mpMaxTherionWhitespaceCharCode)) {
      commandEnd++;
    }

    final String command = trimmed.substring(0, commandEnd);

    if (command.startsWith(mpCommentChar)) {
      return GrammarUtils.trimTherion(trimmed.substring(1));
    }

    final Result<String?> result = _therionCommentParser.parse(
      trimmed.substring(commandEnd),
    );
    final String? comment = (result is Success<String?>) ? result.value : null;

    return (comment == null) ? null : GrammarUtils.trimTherion(comment);
  }

  /// Whether Mapiah reads [line]'s comment differently from Therion. A line
  /// Therion reads whole as a comment, as Mapiah's and xTherion's settings
  /// are, is never read differently: Therion ignores it.
  static bool _readsCommentDifferently(String line) {
    if (!line.contains(mpCommentChar) || _isTherionCommentLine(line)) {
      return false;
    }

    final (bool isParsed, String? mapiah) = mapiahComment(line);

    return isParsed && (therionComment(line) != mapiah);
  }

  static bool _isTherionCommentLine(String line) =>
      GrammarUtils.trimTherion(line).startsWith(mpCommentChar);

  /// Whether Mapiah's grammar reads [line] in any of the contexts a `.th2`
  /// line can be in and, if so, the text of its comment, without the `#`
  /// and the whitespace around it, or null when it has none. An element's
  /// own comment can't stand for it: Mapiah moves the comment of a line
  /// option to the line segment before it.
  static (bool, String?) mapiahComment(String line) {
    for (final Parser parser in _mapiahLineParsers) {
      final Result<dynamic> result = parser.parse(line);

      if (result is Success) {
        final String? comment = _sameLineComment(result.value);

        return (
          true,
          (comment == null)
              ? null
              : GrammarUtils.trimTherion(
                  comment.startsWith(mpCommentChar)
                      ? comment.substring(1)
                      : comment,
                ),
        );
      }
    }

    return (false, null);
  }

  /// The text of the first same-line or full-line comment in [parsed], a
  /// [TH2Grammar] parse result, with its `#`.
  static String? _sameLineComment(dynamic parsed) {
    if (parsed is! List) {
      return null;
    }

    if ((parsed.length == 2) &&
        ((parsed[0] == 'samelinecomment') ||
            (parsed[0] == 'fulllinecomment')) &&
        (parsed[1] is String)) {
      return parsed[1] as String;
    }

    for (final dynamic item in parsed) {
      final String? comment = _sameLineComment(item);

      if (comment != null) {
        return comment;
      }
    }

    return null;
  }
}
