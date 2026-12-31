// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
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

  /// A command word or option name isn't in lowercase, as `POINT`,
  /// `-Text` or `Smooth`: Therion matches them case-sensitively
  /// (`thmatch_token`), so it doesn't know it, while Mapiah reads it in any
  /// case.
  nameCase,

  /// A word outside quotes and brackets holds a non-ASCII space, like a
  /// non-breaking space: Therion counts only the characters up to the space
  /// as whitespace, so it reads one word where Mapiah reads two, as the
  /// unknown command `point<NBSP>1` in `point<NBSP>1 2 station`.
  nonAsciiSpace,

  /// The value of a multiple-choice option isn't in lowercase, as
  /// `-align TOP` or `smooth OFF`: Therion matches it case-sensitively
  /// (`thmatch_token`), so it rejects it, while Mapiah reads it in any case.
  valueCase,

  /// A station name (`-name`, `-station`) or scrap reference (`-scrap`)
  /// holds a double quote, which Therion rejects in a name. Mapiah keeps it,
  /// so the warning stays after Mapiah writes the line anew.
  quoteInName,

  /// The ID on an `endscrap` isn't its scrap's, or has a character Therion
  /// accepts on the `scrap` line but not there, as in `endscrap x.s`:
  /// Therion stops at it. The ID isn't needed.
  endscrapID,
}

/// A line of a `.th2` file that Mapiah accepts but Therion reads
/// differently, usually reporting an error.
class TH2FileWarning {
  final TH2FileWarningKind kind;

  /// The element whose line it is.
  final int mpID;

  /// The element's line as Therion reads it: continued lines joined, without
  /// the whitespace around it. For an element Mapiah wrote anew, which has
  /// no line yet, the part of the line the warning is about, as Mapiah
  /// writes it.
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

/// What the warnings say of a line of a `.th2` file, from its text only. Each
/// one is worked out when it is first needed.
class _TH2LineCheck {
  /// The line as Therion reads it.
  final String line;

  _TH2LineCheck(String originalLine)
    : line = TH2FileWarningAux.therionLine(originalLine);

  late final bool readsCommentDifferently =
      TH2FileWarningAux._readsCommentDifferently(line);
  late final bool hasNameNotInLowercase =
      TH2FileWarningAux._hasNameNotInLowercase(line);
  late final bool hasChoiceValueNotInLowercase =
      TH2FileWarningAux._hasChoiceValueNotInLowercase(line);
  late final bool hasNonAsciiSpaceInWord =
      TH2FileWarningAux._hasNonAsciiSpaceInWord(line);
}

class TH2FileWarningAux {
  const TH2FileWarningAux._();

  /// The checks made, by the text of the lines: the warnings of all the
  /// elements are asked for again after each edit, which leaves most lines as
  /// they were. Emptied when it has [mpTH2LineChecksMaxCount].
  static final Map<String, _TH2LineCheck> _lineChecks =
      <String, _TH2LineCheck>{};

  static int _lineChecksMadeCount = 0;

  /// How many lines were checked, other than those whose check was kept.
  @visibleForTesting
  static int get debugLineChecksMadeCount => _lineChecksMadeCount;

  static _TH2LineCheck _checkOf(String originalLine) {
    final _TH2LineCheck? kept = _lineChecks[originalLine];

    if (kept != null) {
      return kept;
    }

    if (_lineChecks.length >= mpTH2LineChecksMaxCount) {
      _lineChecks.clear();
    }
    _lineChecksMadeCount++;

    return _lineChecks[originalLine] = _TH2LineCheck(originalLine);
  }

  /// After the command word, as Therion's `thsplit_args` reads it: the
  /// arguments as written, then the comment's text, or null when there is
  /// none.
  static final Parser<(String, String?)> _therionArgumentsParser =
      (GrammarUtils.thWhitespaceOptional() &
              GrammarUtils.rawArguments() &
              GrammarUtils.thWhitespaceOptional() &
              (char(mpCommentChar) & any().star().flatten()).pick(1).optional())
          .map(
            (List<dynamic> values) =>
                (values[1] as String, values[3] as String?),
          );

  /// The whitespace characters Mapiah's grammar separates words at but
  /// Therion doesn't: every Unicode space above the ASCII range.
  static final RegExp _nonAsciiSpaceRegExp = RegExp(
    r'[\u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF]',
  );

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

      if (element is THEndscrap) {
        final TH2FileWarning? warning = _endscrapIDWarning(element, th2File);

        if (warning != null) {
          warnings.add(warning);
        }
      }
    }

    return warnings;
  }

  static TH2FileWarning? _endscrapIDWarning(
    THEndscrap endscrap,
    TH2File th2File,
  ) {
    final String id = endscrap.scrapTHID;

    if (id.isEmpty) {
      return null;
    }

    final THIsParentMixin parent = endscrap.parent(th2File: th2File);

    if ((parent is THScrap) && (parent.thID == id) && THIDAux.isKeyword(id)) {
      return null;
    }

    return TH2FileWarning(
      kind: TH2FileWarningKind.endscrapID,
      mpID: endscrap.mpID,
      sourceLine: endscrap.originalLineInTH2File.isEmpty
          ? 'endscrap $id'
          : therionLine(endscrap.originalLineInTH2File),
    );
  }

  /// The warnings on [element]'s line. An `endscrap`'s ID, which depends on
  /// its scrap, is checked by [warningsOf].
  static List<TH2FileWarning> warningsOfElement(THElement element) {
    if ((element is TH2File) ||
        (element is THComment) ||
        (element is THEmptyLine) ||
        (element is THMultilineCommentContent) ||
        (element is THUnrecognizedCommand) ||
        (element is THXTherionConfig) ||
        (element is THXTherionImageInsertConfig)) {
      return const <TH2FileWarning>[];
    }

    final List<TH2FileWarning> warnings = <TH2FileWarning>[];
    final bool hasLine = element.originalLineInTH2File.isNotEmpty;
    final _TH2LineCheck? check = hasLine
        ? _checkOf(element.originalLineInTH2File)
        : null;
    final String line = check?.line ?? '';
    final THCommandOption? quotedNameOption = _quotedNameOption(element);

    if (quotedNameOption != null) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.quoteInName,
          mpID: element.mpID,
          sourceLine: hasLine
              ? line
              : '-${quotedNameOption.typeToFile()} '
                    '${quotedNameOption.specToFile()}',
        ),
      );
    }

    if (check == null) {
      return warnings;
    }

    if (check.readsCommentDifferently) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.commentStart,
          mpID: element.mpID,
          sourceLine: line,
        ),
      );
    }

    if (check.hasNameNotInLowercase) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.nameCase,
          mpID: element.mpID,
          sourceLine: line,
        ),
      );
    }

    if (check.hasChoiceValueNotInLowercase) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.valueCase,
          mpID: element.mpID,
          sourceLine: line,
        ),
      );
    }

    // A line segment's options written on their own lines, as `smooth off`,
    // keep those lines in the options.
    if (element is THHasOptionsMixin) {
      for (final THCommandOption option in element.optionsMap.values) {
        if (option.originalLineInTH2File.isEmpty) {
          continue;
        }

        final _TH2LineCheck optionCheck = _checkOf(
          option.originalLineInTH2File,
        );
        final String optionLine = optionCheck.line;

        if (optionLine == line) {
          continue;
        }

        if (optionCheck.hasNameNotInLowercase) {
          warnings.add(
            TH2FileWarning(
              kind: TH2FileWarningKind.nameCase,
              mpID: element.mpID,
              sourceLine: optionLine,
            ),
          );
        }

        if (optionCheck.hasChoiceValueNotInLowercase) {
          warnings.add(
            TH2FileWarning(
              kind: TH2FileWarningKind.valueCase,
              mpID: element.mpID,
              sourceLine: optionLine,
            ),
          );
        }
      }
    }

    if (check.hasNonAsciiSpaceInWord) {
      warnings.add(
        TH2FileWarning(
          kind: TH2FileWarningKind.nonAsciiSpace,
          mpID: element.mpID,
          sourceLine: line,
        ),
      );
    }

    return warnings;
  }

  /// [element]'s station name or scrap reference option, when its value
  /// holds a double quote.
  static THCommandOption? _quotedNameOption(THElement element) {
    if (element is! THHasOptionsMixin) {
      return null;
    }

    final THCommandOption? station = element.getOption(
      THCommandOptionType.station,
    );

    if ((station is THStationNameCommandOption) &&
        station.name.contains(mpDoubleQuote)) {
      return station;
    }

    final THCommandOption? scrap = element.getOption(THCommandOptionType.scrap);

    if ((scrap is THScrapCommandOption) &&
        scrap.reference.contains(mpDoubleQuote)) {
      return scrap;
    }

    return null;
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
  static String? therionComment(String line) => therionWords(line).comment;

  /// [line] as Therion's `thsplit_word` and `thsplit_args` read it: its
  /// command word, its argument words as written, with their quotes or
  /// brackets, and its comment's text, without the `#` and the whitespace
  /// around it, or null when it has none. A line starting with `#` is all
  /// comment.
  static ({String command, List<String> arguments, String? comment})
  therionWords(String line) {
    final String trimmed = GrammarUtils.trimTherion(line);
    int commandEnd = 0;

    while ((commandEnd < trimmed.length) &&
        (trimmed.codeUnitAt(commandEnd) > mpMaxTherionWhitespaceCharCode)) {
      commandEnd++;
    }

    final String command = trimmed.substring(0, commandEnd);

    if (command.startsWith(mpCommentChar)) {
      return (
        command: '',
        arguments: const <String>[],
        comment: GrammarUtils.trimTherion(trimmed.substring(1)),
      );
    }

    final Result<(String, String?)> result = _therionArgumentsParser.parse(
      trimmed.substring(commandEnd),
    );

    if (result is! Success<(String, String?)>) {
      return (command: command, arguments: const <String>[], comment: null);
    }

    final (String arguments, String? comment) = result.value;

    return (
      command: command,
      arguments: GrammarUtils.splitArguments(arguments),
      comment: (comment == null) ? null : GrammarUtils.trimTherion(comment),
    );
  }

  /// The command words Mapiah's `.th2` grammar matches without regard to
  /// case.
  static const Set<String> _commandWords = <String>{
    'area',
    'comment',
    'encoding',
    'endarea',
    'endcomment',
    'endline',
    'endscrap',
    'join',
    'line',
    'point',
    'scrap',
  };

  /// The option names Mapiah's `.th2` grammar matches without regard to
  /// case (`TH2Grammar.optionName()`). Inside a `line` block they also start
  /// a line, without the `-`, as in `smooth off`.
  static const Set<String> _optionNames = <String>{
    'adjust',
    'align',
    'altitude',
    'anchors',
    'attr',
    'author',
    'border',
    'clip',
    'close',
    'context',
    'copyright',
    'cs',
    'direction',
    'dist',
    'explored',
    'flip',
    'from',
    'gradient',
    'head',
    'height',
    'id',
    'l-size',
    'mark',
    'name',
    'orient',
    'orientation',
    'outline',
    'place',
    'projection',
    'rebelays',
    'reverse',
    'scale',
    'scrap',
    'size',
    'sketch',
    'smooth',
    'station',
    'station-names',
    'stations',
    'subtype',
    'text',
    'title',
    'value',
    'visibility',
    'walls',
  };

  /// Whether [line]'s command word, or one of its option names outside
  /// quotes and brackets, is one Mapiah reads in any case but isn't in
  /// lowercase.
  static bool _hasNameNotInLowercase(String line) {
    if (_isTherionCommentLine(line)) {
      return false;
    }

    final ({String command, List<String> arguments, String? comment}) words =
        therionWords(line);
    final String command = words.command;
    final String lowercaseCommand = command.toLowerCase();

    if ((command != lowercaseCommand) &&
        (_commandWords.contains(lowercaseCommand) ||
            _optionNames.contains(lowercaseCommand))) {
      return true;
    }

    return words.arguments.any((String word) {
      if (!word.startsWith('-') || (word.length < 2)) {
        return false;
      }

      final String name = word.substring(1);
      final String lowercaseName = name.toLowerCase();

      return (name != lowercaseName) && _optionNames.contains(lowercaseName);
    });
  }

  /// The multiple-choice options, whose values are keywords Mapiah reads in
  /// any case (`TH2FileParser._injectMultipleChoiceCommandOption()` and
  /// `_injectMultipleChoiceWithPointChoiceCommandOption()`).
  static const Set<String> _choiceOptionNames = <String>{
    'adjust',
    'align',
    'anchors',
    'border',
    'clip',
    'close',
    'direction',
    'flip',
    'gradient',
    'head',
    'outline',
    'place',
    'rebelays',
    'reverse',
    'smooth',
    'visibility',
    'walls',
  };

  /// Whether the value of a multiple-choice option of [line], written after
  /// `-<name>` or, for a line option on its own line, after its name, isn't
  /// in lowercase.
  static bool _hasChoiceValueNotInLowercase(String line) {
    if (_isTherionCommentLine(line)) {
      return false;
    }

    final ({String command, List<String> arguments, String? comment}) words =
        therionWords(line);

    bool isNotInLowercase(String value) =>
        !value.startsWith(mpDoubleQuote) &&
        !value.startsWith('[') &&
        (value != value.toLowerCase());

    if (_choiceOptionNames.contains(words.command.toLowerCase()) &&
        words.arguments.isNotEmpty &&
        isNotInLowercase(words.arguments.first)) {
      return true;
    }

    for (int index = 0; index < words.arguments.length - 1; index++) {
      final String word = words.arguments[index];

      if (word.startsWith('-') &&
          _choiceOptionNames.contains(word.substring(1).toLowerCase()) &&
          isNotInLowercase(words.arguments[index + 1])) {
        return true;
      }
    }

    return false;
  }

  /// Whether a word of [line] outside quotes and brackets, as Therion splits
  /// it, holds a non-ASCII space.
  static bool _hasNonAsciiSpaceInWord(String line) {
    if (!_nonAsciiSpaceRegExp.hasMatch(line) || _isTherionCommentLine(line)) {
      return false;
    }

    final ({String command, List<String> arguments, String? comment}) words =
        therionWords(line);

    return <String>[words.command, ...words.arguments].any(
      (String word) =>
          !word.startsWith(mpDoubleQuote) &&
          !word.startsWith('[') &&
          _nonAsciiSpaceRegExp.hasMatch(word),
    );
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
