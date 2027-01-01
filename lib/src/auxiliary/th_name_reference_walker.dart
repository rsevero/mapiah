// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_command_block_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_physical_lines_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_select.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_general.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// How a word names objects and surveys, as Therion's `thparse_objectname`
/// and its lookups read it.
enum THNameWordForm {
  /// `object@a.b`: an object (a station, a scrap, a map) of the survey
  /// `a.b`; a word without `@` names no survey.
  object,

  /// `a.b` or `object@a.b`, where the object may itself be a survey: a
  /// `map`'s `-survey`, a thconfig `select` and the rows of a `lookup`.
  surveyOrObject,

  /// `a` or `object@a.b`, where the object may itself be a survey: a
  /// `revise`, which takes a word without `@` as a single id.
  childSurveyOrObject,
}

/// A survey id inside a word: the id and where it starts in the word.
typedef THNameComponent = ({String id, int offset});

/// Walks one `.th` or thconfig file and collects the words that name what
/// [matchOf] looks for: a survey, a scrap or a station. The single walk shared by the
/// finders of the rename commands.
abstract class THNameReferenceWalker {
  static const String _objectSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  static const String _joinPointSeparator = ':';

  static const String _optionPrefix = '-';

  static const String _entranceOption = '-entrance';

  static const String _mapSurveyOption = '-survey';

  static const String _mapPreviewOption = '-preview';

  static const String _stationNamesCommand = 'station-names';

  static const String _stationNamesOption = '-station-names';

  static const String _stationsOption = '-stations';

  static const String _stationListSeparator = ',';

  static const String _breakItem = 'break';

  static const String _joinCommand = 'join';

  static const String _pointCommand = 'point';

  /// The options of a point that name an object.
  static const Map<String, THNameReferenceKind> _pointNameOptions =
      <String, THNameReferenceKind>{
        '-from': THNameReferenceKind.station,
        '-name': THNameReferenceKind.station,
        '-scrap': THNameReferenceKind.section,
        '-station': THNameReferenceKind.station,
      };

  static final RegExp _whitespaceRegExp = RegExp(r'\s');

  final String filePath;

  final List<String> lines;

  final List<THNameReference> _references = <THNameReference>[];

  THNameReferenceWalker({required this.filePath, required String content})
    : lines = THPhysicalLinesAux.splitLines(content);

  /// The characters of [word], written inside the surveys [surveyPath]
  /// (nearest first), that are the id looked for, or null when it doesn't
  /// name it. Therion adds [affixes] to the names of stations.
  ({int start, int end})? matchOf({
    required String word,
    required List<String> surveyPath,
    required THNameWordForm form,
    required THNameReferenceKind kind,
    required THNameAffixes affixes,
  });

  /// Whether the survey whose full path is [fullPath] is the one looked for.
  bool isTheSurvey(List<String> fullPath) => false;

  /// Whether the scrap [scrapID], written inside the surveys [surveyPath], is
  /// the one looked for.
  bool isTheScrap(String scrapID, List<String> surveyPath) => false;

  /// Whether the [index]-th of [words], a line inside a `revise` block, may
  /// name what is looked for. The block may be a map's or a centreline's.
  bool readsReviseWord(List<String> words, int index) => true;

  /// The references of the `.th` [files], in the order of the files and, in
  /// each, of their lines and columns.
  static List<THNameReference> findInData(
    List<THNameReferenceFile> files,
    THNameReferenceWalker Function(THNameReferenceFile file) walkerOf,
  ) => <THNameReference>[
    for (final THNameReferenceFile file in files)
      ...(walkerOf(file)..visit(
            THFileParser()
                .parseString(file.content, filename: file.filePath)
                .elements,
            file.surveyPath,
          ))
          .sortedReferences(),
  ];

  /// The references of the `select` and `unselect` lines, and of the rows of
  /// the `lookup` tables, of the thconfig [files]. Commands inside a
  /// `source` block are not read.
  static List<THNameReference> findInConfig(
    List<THNameReferenceFile> files,
    THNameReferenceWalker Function(THNameReferenceFile file) walkerOf,
  ) => <THNameReference>[
    for (final THNameReferenceFile file in files)
      ...(walkerOf(file).._visitConfig(file)).sortedReferences(),
  ];

  /// Calls [check] with every word of [th2File] that names an object: a
  /// section point's `-scrap`, a point's `-name` and `-from`, a scrap's
  /// `-stations` and `-station-names`, and the items of `join` lines (no
  /// option).
  static void visitTH2(
    TH2File th2File,
    void Function(
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index,
    ])
    check,
  ) {
    for (final THElement element in th2File.elements.values) {
      if (element is TH2Join) {
        final List<String> words = element.words;

        for (final int index in THJoin.itemIndexesOf(words)) {
          check(element, null, words[index], index);
        }
      } else if (element is THPoint) {
        final THCommandOption? name = element.getOption(
          THCommandOptionType.station,
        );
        final THCommandOption? from = element.getOption(
          THCommandOptionType.from,
        );
        final THCommandOption? scrap = element.getOption(
          THCommandOptionType.scrap,
        );

        if (name is THStationNameCommandOption) {
          check(element, THCommandOptionType.station, name.name);
        }
        if (from is THFromCommandOption) {
          check(element, THCommandOptionType.from, from.station);
        }
        if (scrap is THScrapCommandOption) {
          check(element, THCommandOptionType.scrap, scrap.reference);
        }
      } else if (element is THScrap) {
        final THCommandOption? stationNames = element.getOption(
          THCommandOptionType.stationNames,
        );
        final THCommandOption? stations = element.getOption(
          THCommandOptionType.stations,
        );

        if (stationNames is THStationNamesCommandOption) {
          check(
            element,
            THCommandOptionType.stationNames,
            stationNames.prefix,
            0,
          );
          check(
            element,
            THCommandOptionType.stationNames,
            stationNames.suffix,
            1,
          );
        }
        if (stations is THStationsCommandOption) {
          for (int index = 0; index < stations.stations.length; index++) {
            check(
              element,
              THCommandOptionType.stations,
              stations.stations[index],
              index,
            );
          }
        }
      }
    }
  }

  /// The survey ids [word] writes, nearest first, with where each starts in
  /// [word] (quotes included in the count).
  static List<THNameComponent> componentsOf(String word, THNameWordForm form) {
    final String value = GrammarUtils.argumentValue(word);

    if (value.isEmpty) {
      return const <THNameComponent>[];
    }

    final int valueOffset = word.indexOf(value);

    if (valueOffset < 0) {
      return const <THNameComponent>[];
    }

    final int separator = value.indexOf(_objectSurveySeparator);
    final List<THNameComponent> components = <THNameComponent>[];

    void addPath(String path, int offset) {
      int start = 0;

      for (final String id in path.split(_surveyPathSeparator)) {
        components.add((id: id, offset: valueOffset + offset + start));
        start += id.length + _surveyPathSeparator.length;
      }
    }

    if (separator < 0) {
      if (form == THNameWordForm.surveyOrObject) {
        addPath(value, 0);
      } else if (form == THNameWordForm.childSurveyOrObject) {
        components.add((id: value, offset: valueOffset));
      }

      return components;
    }

    if (form != THNameWordForm.object) {
      components.add((id: value.substring(0, separator), offset: valueOffset));
    }

    String path = value.substring(separator + 1);
    final int pointSeparator = path.indexOf(_joinPointSeparator);

    if (pointSeparator >= 0) {
      path = path.substring(0, pointSeparator);
    }
    if (path.isNotEmpty) {
      addPath(path, separator + 1);
    }

    return components;
  }

  void _visitConfig(THNameReferenceFile file) {
    final THConfigFile parsed = THConfigFileParser().parseString(
      file.content,
      filename: file.filePath,
    );

    for (final THConfigElement element in parsed.elements) {
      if (element is THConfigSelect) {
        checkWordAt(
          lineNumber: element.lineNumber,
          wordIndex: 1,
          surveyPath: file.surveyPath,
          form: THNameWordForm.surveyOrObject,
          kind: THNameReferenceKind.select,
        );
      } else if ((element is THConfigSetting) &&
          (element.keyword.toLowerCase() ==
              THCommandBlockLinesAux.lookupCommand)) {
        checkLookup(element.lineNumber);
      }
    }
  }

  /// The references found, by line and column.
  List<THNameReference> sortedReferences() {
    final List<THNameReference> sorted = <THNameReference>[..._references];

    sorted.sort(
      (THNameReference a, THNameReference b) => (a.lineNumber != b.lineNumber)
          ? a.lineNumber.compareTo(b.lineNumber)
          : a.start.compareTo(b.start),
    );

    return sorted;
  }

  /// Walks [elements], written inside the surveys [surveyPath], nearest
  /// first.
  void visit(List<THDataElement> elements, List<String> surveyPath) {
    // The lines inside a `revise` or `lookup` are read with it.
    final Set<int> readLineNumbers = <int>{};

    for (final THDataElement element in elements) {
      if (readLineNumbers.contains(element.lineNumber)) {
        continue;
      }

      if (element is THDataGeneral) {
        final String command = element.keyword.toLowerCase();

        if (command == THCommandBlockLinesAux.reviseCommand) {
          readLineNumbers.addAll(_checkRevise(element.lineNumber, surveyPath));
        } else if (command == THCommandBlockLinesAux.lookupCommand) {
          readLineNumbers.addAll(checkLookup(element.lineNumber));
        }
      } else if (element is THSurvey) {
        _visitSurvey(element, surveyPath);
      } else if (element is THCentreline) {
        _visitCentreline(element, surveyPath);
      } else if (element is THEquate) {
        _checkWords(
          lineNumber: element.lineNumber,
          firstWordIndex: 1,
          surveyPath: surveyPath,
          kind: THNameReferenceKind.station,
        );
      } else if (element is THMap) {
        _visitMap(element, surveyPath);
      } else if (element is THInlineScrap) {
        _visitScrap(element, surveyPath);
      } else if (element is THJoin) {
        _checkJoin(element.lineNumber, surveyPath);
      }
    }
  }

  /// Checks the object of the `revise` at [lineNumber] and those its block
  /// names, and gives the lines of the block.
  List<int> _checkRevise(int lineNumber, List<String> surveyPath) {
    checkWordAt(
      lineNumber: lineNumber,
      wordIndex: 1,
      surveyPath: surveyPath,
      form: THNameWordForm.childSurveyOrObject,
      kind: THNameReferenceKind.revise,
    );
    _checkMapOptions(lineNumber, surveyPath);

    final List<String> reviseWords = wordsAt(lineNumber);

    if (reviseWords.length > 1) {
      _checkEntrance(lineNumber, <String>[
        for (final THNameComponent component in componentsOf(
          reviseWords[1],
          THNameWordForm.childSurveyOrObject,
        ))
          component.id,
        ...surveyPath,
      ]);
    }

    final List<int> body = THCommandBlockLinesAux.reviseBody(lines, lineNumber);

    checkReviseBody(body, surveyPath);

    return body;
  }

  /// Checks the objects the lines [body] of a `revise` block name.
  void checkReviseBody(List<int> body, List<String> surveyPath) {
    for (final int bodyLineNumber in body) {
      final List<String> words = wordsAt(bodyLineNumber);

      if (words.isEmpty) {
        continue;
      }
      if (words.first.startsWith(_optionPrefix)) {
        _checkMapOptions(bodyLineNumber, surveyPath);
      } else {
        // The revised object may be a map or a centreline, so any word may
        // name an object, but for texts such as a station's comment.
        for (int index = 0; index < words.length; index++) {
          if (!readsReviseWord(words, index) ||
              GrammarUtils.argumentValue(words[index])
                  .contains(_whitespaceRegExp)) {
            continue;
          }

          checkWordAt(
            lineNumber: bodyLineNumber,
            wordIndex: index,
            surveyPath: surveyPath,
            form: THNameWordForm.object,
            kind: THNameReferenceKind.revise,
          );
        }
      }
    }
  }

  /// Checks the objects the rows of the `lookup` at [lineNumber] name, which
  /// Therion always reads from the top, and gives the lines of the rows.
  List<int> checkLookup(int lineNumber) {
    final List<int> rows = THCommandBlockLinesAux.objectLookupRows(
      lines,
      lineNumber,
    );

    for (final int rowLineNumber in rows) {
      checkWordAt(
        lineNumber: rowLineNumber,
        wordIndex: 0,
        surveyPath: const <String>[],
        form: THNameWordForm.surveyOrObject,
        kind: THNameReferenceKind.lookup,
      );
    }

    return rows;
  }

  void _visitSurvey(THSurvey survey, List<String> surveyPath) {
    final List<String> inside = <String>[survey.surveyId, ...surveyPath];
    final bool isTheSurvey = this.isTheSurvey(inside);

    if (isTheSurvey) {
      _addWordAt(
        lineNumber: survey.lineNumber,
        wordIndex: 1,
        start: 0,
        length: null,
        kind: THNameReferenceKind.survey,
      );
    }

    _checkEntrance(survey.lineNumber, inside);

    visit(survey.children, inside);

    if (isTheSurvey) {
      _checkBlockEnd(
        survey.endLineNumber,
        survey.surveyId,
        THNameReferenceKind.endsurvey,
      );
    }
  }

  /// Adds the id the closing line at [endLineNumber] repeats, when it is
  /// [id].
  void _checkBlockEnd(int endLineNumber, String id, THNameReferenceKind kind) {
    if (endLineNumber <= 0) {
      return;
    }

    final List<String> words = wordsAt(endLineNumber);

    if ((words.length > 1) && (GrammarUtils.argumentValue(words[1]) == id)) {
      _addWordAt(
        lineNumber: endLineNumber,
        wordIndex: 1,
        start: 0,
        length: null,
        kind: kind,
      );
    }
  }

  /// Reads a scrap written in a `.th` file: its own lines, its `join` lines
  /// and the objects its points name.
  void _visitScrap(THInlineScrap scrap, List<String> surveyPath) {
    final bool isTheScrap = this.isTheScrap(
      GrammarUtils.argumentValue(scrap.scrapId),
      surveyPath,
    );

    if (isTheScrap) {
      _addWordAt(
        lineNumber: scrap.lineNumber,
        wordIndex: 1,
        start: 0,
        length: null,
        kind: THNameReferenceKind.scrap,
      );
      _checkBlockEnd(
        scrap.endLineNumber,
        GrammarUtils.argumentValue(scrap.scrapId),
        THNameReferenceKind.endscrap,
      );
      _checkPlainEndscrap(scrap.endLineNumber);
    }

    final THNameAffixes affixes = _stationNamesOf(scrap.lineNumber);

    _checkScrapOptions(scrap.lineNumber, surveyPath, affixes);

    for (final int lineNumber in _bodyLineNumbers(scrap)) {
      final List<String> words = wordsAt(lineNumber);
      final String command = words.isEmpty ? '' : words.first.toLowerCase();

      if (command == _joinCommand) {
        _checkJoin(lineNumber, surveyPath);
      } else if (command == _pointCommand) {
        for (int index = 1; index < (words.length - 1); index++) {
          final THNameReferenceKind? kind =
              _pointNameOptions[words[index].toLowerCase()];

          if (kind != null) {
            checkWordAt(
              lineNumber: lineNumber,
              wordIndex: index + 1,
              surveyPath: surveyPath,
              form: THNameWordForm.object,
              kind: kind,
              affixes: affixes,
            );
          }
        }
      }
    }
  }

  /// Adds the `endscrap` at [endLineNumber] when it has no ID: an empty word
  /// right after the command, where the ID would go.
  void _checkPlainEndscrap(int endLineNumber) {
    if ((endLineNumber <= 0) || (wordsAt(endLineNumber).length != 1)) {
      return;
    }

    final ({int lineNumber, int start, int end})? place =
        THPhysicalLinesAux.locateWord(lines, endLineNumber, 0);

    if (place == null) {
      return;
    }

    _references.add(
      THNameReference(
        filePath: filePath,
        lineNumber: place.lineNumber,
        start: place.end,
        end: place.end,
        word: '',
        kind: THNameReferenceKind.endscrap,
      ),
    );
  }

  /// Checks the items of the `join` at [lineNumber], but not its options.
  void _checkJoin(int lineNumber, List<String> surveyPath) {
    for (final int index in THJoin.itemIndexesOf(wordsAt(lineNumber))) {
      checkWordAt(
        lineNumber: lineNumber,
        wordIndex: index,
        surveyPath: surveyPath,
        form: THNameWordForm.object,
        kind: THNameReferenceKind.join,
      );
    }
  }

  /// The prefix and suffix the `-station-names` of the `scrap` at
  /// [lineNumber] adds to its stations; empty when it has none.
  THNameAffixes _stationNamesOf(int lineNumber) {
    final List<String> words = wordsAt(lineNumber);

    for (int index = 2; index < (words.length - 2); index++) {
      if (words[index].toLowerCase() == _stationNamesOption) {
        return (
          prefix: GrammarUtils.argumentValue(words[index + 1]),
          suffix: GrammarUtils.argumentValue(words[index + 2]),
        );
      }
    }

    return thNoNameAffixes;
  }

  /// Checks the `-stations` and `-station-names` of the `scrap` at
  /// [lineNumber], whose stations have [affixes].
  void _checkScrapOptions(
    int lineNumber,
    List<String> surveyPath,
    THNameAffixes affixes,
  ) {
    final List<String> words = wordsAt(lineNumber);

    for (int index = 2; index < words.length; index++) {
      final String option = words[index].toLowerCase();

      if (option == _stationNamesOption) {
        // `-station-names <prefix> <suffix>`.
        for (int value = index + 1; value <= index + 2; value++) {
          checkWordAt(
            lineNumber: lineNumber,
            wordIndex: value,
            surveyPath: surveyPath,
            form: THNameWordForm.object,
            kind: THNameReferenceKind.stationNames,
          );
        }
      } else if ((option == _stationsOption) && (index + 1 < words.length)) {
        _checkStationList(lineNumber, index + 1, surveyPath, affixes);
      }
    }
  }

  /// Checks each station of the comma-separated list that is the
  /// [wordIndex]-th word of the line at [lineNumber].
  void _checkStationList(
    int lineNumber,
    int wordIndex,
    List<String> surveyPath,
    THNameAffixes affixes,
  ) {
    final String word = wordsAt(lineNumber)[wordIndex];
    final String list = GrammarUtils.argumentValue(word);
    int start = word.indexOf(list);

    if (start < 0) {
      return;
    }

    for (final String station in list.split(_stationListSeparator)) {
      final ({int start, int end})? match = matchOf(
        word: station,
        surveyPath: surveyPath,
        form: THNameWordForm.object,
        kind: THNameReferenceKind.station,
        affixes: affixes,
      );

      if (match != null) {
        _addWordAt(
          lineNumber: lineNumber,
          wordIndex: wordIndex,
          start: start + match.start,
          length: match.end - match.start,
          kind: THNameReferenceKind.station,
          affixes: affixes,
        );
      }

      start += station.length + _stationListSeparator.length;
    }
  }

  /// Checks the `-entrance` of the `survey` or `revise` at [lineNumber],
  /// which Therion reads inside the survey itself, [inside].
  void _checkEntrance(int lineNumber, List<String> inside) {
    final List<String> words = wordsAt(lineNumber);

    for (int index = 0; index < (words.length - 1); index++) {
      if (words[index].toLowerCase() == _entranceOption) {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 1,
          surveyPath: inside,
          form: THNameWordForm.object,
          kind: THNameReferenceKind.entrance,
        );
      }
    }
  }

  /// Checks the stations [occurrences] of a centreline's lines.
  void checkOccurrences(
    Iterable<THCentrelineNameOccurrence> occurrences,
    List<String> surveyPath,
  ) {
    for (final THCentrelineNameOccurrence occurrence in occurrences) {
      checkWordAt(
        lineNumber: occurrence.lineNumber,
        wordIndex: occurrence.wordIndex,
        surveyPath: surveyPath,
        form: THNameWordForm.object,
        kind: THNameReferenceKind.station,
        affixes: (prefix: occurrence.prefix, suffix: occurrence.suffix),
        expectedWord: occurrence.word,
      );
    }
  }

  void _visitCentreline(THCentreline centreline, List<String> surveyPath) {
    checkOccurrences(
      THCentrelineAux.read(centreline).nameOccurrences,
      surveyPath,
    );

    for (final int lineNumber in _bodyLineNumbers(centreline)) {
      final List<String> words = wordsAt(lineNumber);
      final bool isStationNames =
          words.isNotEmpty &&
          (words.first.toLowerCase() == _stationNamesCommand);

      if (isStationNames) {
        _checkWords(
          lineNumber: lineNumber,
          firstWordIndex: 1,
          surveyPath: surveyPath,
          kind: THNameReferenceKind.stationNames,
        );
      }
    }
  }

  void _visitMap(THMap map, List<String> surveyPath) {
    _checkMapOptions(map.lineNumber, surveyPath);

    for (final int lineNumber in _bodyLineNumbers(map)) {
      final List<String> words = wordsAt(lineNumber);

      if (words.isEmpty) {
        continue;
      }
      if (words.first.startsWith(_optionPrefix)) {
        _checkMapOptions(lineNumber, surveyPath);
      } else if (words.first != _breakItem) {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: 0,
          surveyPath: surveyPath,
          form: THNameWordForm.object,
          kind: THNameReferenceKind.mapItem,
        );
      }
    }
  }

  void _checkMapOptions(int lineNumber, List<String> surveyPath) {
    final List<String> words = wordsAt(lineNumber);

    for (int index = 0; index < words.length; index++) {
      final String option = words[index].toLowerCase();

      if (option == _mapSurveyOption) {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 1,
          surveyPath: surveyPath,
          form: THNameWordForm.surveyOrObject,
          kind: THNameReferenceKind.mapSurvey,
        );
      } else if (option == _mapPreviewOption) {
        // `-preview above|below <map>`.
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 2,
          surveyPath: surveyPath,
          form: THNameWordForm.object,
          kind: THNameReferenceKind.mapPreview,
        );
      }
    }
  }

  /// The first physical line of each logical line inside a block, between
  /// its first line (continued lines included) and its closing line.
  List<int> _bodyLineNumbers(THDataElement block) {
    final List<int> lineNumbers = <int>[];
    final int last = (block.endLineNumber > 0)
        ? block.endLineNumber - 1
        : lines.length;
    int lineNumber = THCommandBlockLinesAux.afterContinuations(
      lines,
      block.lineNumber,
    );

    while (lineNumber <= last) {
      lineNumbers.add(lineNumber);
      lineNumber = THCommandBlockLinesAux.afterContinuations(lines, lineNumber);
    }

    return lineNumbers;
  }

  /// Checks the words of the line at [lineNumber], from [firstWordIndex]
  /// on, as objects; options and their values never have `@`.
  void _checkWords({
    required int lineNumber,
    required int firstWordIndex,
    required List<String> surveyPath,
    required THNameReferenceKind kind,
  }) {
    final List<String> words = wordsAt(lineNumber);

    for (int index = firstWordIndex; index < words.length; index++) {
      checkWordAt(
        lineNumber: lineNumber,
        wordIndex: index,
        surveyPath: surveyPath,
        form: THNameWordForm.object,
        kind: kind,
      );
    }
  }

  /// Adds the [wordIndex]-th word of the line at [lineNumber] when it names
  /// what is looked for, read inside [surveyPath]. With [expectedWord], the word
  /// found there must be it.
  void checkWordAt({
    required int lineNumber,
    required int wordIndex,
    required List<String> surveyPath,
    required THNameWordForm form,
    required THNameReferenceKind kind,
    THNameAffixes affixes = thNoNameAffixes,
    String? expectedWord,
  }) {
    final List<String> words = wordsAt(lineNumber);

    if ((wordIndex < 0) || (wordIndex >= words.length)) {
      return;
    }

    final String word = words[wordIndex];

    if ((expectedWord != null) && (word != expectedWord)) {
      return;
    }

    final ({int start, int end})? match = matchOf(
      word: word,
      surveyPath: surveyPath,
      form: form,
      kind: kind,
      affixes: affixes,
    );

    if (match == null) {
      return;
    }

    _addWordAt(
      lineNumber: lineNumber,
      wordIndex: wordIndex,
      start: match.start,
      length: match.end - match.start,
      kind: kind,
      affixes: affixes,
    );
  }

  /// Adds the [wordIndex]-th word of the line at [lineNumber], with the
  /// id from [start] in the word, [length] long (the whole value of
  /// the word when null). A word that can't be located, such as one split
  /// by a continuation, is left out.
  void _addWordAt({
    required int lineNumber,
    required int wordIndex,
    required int start,
    required int? length,
    required THNameReferenceKind kind,
    THNameAffixes affixes = thNoNameAffixes,
  }) {
    final ({int lineNumber, int start, int end})? place =
        THPhysicalLinesAux.locateWord(lines, lineNumber, wordIndex);

    if (place == null) {
      return;
    }

    final String word = lines[place.lineNumber - 1].substring(
      place.start,
      place.end,
    );
    int idStart = start;
    int idLength = length ?? word.length;

    if (length == null) {
      final String value = GrammarUtils.argumentValue(word);
      final int valueOffset = word.indexOf(value);

      if (value.isNotEmpty && (valueOffset >= 0)) {
        idStart = valueOffset;
        idLength = value.length;
      }
    }

    _references.add(
      THNameReference(
        filePath: filePath,
        lineNumber: place.lineNumber,
        start: place.start + idStart,
        end: place.start + idStart + idLength,
        word: word,
        kind: kind,
        affixes: affixes,
      ),
    );
  }

  /// The words of the line at [lineNumber], with the lines that continue it.
  List<String> wordsAt(int lineNumber) =>
      GrammarUtils.lineWords(THPhysicalLinesAux.joinedLine(lines, lineNumber));

  /// Whether [a] and [b] are the same path of surveys.
  static bool samePath(List<String> a, List<String> b) {
    if (a.length != b.length) {
      return false;
    }

    for (int index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }

    return true;
  }
}
