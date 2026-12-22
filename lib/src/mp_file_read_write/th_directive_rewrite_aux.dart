// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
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
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// Rewrites the relative directive paths of Therion config (`thconfig`) and
/// data (`.th`) files so they keep resolving to the same targets across a
/// Save As move (Phase 10). Two independent operations:
///
/// - "own outgoing": the containing file itself moved; every one of its
///   *relative* `source`/`input`/`import` directives is recomputed against
///   its new directory, regardless of what it points at. An absolute
///   directive is unaffected by the containing file's own move and is left
///   untouched.
/// - "incoming": some other file the containing file references moved;
///   every directive (relative or absolute) whose *resolved* target equals
///   the old canonical path is rewritten to reach the new one. An absolute
///   directive stays absolute (mirrors `MPDirectoryAux.rebaseRelativePath`'s
///   existing absolute-stays-absolute precedent); a relative directive
///   becomes a new relative path.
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

  /// Rewrites [configFile]'s own relative `source`/`input` directives after
  /// the file itself moves from [oldAbsolutePath] to [newAbsolutePath].
  /// Returns the number of elements rewritten.
  static int rewriteOwnOutgoingConfigDirectives({
    required THConfigFile configFile,
    required String oldAbsolutePath,
    required String newAbsolutePath,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < configFile.elements.length; i++) {
      final element = configFile.elements[i];

      if (element is THConfigSource && element.isMultiLine) {
        rewrittenCount += _rewriteSourceBlock(
          configFile: configFile,
          index: i,
          rewriteElements: (List<THDataElement> elements) =>
              _rewriteOwnOutgoingDataElements(
                elements: elements,
                oldAbsolutePath: oldAbsolutePath,
                newAbsolutePath: newAbsolutePath,
              ),
        );
      } else if (element is THConfigSource &&
          element.filePath.isNotEmpty &&
          !p.isAbsolute(element.filePath)) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: oldAbsolutePath,
          defaultExtension: '.th',
        );
        final String newRawPath = _relativeRawPath(
          targetPath: target,
          referencePath: newAbsolutePath,
        );

        configFile.elements[i] = THConfigSource(
          filePath: newRawPath,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepConfigOriginalLine(configFile.elements[i], element.originalLine);
        rewrittenCount++;
      } else if (element is THConfigInput &&
          element.filePath.isNotEmpty &&
          !p.isAbsolute(element.filePath)) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: oldAbsolutePath,
        );
        final String newRawPath = _relativeRawPath(
          targetPath: target,
          referencePath: newAbsolutePath,
        );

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

  /// Rewrites every directive in [dependentConfigFile] (located at
  /// [dependentAbsolutePath], unmoved) whose resolved target equals
  /// [oldTargetCanonicalPath], retargeting it to
  /// [newTargetCanonicalPath]. Returns the number of elements rewritten.
  static int rewriteIncomingConfigDirectives({
    required THConfigFile dependentConfigFile,
    required String dependentAbsolutePath,
    required String oldTargetCanonicalPath,
    required String newTargetCanonicalPath,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < dependentConfigFile.elements.length; i++) {
      final element = dependentConfigFile.elements[i];

      if (element is THConfigSource && element.isMultiLine) {
        rewrittenCount += _rewriteSourceBlock(
          configFile: dependentConfigFile,
          index: i,
          rewriteElements: (List<THDataElement> elements) =>
              _rewriteIncomingDataElements(
                elements: elements,
                dependentAbsolutePath: dependentAbsolutePath,
                oldTargetCanonicalPath: oldTargetCanonicalPath,
                newTargetCanonicalPath: newTargetCanonicalPath,
              ),
        );
      } else if (element is THConfigSource && element.filePath.isNotEmpty) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: dependentAbsolutePath,
          defaultExtension: '.th',
        );

        if (target != oldTargetCanonicalPath) {
          continue;
        }

        dependentConfigFile.elements[i] = THConfigSource(
          filePath: _rebasedRawPath(
            oldRawPath: element.filePath,
            dependentAbsolutePath: dependentAbsolutePath,
            newTargetCanonicalPath: newTargetCanonicalPath,
          ),
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepConfigOriginalLine(
          dependentConfigFile.elements[i],
          element.originalLine,
        );
        rewrittenCount++;
      } else if (element is THConfigInput && element.filePath.isNotEmpty) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: dependentAbsolutePath,
        );

        if (target != oldTargetCanonicalPath) {
          continue;
        }

        dependentConfigFile.elements[i] = THConfigInput(
          filePath: _rebasedRawPath(
            oldRawPath: element.filePath,
            dependentAbsolutePath: dependentAbsolutePath,
            newTargetCanonicalPath: newTargetCanonicalPath,
          ),
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepConfigOriginalLine(
          dependentConfigFile.elements[i],
          element.originalLine,
        );
        rewrittenCount++;
      }
    }

    return rewrittenCount;
  }

  /// Rewrites [dataFile]'s own relative `input`/`import` directives
  /// (including any nested inside `survey ... endsurvey` blocks) after the
  /// file itself moves from [oldAbsolutePath] to [newAbsolutePath]. Returns
  /// the number of elements rewritten.
  static int rewriteOwnOutgoingDataDirectives({
    required THDataFile dataFile,
    required String oldAbsolutePath,
    required String newAbsolutePath,
  }) {
    return _rewriteOwnOutgoingDataElements(
      elements: dataFile.elements,
      oldAbsolutePath: oldAbsolutePath,
      newAbsolutePath: newAbsolutePath,
    );
  }

  static int _rewriteOwnOutgoingDataElements({
    required List<THDataElement> elements,
    required String oldAbsolutePath,
    required String newAbsolutePath,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < elements.length; i++) {
      final element = elements[i];

      if (element is THSurvey) {
        rewrittenCount += _rewriteOwnOutgoingDataElements(
          elements: element.children,
          oldAbsolutePath: oldAbsolutePath,
          newAbsolutePath: newAbsolutePath,
        );
      } else if (element is THDataInput &&
          element.rawPath.isNotEmpty &&
          !p.isAbsolute(element.rawPath)) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.rawPath,
          includingFileAbsolutePath: oldAbsolutePath,
          defaultExtension: '.th',
        );
        final String newRawPath = _relativeRawPath(
          targetPath: target,
          referencePath: newAbsolutePath,
        );

        elements[i] = THDataInput(
          rawPath: newRawPath,
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepDataOriginalLine(elements[i], element.originalLine);
        rewrittenCount++;
      } else if (element is THImport &&
          element.filePath.isNotEmpty &&
          !p.isAbsolute(element.filePath)) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: oldAbsolutePath,
        );
        final String newRawPath = _relativeRawPath(
          targetPath: target,
          referencePath: newAbsolutePath,
        );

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

  /// Rewrites every directive in [dependentDataFile] (located at
  /// [dependentAbsolutePath], unmoved, including nested `survey` blocks)
  /// whose resolved target equals [oldTargetCanonicalPath], retargeting it
  /// to [newTargetCanonicalPath]. Returns the number of elements rewritten.
  static int rewriteIncomingDataDirectives({
    required THDataFile dependentDataFile,
    required String dependentAbsolutePath,
    required String oldTargetCanonicalPath,
    required String newTargetCanonicalPath,
  }) {
    return _rewriteIncomingDataElements(
      elements: dependentDataFile.elements,
      dependentAbsolutePath: dependentAbsolutePath,
      oldTargetCanonicalPath: oldTargetCanonicalPath,
      newTargetCanonicalPath: newTargetCanonicalPath,
    );
  }

  static int _rewriteIncomingDataElements({
    required List<THDataElement> elements,
    required String dependentAbsolutePath,
    required String oldTargetCanonicalPath,
    required String newTargetCanonicalPath,
  }) {
    int rewrittenCount = 0;

    for (int i = 0; i < elements.length; i++) {
      final element = elements[i];

      if (element is THSurvey) {
        rewrittenCount += _rewriteIncomingDataElements(
          elements: element.children,
          dependentAbsolutePath: dependentAbsolutePath,
          oldTargetCanonicalPath: oldTargetCanonicalPath,
          newTargetCanonicalPath: newTargetCanonicalPath,
        );
      } else if (element is THDataInput && element.rawPath.isNotEmpty) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.rawPath,
          includingFileAbsolutePath: dependentAbsolutePath,
          defaultExtension: '.th',
        );

        if (target != oldTargetCanonicalPath) {
          continue;
        }

        elements[i] = THDataInput(
          rawPath: _rebasedRawPath(
            oldRawPath: element.rawPath,
            dependentAbsolutePath: dependentAbsolutePath,
            newTargetCanonicalPath: newTargetCanonicalPath,
          ),
          lineNumber: element.lineNumber,
          trailingComment: element.trailingComment,
          indentation: element.indentation,
          isModified: true,
        );
        _keepDataOriginalLine(elements[i], element.originalLine);
        rewrittenCount++;
      } else if (element is THImport && element.filePath.isNotEmpty) {
        final String target = THProjectPathResolver.resolve(
          rawPath: element.filePath,
          includingFileAbsolutePath: dependentAbsolutePath,
        );

        if (target != oldTargetCanonicalPath) {
          continue;
        }

        elements[i] = THImport(
          filePath: _rebasedRawPath(
            oldRawPath: element.filePath,
            dependentAbsolutePath: dependentAbsolutePath,
            newTargetCanonicalPath: newTargetCanonicalPath,
          ),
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

  /// An absolute directive stays absolute (canonicalized); a relative one
  /// is recomputed relative to the unmoved referencing file. Either is
  /// written with `/` separators (see [MPDirectoryAux.forwardSlashPath]).
  static String _rebasedRawPath({
    required String oldRawPath,
    required String dependentAbsolutePath,
    required String newTargetCanonicalPath,
  }) {
    if (p.isAbsolute(oldRawPath)) {
      return MPDirectoryAux.forwardSlashPath(
        THProjectPathResolver.canonicalize(newTargetCanonicalPath),
      );
    }

    return _relativeRawPath(
      targetPath: newTargetCanonicalPath,
      referencePath: dependentAbsolutePath,
    );
  }

  /// [targetPath] relative to the directory of [referencePath], or
  /// [targetPath] itself on another Windows drive, written with `/`
  /// separators.
  static String _relativeRawPath({
    required String targetPath,
    required String referencePath,
  }) {
    return MPDirectoryAux.forwardSlashPath(
      MPDirectoryAux.relativePathFromReferencePath(
        targetPath: targetPath,
        referencePath: referencePath,
      ),
    );
  }
}
