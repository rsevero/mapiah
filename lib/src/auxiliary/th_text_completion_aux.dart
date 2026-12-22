// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/auxiliary/th2_text_completion_vocabulary.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_name_rules.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_vocabulary.dart';

export 'package:mapiah/src/auxiliary/th_text_completion_types.dart';

/// A number that starts with `-`, such as a negative clino reading, which is
/// not an option.
final RegExp _thTextCompletionNegativeNumberRegExp = RegExp(r'^-[\d.]');

/// The words to suggest at a text editor's caret, and inserting one of them.
///
/// Like the syntax highlighter, it reads the text shallowly, line by line:
/// the caret's logical line (joining `\`-continued lines) and the first word
/// of each line before it, to know the open blocks. The grammars remain the
/// only authority on what is valid.
abstract final class THTextCompletionAux {
  /// What to suggest at [value]'s caret, or `null` when nothing.
  ///
  /// [isExplicit] is a request by the user (Ctrl+Space): it also suggests
  /// with no word typed yet, and when the only suggestion is the word
  /// already typed. [names] are read only where names are suggested.
  static THTextCompletionResult? complete({
    required TextEditingValue value,
    required THTextCompletionDialect dialect,
    THTextCompletionNames? names,
    bool isExplicit = false,
  }) {
    final TextSelection selection = value.selection;

    if (!selection.isValid || !selection.isCollapsed) {
      return null;
    }

    final String text = value.text;
    final int caret = selection.baseOffset;

    if (caret > text.length) {
      return null;
    }

    final int lineStart = _lineStartOf(text, caret);
    int wordStart = caret;

    while ((wordStart > lineStart) &&
        isWordCharacter(text.codeUnitAt(wordStart - 1))) {
      wordStart--;
    }

    final String word = text.substring(wordStart, caret);
    final String lowerWord = word.toLowerCase();

    if (lowerWord.isEmpty && !isExplicit) {
      return null;
    }

    if (_thTextCompletionNegativeNumberRegExp.hasMatch(lowerWord)) {
      return null;
    }

    /// The caret's logical line before the word, from the first of the
    /// physical lines `\` joins into it.
    String before = text.substring(lineStart, wordStart);
    int logicalStart = lineStart;

    while (logicalStart > 0) {
      final int previousEnd = logicalStart - 1;
      final int previousStart = _lineStartOf(text, previousEnd);
      String previousLine = text.substring(previousStart, previousEnd);

      if (previousLine.endsWith('\r')) {
        previousLine = previousLine.substring(0, previousLine.length - 1);
      }

      if (!previousLine.endsWith(r'\')) {
        break;
      }

      before = '${previousLine.substring(0, previousLine.length - 1)} $before';
      logicalStart = previousStart;
    }

    final List<String>? words = _splitWords(before);

    /// In a comment or a quoted or bracketed value.
    if (words == null) {
      return null;
    }

    final List<_THTextCompletionOpenBlock> blocks = _openBlocks(
      text,
      logicalStart,
      dialect,
    );
    final String? innermostBlock = blocks.isEmpty ? null : blocks.last.word;
    final String context = (innermostBlock == null)
        ? ''
        : _contextOf(innermostBlock);
    final List<THTextCompletionItem> candidates = <THTextCompletionItem>[];
    final THTextCompletionNames projectNames =
        names ?? THTextCompletionNames.empty;
    final List<THTextCompletionBlock> nameBlocks = <THTextCompletionBlock>[
      for (final _THTextCompletionOpenBlock block in blocks)
        (word: block.word, lineStart: block.lineStart),
    ];

    if (words.isEmpty && lowerWord.startsWith('-')) {
      return null;
    }

    if (dialect == THTextCompletionDialect.th2) {
      final String lineType = (context == 'line')
          ? _th2LineTypeAt(text, blocks.last.lineStart)
          : '';

      candidates.addAll(
        words.isEmpty
            ? <THTextCompletionItem>[
                if (innermostBlock != null) _blockEndItem(innermostBlock),
                ...TH2TextCompletionVocabulary.firstWords(
                  context: context,
                  lineType: lineType,
                  allowsEncoding:
                      (innermostBlock == null) &&
                      !_hasCommandBefore(text, logicalStart),
                ),
              ]
            : THTextCompletionNameRules.isTH2Join(context, words)
            /// Written as in a `.th` file.
            ? _following(
                THTextCompletionDialect.thData,
                '',
                words,
                isOption: lowerWord.startsWith('-'),
              )
            : TH2TextCompletionVocabulary.following(
                context: context,
                lineType: lineType,
                words: words,
                lowerWord: lowerWord,
                isOption: lowerWord.startsWith('-'),
              ),
      );
    } else if (words.isEmpty) {
      candidates.addAll(_firstWords(dialect, innermostBlock, context));
    } else {
      candidates.addAll(
        _following(
          dialect,
          context,
          words,
          isOption: lowerWord.startsWith('-'),
        ),
      );
    }

    if (words.isEmpty) {
      candidates.addAll(
        THTextCompletionNameRules.firstWords(
          dialect: dialect,
          context: context,
          text: text,
          logicalStart: logicalStart,
          blocks: nameBlocks,
          names: projectNames,
        ),
      );
    } else {
      candidates.addAll(
        THTextCompletionNameRules.following(
          dialect: dialect,
          context: context,
          text: text,
          logicalStart: logicalStart,
          blocks: nameBlocks,
          words: words,
          word: word,
          names: projectNames,
        ),
      );
    }

    final List<THTextCompletionItem> items = _filter(
      words.isEmpty ? _withBlockEnds(candidates, dialect, context) : candidates,
      lowerWord,
    );

    if (items.isEmpty) {
      return null;
    }

    if (!isExplicit &&
        (items.length == 1) &&
        (items.first.label.toLowerCase() == lowerWord)) {
      return null;
    }

    return THTextCompletionResult(
      replaceRange: TextRange(start: wordStart, end: caret),
      items: items,
    );
  }

  /// [value] with [item] inserted in place of [result]'s word, the caret
  /// after it.
  ///
  /// With [addsBlockEnd], a word that opens a block also gets the block's
  /// `end…` below its line, at the line's indentation, with an empty line
  /// one level deeper between them, the lines broken with [lineEnding];
  /// unless the block is already closed below. The caret stays after the
  /// word.
  static TextEditingValue apply(
    TextEditingValue value,
    THTextCompletionResult result,
    THTextCompletionItem item, {
    bool addsBlockEnd = false,
    String lineEnding = mpUnixLineBreak,
  }) {
    final TextRange range = result.replaceRange;
    String text = value.text.replaceRange(
      range.start,
      range.end,
      item.insertText,
    );
    int caret = range.start + item.insertText.length;

    if (item.addsSpace) {
      final bool isSpaceNext =
          (caret < text.length) &&
          ((text[caret] == ' ') || (text[caret] == '\t'));

      if (!isSpaceNext) {
        text = text.replaceRange(caret, caret, ' ');
      }

      caret++;
    }

    final String? blockEnd = item.blockEnd;

    if (addsBlockEnd && (blockEnd != null)) {
      text = _withBlockEnd(text, caret, blockEnd, lineEnding);
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  /// [candidates], the ones that open a block in [context] with their
  /// `end…`. `source` is left out: it mostly names a file on its own line,
  /// without an `endsource`.
  static List<THTextCompletionItem> _withBlockEnds(
    List<THTextCompletionItem> candidates,
    THTextCompletionDialect dialect,
    String context,
  ) {
    final Set<String> openers = _nestedBlocks(dialect, context);

    return <THTextCompletionItem>[
      for (final THTextCompletionItem item in candidates)
        ((item.kind == THTextCompletionKind.keyword) &&
                (item.label != 'source') &&
                openers.contains(item.label))
            ? item.withBlockEnd(
                THTextCompletionVocabulary.blockEnds[item.label]!,
              )
            : item,
    ];
  }

  /// [text] with [blockEnd] added below the line of [caret], which opens
  /// the block it closes, unless that block is already closed below.
  static String _withBlockEnd(
    String text,
    int caret,
    String blockEnd,
    String lineEnding,
  ) {
    final int lineStart = _lineStartOf(text, caret);
    int lineEnd = text.indexOf('\n', caret);

    if (lineEnd == -1) {
      lineEnd = text.length;
    }

    final String indent = text.substring(
      lineStart,
      _indentEnd(text, lineStart, lineEnd),
    );

    if (_isClosedBelow(text, lineEnd, blockEnd, indent)) {
      return text;
    }

    if ((lineEnd > lineStart) && (text[lineEnd - 1] == '\r')) {
      lineEnd--;
    }

    return text.replaceRange(
      lineEnd,
      lineEnd,
      '$lineEnding$indent$mpIndentation$lineEnding$indent$blockEnd',
    );
  }

  /// Where the blanks that start the line from [lineStart] to [lineEnd]
  /// end.
  static int _indentEnd(String text, int lineStart, int lineEnd) {
    int indentEnd = lineStart;

    while ((indentEnd < lineEnd) &&
        ((text[indentEnd] == ' ') || (text[indentEnd] == '\t'))) {
      indentEnd++;
    }

    return indentEnd;
  }

  /// Whether a line after [from] already holds the [blockEnd] that closes
  /// the block opened at [indent]: the first `end…` below that closes no
  /// block opened after [from] is [blockEnd], at [indent]. One at another
  /// indentation closes a block around it, such as a survey in a survey.
  static bool _isClosedBelow(
    String text,
    int from,
    String blockEnd,
    String indent,
  ) {
    final List<String> innerBlocks = <String>[];
    int lineStart = from + 1;

    while (lineStart <= text.length) {
      int lineEnd = text.indexOf('\n', lineStart);

      if (lineEnd == -1) {
        lineEnd = text.length;
      }

      final int wordStart = _indentEnd(text, lineStart, lineEnd);
      int wordEnd = wordStart;

      while ((wordEnd < lineEnd) && isWordCharacter(text.codeUnitAt(wordEnd))) {
        wordEnd++;
      }

      final String firstWord = text.substring(wordStart, wordEnd).toLowerCase();

      if (THTextCompletionVocabulary.blockEnds.containsValue(firstWord)) {
        final int closedIndex = innerBlocks.lastIndexWhere(
          (String block) =>
              THTextCompletionVocabulary.blockEnds[block] == firstWord,
        );

        if (closedIndex != -1) {
          innerBlocks.removeRange(closedIndex, innerBlocks.length);
        } else {
          return (firstWord == blockEnd) &&
              (text.substring(lineStart, wordStart) == indent);
        }
      } else if (THTextCompletionVocabulary.blockEnds.containsKey(firstWord) &&
          ((firstWord != 'source') || _isRestBlank(text, wordEnd, lineEnd))) {
        innerBlocks.add(firstWord);
      }

      lineStart = lineEnd + 1;
    }

    return false;
  }

  static int _lineStartOf(String text, int offset) {
    if (offset <= 0) {
      return 0;
    }

    return text.lastIndexOf('\n', offset - 1) + 1;
  }

  /// Letters, digits and `_ - . / @ :`, as Therion words use them.
  static bool isWordCharacter(int char) {
    return ((char >= 0x61) && (char <= 0x7A)) ||
        ((char >= 0x41) && (char <= 0x5A)) ||
        ((char >= 0x30) && (char <= 0x39)) ||
        (char == 0x5F) ||
        (char == 0x2D) ||
        (char == 0x2E) ||
        (char == 0x2F) ||
        (char == 0x40) ||
        (char == 0x3A);
  }

  /// Whether [word] is an option, such as `-title`, not a negative number.
  static bool isOptionWord(String word) {
    return (word.length > 1) &&
        word.startsWith('-') &&
        !_thTextCompletionNegativeNumberRegExp.hasMatch(word);
  }

  /// The words of [line] before any comment, a quoted or bracketed value
  /// counting as one.
  static List<String> lineWords(String line) {
    return _splitWords(line, stopsAtComment: true)!;
  }

  /// The words of [line], a quoted or bracketed value counting as one, or
  /// `null` when [line] ends in a comment or inside such a value, unless
  /// [stopsAtComment], which gives the words before them.
  static List<String>? _splitWords(String line, {bool stopsAtComment = false}) {
    final List<String> words = <String>[];
    final StringBuffer current = StringBuffer();
    bool isInQuote = false;
    bool isInBracket = false;

    void endWord() {
      if (current.isNotEmpty) {
        words.add(current.toString());
        current.clear();
      }
    }

    for (int index = 0; index < line.length; index++) {
      final String char = line[index];

      if (isInQuote) {
        current.write(char);

        if (char == '"') {
          isInQuote = false;
        }

        continue;
      }

      if (isInBracket) {
        current.write(char);

        if (char == ']') {
          isInBracket = false;
        }

        continue;
      }

      switch (char) {
        case '#':
          if (!stopsAtComment) {
            return null;
          }

          endWord();

          return words;
        case '"':
          isInQuote = true;
          current.write(char);
        case '[':
          isInBracket = true;
          current.write(char);
        case ' ':
        case '\t':
        case '\r':
          endWord();
        default:
          current.write(char);
      }
    }

    if ((isInQuote || isInBracket) && !stopsAtComment) {
      return null;
    }

    endWord();

    return words;
  }

  /// The blocks open at [end], outermost first, from the first word of each
  /// line before it.
  static List<_THTextCompletionOpenBlock> _openBlocks(
    String text,
    int end,
    THTextCompletionDialect dialect,
  ) {
    final List<_THTextCompletionOpenBlock> blocks =
        <_THTextCompletionOpenBlock>[];
    int lineStart = 0;

    while (lineStart < end) {
      int lineEnd = text.indexOf('\n', lineStart);

      if ((lineEnd == -1) || (lineEnd > end)) {
        lineEnd = end;
      }

      int wordStart = lineStart;

      while ((wordStart < lineEnd) &&
          ((text[wordStart] == ' ') || (text[wordStart] == '\t'))) {
        wordStart++;
      }

      int wordEnd = wordStart;

      while ((wordEnd < lineEnd) && isWordCharacter(text.codeUnitAt(wordEnd))) {
        wordEnd++;
      }

      if (wordEnd > wordStart) {
        final String firstWord = text
            .substring(wordStart, wordEnd)
            .toLowerCase();
        final int closedIndex = blocks.lastIndexWhere(
          (_THTextCompletionOpenBlock block) =>
              THTextCompletionVocabulary.blockEnds[block.word] == firstWord,
        );

        if (closedIndex != -1) {
          blocks.removeRange(closedIndex, blocks.length);
        } else {
          final String context = blocks.isEmpty
              ? ''
              : _contextOf(blocks.last.word);

          if (_nestedBlocks(dialect, context).contains(firstWord) &&
              ((firstWord != 'source') ||
                  _isRestBlank(text, wordEnd, lineEnd))) {
            blocks.add(
              _THTextCompletionOpenBlock(word: firstWord, lineStart: lineStart),
            );
          }
        }
      }

      lineStart = lineEnd + 1;
    }

    return blocks;
  }

  /// Whether a line before [end] holds a command: anything but blanks and
  /// comments.
  static bool _hasCommandBefore(String text, int end) {
    int lineStart = 0;

    while (lineStart < end) {
      int lineEnd = text.indexOf('\n', lineStart);

      if ((lineEnd == -1) || (lineEnd > end)) {
        lineEnd = end;
      }

      if (!_isRestBlank(text, lineStart, lineEnd)) {
        return true;
      }

      lineStart = lineEnd + 1;
    }

    return false;
  }

  /// The type of the `.th2` line whose `line` command starts at [lineStart]:
  /// its second word, before any comment.
  static String _th2LineTypeAt(String text, int lineStart) {
    int lineEnd = text.indexOf('\n', lineStart);

    if (lineEnd == -1) {
      lineEnd = text.length;
    }

    String line = text.substring(lineStart, lineEnd);
    final int comment = line.indexOf('#');

    if (comment != -1) {
      line = line.substring(0, comment);
    }

    final List<String> words = line
        .trim()
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .toList();

    return (words.length > 1) ? words[1].toLowerCase() : '';
  }

  /// Whether [text] from [start] to [end] holds only blanks or a comment.
  static bool _isRestBlank(String text, int start, int end) {
    for (int index = start; index < end; index++) {
      final String char = text[index];

      if (char == '#') {
        return true;
      }

      if ((char != ' ') && (char != '\t') && (char != '\r')) {
        return false;
      }
    }

    return true;
  }

  /// The vocabulary key of a block.
  static String _contextOf(String block) {
    return (block == 'centerline') ? 'centreline' : block;
  }

  static bool _isConfigOwnContext(String context) {
    return (context == '') ||
        (context == 'layout') ||
        (context == 'code') ||
        (context == 'source');
  }

  static Set<String> _nestedBlocks(
    THTextCompletionDialect dialect,
    String context,
  ) {
    if (dialect == THTextCompletionDialect.th2) {
      return TH2TextCompletionVocabulary.nestedBlocks[context] ??
          const <String>{};
    }

    if ((dialect == THTextCompletionDialect.thConfig) &&
        _isConfigOwnContext(context)) {
      return THTextCompletionVocabulary.thConfigNestedBlocks[context] ??
          const <String>{};
    }

    return THTextCompletionVocabulary.thDataNestedBlocks[context] ??
        const <String>{};
  }

  /// The commands of [context], with what may follow them.
  static Map<String, THTextCompletionCommand> _commands(
    THTextCompletionDialect dialect,
    String context,
  ) {
    if (dialect == THTextCompletionDialect.thConfig) {
      if (context == '') {
        return THTextCompletionVocabulary.thConfigCommands;
      }

      if (context == 'layout') {
        return THTextCompletionVocabulary.layoutCommands;
      }

      if (context == 'code') {
        return const <String, THTextCompletionCommand>{};
      }
    }

    return THTextCompletionVocabulary.thDataCommands;
  }

  static List<String> _firstWordsOf(
    THTextCompletionDialect dialect,
    String context,
  ) {
    if (dialect == THTextCompletionDialect.thConfig) {
      switch (context) {
        case '':
          return THTextCompletionVocabulary.thConfigTopLevel;
        case 'layout':
          return THTextCompletionVocabulary.thConfigInLayout;
        case 'code':
          return const <String>[];
        case 'source':
          return THTextCompletionVocabulary.thDataFirstWords['']!;
      }
    }

    return THTextCompletionVocabulary.thDataFirstWords[context] ??
        const <String>[];
  }

  /// The first words of a line in [context]: the `end…` of the innermost
  /// block, then the commands.
  static List<THTextCompletionItem> _firstWords(
    THTextCompletionDialect dialect,
    String? innermostBlock,
    String context,
  ) {
    final Map<String, THTextCompletionCommand> commands = _commands(
      dialect,
      context,
    );
    final List<THTextCompletionItem> items = <THTextCompletionItem>[];

    if (innermostBlock != null) {
      items.add(_blockEndItem(innermostBlock));
    }

    for (final String command in _firstWordsOf(dialect, context)) {
      final THTextCompletionCommand? spec = (command == 'export')
          ? null
          : commands[command];

      items.add(
        THTextCompletionItem(
          label: command,
          kind: THTextCompletionKind.keyword,
          addsSpace: spec?.takesArguments ?? true,
          reopensCompletion: (command == 'export')
              ? (dialect == THTextCompletionDialect.thConfig)
              : ((spec?.argumentValuesAt(0).isNotEmpty ?? false) ||
                    THTextCompletionNameRules.commandTakesNames(
                      dialect,
                      context,
                      command,
                    )),
        ),
      );
    }

    return items;
  }

  /// The `end…` that closes [block].
  static THTextCompletionItem _blockEndItem(String block) {
    return THTextCompletionItem(
      label: THTextCompletionVocabulary.blockEnds[block]!,
      kind: THTextCompletionKind.keyword,
    );
  }

  /// The options or values that may follow [words] on a line in [context].
  static List<THTextCompletionItem> _following(
    THTextCompletionDialect dialect,
    String context,
    List<String> words, {
    required bool isOption,
  }) {
    final String command = words.first.toLowerCase();
    final bool isExport =
        (dialect == THTextCompletionDialect.thConfig) &&
        (context == '') &&
        (command == 'export');
    final String exportType = (words.length > 1) ? words[1].toLowerCase() : '';
    final THTextCompletionCommand? spec = isExport
        ? null
        : _commands(dialect, context)[command];

    if (!isExport && (spec == null)) {
      return const <THTextCompletionItem>[];
    }

    List<String> optionValuesOf(String option) {
      if (!isExport) {
        return spec!.optionValues[option] ?? const <String>[];
      }

      if ((option == '-format') || (option == '-fmt')) {
        return THTextCompletionVocabulary.exportFormats[exportType] ??
            const <String>[];
      }

      return THTextCompletionVocabulary.exportOptionValues[option] ??
          const <String>[];
    }

    if (isOption) {
      final List<String> options = isExport
          ? <String>[
              ...THTextCompletionVocabulary.exportCommonOptions,
              ...?THTextCompletionVocabulary.exportOptions[exportType],
            ]
          : spec!.options;
      final Set<String> present = <String>{
        for (final String word in words)
          if (isOptionWord(word)) word.toLowerCase(),
      };

      return <THTextCompletionItem>[
        for (final String option in options)
          if (!present.contains(option) ||
              THTextCompletionVocabulary.repeatableOptions.contains(option))
            THTextCompletionItem(
              label: option,
              kind: THTextCompletionKind.option,
              addsSpace: true,
              reopensCompletion:
                  optionValuesOf(option).isNotEmpty ||
                  (isExport && (option == '-layout')),
            ),
      ];
    }

    final String previous = words.last.toLowerCase();
    final List<String> values;

    if (isOptionWord(previous)) {
      values = optionValuesOf(previous);
    } else {
      int index = 0;

      for (int wordIndex = 1; wordIndex < words.length; wordIndex++) {
        if (isOptionWord(words[wordIndex])) {
          /// Skips the option's value.
          wordIndex++;
        } else {
          index++;
        }
      }

      if (isExport) {
        values = (index == 0)
            ? THTextCompletionVocabulary.exportTypes
            : const <String>[];
      } else {
        values = spec!.argumentValuesAt(index);
      }
    }

    return <THTextCompletionItem>[
      for (final String value in values)
        THTextCompletionItem(label: value, kind: THTextCompletionKind.value),
    ];
  }

  /// The [candidates] that start with [lowerWord], by sort group, then in
  /// alphabetical order, except that a block's `end…`, which comes first in
  /// [candidates], stays first. Candidates that only contain [lowerWord]
  /// elsewhere are left out.
  static List<THTextCompletionItem> _filter(
    List<THTextCompletionItem> candidates,
    String lowerWord,
  ) {
    final Set<String> seen = <String>{};
    final List<THTextCompletionItem> prefixMatches = <THTextCompletionItem>[];
    THTextCompletionItem? blockEnd;

    for (int index = 0; index < candidates.length; index++) {
      final THTextCompletionItem item = candidates[index];
      final String label = item.label.toLowerCase();

      if (!seen.add(label)) {
        continue;
      }

      final bool isBlockEnd =
          (index == 0) &&
          THTextCompletionVocabulary.blockEnds.containsValue(label);

      if (!label.startsWith(lowerWord)) {
        continue;
      }

      if (isBlockEnd) {
        blockEnd = item;
      } else {
        prefixMatches.add(item);
      }
    }

    int byLabel(THTextCompletionItem a, THTextCompletionItem b) {
      final int byGroup = a.sortGroup.compareTo(b.sortGroup);

      return (byGroup != 0) ? byGroup : a.label.compareTo(b.label);
    }

    prefixMatches.sort(byLabel);

    return <THTextCompletionItem>[?blockEnd, ...prefixMatches];
  }
}

/// A block open at the caret: its opening word and where its line starts.
class _THTextCompletionOpenBlock {
  final String word;
  final int lineStart;

  const _THTextCompletionOpenBlock({
    required this.word,
    required this.lineStart,
  });
}
