// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_command_block_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_select.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_general.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// How a word names objects and surveys, as Therion's `thparse_objectname`
/// and its lookups read it.
enum _THSurveyWordForm {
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
typedef _THSurveyComponent = ({String id, int offset});

/// Finds where `.th`, thconfig and `.th2` files name a given survey: its
/// `survey` and `endsurvey` lines and every reference whose survey path
/// passes through it. Not tied to any command, so _Rename survey…_ and
/// others can use it. See `docs/plans/2026-12-21-rename-survey.md`,
/// section 2.
///
/// A survey is given by its full path, nearest first (`['main', 'cave']`
/// for `main.cave`), with every survey around it, `-namespace off` ones
/// included, as Therion's full survey names have them. A written path is
/// read from where it is written, as Therion does (`thdatabase::get_survey`
/// appends the current survey's full name), so a reference written inside
/// the survey doesn't name it.
class THSurveyReferencesAux {
  const THSurveyReferencesAux._();

  static const String _objectSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  static const String _joinPointSeparator = ':';

  static const String _optionPrefix = '-';

  static const String _entranceOption = '-entrance';

  static const String _mapSurveyOption = '-survey';

  static const String _mapPreviewOption = '-preview';

  static const String _stationNamesCommand = 'station-names';

  /// Every place of the project's files that names the survey whose full
  /// path is [surveyFullPath]: the single source of a survey's references.
  static THSurveyReferences findAll({
    required List<String> surveyFullPath,
    required List<THSurveyReferenceFile> thFiles,
    required List<THSurveyReferenceFile> configFiles,
    required List<TH2SurveyReferenceFile> th2Files,
  }) => THSurveyReferences(
    th: <THSurveyReference>[
      ...find(surveyFullPath: surveyFullPath, files: thFiles),
      ...findInConfig(surveyFullPath: surveyFullPath, files: configFiles),
    ],
    th2: <TH2SurveyReference>[
      for (final TH2SurveyReferenceFile file in th2Files)
        ...findInTH2(
          surveyFullPath: surveyFullPath,
          filePath: file.filePath,
          th2File: file.th2File,
          surveyPath: file.surveyPath,
        ),
    ],
  );

  /// The words of the `.th` [files] that name the survey [surveyFullPath],
  /// in the order of the files and, in each, of their lines and columns.
  static List<THSurveyReference> find({
    required List<String> surveyFullPath,
    required List<THSurveyReferenceFile> files,
  }) {
    final List<THSurveyReference> references = <THSurveyReference>[];

    for (final THSurveyReferenceFile file in files) {
      final THDataFile parsed = THFileParser().parseString(
        file.content,
        filename: file.filePath,
      );
      final _THSurveyWordFinder finder = _THSurveyWordFinder(
        filePath: file.filePath,
        lines: THStationReferencesAux.splitLines(file.content),
        surveyFullPath: surveyFullPath,
      );

      finder.visit(parsed.elements, file.surveyPath);
      references.addAll(finder.sortedReferences());
    }

    return references;
  }

  /// The `select` and `unselect` lines, and the rows of the `lookup` tables,
  /// of the thconfig [files] that name the survey [surveyFullPath]. Their objects are read from the top, with the
  /// whole path. Commands inside a `source` block are not read.
  static List<THSurveyReference> findInConfig({
    required List<String> surveyFullPath,
    required List<THSurveyReferenceFile> files,
  }) {
    final List<THSurveyReference> references = <THSurveyReference>[];

    for (final THSurveyReferenceFile file in files) {
      final THConfigFile parsed = THConfigFileParser().parseString(
        file.content,
        filename: file.filePath,
      );
      final _THSurveyWordFinder finder = _THSurveyWordFinder(
        filePath: file.filePath,
        lines: THStationReferencesAux.splitLines(file.content),
        surveyFullPath: surveyFullPath,
      );

      for (final THConfigElement element in parsed.elements) {
        if (element is THConfigSelect) {
          finder.checkWordAt(
            lineNumber: element.lineNumber,
            wordIndex: 1,
            surveyPath: file.surveyPath,
            form: _THSurveyWordForm.surveyOrObject,
            kind: THSurveyReferenceKind.select,
          );
        } else if ((element is THConfigSetting) &&
            (element.keyword.toLowerCase() ==
                THCommandBlockLinesAux.lookupCommand)) {
          finder.checkLookup(element.lineNumber);
        }
      }

      references.addAll(finder.sortedReferences());
    }

    return references;
  }

  /// The options of [th2File], at [filePath] and input inside the surveys
  /// [surveyPath] (nearest first), that name the survey [surveyFullPath]:
  /// a section point's `-scrap`, a point's `-name` and `-from`, and a
  /// scrap's `-stations` and `-station-names`.
  static List<TH2SurveyReference> findInTH2({
    required List<String> surveyFullPath,
    required String filePath,
    required TH2File th2File,
    required List<String> surveyPath,
  }) {
    final List<TH2SurveyReference> references = <TH2SurveyReference>[];

    void check(
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index = 0,
    ]) {
      final _THSurveyComponent? component = _componentNaming(
        word: word,
        surveyPath: surveyPath,
        surveyFullPath: surveyFullPath,
        form: _THSurveyWordForm.object,
      );

      if (component == null) {
        return;
      }

      references.add(
        TH2SurveyReference(
          filePath: filePath,
          elementMPID: element.mpID,
          optionType: type,
          word: word,
          start: component.offset,
          end: component.offset + component.id.length,
          index: index,
        ),
      );
    }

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

    return references;
  }

  /// The survey id of [word], written inside the surveys [surveyPath]
  /// (nearest first), that is the survey [surveyFullPath], with where it
  /// starts in [word]; null when [word] doesn't name that survey, as when
  /// it is written inside it.
  static _THSurveyComponent? _componentNaming({
    required String word,
    required List<String> surveyPath,
    required List<String> surveyFullPath,
    required _THSurveyWordForm form,
  }) {
    if (surveyFullPath.isEmpty) {
      return null;
    }

    final List<_THSurveyComponent> written = _componentsOf(word, form);
    final List<String> path = <String>[
      for (final _THSurveyComponent component in written) component.id,
      ...surveyPath,
    ];
    final int index = path.length - surveyFullPath.length;

    if ((index < 0) || (index >= written.length)) {
      return null;
    }

    for (int i = 0; i < surveyFullPath.length; i++) {
      if (path[index + i] != surveyFullPath[i]) {
        return null;
      }
    }

    return written[index];
  }

  /// The survey ids [word] writes, nearest first, with where each starts in
  /// [word] (quotes included in the count).
  static List<_THSurveyComponent> _componentsOf(
    String word,
    _THSurveyWordForm form,
  ) {
    final String value = GrammarUtils.argumentValue(word);

    if (value.isEmpty) {
      return const <_THSurveyComponent>[];
    }

    final int valueOffset = word.indexOf(value);

    if (valueOffset < 0) {
      return const <_THSurveyComponent>[];
    }

    final int separator = value.indexOf(_objectSurveySeparator);
    final List<_THSurveyComponent> components = <_THSurveyComponent>[];

    void addPath(String path, int offset) {
      int start = 0;

      for (final String id in path.split(_surveyPathSeparator)) {
        components.add((id: id, offset: valueOffset + offset + start));
        start += id.length + _surveyPathSeparator.length;
      }
    }

    if (separator < 0) {
      if (form == _THSurveyWordForm.surveyOrObject) {
        addPath(value, 0);
      } else if (form == _THSurveyWordForm.childSurveyOrObject) {
        components.add((id: value, offset: valueOffset));
      }

      return components;
    }

    if (form != _THSurveyWordForm.object) {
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
}

/// Collects the survey references of one `.th` or thconfig file.
class _THSurveyWordFinder {
  static final RegExp _whitespaceRegExp = RegExp(r'\s');

  final String filePath;

  final List<String> lines;

  final List<String> surveyFullPath;

  final List<THSurveyReference> _references = <THSurveyReference>[];

  _THSurveyWordFinder({
    required this.filePath,
    required this.lines,
    required this.surveyFullPath,
  });

  /// The references found, by line and column.
  List<THSurveyReference> sortedReferences() {
    final List<THSurveyReference> sorted = <THSurveyReference>[..._references];

    sorted.sort(
      (THSurveyReference a, THSurveyReference b) =>
          (a.lineNumber != b.lineNumber)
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
          kind: THSurveyReferenceKind.station,
        );
      } else if (element is THMap) {
        _visitMap(element, surveyPath);
      } else if (element is THJoin) {
        _checkWords(
          lineNumber: element.lineNumber,
          firstWordIndex: 1,
          surveyPath: surveyPath,
          kind: THSurveyReferenceKind.join,
        );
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
      form: _THSurveyWordForm.childSurveyOrObject,
      kind: THSurveyReferenceKind.revise,
    );
    _checkMapOptions(lineNumber, surveyPath);

    final List<String> reviseWords = _wordsAt(lineNumber);

    if (reviseWords.length > 1) {
      _checkEntrance(lineNumber, <String>[
        for (final _THSurveyComponent component
            in THSurveyReferencesAux._componentsOf(
              reviseWords[1],
              _THSurveyWordForm.childSurveyOrObject,
            ))
          component.id,
        ...surveyPath,
      ]);
    }

    final List<int> body = THCommandBlockLinesAux.reviseBody(lines, lineNumber);

    for (final int bodyLineNumber in body) {
      final List<String> words = _wordsAt(bodyLineNumber);

      if (words.isEmpty) {
        continue;
      }
      if (words.first.startsWith(THSurveyReferencesAux._optionPrefix)) {
        _checkMapOptions(bodyLineNumber, surveyPath);
      } else {
        // The revised object may be a map or a centreline, so any word may
        // name an object, but for texts such as a station's comment.
        for (int index = 0; index < words.length; index++) {
          if (GrammarUtils.argumentValue(words[index])
              .contains(_whitespaceRegExp)) {
            continue;
          }

          checkWordAt(
            lineNumber: bodyLineNumber,
            wordIndex: index,
            surveyPath: surveyPath,
            form: _THSurveyWordForm.object,
            kind: THSurveyReferenceKind.revise,
          );
        }
      }
    }

    return body;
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
        form: _THSurveyWordForm.surveyOrObject,
        kind: THSurveyReferenceKind.lookup,
      );
    }

    return rows;
  }

  void _visitSurvey(THSurvey survey, List<String> surveyPath) {
    final List<String> inside = <String>[survey.surveyId, ...surveyPath];
    final bool isTheSurvey = _samePath(inside, surveyFullPath);

    if (isTheSurvey) {
      _addWordAt(
        lineNumber: survey.lineNumber,
        wordIndex: 1,
        start: 0,
        length: null,
        kind: THSurveyReferenceKind.survey,
      );
    }

    _checkEntrance(survey.lineNumber, inside);

    visit(survey.children, inside);

    if (isTheSurvey && (survey.endLineNumber > 0)) {
      final List<String> endWords = _wordsAt(survey.endLineNumber);

      if ((endWords.length > 1) &&
          (GrammarUtils.argumentValue(endWords[1]) == survey.surveyId)) {
        _addWordAt(
          lineNumber: survey.endLineNumber,
          wordIndex: 1,
          start: 0,
          length: null,
          kind: THSurveyReferenceKind.endsurvey,
        );
      }
    }
  }

  /// Checks the `-entrance` of the `survey` or `revise` at [lineNumber],
  /// which Therion reads inside the survey itself, [inside].
  void _checkEntrance(int lineNumber, List<String> inside) {
    final List<String> words = _wordsAt(lineNumber);

    for (int index = 0; index < (words.length - 1); index++) {
      if (words[index].toLowerCase() == THSurveyReferencesAux._entranceOption) {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 1,
          surveyPath: inside,
          form: _THSurveyWordForm.object,
          kind: THSurveyReferenceKind.entrance,
        );
      }
    }
  }

  void _visitCentreline(THCentreline centreline, List<String> surveyPath) {
    for (final THCentrelineNameOccurrence occurrence in THCentrelineAux.read(
      centreline,
    ).nameOccurrences) {
      checkWordAt(
        lineNumber: occurrence.lineNumber,
        wordIndex: occurrence.wordIndex,
        surveyPath: surveyPath,
        form: _THSurveyWordForm.object,
        kind: THSurveyReferenceKind.station,
        expectedWord: occurrence.word,
      );
    }

    for (final int lineNumber in _bodyLineNumbers(centreline)) {
      final List<String> words = _wordsAt(lineNumber);
      final bool isStationNames =
          words.isNotEmpty &&
          (words.first.toLowerCase() ==
              THSurveyReferencesAux._stationNamesCommand);

      if (isStationNames) {
        _checkWords(
          lineNumber: lineNumber,
          firstWordIndex: 1,
          surveyPath: surveyPath,
          kind: THSurveyReferenceKind.stationNames,
        );
      }
    }
  }

  void _visitMap(THMap map, List<String> surveyPath) {
    _checkMapOptions(map.lineNumber, surveyPath);

    for (final int lineNumber in _bodyLineNumbers(map)) {
      final List<String> words = _wordsAt(lineNumber);

      if (words.isEmpty) {
        continue;
      }
      if (words.first.startsWith(THSurveyReferencesAux._optionPrefix)) {
        _checkMapOptions(lineNumber, surveyPath);
      } else {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: 0,
          surveyPath: surveyPath,
          form: _THSurveyWordForm.object,
          kind: THSurveyReferenceKind.mapItem,
        );
      }
    }
  }

  void _checkMapOptions(int lineNumber, List<String> surveyPath) {
    final List<String> words = _wordsAt(lineNumber);

    for (int index = 0; index < words.length; index++) {
      final String option = words[index].toLowerCase();

      if (option == THSurveyReferencesAux._mapSurveyOption) {
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 1,
          surveyPath: surveyPath,
          form: _THSurveyWordForm.surveyOrObject,
          kind: THSurveyReferenceKind.mapSurvey,
        );
      } else if (option == THSurveyReferencesAux._mapPreviewOption) {
        // `-preview above|below <map>`.
        checkWordAt(
          lineNumber: lineNumber,
          wordIndex: index + 2,
          surveyPath: surveyPath,
          form: _THSurveyWordForm.object,
          kind: THSurveyReferenceKind.mapPreview,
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
    required THSurveyReferenceKind kind,
  }) {
    final List<String> words = _wordsAt(lineNumber);

    for (int index = firstWordIndex; index < words.length; index++) {
      checkWordAt(
        lineNumber: lineNumber,
        wordIndex: index,
        surveyPath: surveyPath,
        form: _THSurveyWordForm.object,
        kind: kind,
      );
    }
  }

  /// Adds the [wordIndex]-th word of the line at [lineNumber] when it names
  /// the survey, read inside [surveyPath]. With [expectedWord], the word
  /// found there must be it.
  void checkWordAt({
    required int lineNumber,
    required int wordIndex,
    required List<String> surveyPath,
    required _THSurveyWordForm form,
    required THSurveyReferenceKind kind,
    String? expectedWord,
  }) {
    final List<String> words = _wordsAt(lineNumber);

    if ((wordIndex < 0) || (wordIndex >= words.length)) {
      return;
    }

    final String word = words[wordIndex];

    if ((expectedWord != null) && (word != expectedWord)) {
      return;
    }

    final _THSurveyComponent? component =
        THSurveyReferencesAux._componentNaming(
          word: word,
          surveyPath: surveyPath,
          surveyFullPath: surveyFullPath,
          form: form,
        );

    if (component == null) {
      return;
    }

    _addWordAt(
      lineNumber: lineNumber,
      wordIndex: wordIndex,
      start: component.offset,
      length: component.id.length,
      kind: kind,
    );
  }

  /// Adds the [wordIndex]-th word of the line at [lineNumber], with the
  /// survey id from [start] in the word, [length] long (the whole value of
  /// the word when null). A word that can't be located, such as one split
  /// by a continuation, is left out.
  void _addWordAt({
    required int lineNumber,
    required int wordIndex,
    required int start,
    required int? length,
    required THSurveyReferenceKind kind,
  }) {
    final ({int lineNumber, int start, int end})? place =
        THStationReferencesAux.locateWord(lines, lineNumber, wordIndex);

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
      THSurveyReference(
        filePath: filePath,
        lineNumber: place.lineNumber,
        start: place.start + idStart,
        end: place.start + idStart + idLength,
        word: word,
        kind: kind,
      ),
    );
  }

  List<String> _wordsAt(int lineNumber) => GrammarUtils.lineWords(
    THStationReferencesAux.joinedLine(lines, lineNumber),
  );

  static bool _samePath(List<String> a, List<String> b) {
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
