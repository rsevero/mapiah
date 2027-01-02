// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// A file that _Save as_ moves from [oldPath] to [newPath], and how the lines
/// of the project find their files before and after it. All the paths are
/// canonical ones.
class THDirectiveMove {
  /// The only folder separator Therion knows, on every platform.
  static const String _folderSeparator = '/';

  static const String _currentFolderPrefix = './';

  final String oldPath;
  final String newPath;

  /// The project's root file once the file is moved: a `source` line is
  /// written from its folder, where Therion runs, whatever file it is in.
  final String newRootPath;

  final THIncludePathResolver oldResolver;
  final THIncludePathResolver newResolver;

  const THDirectiveMove({
    required this.oldPath,
    required this.newPath,
    required this.newRootPath,
    required this.oldResolver,
    required this.newResolver,
  });

  /// The path the [command] line of the file at [includingPath] must have to
  /// go on reading the same file, the moved one in its new place. Null when
  /// [rawPath] already does, and when Therion couldn't read it before the move
  /// either. An absolute path stays absolute as long as Therion reads it.
  ///
  /// [newResolver] records the file the line reads, so ask for the lines of a
  /// file before those of the files it reads.
  String? newRawPathOf({
    required THIncludeCommand command,
    required String rawPath,
    required String includingPath,
  }) {
    final String newIncludingPath = _movedPath(includingPath);

    String targetAfterMove(String path, THIncludePathResolver resolver) =>
        THIncludeLinesAux.targetPathOf(
          command: command,
          rawPath: path,
          includingPath: newIncludingPath,
          resolver: resolver,
        );

    final String? newRawPath = _newRawPath(
      rawPath: rawPath,
      target: THIncludeLinesAux.targetPathOf(
        command: command,
        rawPath: rawPath,
        includingPath: includingPath,
        resolver: oldResolver,
      ),
      targetAfterMove: (String path) =>
          targetAfterMove(path, _copyOfNewResolver()),
      referencePath: (command == THIncludeCommand.source)
          ? newRootPath
          : newIncludingPath,
      wasAbsolutePathRead: () =>
          (command == THIncludeCommand.source) ||
          !oldResolver.namesWithDirectory.contains(includingPath),
    );

    targetAfterMove(newRawPath ?? rawPath, newResolver);

    return newRawPath;
  }

  /// Like [newRawPathOf], for an `import` line, which is read from the
  /// folder of its file, or by its absolute path.
  String? newImportPathOf({
    required String rawPath,
    required String includingPath,
  }) {
    final String newIncludingPath = _movedPath(includingPath);

    return _newRawPath(
      rawPath: rawPath,
      target: _importTarget(rawPath, includingPath),
      targetAfterMove: (String path) => _importTarget(path, newIncludingPath),
      referencePath: newIncludingPath,
      wasAbsolutePathRead: () => true,
    );
  }

  /// A copy of [newResolver] to try a path with: resolving one records the
  /// file it leads to, even when the line gets another path in the end.
  THIncludePathResolver _copyOfNewResolver() => newResolver.afterMove(
    oldPath: newPath,
    newPath: newPath,
    isConfig: false,
    newProjectRootDirectory: newResolver.projectRootDirectory,
  );

  String _movedPath(String path) => (path == oldPath) ? newPath : path;

  static String _importTarget(String rawPath, String includingPath) =>
      THProjectPathResolver.canonicalize(
        THProjectPathResolver.resolve(
          rawPath: rawPath,
          includingFileAbsolutePath: includingPath,
        ),
      );

  /// The path to write in the place of [rawPath], which led to [target], or
  /// null to keep it. [wasAbsolutePathRead] tells whether Therion read an
  /// absolute path in this line before the move.
  String? _newRawPath({
    required String rawPath,
    required String target,
    required String Function(String path) targetAfterMove,
    required String referencePath,
    required bool Function() wasAbsolutePathRead,
  }) {
    final String newTarget = _movedPath(target);

    if (targetAfterMove(rawPath) == newTarget) {
      return null;
    }

    if (p.isAbsolute(rawPath)) {
      if ((newTarget == target) && !wasAbsolutePathRead()) {
        return null;
      }

      final String newAbsolutePath = MPDirectoryAux.forwardSlashPath(newTarget);

      if (targetAfterMove(newAbsolutePath) == newTarget) {
        return newAbsolutePath;
      }
    }

    return _relativePath(
      rawPath: rawPath,
      newTarget: newTarget,
      referencePath: referencePath,
    );
  }

  /// The path of [newTarget] from the folder of [referencePath]. A file of
  /// that folder gets a leading `./` only when [rawPath] has a folder: with
  /// one, Therion would no longer read the absolute `input` paths of the file
  /// (see [THIncludePathResolver.namesWithDirectory]).
  static String _relativePath({
    required String rawPath,
    required String newTarget,
    required String referencePath,
  }) {
    final String relativePath = MPDirectoryAux.forwardSlashPath(
      MPDirectoryAux.relativePathFromReferencePath(
        targetPath: newTarget,
        referencePath: referencePath,
      ),
    );

    if (rawPath.contains(_folderSeparator) ||
        !relativePath.startsWith(_currentFolderPrefix)) {
      return relativePath;
    }

    final String pathInFolder = relativePath.substring(
      _currentFolderPrefix.length,
    );

    return pathInFolder.contains(_folderSeparator)
        ? relativePath
        : pathInFolder;
  }
}

/// Rewrites the directive paths of Therion config (`thconfig`) and data
/// (`.th`) files so they keep reading the same files across a Save As move
/// (Phase 10): the lines of the moved file, those that read it, and those
/// that would find another file, or none, once it has moved. The other lines
/// stay as they are. See [THDirectiveMove].
///
/// `THConfigSource.filePath`, `THConfigInput.filePath`,
/// `THDataInput.rawPath`, and `THImport.filePath` are all `final`, so a
/// rewrite always replaces the element instance at its index rather than
/// mutating a field; every other element (comments, blanks, unrelated
/// directives) is left byte-for-byte untouched because its `originalLine`
/// is never cleared.
///
/// A rewritten element keeps the original line with only the path in it
/// replaced, quoted when Therion needs it (see
/// [THDirectiveLineAux.replaceFirstArgument]), so its indentation, options,
/// trailing comment and line continuations survive. As that line is up to
/// date, the element is not marked modified. Only when the path can't be
/// found in the line is the element left modified, with no original line,
/// so the writer builds the line anew.
///
/// The lines of a multi-line `source ... endsource` block are .th data
/// whose paths are relative to the configuration file. They are parsed as
/// a .th file and rewritten as one, and each rewritten line replaces its
/// line in `THConfigSource.inlineCommands` and in the block's original
/// line. The `source` and `endsource` lines are kept as they were.
class THDirectiveRewriteAux {
  const THDirectiveRewriteAux._();

  /// Rewrites the `source` and `input` directives of [configFile], at
  /// [canonicalPath] before [move]. Returns the number of elements rewritten.
  static int rewriteConfigDirectives({
    required THConfigFile configFile,
    required String canonicalPath,
    required THDirectiveMove move,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < configFile.elements.length; i++) {
      final THConfigElement element = configFile.elements[i];

      if (element is THConfigSource && element.isMultiLine) {
        rewrittenCount += _rewriteSourceBlock(
          configFile: configFile,
          index: i,
          rewriteElements: (List<THDataElement> elements) =>
              _rewriteDataElements(
                elements: elements,
                canonicalPath: canonicalPath,
                move: move,
              ),
        );
      } else if (element is THConfigSource && element.filePath.isNotEmpty) {
        final String? newRawPath = move.newRawPathOf(
          command: THIncludeCommand.source,
          rawPath: element.filePath,
          includingPath: canonicalPath,
        );

        if (newRawPath == null) {
          continue;
        }

        configFile.elements[i] = THConfigSource(
          filePath: newRawPath,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepConfigOriginalLine(configFile.elements[i], element.originalLine);
        rewrittenCount++;
      } else if (element is THConfigInput && element.filePath.isNotEmpty) {
        final String? newRawPath = move.newRawPathOf(
          command: THIncludeCommand.configInput,
          rawPath: element.filePath,
          includingPath: canonicalPath,
        );

        if (newRawPath == null) {
          continue;
        }

        configFile.elements[i] = THConfigInput(
          filePath: newRawPath,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepConfigOriginalLine(configFile.elements[i], element.originalLine);
        rewrittenCount++;
      }
    }

    return rewrittenCount;
  }

  /// Rewrites the `input` and `import` directives of [dataFile], at
  /// [canonicalPath] before [move], including any nested inside
  /// `survey ... endsurvey` blocks. Returns the number of elements rewritten.
  static int rewriteDataDirectives({
    required THDataFile dataFile,
    required String canonicalPath,
    required THDirectiveMove move,
  }) => _rewriteDataElements(
    elements: dataFile.elements,
    canonicalPath: canonicalPath,
    move: move,
  );

  static int _rewriteDataElements({
    required List<THDataElement> elements,
    required String canonicalPath,
    required THDirectiveMove move,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < elements.length; i++) {
      final THDataElement element = elements[i];

      if (element is THSurvey) {
        rewrittenCount += _rewriteDataElements(
          elements: element.children,
          canonicalPath: canonicalPath,
          move: move,
        );
      } else if (element is THDataInput && element.rawPath.isNotEmpty) {
        final String? newRawPath = move.newRawPathOf(
          command: THIncludeCommand.dataInput,
          rawPath: element.rawPath,
          includingPath: canonicalPath,
        );

        if (newRawPath == null) {
          continue;
        }

        elements[i] = THDataInput(
          rawPath: newRawPath,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepDataOriginalLine(elements[i], element.originalLine);
        rewrittenCount++;
      } else if (element is THImport && element.filePath.isNotEmpty) {
        final String? newRawPath = move.newImportPathOf(
          rawPath: element.filePath,
          includingPath: canonicalPath,
        );

        if (newRawPath == null) {
          continue;
        }

        elements[i] = THImport(
          filePath: newRawPath,
          rawOptions: element.rawOptions,
          parsedOptions: element.parsedOptions,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepDataOriginalLine(elements[i], element.originalLine);
        rewrittenCount++;
      }
    }

    return rewrittenCount;
  }

  /// Rewrites the paths in the multi-line `source ... endsource` block at
  /// [index] of [configFile] with [rewriteElements], which rewrites the
  /// directives of a parsed .th file and returns how many it rewrote.
  /// Replaces the block with one holding the updated lines. Returns the
  /// number of directives rewritten.
  static int _rewriteSourceBlock({
    required THConfigFile configFile,
    required int index,
    required int Function(List<THDataElement> elements) rewriteElements,
  }) {
    final THConfigSource block = configFile.elements[index] as THConfigSource;

    if (block.inlineCommands.isEmpty) {
      return 0;
    }

    final THDataFile blockDataFile = THFileParser().parseString(
      block.inlineCommands.join('\n'),
    );
    final Set<THDataElement> elementsBefore = Set<THDataElement>.identity()
      ..addAll(_directives(blockDataFile.elements));
    final Map<int, int> lineCountsByLineNumber = <int, int>{
      for (final THDataElement element in elementsBefore)
        element.lineNumber: _lineCount(
          element.originalLine,
          blockDataFile.lineEnding,
        ),
    };
    final int rewrittenCount = rewriteElements(blockDataFile.elements);

    if (rewrittenCount == 0) {
      return 0;
    }

    final List<THDataElement> rewrittenElements =
        _directives(blockDataFile.elements)
            .where((THDataElement element) => !elementsBefore.contains(element))
            .toList()
          // From the last line up, so replacing a span of lines doesn't move
          // the ones still to be replaced.
          ..sort(
            (THDataElement a, THDataElement b) =>
                b.lineNumber.compareTo(a.lineNumber),
          );
    final List<String> newInlineCommands = List<String>.of(
      block.inlineCommands,
    );

    for (final THDataElement element in rewrittenElements) {
      // A line the path couldn't be found in is built anew by the writer.
      final String newLine = element.originalLine.isEmpty
          ? THFileWriter().serialize(
              THDataFile(
                lineEnding: blockDataFile.lineEnding,
                elements: <THDataElement>[element],
              ),
            )
          : element.originalLine;
      final int start = element.lineNumber - 1;

      newInlineCommands.replaceRange(
        start,
        start + (lineCountsByLineNumber[element.lineNumber] ?? 1),
        newLine.split(blockDataFile.lineEnding),
      );
    }

    final String? newOriginalLine = _sourceBlockOriginalLine(
      originalLine: block.originalLine,
      lineEnding: configFile.lineEnding,
      oldInlineCommands: block.inlineCommands,
      newInlineCommands: newInlineCommands,
    );

    configFile.elements[index] = THConfigSource(
      isMultiLine: true,
      inlineCommands: newInlineCommands,
      lineNumber: block.lineNumber,
      originalLine: newOriginalLine ?? '',
      isModified: newOriginalLine == null,
    );

    return rewrittenCount;
  }

  /// The `input` and `import` directives in [elements], including those
  /// nested in `survey` blocks.
  static List<THDataElement> _directives(List<THDataElement> elements) {
    final List<THDataElement> directives = <THDataElement>[];

    for (final THDataElement element in elements) {
      if (element is THSurvey) {
        directives.addAll(_directives(element.children));
      } else if ((element is THDataInput) || (element is THImport)) {
        directives.add(element);
      }
    }

    return directives;
  }

  /// The number of physical lines in [line], which holds more than one when
  /// it is continued with a trailing backslash.
  static int _lineCount(String line, String lineEnding) =>
      line.isEmpty ? 1 : lineEnding.allMatches(line).length + 1;

  /// [originalLine], the whole `source ... endsource` block as read, with
  /// its lines [oldInlineCommands] replaced by [newInlineCommands], keeping
  /// the `source` and `endsource` lines. Returns null when [originalLine]
  /// doesn't hold [oldInlineCommands] where they should be.
  static String? _sourceBlockOriginalLine({
    required String originalLine,
    required String lineEnding,
    required List<String> oldInlineCommands,
    required List<String> newInlineCommands,
  }) {
    if (originalLine.isEmpty) {
      return null;
    }

    final List<String> lines = originalLine.split(lineEnding);
    final bool hasEndSource = RegExp(
      r'^\s*endsource\b',
      caseSensitive: false,
    ).hasMatch(lines.last);
    final int headerLineCount =
        lines.length - oldInlineCommands.length - (hasEndSource ? 1 : 0);

    if (headerLineCount < 1) {
      return null;
    }

    for (int i = 0; i < oldInlineCommands.length; i++) {
      if (lines[headerLineCount + i] != oldInlineCommands[i]) {
        return null;
      }
    }

    return <String>[
      ...lines.sublist(0, headerLineCount),
      ...newInlineCommands,
      if (hasEndSource) lines.last,
    ].join(lineEnding);
  }

  /// Gives [rewritten], a `source` or `input` directive that replaces one
  /// whose original line was [originalLine], that line with only the path
  /// replaced by its new one, and marks it unmodified. Leaves [rewritten]
  /// as it is when the path can't be found in the line.
  static void _keepConfigOriginalLine(
    THConfigElement rewritten,
    String originalLine,
  ) {
    final String? line = switch (rewritten) {
      THConfigSource() => _replacedPathLine(
        originalLine,
        'source',
        rewritten.filePath,
      ),
      THConfigInput() => _replacedPathLine(
        originalLine,
        'input',
        rewritten.filePath,
      ),
      _ => null,
    };

    if (line != null) {
      rewritten
        ..originalLine = line
        ..isModified = false;
    }
  }

  /// Like [_keepConfigOriginalLine], for an `input` or `import` directive of
  /// a data file.
  static void _keepDataOriginalLine(
    THDataElement rewritten,
    String originalLine,
  ) {
    final String? line = switch (rewritten) {
      THDataInput() => _replacedPathLine(
        originalLine,
        'input',
        rewritten.rawPath,
      ),
      THImport() => _replacedPathLine(
        originalLine,
        'import',
        rewritten.filePath,
      ),
      _ => null,
    };

    if (line != null) {
      rewritten
        ..originalLine = line
        ..isModified = false;
    }
  }

  static String? _replacedPathLine(
    String originalLine,
    String keyword,
    String newPath,
  ) {
    if (originalLine.isEmpty) {
      return null;
    }

    return THDirectiveLineAux.replaceFirstArgument(
      line: originalLine,
      keyword: keyword,
      newPath: newPath,
    );
  }
}
