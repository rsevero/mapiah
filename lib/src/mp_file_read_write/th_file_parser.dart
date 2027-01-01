// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_comment.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_general.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_surface.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_file_parse_error.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_grammar.dart';
import 'package:petitparser/petitparser.dart';

/// Parser for Therion survey data (`.th`) files.
class THFileParser {
  final THGrammar _grammar = THGrammar();

  /// A line of a `map ... endmap` block: its words as written, without the
  /// surrounding whitespace and the trailing comment.
  static final Parser _mapItemArgumentsParser =
      (GrammarUtils.thWhitespaceOptional() & GrammarUtils.rawArguments()).pick(
        1,
      );

  late final Parser _statementParser;

  static final Parser _lookupRowParser = GrammarUtils.lookupRow();

  /// The survey option that says whether the survey makes a namespace.
  static const String _namespaceOption = '-namespace';

  /// The value of an on/off option that turns it off.
  static const String _offValue = 'off';

  /// The file system [parseFile] reads from: the one given to the
  /// constructor, or `MPLocator().mpFileSystem`.
  final MPFileSystem? _fileSystemOverride;

  MPFileSystem get _fileSystem =>
      _fileSystemOverride ?? MPLocator().mpFileSystem;

  /// [fileSystem] defaults to `MPLocator().mpFileSystem`.
  THFileParser({MPFileSystem? fileSystem}) : _fileSystemOverride = fileSystem {
    _statementParser = _grammar.buildFrom(_grammar.thDataStatement());
  }

  /// Parses a .th file from the given file path.
  Future<THDataFile> parseFile(String filePath) async {
    final MPFileSystem fileSystem = _fileSystem;

    if (!await fileSystem.fileExists(filePath)) {
      return THDataFile(
        filename: filePath,
        parseErrors: <THFileParseError>[
          THFileParseError(
            kind: THFileParseErrorKind.fileNotFound,
            lineNumber: 0,
            detail: filePath,
          ),
        ],
      );
    }

    final String content = await fileSystem.readAsString(filePath);

    return parseString(content, filename: filePath);
  }

  /// The line starting at [lineIndex] of [lines], joined with the next ones
  /// while it ends in a backslash, as Therion's `read_line` does.
  String _readContinuedLine(List<String> lines, int lineIndex) {
    String line = lines[lineIndex];

    while (GrammarUtils.isContinuedLine(line) &&
        ((lineIndex + 1) < lines.length)) {
      lineIndex++;
      line = GrammarUtils.joinContinuedLine(line, lines[lineIndex]);
    }

    return line;
  }

  /// The index of the last physical line of the line [_readContinuedLine]
  /// reads from [lineIndex].
  int _continuedLineEnd(List<String> lines, int lineIndex) {
    while (GrammarUtils.isContinuedLine(lines[lineIndex]) &&
        ((lineIndex + 1) < lines.length)) {
      lineIndex++;
    }

    return lineIndex;
  }

  /// Whether a survey with the options [rawOptions] makes a namespace: it
  /// does unless they say `-namespace off`.
  static bool _createsNamespace(String rawOptions) {
    final List<String> words = GrammarUtils.splitArguments(rawOptions);

    for (int index = 0; index < (words.length - 1); index++) {
      final bool isNamespaceOption =
          words[index].toLowerCase() == _namespaceOption;

      if (!isNamespaceOption) {
        continue;
      }

      final String value = GrammarUtils.argumentValue(words[index + 1]);

      return value.toLowerCase() != _offValue;
    }

    return true;
  }

  /// Parses .th file content from a raw string.
  THDataFile parseString(String content, {String filename = ''}) {
    final String lineEnding = content.contains('\r\n')
        ? '\r\n'
        : (content.contains('\n')
              ? '\n'
              : MPDirectoryAux.getDefaultLineEnding());

    final List<String> lines = content.split(RegExp(r'\r?\n'));

    final THDataFile dataFile = THDataFile(
      filename: filename,
      lineEnding: lineEnding,
    );

    final List<THSurvey> surveyStack = <THSurvey>[];
    int lineIndex = 0;
    bool isInsideLookup = false;

    while (lineIndex < lines.length) {
      final int startLineNumber = lineIndex + 1;
      String currentLine = lines[lineIndex];

      // Handle line continuations (trailing \)
      while (GrammarUtils.isContinuedLine(currentLine) &&
          ((lineIndex + 1) < lines.length)) {
        lineIndex++;
        currentLine = GrammarUtils.joinContinuedLine(
          currentLine,
          lines[lineIndex],
        );
      }

      // The physical lines as read, so a command continued with a trailing
      // backslash is written back on its lines when the file is saved.
      final String originalFullLine = lines
          .sublist(startLineNumber - 1, lineIndex + 1)
          .join(lineEnding);
      final String trimmed = GrammarUtils.trimTherion(currentLine);

      if (trimmed.isEmpty) {
        final THDataComment emptyComment = THDataComment(
          commentText: '',
          isEmptyLine: true,
          lineNumber: startLineNumber,
          originalLine: lines[startLineNumber - 1],
        );
        emptyComment.endLineNumber = startLineNumber;
        _addElement(dataFile, surveyStack, emptyComment);
        lineIndex++;
        continue;
      }

      if (trimmed.startsWith('#')) {
        final THDataComment comment = THDataComment(
          commentText: trimmed,
          isEmptyLine: false,
          lineNumber: startLineNumber,
          originalLine: originalFullLine,
        );
        comment.endLineNumber = lineIndex + 1;
        _addElement(dataFile, surveyStack, comment);
        lineIndex++;
        continue;
      }

      // Check if starting centreline block
      if (GrammarUtils.commandRegExp('cent(?:re|er)line').hasMatch(trimmed)) {
        final List<String> blockLines = <String>[];
        final List<THCentrelineShot> shots = <THCentrelineShot>[];
        final int blockStart = startLineNumber - 1;
        final String headerOptions = GrammarUtils.lineWords(trimmed)
            .skip(1)
            .join(' ');
        final int firstDataLineNumber = lineIndex + 2;
        lineIndex++;

        while (lineIndex < lines.length) {
          final int lineStart = lineIndex;
          final String line = _readContinuedLine(lines, lineIndex);
          lineIndex = _continuedLineEnd(lines, lineIndex);
          if (GrammarUtils.commandRegExp('endcent(?:re|er)line')
              .hasMatch(line)) {
            break;
          }
          final String physicalLines = lines
              .sublist(lineStart, lineIndex + 1)
              .join(lineEnding);
          blockLines.addAll(lines.sublist(lineStart, lineIndex + 1));

          final Result<dynamic> shotResult = _statementParser.parse(
            GrammarUtils.trimTherion(line),
          );
          if (shotResult is Success) {
            final Map<String, dynamic> data =
                shotResult.value as Map<String, dynamic>;
            if (data['type'] == 'shot') {
              shots.add(
                THCentrelineShot(
                  fromStation: data['from'] as String? ?? '',
                  toStation: data['to'] as String? ?? '',
                  length: data['length'] as double? ?? 0.0,
                  originalLine: physicalLines,
                ),
              );
            }
          }

          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        final THCentreline centreline = THCentreline(
          headerOptions: headerOptions,
          firstDataLineNumber: firstDataLineNumber,
          shots: shots,
          rawDataLines: blockLines,
          lineNumber: startLineNumber,
          originalLine: originalBlock,
        );
        centreline.endLineNumber = _blockEndLineNumber(lineIndex, lines.length);
        _addElement(dataFile, surveyStack, centreline);

        lineIndex++;
        continue;
      }

      // Check if starting map block
      final RegExpMatch? mapMatch = GrammarUtils.commandRegExp(
        'map',
        '${GrammarUtils.whitespaceRegExpClass}+'
            '(${GrammarUtils.nonWhitespaceRegExpClass}+)',
      ).firstMatch(trimmed);

      if (mapMatch != null) {
        final String mapId = mapMatch.group(1)!;
        final List<String> blockLines = <String>[];
        final List<String> items = <String>[];
        final int blockStart = startLineNumber - 1;
        lineIndex++;

        while (lineIndex < lines.length) {
          final int lineStart = lineIndex;
          final String line = _readContinuedLine(lines, lineIndex);
          lineIndex = _continuedLineEnd(lines, lineIndex);
          if (GrammarUtils.commandRegExp('endmap').hasMatch(line)) {
            break;
          }
          // As in Therion's `thmap::parse_item`, an item line is read as
          // words, up to a comment: the item is the first word, optionally
          // followed by an offset and `above`/`below`/`none`.
          final List<String> itemWords = GrammarUtils.splitArguments(
            _mapItemArgumentsParser.parse(line).value as String,
          );
          if (itemWords.isNotEmpty) {
            items.add(GrammarUtils.argumentValue(itemWords.first));
          }
          blockLines.addAll(lines.sublist(lineStart, lineIndex + 1));
          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        final THMap map = THMap(
          mapId: mapId,
          items: items,
          lineNumber: startLineNumber,
          originalLine: originalBlock,
        );
        map.endLineNumber = _blockEndLineNumber(lineIndex, lines.length);
        _addElement(dataFile, surveyStack, map);

        lineIndex++;
        continue;
      }

      // Check if starting inline scrap block
      final RegExpMatch? scrapMatch = GrammarUtils.commandRegExp(
        'scrap',
        '${GrammarUtils.whitespaceRegExpClass}+'
            '(${GrammarUtils.nonWhitespaceRegExpClass}+)',
      ).firstMatch(trimmed);

      if (scrapMatch != null) {
        final String scrapId = scrapMatch.group(1)!;
        final List<String> blockLines = <String>[];
        final int blockStart = startLineNumber - 1;
        lineIndex++;

        while (lineIndex < lines.length) {
          final int lineStart = lineIndex;
          final String line = _readContinuedLine(lines, lineIndex);
          lineIndex = _continuedLineEnd(lines, lineIndex);
          if (GrammarUtils.commandRegExp('endscrap').hasMatch(line)) {
            break;
          }
          blockLines.addAll(lines.sublist(lineStart, lineIndex + 1));
          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        final THInlineScrap scrap = THInlineScrap(
          scrapId: scrapId,
          rawLines: blockLines,
          lineNumber: startLineNumber,
          originalLine: originalBlock,
        );
        scrap.endLineNumber = _blockEndLineNumber(lineIndex, lines.length);
        _addElement(dataFile, surveyStack, scrap);

        lineIndex++;
        continue;
      }

      // Check if starting surface block
      if (GrammarUtils.commandRegExp('surface').hasMatch(trimmed)) {
        final List<String> blockLines = <String>[];
        final int blockStart = startLineNumber - 1;
        lineIndex++;

        while (lineIndex < lines.length) {
          final int lineStart = lineIndex;
          final String line = _readContinuedLine(lines, lineIndex);
          lineIndex = _continuedLineEnd(lines, lineIndex);
          if (GrammarUtils.commandRegExp('endsurface').hasMatch(line)) {
            break;
          }
          blockLines.addAll(lines.sublist(lineStart, lineIndex + 1));
          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        final THSurface surface = THSurface(
          rawLines: blockLines,
          lineNumber: startLineNumber,
          originalLine: originalBlock,
        );
        surface.endLineNumber = _blockEndLineNumber(lineIndex, lines.length);
        _addElement(dataFile, surveyStack, surface);

        lineIndex++;
        continue;
      }

      // Single-line statement parsing
      Result<dynamic> parseResult = _statementParser.parse(currentLine);

      if (isInsideLookup && (parseResult is! Success)) {
        parseResult = _lookupRowParser.parse(currentLine);
      }
      isInsideLookup = GrammarUtils.isInsideLookupAfter(
        currentLine,
        isInsideLookup: isInsideLookup,
      );

      if (parseResult is Success) {
        final Map<String, dynamic> data =
            parseResult.value as Map<String, dynamic>;
        final String type = data['type'] as String? ?? 'general';

        if (type == 'surveyStart') {
          final String surveyId = data['surveyId'] as String? ?? '';
          final THSurvey survey = THSurvey(
            surveyId: surveyId,
            createsNamespace: _createsNamespace(
              data['rawOptions'] as String? ?? '',
            ),
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          survey.endLineNumber = 0;
          _addElement(dataFile, surveyStack, survey);
          surveyStack.add(survey);
        } else if (type == 'surveyEnd') {
          if (surveyStack.isNotEmpty) {
            surveyStack.removeLast()
              ..endLine = originalFullLine
              ..endLineNumber = lineIndex + 1;
          }
        } else if (type == 'input') {
          final String path = data['filePath'] as String? ?? '';
          final THDataInput input = THDataInput(
            rawPath: path,
            trailingComment: data['comment'] as String? ?? '',
            indentation: GrammarUtils.leadingWhitespace(originalFullLine),
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          input.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, input);
        } else if (type == 'equate') {
          final List<String> stations =
              (data['stations'] as List<dynamic>?)?.cast<String>() ??
              <String>[];
          final THEquate equate = THEquate(
            stations: stations,
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          equate.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, equate);
        } else if (type == 'join') {
          final ({List<THJoinItem> items, List<String> rawOptions}) words =
              THJoin.splitWords(
                GrammarUtils.splitArguments(
                  data['rawArguments'] as String? ?? '',
                ),
              );
          final THJoin join = THJoin(
            items: words.items,
            rawOptions: words.rawOptions,
            trailingComment: data['comment'] as String? ?? '',
            indentation: GrammarUtils.leadingWhitespace(originalFullLine),
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          join.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, join);
        } else if (type == 'import') {
          final String path = data['filePath'] as String? ?? '';
          final String rawOpts = data['rawOptions'] as String? ?? '';
          final THImport imp = THImport(
            filePath: path,
            rawOptions: rawOpts.isEmpty
                ? null
                : GrammarUtils.splitArguments(rawOpts),
            trailingComment: data['comment'] as String? ?? '',
            indentation: GrammarUtils.leadingWhitespace(originalFullLine),
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          imp.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, imp);
        } else if (type == 'setting') {
          final String keyword = data['keyword'] as String? ?? '';
          final String rawArgs = data['rawArguments'] as String? ?? '';
          if (keyword.toLowerCase() == 'encoding') {
            final List<String> words = GrammarUtils.splitArguments(rawArgs);

            dataFile.encoding = words.isEmpty
                ? ''
                : GrammarUtils.argumentValue(words.first);
          }
          final THDataGeneral setting = THDataGeneral(
            keyword: keyword,
            rawArguments: rawArgs,
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          setting.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, setting);
        } else if (type == 'general') {
          final String keyword = data['keyword'] as String? ?? '';
          final String rawArgs = data['rawArguments'] as String? ?? '';
          final THDataGeneral general = THDataGeneral(
            keyword: keyword,
            rawArguments: rawArgs,
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          );
          general.endLineNumber = lineIndex + 1;
          _addElement(dataFile, surveyStack, general);
        }
      } else {
        dataFile.parseErrors.add(
          THFileParseError(
            kind: THFileParseErrorKind.syntaxError,
            lineNumber: startLineNumber,
            detail: parseResult.message,
          ),
        );
      }

      lineIndex++;
    }

    return dataFile;
  }

  /// The closing line of a block whose scan stopped at [lineIndex]: past
  /// the last line means the closing line wasn't found.
  static int _blockEndLineNumber(int lineIndex, int lineCount) =>
      (lineIndex < lineCount) ? (lineIndex + 1) : 0;

  void _addElement(
    THDataFile dataFile,
    List<THSurvey> surveyStack,
    THDataElement element,
  ) {
    if (surveyStack.isNotEmpty) {
      surveyStack.last.children.add(element);
    } else {
      dataFile.elements.add(element);
    }
  }
}
