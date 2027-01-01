// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_physical_lines_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:path/path.dart' as p;

/// Works out what renaming a file of the project changes, without changing
/// anything. The file stays in its folder, so only the last part of the
/// paths that lead to it changes. See
/// `docs/plans/2026-12-27-rename-project-file.md`, step 2.
class THFileRenameAux {
  const THFileRenameAux._();

  static final RegExp _invalidCharactersRegExp = RegExp(r'[/\\\x00-\x1F\x7F]');

  static final RegExp _invalidOnWindowsRegExp = RegExp(r'[<>:"|?*]|[. ]$');

  static final RegExp _reservedOnWindowsRegExp = RegExp(
    r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])(\.|$)',
    caseSensitive: false,
  );

  /// The extension the file at [filePath] keeps, shown beside the name;
  /// empty for a configuration file ([isConfig]), whose name is edited
  /// whole.
  static String fixedExtensionOf(String filePath, {required bool isConfig}) =>
      isConfig ? '' : p.extension(filePath);

  /// Renames the file at [filePath] to [newName], without the extension it
  /// keeps, or with it.
  ///
  /// [includeLines] are all the include lines of the project, [resolver]
  /// finds their files as they are now, [contents] and [encodings] are those
  /// of the project's text files by path, and [isTaken] says whether a path
  /// is already used by another file.
  static THFileRenamePlan plan({
    required String filePath,
    required bool isConfig,
    required String newName,
    required List<THIncludeLine> includeLines,
    required THIncludePathResolver resolver,
    required Map<String, String> contents,
    required Map<String, String> encodings,
    required bool Function(String path) isTaken,
    required bool isWindows,
  }) {
    final String extension = fixedExtensionOf(filePath, isConfig: isConfig);
    final String newBasename = _newBasename(newName, extension);
    final String newPath = p.join(p.dirname(filePath), newBasename);
    final THFileRenameProblem? nameProblem = _nameProblem(
      filePath: filePath,
      newBasename: newBasename,
      extension: extension,
      isWindows: isWindows,
    );

    if (nameProblem != null) {
      return THFileRenamePlan.failed(nameProblem);
    }

    if (isTaken(newPath)) {
      return const THFileRenamePlan.failed(THFileRenameProblem.nameTaken);
    }

    final Map<THIncludeLine, String> newRawPaths =
        Map<THIncludeLine, String>.identity();

    for (final THIncludeLine line in includeLines) {
      if (line.targetPath != filePath) {
        continue;
      }

      final String? newRawPath = _newRawPath(
        line.rawPath,
        oldBasename: p.basename(filePath),
        newBasename: newBasename,
      );

      if (newRawPath == null) {
        return THFileRenamePlan.failed(
          THFileRenameProblem.lineNotUnderstood,
          includeLine: line,
        );
      }

      if (!_isWritableIn(newBasename, encodings[line.includingPath])) {
        return THFileRenamePlan.failed(
          THFileRenameProblem.notInEncoding,
          includeLine: line,
        );
      }

      newRawPaths[line] = newRawPath;
    }

    final THIncludeLine? misled = _misledLine(
      includeLines: includeLines,
      newRawPaths: newRawPaths,
      filePath: filePath,
      newPath: newPath,
      resolver: resolver.afterRename(oldPath: filePath, newPath: newPath),
    );

    if (misled != null) {
      return THFileRenamePlan.failed(
        THFileRenameProblem.readsAnotherFile,
        includeLine: misled,
      );
    }

    return _planOf(
      newPath: newPath,
      newRawPaths: newRawPaths,
      contents: contents,
    );
  }

  /// [newName] with [extension], unless it was typed with it.
  static String _newBasename(String newName, String extension) {
    final String name = newName.trim();
    final bool hasExtension =
        extension.isNotEmpty &&
        name.toLowerCase().endsWith(extension.toLowerCase());
    final String stem = hasExtension
        ? name.substring(0, name.length - extension.length)
        : name;

    return '$stem$extension';
  }

  static THFileRenameProblem? _nameProblem({
    required String filePath,
    required String newBasename,
    required String extension,
    required bool isWindows,
  }) {
    if (newBasename == extension) {
      return THFileRenameProblem.empty;
    }

    if (newBasename == p.basename(filePath)) {
      return THFileRenameProblem.sameName;
    }

    if ((newBasename == '.') ||
        (newBasename == '..') ||
        _invalidCharactersRegExp.hasMatch(newBasename) ||
        (isWindows &&
            (_invalidOnWindowsRegExp.hasMatch(newBasename) ||
                _reservedOnWindowsRegExp.hasMatch(newBasename)))) {
      return THFileRenameProblem.invalidName;
    }

    if (MPOpenFileAux.kindOf(newBasename) != MPOpenFileAux.kindOf(filePath)) {
      return THFileRenameProblem.otherKindOfFile;
    }

    return null;
  }

  /// [rawPath], the path in a line, with the file's name changed. A name
  /// without its extension stays without it, unless the new one has a dot,
  /// which would be taken for an extension, or ends in a non-ASCII
  /// character, which Therion drops at the end of a line on some systems.
  /// Null when the path doesn't end in the file's name.
  static String? _newRawPath(
    String rawPath, {
    required String oldBasename,
    required String newBasename,
  }) {
    final String oldSegment = p.basename(rawPath);

    if (!rawPath.endsWith(oldSegment)) {
      return null;
    }

    final String folder = rawPath.substring(
      0,
      rawPath.length - oldSegment.length,
    );

    if (oldSegment == oldBasename) {
      return '$folder$newBasename';
    }

    if ('$oldSegment$mpTherionDataFileExtension' != oldBasename) {
      return null;
    }

    final String newStem = p.basenameWithoutExtension(newBasename);
    final bool needsExtension =
        newStem.contains('.') ||
        (newStem.codeUnitAt(newStem.length - 1) > mpMaxAsciiCharCode);

    return '$folder${needsExtension ? newBasename : newStem}';
  }

  /// Whether [name] reads the same once written in the encoding of a file,
  /// UTF-8 when it isn't known.
  static bool _isWritableIn(String name, String? encoding) {
    final String encodingName = encoding ?? mpDefaultEncoding;

    try {
      return MPEncodingAux.decode(
            MPEncodingAux.encode(name, encodingName),
            encodingName,
          ) ==
          name;
    } on ArgumentError {
      return false;
    } on FormatException {
      return false;
    }
  }

  /// The first line that, once the file has its new name, would no longer
  /// read the file it should: the renamed one for a changed line, the same
  /// one as today for the others. Null when there is none.
  static THIncludeLine? _misledLine({
    required List<THIncludeLine> includeLines,
    required Map<THIncludeLine, String> newRawPaths,
    required String filePath,
    required String newPath,
    required THIncludePathResolver resolver,
  }) {
    for (final THIncludeLine line in includeLines) {
      final String? newRawPath = newRawPaths[line];
      final String newTarget = THIncludeLinesAux.targetPathOf(
        command: line.command,
        rawPath: newRawPath ?? line.rawPath,
        includingPath: (line.includingPath == filePath)
            ? newPath
            : line.includingPath,
        resolver: resolver,
      );

      if (newTarget != ((newRawPath == null) ? line.targetPath : newPath)) {
        return line;
      }
    }

    return null;
  }

  static THFileRenamePlan _planOf({
    required String newPath,
    required Map<THIncludeLine, String> newRawPaths,
    required Map<String, String> contents,
  }) {
    final Map<THIncludeLine, THFileRenameEdit> edits =
        Map<THIncludeLine, THFileRenameEdit>.identity();
    final Map<String, List<String>> newLines = <String, List<String>>{};

    /// From the last line up: an edit can change the number of lines.
    final List<THIncludeLine> fromTheEnd = newRawPaths.keys.toList()
      ..sort(
        (THIncludeLine a, THIncludeLine b) =>
            b.firstLine.compareTo(a.firstLine),
      );

    for (final THIncludeLine line in fromTheEnd) {
      final List<String> lines = newLines.putIfAbsent(
        line.includingPath,
        () => (contents[line.includingPath] ?? '').split('\n'),
      );
      final int start = line.firstLine - 1;

      if ((start < 0) || (line.lastLine > lines.length)) {
        return THFileRenamePlan.failed(
          THFileRenameProblem.lineNotUnderstood,
          includeLine: line,
        );
      }

      final String oldText = lines.sublist(start, line.lastLine).join('\n');
      final String? newText = _newText(
        oldText,
        keyword: line.command.keyword,
        newRawPath: newRawPaths[line]!,
      );

      if (newText == null) {
        return THFileRenamePlan.failed(
          THFileRenameProblem.lineNotUnderstood,
          includeLine: line,
        );
      }

      lines.replaceRange(start, line.lastLine, newText.split('\n'));
      edits[line] = THFileRenameEdit(
        includeLine: line,
        oldText: _withoutCarriageReturns(oldText),
        newText: _withoutCarriageReturns(newText),
      );
    }

    return THFileRenamePlan(
      newPath: newPath,
      edits: <THFileRenameEdit>[
        for (final THIncludeLine line in newRawPaths.keys) edits[line]!,
      ],
      newContents: <String, String>{
        for (final MapEntry<String, List<String>> file in newLines.entries)
          file.key: file.value.join('\n'),
      },
    );
  }

  /// [oldText], an include line as written, with its path changed to
  /// [newRawPath]. When the path itself is split by a continuation, the
  /// lines are joined in one first.
  static String? _newText(
    String oldText, {
    required String keyword,
    required String newRawPath,
  }) {
    final String? replaced = THDirectiveLineAux.replaceFirstArgument(
      line: oldText,
      keyword: keyword,
      newPath: newRawPath,
      keepQuotes: true,
    );

    if (replaced != null) {
      return replaced;
    }

    final String? joined = THDirectiveLineAux.replaceFirstArgument(
      line: THPhysicalLinesAux.joinedLine(
        THPhysicalLinesAux.splitLines(oldText),
        1,
      ),
      keyword: keyword,
      newPath: newRawPath,
      keepQuotes: true,
    );

    if (joined == null) {
      return null;
    }

    return oldText.endsWith('\r') ? '$joined\r' : joined;
  }

  static String _withoutCarriageReturns(String text) =>
      THPhysicalLinesAux.splitLines(text).join('\n');
}
