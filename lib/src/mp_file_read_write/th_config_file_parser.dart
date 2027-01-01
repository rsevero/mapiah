// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_config/th_config_comment.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_export.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_layout.dart';
import 'package:mapiah/src/elements/th_config/th_config_select.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_file_parse_error.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_grammar.dart';
import 'package:petitparser/petitparser.dart';

/// Parser for Therion configuration (`thconfig`) files.
class THConfigFileParser {
  final THConfigGrammar _grammar = THConfigGrammar();

  late final Parser _statementParser;

  static final Parser _lookupRowParser = GrammarUtils.lookupRow();

  /// The file system [parseFile] reads from: the one given to the
  /// constructor, or `MPLocator().mpFileSystem`.
  final MPFileSystem? _fileSystemOverride;

  MPFileSystem get _fileSystem =>
      _fileSystemOverride ?? MPLocator().mpFileSystem;

  /// [fileSystem] defaults to `MPLocator().mpFileSystem`.
  THConfigFileParser({MPFileSystem? fileSystem})
    : _fileSystemOverride = fileSystem {
    _statementParser = _grammar.buildFrom(_grammar.thConfigStatement());
  }

  /// Parses a thconfig file from the given file path.
  Future<THConfigFile> parseFile(String filePath) async {
    final MPFileSystem fileSystem = _fileSystem;

    if (!await fileSystem.fileExists(filePath)) {
      return THConfigFile(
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

  /// Parses thconfig file content from a raw string.
  THConfigFile parseString(String content, {String filename = ''}) {
    final String lineEnding = content.contains('\r\n')
        ? '\r\n'
        : (content.contains('\n')
              ? '\n'
              : MPDirectoryAux.getDefaultLineEnding());

    final List<String> lines = content.split(RegExp(r'\r?\n'));

    final THConfigFile configFile = THConfigFile(
      filename: filename,
      lineEnding: lineEnding,
    );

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
        configFile.elements.add(
          THConfigComment(
            commentText: '',
            isEmptyLine: true,
            lineNumber: startLineNumber,
            originalLine: lines[startLineNumber - 1],
          )..endLineNumber = startLineNumber,
        );
        lineIndex++;
        continue;
      }

      if (trimmed.startsWith('#')) {
        configFile.elements.add(
          THConfigComment(
            commentText: trimmed,
            isEmptyLine: false,
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          )..endLineNumber = lineIndex + 1,
        );
        lineIndex++;
        continue;
      }

      // Check if starting multi-line source block: a bare `source`, possibly
      // followed by a comment.
      if (GrammarUtils.commandRegExp(
        'source',
        '(?:${GrammarUtils.whitespaceRegExpClass}+#.*)?\$',
      ).hasMatch(trimmed)) {
        final List<String> blockLines = <String>[];
        final int blockStart = startLineNumber - 1;
        lineIndex++;

        while (lineIndex < lines.length) {
          final String line = lines[lineIndex];
          if (GrammarUtils.commandRegExp('endsource').hasMatch(line)) {
            break;
          }
          blockLines.add(line);
          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        configFile.elements.add(
          THConfigSource(
            filePath: '',
            isMultiLine: true,
            inlineCommands: blockLines,
            lineNumber: startLineNumber,
            originalLine: originalBlock,
          )..endLineNumber = _blockEndLineNumber(lineIndex, lines.length),
        );

        lineIndex++;
        continue;
      }

      // Check if starting layout block
      final RegExpMatch? layoutMatch = GrammarUtils.commandRegExp(
        'layout',
        '${GrammarUtils.whitespaceRegExpClass}+'
            '(${GrammarUtils.nonWhitespaceRegExpClass}+)',
      ).firstMatch(trimmed);

      if (layoutMatch != null) {
        final String layoutId = layoutMatch.group(1)!;
        final List<String> blockLines = <String>[];
        final int blockStart = startLineNumber - 1;
        lineIndex++;

        while (lineIndex < lines.length) {
          final String line = lines[lineIndex];
          if (GrammarUtils.commandRegExp('endlayout').hasMatch(line)) {
            break;
          }
          blockLines.add(line);
          lineIndex++;
        }

        final String originalBlock = lines
            .sublist(
              blockStart,
              lineIndex < lines.length ? lineIndex + 1 : lines.length,
            )
            .join(lineEnding);

        configFile.elements.add(
          THConfigLayout(
            layoutId: layoutId,
            rawLines: blockLines,
            lineNumber: startLineNumber,
            originalLine: originalBlock,
          )..endLineNumber = _blockEndLineNumber(lineIndex, lines.length),
        );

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

        final THConfigElement element = _buildElementFromMap(
          data: data,
          lineNumber: startLineNumber,
          originalLine: originalFullLine,
        );

        // Track encoding header if specified
        if ((element is THConfigSetting) &&
            (element.keyword.toLowerCase() == 'encoding') &&
            element.arguments.isNotEmpty) {
          configFile.encoding = element.arguments.first;
        }

        element.endLineNumber = lineIndex + 1;
        configFile.elements.add(element);
      } else {
        configFile.parseErrors.add(
          THFileParseError(
            kind: THFileParseErrorKind.syntaxError,
            lineNumber: startLineNumber,
            detail: parseResult.message,
          ),
        );

        configFile.elements.add(
          THConfigComment(
            commentText: currentLine,
            lineNumber: startLineNumber,
            originalLine: originalFullLine,
          )..endLineNumber = lineIndex + 1,
        );
      }

      lineIndex++;
    }

    return configFile;
  }

  /// The closing line of a block whose scan stopped at [lineIndex]: past
  /// the last line means the closing line wasn't found.
  static int _blockEndLineNumber(int lineIndex, int lineCount) =>
      (lineIndex < lineCount) ? (lineIndex + 1) : 0;

  THConfigElement _buildElementFromMap({
    required Map<String, dynamic> data,
    required int lineNumber,
    required String originalLine,
  }) {
    final String type = data['type'] as String? ?? 'general';

    switch (type) {
      case 'source':
        return THConfigSource(
          filePath: data['filePath'] as String? ?? '',
          isMultiLine: data['isMultiLine'] as bool? ?? false,
          trailingComment: data['comment'] as String? ?? '',
          indentation: GrammarUtils.leadingWhitespace(originalLine),
          lineNumber: lineNumber,
          originalLine: originalLine,
        );

      case 'input':
        return THConfigInput(
          filePath: data['filePath'] as String? ?? '',
          trailingComment: data['comment'] as String? ?? '',
          indentation: GrammarUtils.leadingWhitespace(originalLine),
          lineNumber: lineNumber,
          originalLine: originalLine,
        );

      case 'export':
        final String exportType = data['exportType'] as String? ?? 'map';
        final String rawOpts = data['rawOptions'] as String? ?? '';
        final ({
          String? output,
          String? layout,
          String? projection,
          String? format,
        })
        parsed = _parseExportOptions(exportType, rawOpts);

        return THConfigExport(
          exportType: exportType,
          outputFilePath: parsed.output,
          layoutId: parsed.layout,
          projection: parsed.projection,
          format: parsed.format,
          rawOptions: rawOpts.isNotEmpty
              ? GrammarUtils.splitArguments(rawOpts)
              : null,
          lineNumber: lineNumber,
          originalLine: originalLine,
        );

      case 'select':
        final bool isSelect = data['isSelect'] as bool? ?? true;
        final String targetId = data['targetId'] as String? ?? '';
        final String rawOpts = data['rawOptions'] as String? ?? '';

        return THConfigSelect(
          isSelect: isSelect,
          targetObjectId: targetId,
          rawOptions: rawOpts.isNotEmpty
              ? GrammarUtils.splitArguments(rawOpts)
              : null,
          lineNumber: lineNumber,
          originalLine: originalLine,
        );

      case 'setting':
        final String keyword = data['keyword'] as String? ?? '';
        final String rawArgs = data['rawArguments'] as String? ?? '';
        final List<String> args = GrammarUtils.splitArguments(rawArgs);

        return THConfigSetting(
          keyword: keyword,
          arguments: args,
          lineNumber: lineNumber,
          originalLine: originalLine,
        );

      default:
        final String keyword = data['keyword'] as String? ?? '';
        final String rawArgs = data['rawArguments'] as String? ?? '';
        final List<String> args = GrammarUtils.splitArguments(rawArgs);

        return THConfigSetting(
          keyword: keyword,
          arguments: args,
          lineNumber: lineNumber,
          originalLine: originalLine,
        );
    }
  }

  /// The output file, layout, projection and format an `export` command of
  /// [exportType] with [rawOptions] sets, read as Therion reads them: its
  /// option tables (`thexport.h`, `thexpmap.h` and the other `thexp*.h`)
  /// give `-o`/`-output` and `-fmt`/`-format` to every export and `-layout`
  /// and `-proj`/`-projection` to `map` and `atlas` exports, matched
  /// case-sensitively; options are read in order, each with the word after
  /// it as its value, so a later one wins.
  ({String? output, String? layout, String? projection, String? format})
  _parseExportOptions(String exportType, String rawOptions) {
    final List<String> words = GrammarUtils.splitArguments(rawOptions);
    final bool isMapExport = (exportType == 'map') || (exportType == 'atlas');
    String? output;
    String? layout;
    String? projection;
    String? format;

    for (int i = 0; i < (words.length - 1); i++) {
      final String option = words[i];
      final String value = GrammarUtils.argumentValue(words[i + 1]);

      switch (option) {
        case '-o':
        case '-output':
          output = value;
        case '-fmt':
        case '-format':
          format = value;
        case '-layout' when isMapExport:
          layout = value;
        case '-proj' when isMapExport:
        case '-projection' when isMapExport:
          projection = value;
        default:
          continue;
      }

      i++;
    }

    return (
      output: output,
      layout: layout,
      projection: projection,
      format: format,
    );
  }
}
