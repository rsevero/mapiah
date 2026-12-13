// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_data_comment.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_general.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';
import 'package:path/path.dart' as p;

/// The kind of file a new project file is.
enum MPNewProjectFileType { th, th2 }

/// Where the include line of a new file goes, relative to the clicked tree
/// row's element.
enum MPIncludeAnchor { before, inside, after }

/// Why a new project file can't be created at a path.
enum MPNewProjectFileProblem { fileExists, alreadyIncluded }

/// Where an include line goes in its file: before the 1-based [beforeLine],
/// or at the end of the file when it is null, with [indentation].
class MPIncludePlacement {
  final int? beforeLine;
  final String indentation;

  const MPIncludePlacement({
    required this.beforeLine,
    required this.indentation,
  });
}

/// Creating `.th` and `.th2` files inside an open project and the line that
/// includes them. See `docs/plans/2026-12-11-new-files-in-project.md`.
class MPNewProjectFileAux {
  static const String _currentFolderPrefix = './';

  static String extensionOf(MPNewProjectFileType type) => switch (type) {
    MPNewProjectFileType.th => mpTherionDataFileExtension,
    MPNewProjectFileType.th2 => mpTH2FileExtension,
  };

  /// The type of a file at [path], or null when it is neither `.th` nor
  /// `.th2`.
  static MPNewProjectFileType? typeOfPath(String path) {
    final String extension = p.extension(path).toLowerCase();

    if (extension == mpTherionDataFileExtension) {
      return MPNewProjectFileType.th;
    }

    if (extension == mpTH2FileExtension) {
      return MPNewProjectFileType.th2;
    }

    return null;
  }

  /// The starter content of a new file named [name]: a `.th` holds a survey
  /// named [name], a `.th2` one scrap called [scrapID] (`<name>-s1` by
  /// default). When [name] isn't a valid Therion id, only the encoding line.
  static String starterContent(
    MPNewProjectFileType type,
    String name, {
    String? scrapID,
  }) {
    const String encodingLine = '$mpNewProjectFileEncodingLine\n';

    if (MPNewProjectAux.validateName(name) != null) {
      return encodingLine;
    }

    return switch (type) {
      MPNewProjectFileType.th => '${encodingLine}survey $name\nendsurvey\n',
      MPNewProjectFileType.th2 =>
        '${encodingLine}scrap ${scrapID ?? '$name$mpNewProjectScrapIDSuffix'}\n'
            'endscrap\n',
    };
  }

  /// `<name>-s1`, or the first `<name>-sN` that isn't in [takenIDs].
  static String freeScrapID(String name, Set<String> takenIDs) {
    int index = 1;

    while (takenIDs.contains('$name$mpNewProjectFileScrapIDPrefix$index')) {
      index++;
    }

    return '$name$mpNewProjectFileScrapIDPrefix$index';
  }

  /// [newFilePath] as the argument of an include line whose paths are read
  /// from the folder of [referencePath]: relative, with `/` separators, and
  /// quoted when Therion would otherwise read it differently.
  static String includeArgument({
    required String referencePath,
    required String newFilePath,
  }) {
    String path = MPDirectoryAux.forwardSlashPath(
      MPDirectoryAux.relativePathFromReferencePath(
        targetPath: newFilePath,
        referencePath: referencePath,
      ),
    );

    if (path.startsWith(_currentFolderPrefix)) {
      path = path.substring(_currentFolderPrefix.length);
    }

    return THDirectiveLineAux.argument(path);
  }

  /// [content] with [line] inserted before its 1-based [beforeLine], or at
  /// its end when [beforeLine] is null or past its last line. The file's own
  /// line ending is used, and a missing final newline is added first.
  static String insertLine({
    required String content,
    required String line,
    int? beforeLine,
  }) {
    final String lineEnding = content.contains('\r\n') ? '\r\n' : '\n';

    if (beforeLine != null) {
      final int? offset = _lineStartOffset(content, beforeLine);

      if ((offset != null) && (offset < content.length)) {
        return '${content.substring(0, offset)}$line$lineEnding'
            '${content.substring(offset)}';
      }
    }

    final bool needsNewline = content.isNotEmpty && !content.endsWith('\n');

    return '$content${needsNewline ? lineEnding : ''}$line$lineEnding';
  }

  /// Where an include line goes in the `.th` file [file], parsed from
  /// [content]:
  /// * [MPIncludeAnchor.inside] without [elementLineNumber]: inside the
  ///   file's single top-level survey, as below; in a file without one,
  ///   right after its last top-level `input` line, or else after its
  ///   `encoding` line, or first;
  /// * [MPIncludeAnchor.inside] with [elementLineNumber]: inside the survey
  ///   that starts at that line, right after its last own `input` line, or
  ///   else right after its `survey` line;
  /// * [MPIncludeAnchor.before] and [MPIncludeAnchor.after]: next to the
  ///   element that starts at [elementLineNumber], at its indentation.
  ///
  /// Null when there is no such element or no safe place, as after or
  /// inside a block without its closing line.
  static MPIncludePlacement? placementInDataFile(
    THDataFile file,
    String content, {
    required MPIncludeAnchor anchor,
    int? elementLineNumber,
  }) {
    final List<String> lines = content.split(RegExp(r'\r?\n'));

    if (elementLineNumber == null) {
      if (anchor != MPIncludeAnchor.inside) {
        return null;
      }

      final List<THDataElement> meaningful = file.elements
          .where(
            (THDataElement element) =>
                (element is! THDataComment) && !_isEncodingLine(element),
          )
          .toList();

      if ((meaningful.length == 1) && (meaningful.single is THSurvey)) {
        final THSurvey survey = meaningful.single as THSurvey;

        if (survey.endLineNumber > 0) {
          return _insideSurvey(survey, lines);
        }
      }

      final MPIncludePlacement? afterLastInput = _afterLastInclude(
        file.elements,
        lines,
      );

      if (afterLastInput != null) {
        return afterLastInput;
      }

      for (final THDataElement element in file.elements) {
        if (_isEncodingLine(element)) {
          return MPIncludePlacement(
            beforeLine: _continuedLineEnd(lines, element.lineNumber) + 1,
            indentation: '',
          );
        }
      }

      return const MPIncludePlacement(beforeLine: 1, indentation: '');
    }

    final THDataElement? element = _dataElementAt(
      file.elements,
      elementLineNumber,
    );

    if (element == null) {
      return null;
    }

    switch (anchor) {
      case MPIncludeAnchor.inside:
        if ((element is! THSurvey) || (element.endLineNumber == 0)) {
          return null;
        }

        return _insideSurvey(element, lines);
      case MPIncludeAnchor.before:
        return MPIncludePlacement(
          beforeLine: element.lineNumber,
          indentation: _indentationOf(lines, element.lineNumber),
        );
      case MPIncludeAnchor.after:
        return _after(element.lineNumber, element.endLineNumber, lines);
    }
  }

  /// Where an include line goes in the configuration file [file], parsed
  /// from [content]: [MPIncludeAnchor.inside] puts it right after the last
  /// top-level `source` or `input` line, or else right after the `encoding`
  /// line, or first when there is none; [MPIncludeAnchor.before]
  /// and [MPIncludeAnchor.after] put it next to the top-level element that
  /// starts at [elementLineNumber]. Null when there is no such element or
  /// no safe place.
  static MPIncludePlacement? placementInConfigFile(
    THConfigFile file,
    String content, {
    required MPIncludeAnchor anchor,
    int? elementLineNumber,
  }) {
    final List<String> lines = content.split(RegExp(r'\r?\n'));

    if (anchor == MPIncludeAnchor.inside) {
      final MPIncludePlacement? afterLastInclude = _afterLastInclude(
        file.elements,
        lines,
      );

      if (afterLastInclude != null) {
        return afterLastInclude;
      }

      for (final THConfigElement element in file.elements) {
        if ((element is THConfigSetting) &&
            (element.keyword.toLowerCase() == 'encoding')) {
          return MPIncludePlacement(
            beforeLine: element.endLineNumber + 1,
            indentation: '',
          );
        }
      }

      return const MPIncludePlacement(beforeLine: 1, indentation: '');
    }

    if (elementLineNumber == null) {
      return null;
    }

    THConfigElement? element;

    for (final THConfigElement candidate in file.elements) {
      if (candidate.lineNumber == elementLineNumber) {
        element = candidate;
        break;
      }
    }

    if (element == null) {
      return null;
    }

    if (anchor == MPIncludeAnchor.before) {
      return MPIncludePlacement(
        beforeLine: element.lineNumber,
        indentation: _indentationOf(lines, element.lineNumber),
      );
    }

    return _after(element.lineNumber, element.endLineNumber, lines);
  }

  /// Why a new file can't be created at [path]: something already exists
  /// there, or the including file already reads that path
  /// ([includedCanonicalPaths]). Null when it can.
  static MPNewProjectFileProblem? fileProblem(
    String path,
    Set<String> includedCanonicalPaths,
  ) {
    if (FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound) {
      return MPNewProjectFileProblem.fileExists;
    }

    if (includedCanonicalPaths.contains(p.normalize(p.absolute(path)))) {
      return MPNewProjectFileProblem.alreadyIncluded;
    }

    return null;
  }

  /// Writes [content] to a new file at [path]. Never overwrites: a file
  /// already there makes it fail. With [createFolders], missing folders on
  /// the way are created. On failure, what this call created is removed and
  /// an [MPNewProjectException] is thrown.
  ///
  /// [beforeWriteForTesting] is called with [path] just before the file is
  /// created.
  static Future<void> writeNewFile(
    String path,
    String content, {
    bool createFolders = false,
    void Function(String path)? beforeWriteForTesting,
  }) async {
    final List<Directory> createdFolders = <Directory>[];
    final File file = File(path);
    bool createdFile = false;

    try {
      if (createFolders) {
        Directory folder = Directory(p.dirname(path));
        final List<Directory> missing = <Directory>[];

        while (!folder.existsSync() && (folder.path != folder.parent.path)) {
          missing.add(folder);
          folder = folder.parent;
        }

        for (final Directory directory in missing.reversed) {
          directory.createSync();
          createdFolders.add(directory);
        }
      }

      beforeWriteForTesting?.call(path);

      /// Exclusive: a file that appeared meanwhile makes this fail instead
      /// of being overwritten.
      file.createSync(exclusive: true);
      createdFile = true;
      file.writeAsStringSync(content, flush: true);
    } on FileSystemException catch (error) {
      if (createdFile) {
        _tryDelete(file);
      }

      for (final Directory directory in createdFolders.reversed) {
        _tryDelete(directory);
      }

      final String? osMessage = error.osError?.message;

      throw MPNewProjectException(
        path,
        ((osMessage != null) && osMessage.isNotEmpty)
            ? osMessage
            : error.message,
      );
    }
  }

  static void _tryDelete(FileSystemEntity entity) {
    try {
      entity.deleteSync();
    } on FileSystemException {
      // The original failure is the one reported.
    }
  }

  static bool _isEncodingLine(THDataElement element) =>
      (element is THDataGeneral) &&
      (element.keyword.toLowerCase() == 'encoding');

  static THDataElement? _dataElementAt(
    List<THDataElement> elements,
    int lineNumber,
  ) {
    for (final THDataElement element in elements) {
      if ((element.lineNumber == lineNumber) && (element is! THDataComment)) {
        return element;
      }

      if (element is THSurvey) {
        final THDataElement? child = _dataElementAt(
          element.children,
          lineNumber,
        );

        if (child != null) {
          return child;
        }
      }
    }

    return null;
  }

  /// Right after the last of [elements] that is an include line (`input`
  /// in a `.th` file, `source` or `input` in a configuration file), at its
  /// indentation. Elements nested in blocks don't count. Null when there is
  /// none, or its last line isn't known.
  static MPIncludePlacement? _afterLastInclude(
    List<Object> elements,
    List<String> lines,
  ) {
    for (final Object element in elements.reversed) {
      switch (element) {
        case THDataInput():
          return _after(element.lineNumber, element.endLineNumber, lines);
        case THConfigSource():
          return _after(element.lineNumber, element.endLineNumber, lines);
        case THConfigInput():
          return _after(element.lineNumber, element.endLineNumber, lines);
      }
    }

    return null;
  }

  /// Right after [survey]'s last own `input` line, at its indentation, or
  /// else right after its `survey` line, at the indentation of its children,
  /// or of its `survey` line plus [mpNewProjectFileChildIndentation] without
  /// children.
  static MPIncludePlacement _insideSurvey(THSurvey survey, List<String> lines) {
    final MPIncludePlacement? afterLastInput = _afterLastInclude(
      survey.children,
      lines,
    );

    if (afterLastInput != null) {
      return afterLastInput;
    }

    final int beforeLine = _continuedLineEnd(lines, survey.lineNumber) + 1;

    for (final THDataElement child in survey.children) {
      if ((child is THDataComment) && child.isEmptyLine) {
        continue;
      }

      return MPIncludePlacement(
        beforeLine: beforeLine,
        indentation: _indentationOf(lines, child.lineNumber),
      );
    }

    return MPIncludePlacement(
      beforeLine: beforeLine,
      indentation:
          '${_indentationOf(lines, survey.lineNumber)}'
          '$mpNewProjectFileChildIndentation',
    );
  }

  /// The 1-based last line of the directive that starts at the 1-based
  /// [lineNumber], continued with trailing backslashes.
  static int _continuedLineEnd(List<String> lines, int lineNumber) {
    int index = lineNumber - 1;

    while ((index >= 0) &&
        ((index + 1) < lines.length) &&
        GrammarUtils.isContinuedLine(lines[index])) {
      index++;
    }

    return index + 1;
  }

  /// Right after the element of [lineNumber] that ends at [endLineNumber].
  static MPIncludePlacement? _after(
    int lineNumber,
    int endLineNumber,
    List<String> lines,
  ) {
    if (endLineNumber == 0) {
      return null;
    }

    return MPIncludePlacement(
      beforeLine: endLineNumber + 1,
      indentation: _indentationOf(lines, lineNumber),
    );
  }

  static String _indentationOf(List<String> lines, int lineNumber) {
    if ((lineNumber < 1) || (lineNumber > lines.length)) {
      return '';
    }

    return GrammarUtils.leadingWhitespace(lines[lineNumber - 1]);
  }

  /// The offset where the 1-based [lineNumber] starts in [content], or null
  /// when [content] has fewer lines.
  static int? _lineStartOffset(String content, int lineNumber) {
    if (lineNumber <= 1) {
      return 0;
    }

    int found = 1;

    for (int index = 0; index < content.length; index++) {
      if (content.codeUnitAt(index) == mpLineFeedByte) {
        found++;

        if (found == lineNumber) {
          return index + 1;
        }
      }
    }

    return null;
  }
}
