// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th2_object_ids_aux.dart';
import 'package:mapiah/src/auxiliary/th_centreline_commands.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';

/// A block open at the caret: its opening word and where its line starts.
typedef THTextCompletionBlock = ({String word, int lineStart});

/// The names autocomplete suggests: those of the project, from
/// [THTextCompletionNames], made relative to the survey at the caret, and
/// those of the text itself, such as a scrap's line IDs and a centreline's
/// stations. See `docs/plans/2026-12-13-text-editor-autocomplete.md`,
/// phase 4.
abstract final class THTextCompletionNameRules {
  static const String _surveyNameSeparator = '@';

  static const String _surveyPathSeparator = '.';

  static const String _folderSeparator = '/';

  /// The readings of a `data` line that name stations.
  static const Set<String> _stationReadings = <String>{'from', 'to', 'station'};

  /// What a data line writes for a station without a name.
  static const Set<String> _anonymousStations = <String>{'-', '.', '..', '...'};

  /// The centreline commands whose arguments are stations, with the index
  /// of the only one, or `null` when any of them may be.
  static const Map<String, int?> _stationCommands = <String, int?>{
    'fix': 0,
    'station': 0,
    'equate': null,
    'extend': null,
    'mark': null,
  };

  /// Whether inserting [command], the first word of a line in [context],
  /// leads to names, so the list can open again after it.
  static bool commandTakesNames(
    THTextCompletionDialect dialect,
    String context,
    String command,
  ) {
    switch (command) {
      case 'input':
      case 'equate':
      case 'join':
        return dialect != THTextCompletionDialect.th2;
      case 'source':
      case 'select':
      case 'unselect':
        return (dialect == THTextCompletionDialect.thConfig) && (context == '');
      default:
        return false;
    }
  }

  /// Whether [words] start a `join` line of a `.th2` file, which Therion
  /// reads in a scrap and outside them.
  static bool isTH2Join(String context, List<String> words) =>
      ((context == '') || (context == 'scrap')) &&
      (words.first.toLowerCase() == 'join');

  /// The names that are first words of a line in [context], besides its
  /// commands: the line IDs of a `.th2` area, or the maps and scraps of a
  /// `map` block.
  static List<THTextCompletionItem> firstWords({
    required THTextCompletionDialect dialect,
    required String context,
    required String text,
    required int logicalStart,
    required List<THTextCompletionBlock> blocks,
    required THTextCompletionNames names,
  }) {
    if (dialect == THTextCompletionDialect.th2) {
      return (context == 'area')
          ? _areaLineIds(text, logicalStart, blocks)
          : const <THTextCompletionItem>[];
    }

    if (context != 'map') {
      return const <THTextCompletionItem>[];
    }

    final String path = _namespacePath(dialect, text, blocks, names);

    return <THTextCompletionItem>[
      ..._relativeItems(names.maps, path, THTextCompletionKind.map),
      ..._relativeItems(names.scraps, path, THTextCompletionKind.scrap),
    ];
  }

  /// The names that may follow [words] on a line in [context], with [word]
  /// being typed.
  static List<THTextCompletionItem> following({
    required THTextCompletionDialect dialect,
    required String context,
    required String text,
    required int logicalStart,
    required List<THTextCompletionBlock> blocks,
    required List<String> words,
    required String word,
    required THTextCompletionNames names,
  }) {
    if (THTextCompletionAux.isOptionWord(word)) {
      return const <THTextCompletionItem>[];
    }

    final String command = words.first.toLowerCase();
    final String previous = words.last.toLowerCase();

    if (dialect == THTextCompletionDialect.th2) {
      if (isTH2Join(context, words)) {
        return THTextCompletionAux.isOptionWord(previous)
            ? const <THTextCompletionItem>[]
            : _joinItems(
                words,
                word,
                _namespacePath(dialect, text, blocks, names),
                names,
                textIds: TH2ObjectIdsAux.inContent(text),
              );
      }

      if ((context != 'scrap') || (command != 'point')) {
        return const <THTextCompletionItem>[];
      }

      switch (previous) {
        case '-name':
        case '-from':
          return _stations(dialect, text, blocks, names);
        case '-scrap':
          final String path = _namespacePath(dialect, text, blocks, names);

          return <THTextCompletionItem>[
            for (final String id in _secondWordsOf(text, 'scrap'))
              THTextCompletionItem(label: id, kind: THTextCompletionKind.scrap),
            ..._relativeItems(names.scraps, path, THTextCompletionKind.scrap),
          ];
        default:
          return const <THTextCompletionItem>[];
      }
    }

    final bool isConfigTop =
        (dialect == THTextCompletionDialect.thConfig) && (context == '');

    if (THTextCompletionAux.isOptionWord(previous)) {
      if (isConfigTop && (command == 'export') && (previous == '-layout')) {
        return <THTextCompletionItem>[
          for (final String layout in <String>[
            ..._secondWordsOf(text, 'layout'),
            ...names.layouts,
          ])
            THTextCompletionItem(
              label: layout,
              kind: THTextCompletionKind.layout,
            ),
        ];
      }

      return const <THTextCompletionItem>[];
    }

    final int index = _argumentIndex(words);

    if ((index == 0) &&
        ((command == 'input') || (isConfigTop && (command == 'source')))) {
      return _paths(word, names);
    }

    if (isConfigTop) {
      return ((index == 0) &&
              ((command == 'select') || (command == 'unselect')))
          ? <THTextCompletionItem>[
              for (final String survey in names.surveys)
                THTextCompletionItem(
                  label: survey,
                  kind: THTextCompletionKind.survey,
                ),
              for (final String map in names.maps)
                THTextCompletionItem(
                  label: map,
                  kind: THTextCompletionKind.map,
                ),
              for (final String scrap in names.scraps)
                THTextCompletionItem(
                  label: scrap,
                  kind: THTextCompletionKind.scrap,
                ),
            ]
          : const <THTextCompletionItem>[];
    }

    if (command == 'join') {
      return _joinItems(
        words,
        word,
        _namespacePath(dialect, text, blocks, names),
        names,
      );
    }

    final bool isInCentreline = (context == 'centreline');

    if ((command == 'equate') ||
        (isInCentreline &&
            _stationCommands.containsKey(command) &&
            ((_stationCommands[command] == null) ||
                (_stationCommands[command] == index)))) {
      return _stations(dialect, text, blocks, names);
    }

    return const <THTextCompletionItem>[];
  }

  /// What a `join` can still name after [words]: two scraps, or any number
  /// of points and lines, which only have a name when they have an ID. The
  /// first item tells which; the ones already there are left out. Each line
  /// is followed by its points, unless [word] is its whole name: the list
  /// would then stay open and take the Enter that ends the text's line.
  /// [textIds] are those of the text itself, for a `.th2` file.
  static List<THTextCompletionItem> _joinItems(
    List<String> words,
    String word,
    String path,
    THTextCompletionNames names, {
    THTextCompletionTH2Ids textIds = const THTextCompletionTH2Ids(),
  }) {
    final Set<String> chosen = _arguments(words)
        .map((String argument) => THJoinItem.parse(argument).object)
        .toSet();

    bool isChosen(THTextCompletionItem item) => chosen.contains(item.label);

    final List<THTextCompletionItem> scraps = <THTextCompletionItem>[
      for (final String id in textIds.scraps)
        THTextCompletionItem(label: id, kind: THTextCompletionKind.scrap),
      ..._relativeItems(names.scraps, path, THTextCompletionKind.scrap),
    ];
    final Map<String, List<String>> marksByLine = <String, List<String>>{
      for (final MapEntry<String, List<String>> line in names.lineMarks.entries)
        ?_relativeName(line.key, path): line.value,
      ...textIds.lineMarks,
    };
    final List<THTextCompletionItem> pointsAndLines =
        <THTextCompletionItem>[
          for (final String line in marksByLine.keys)
            THTextCompletionItem(label: line, kind: THTextCompletionKind.id),
          for (final String id in textIds.points)
            THTextCompletionItem(label: id, kind: THTextCompletionKind.pointId),
          ..._relativeItems(names.points, path, THTextCompletionKind.pointId),
        ]..sort(
          (THTextCompletionItem a, THTextCompletionItem b) =>
              a.label.compareTo(b.label),
        );
    final bool hasScrap = scraps.any(isChosen);
    final bool hasPointOrLine = pointsAndLines.any(isChosen);
    final List<THTextCompletionItem> items = <THTextCompletionItem>[
      if (!hasPointOrLine && (chosen.length < mpJoinScrapItems))
        for (final THTextCompletionItem scrap in scraps)
          if (!isChosen(scrap)) scrap,
    ];

    if (hasScrap) {
      return items;
    }

    /// A group for each, to keep the points of a line right after it.
    int sortGroup = 0;

    void add(String label, THTextCompletionKind kind) {
      sortGroup++;
      items.add(
        THTextCompletionItem(label: label, kind: kind, sortGroup: sortGroup),
      );
    }

    for (final THTextCompletionItem item in pointsAndLines) {
      if (isChosen(item)) {
        continue;
      }

      final String name = item.label;

      add(name, item.kind);

      if ((item.kind != THTextCompletionKind.id) || (word == name)) {
        continue;
      }

      add(
        THJoinItem.textOf(name, THJoinAux.startMark),
        THTextCompletionKind.firstLinePoint,
      );
      add(
        THJoinItem.textOf(name, THJoinAux.endMark),
        THTextCompletionKind.lastLinePoint,
      );
      for (final String mark in marksByLine[name] ?? const <String>[]) {
        add(THJoinItem.textOf(name, mark), THTextCompletionKind.lineMark);
      }
    }

    return items;
  }

  /// The arguments of the command [words] starts with, without its options
  /// and their values.
  static List<String> _arguments(List<String> words) {
    final List<String> arguments = <String>[];

    for (int wordIndex = 1; wordIndex < words.length; wordIndex++) {
      if (THTextCompletionAux.isOptionWord(words[wordIndex])) {
        /// Skips the option's value.
        wordIndex++;
      } else {
        arguments.add(words[wordIndex]);
      }
    }

    return arguments;
  }

  /// The index of the argument being typed after [words]: options and
  /// their values don't count.
  static int _argumentIndex(List<String> words) => _arguments(words).length;

  /// The surveys around the caret that make a namespace, as a full path,
  /// nearest first: those open in the text, then those around the file.
  static String _namespacePath(
    THTextCompletionDialect dialect,
    String text,
    List<THTextCompletionBlock> blocks,
    THTextCompletionNames names,
  ) {
    final List<String> surveys = <String>[];

    if (dialect != THTextCompletionDialect.th2) {
      for (final THTextCompletionBlock block in blocks.reversed) {
        if (block.word != 'survey') {
          continue;
        }

        final List<String> words = THTextCompletionAux.lineWords(
          _lineAt(text, block.lineStart),
        );

        if ((words.length > 1) && !_isNamespaceOff(words)) {
          surveys.add(words[1]);
        }
      }
    }

    surveys.addAll(names.fileNamespace);

    return surveys.join(_surveyPathSeparator);
  }

  static bool _isNamespaceOff(List<String> words) {
    final int option = words.indexWhere(
      (String word) => word.toLowerCase() == '-namespace',
    );

    return (option != -1) &&
        (option + 1 < words.length) &&
        (words[option + 1].toLowerCase() == 'off');
  }

  /// [fullName], `name@leaf.….top` or `name`, as written inside the surveys
  /// of [path]; `null` when it can't be named from there.
  static String? _relativeName(String fullName, String path) {
    if (path.isEmpty) {
      return fullName;
    }

    final int separator = fullName.indexOf(_surveyNameSeparator);

    if (separator == -1) {
      return null;
    }

    final String name = fullName.substring(0, separator);
    final String surveys = fullName.substring(separator + 1);

    if (surveys == path) {
      return name;
    }

    final String suffix = '$_surveyPathSeparator$path';

    if (!surveys.endsWith(suffix)) {
      return null;
    }

    return '$name$_surveyNameSeparator'
        '${surveys.substring(0, surveys.length - suffix.length)}';
  }

  static List<THTextCompletionItem> _relativeItems(
    List<String> fullNames,
    String path,
    THTextCompletionKind kind,
  ) {
    return <THTextCompletionItem>[
      for (final String fullName in fullNames)
        if (_relativeName(fullName, path) case final String name)
          THTextCompletionItem(label: name, kind: kind),
    ];
  }

  /// The stations of the centreline open at the caret, then those of the
  /// project, as named from the survey at the caret.
  static List<THTextCompletionItem> _stations(
    THTextCompletionDialect dialect,
    String text,
    List<THTextCompletionBlock> blocks,
    THTextCompletionNames names,
  ) {
    final THTextCompletionBlock? centreline = blocks
        .where(
          (THTextCompletionBlock block) =>
              (block.word == 'centreline') || (block.word == 'centerline'),
        )
        .lastOrNull;
    final String path = _namespacePath(dialect, text, blocks, names);

    return <THTextCompletionItem>[
      if (centreline != null)
        for (final String station in _centrelineStations(text, centreline))
          THTextCompletionItem(
            label: station,
            kind: THTextCompletionKind.station,
          ),
      ..._relativeItems(names.stations, path, THTextCompletionKind.station),
    ];
  }

  /// The stations the data lines of [centreline] name, read in the columns
  /// its `data` lines give them.
  static List<String> _centrelineStations(
    String text,
    THTextCompletionBlock centreline,
  ) {
    final Set<String> stations = <String>{};

    /// Therion's default: `data normal from to length compass clino`.
    List<int> columns = const <int>[0, 1];

    /// The readings on a line of their own before `newline`; null without
    /// one.
    int? interleavedCount;
    bool isFirstLine = true;

    _forEachLogicalLine(text, centreline.lineStart, (int start, String line) {
      if (isFirstLine) {
        isFirstLine = false;

        return true;
      }

      final List<String> words = THTextCompletionAux.lineWords(line);

      if (words.isEmpty) {
        return true;
      }

      final String first = words.first.toLowerCase();

      if ((first == 'endcentreline') || (first == 'endcenterline')) {
        return false;
      }

      if (first == 'data') {
        final List<String> readings = words
            .skip(2)
            .map((String word) => word.toLowerCase())
            .toList();
        final int newline = readings.indexOf('newline');

        interleavedCount = (newline == -1) ? null : newline;
        columns = <int>[
          for (int index = 0; index < readings.length; index++)
            if (_stationReadings.contains(readings[index]) &&
                ((newline == -1) || (index < newline)))
              index,
        ];

        return true;
      }

      if (thCentrelineCommands.contains(first)) {
        return true;
      }

      if ((interleavedCount != null) && (words.length != interleavedCount)) {
        return true;
      }

      for (final int column in columns) {
        if ((column < words.length) &&
            !_anonymousStations.contains(words[column])) {
          stations.add(words[column]);
        }
      }

      return true;
    });

    return stations.toList();
  }

  /// The IDs of the lines of the scrap open at the caret, but those the
  /// area at the caret already lists.
  static List<THTextCompletionItem> _areaLineIds(
    String text,
    int logicalStart,
    List<THTextCompletionBlock> blocks,
  ) {
    final THTextCompletionBlock scrap = blocks.first;
    final THTextCompletionBlock area = blocks.last;
    final List<String> ids = <String>[];
    final Set<String> listed = <String>{};
    bool isInArea = false;

    _forEachLogicalLine(text, scrap.lineStart, (int start, String line) {
      final List<String> words = THTextCompletionAux.lineWords(line);

      if (words.isEmpty) {
        return true;
      }

      final String first = words.first.toLowerCase();

      if ((first == 'endscrap') && (start > scrap.lineStart)) {
        return false;
      }

      if (start == area.lineStart) {
        isInArea = true;

        return true;
      }

      if (isInArea) {
        if (first == 'endarea') {
          isInArea = false;
        } else if (start != logicalStart) {
          listed.add(words.first);
        }

        return true;
      }

      if (first == 'line') {
        final int option = words.indexWhere(
          (String word) => word.toLowerCase() == '-id',
        );

        if ((option != -1) && (option + 1 < words.length)) {
          ids.add(words[option + 1]);
        }
      }

      return true;
    });

    return <THTextCompletionItem>[
      for (final String id in ids)
        if (!listed.contains(id))
          THTextCompletionItem(label: id, kind: THTextCompletionKind.id),
    ];
  }

  /// The second words of the lines of [text] whose first word is
  /// [command], such as the IDs of its scraps.
  static List<String> _secondWordsOf(String text, String command) {
    final List<String> result = <String>[];

    _forEachLogicalLine(text, 0, (int start, String line) {
      final List<String> words = THTextCompletionAux.lineWords(line);

      if ((words.length > 1) && (words.first.toLowerCase() == command)) {
        result.add(words[1]);
      }

      return true;
    });

    return result;
  }

  /// The files and folders of the folder [word] names, as written after it.
  static List<THTextCompletionItem> _paths(
    String word,
    THTextCompletionNames names,
  ) {
    final THTextCompletionFolderLister? listFolder = names.listFolder;

    if (listFolder == null) {
      return const <THTextCompletionItem>[];
    }

    final int separator = word.lastIndexOf(_folderSeparator);
    final String folder = (separator == -1)
        ? ''
        : word.substring(0, separator + 1);
    final bool showsHidden = word.substring(folder.length).startsWith('.');
    final List<THTextCompletionPathEntry>? entries = listFolder(folder);

    if (entries == null) {
      return const <THTextCompletionItem>[];
    }

    return <THTextCompletionItem>[
      for (final THTextCompletionPathEntry entry in entries)
        if (showsHidden || !entry.name.startsWith('.'))
          entry.isFolder
              ? THTextCompletionItem(
                  label: '$folder${entry.name}$_folderSeparator',
                  kind: THTextCompletionKind.folder,
                  reopensCompletion: true,
                  sortGroup: 1,
                )
              : THTextCompletionItem(
                  label: '$folder${entry.name}',
                  kind: THTextCompletionKind.file,
                  sortGroup: _isTherionFile(entry.name) ? 0 : 2,
                ),
    ];
  }

  static bool _isTherionFile(String name) {
    final String lower = name.toLowerCase();

    return lower.endsWith(mpTherionDataFileExtension) ||
        lower.endsWith(mpTH2FileExtension) ||
        lower.endsWith(mpTherionConfigFileExtension) ||
        (lower == mpTherionConfigFileName);
  }

  /// The physical line of [text] that starts at [lineStart].
  static String _lineAt(String text, int lineStart) {
    final int lineEnd = text.indexOf('\n', lineStart);

    return text.substring(lineStart, (lineEnd == -1) ? text.length : lineEnd);
  }

  /// Calls [visit] with each logical line of [text] from [start], `\`
  /// joining a line with the next, until it returns false.
  static void _forEachLogicalLine(
    String text,
    int start,
    bool Function(int lineStart, String line) visit,
  ) {
    int lineStart = start;

    while (lineStart < text.length) {
      final int logicalStart = lineStart;
      final StringBuffer line = StringBuffer();

      while (true) {
        final int lineEnd = text.indexOf('\n', lineStart);
        String physical = text.substring(
          lineStart,
          (lineEnd == -1) ? text.length : lineEnd,
        );

        if (physical.endsWith('\r')) {
          physical = physical.substring(0, physical.length - 1);
        }

        lineStart = (lineEnd == -1) ? text.length : lineEnd + 1;

        if (physical.endsWith(r'\') && (lineStart < text.length)) {
          line
            ..write(physical.substring(0, physical.length - 1))
            ..write(' ');

          continue;
        }

        line.write(physical);

        break;
      }

      if (!visit(logicalStart, line.toString())) {
        return;
      }
    }
  }
}
