// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// The command of an include line. The `input` lines of configuration files
/// and those of data files, `source` blocks included, find files differently.
enum THIncludeCommand {
  configInput(mpTherionInputCommand),
  dataInput(mpTherionInputCommand),
  source(mpTherionSourceCommand);

  /// The command as written in the file.
  final String keyword;

  const THIncludeCommand(this.keyword);
}

/// A `source` or `input` line, or several joined by continuations, and the
/// file it reads.
class THIncludeLine {
  /// The canonical path of the file the line is in.
  final String includingPath;

  final THIncludeCommand command;

  /// The path in the line, without quotes.
  final String rawPath;

  /// The canonical path of the file the line reads, which may be missing.
  final String targetPath;

  /// The 1-based first and last line, continuation lines included.
  final int firstLine;
  final int lastLine;

  /// Whether the line is inside a `source … endsource` block of a
  /// configuration file.
  final bool isInSourceBlock;

  const THIncludeLine({
    required this.includingPath,
    required this.command,
    required this.rawPath,
    required this.targetPath,
    required this.firstLine,
    required this.lastLine,
    required this.isInSourceBlock,
  });
}

/// Finds the lines of a project file that read other files. See
/// `docs/plans/2026-12-27-rename-project-file.md`, step 1.
class THIncludeLinesAux {
  const THIncludeLinesAux._();

  /// The include lines of [configFile], at [canonicalPath], those of its
  /// `source` blocks included, in the order they are written.
  static List<THIncludeLine> ofConfigFile({
    required THConfigFile configFile,
    required String canonicalPath,
    required THIncludePathResolver resolver,
  }) {
    final List<THIncludeLine> lines = <THIncludeLine>[];

    for (final THConfigElement element in configFile.elements) {
      if (element is THConfigInput) {
        if (element.filePath.isNotEmpty) {
          lines.add(
            _line(
              includingPath: canonicalPath,
              command: THIncludeCommand.configInput,
              rawPath: element.filePath,
              resolver: resolver,
              firstLine: element.lineNumber,
              endLine: element.endLineNumber,
            ),
          );
        }
      } else if (element is THConfigSource) {
        if (element.isMultiLine) {
          lines.addAll(
            _ofDataElements(
              elements: THFileParser()
                  .parseString(element.inlineContent, filename: canonicalPath)
                  .elements,
              canonicalPath: canonicalPath,
              resolver: resolver,
              isInSourceBlock: true,
            ),
          );
        } else if (element.filePath.isNotEmpty) {
          lines.add(
            _line(
              includingPath: canonicalPath,
              command: THIncludeCommand.source,
              rawPath: element.filePath,
              resolver: resolver,
              firstLine: element.lineNumber,
              endLine: element.endLineNumber,
            ),
          );
        }
      }
    }

    return lines;
  }

  /// The `input` lines of [dataFile], at [canonicalPath], those inside its
  /// surveys included, in the order they are written.
  static List<THIncludeLine> ofDataFile({
    required THDataFile dataFile,
    required String canonicalPath,
    required THIncludePathResolver resolver,
  }) => _ofDataElements(
    elements: dataFile.elements,
    canonicalPath: canonicalPath,
    resolver: resolver,
    isInSourceBlock: false,
  );

  static List<THIncludeLine> _ofDataElements({
    required List<THDataElement> elements,
    required String canonicalPath,
    required THIncludePathResolver resolver,
    required bool isInSourceBlock,
  }) {
    final List<THIncludeLine> lines = <THIncludeLine>[];

    for (final THDataElement element in elements) {
      if (element is THSurvey) {
        lines.addAll(
          _ofDataElements(
            elements: element.children,
            canonicalPath: canonicalPath,
            resolver: resolver,
            isInSourceBlock: isInSourceBlock,
          ),
        );
      } else if ((element is THDataInput) && element.rawPath.isNotEmpty) {
        lines.add(
          _line(
            includingPath: canonicalPath,
            command: THIncludeCommand.dataInput,
            rawPath: element.rawPath,
            resolver: resolver,
            firstLine: element.lineNumber,
            endLine: element.endLineNumber,
            isInSourceBlock: isInSourceBlock,
          ),
        );
      }
    }

    return lines;
  }

  /// The canonical path of the file a [command] line with [rawPath] of the
  /// file at [includingPath] reads.
  static String targetPathOf({
    required THIncludeCommand command,
    required String rawPath,
    required String includingPath,
    required THIncludePathResolver resolver,
  }) {
    final String resolvedPath = switch (command) {
      THIncludeCommand.configInput => resolver.resolveConfigInput(
        rawPath: rawPath,
        includingFilePath: includingPath,
      ),
      THIncludeCommand.dataInput => resolver.resolveDataInput(
        rawPath: rawPath,
        includingFilePath: includingPath,
      ),
      THIncludeCommand.source => resolver.resolveSource(rawPath),
    };

    return THProjectPathResolver.canonicalize(p.absolute(resolvedPath));
  }

  static THIncludeLine _line({
    required String includingPath,
    required THIncludeCommand command,
    required String rawPath,
    required THIncludePathResolver resolver,
    required int firstLine,
    required int endLine,
    bool isInSourceBlock = false,
  }) => THIncludeLine(
    includingPath: includingPath,
    command: command,
    rawPath: rawPath,
    targetPath: targetPathOf(
      command: command,
      rawPath: rawPath,
      includingPath: includingPath,
      resolver: resolver,
    ),
    firstLine: firstLine,
    lastLine: (endLine < firstLine) ? firstLine : endLine,
    isInSourceBlock: isInSourceBlock,
  );
}
