// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_data_comment.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';

/// Where an `equate` line goes, how its stations are named there, and the
/// line itself. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 3
/// to 5 and section 4.2.
class THEquateAux {
  const THEquateAux._();

  static const String _equateKeyword = 'equate';

  static const String _stationSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  /// The deepest survey that holds every station of [stations] (each
  /// station's own survey or one of its parents), counting only surveys
  /// that make a namespace; null when they share none or [stations] is
  /// empty.
  static THSurveyNode? commonSurvey(List<THStationIndexEntry> stations) {
    if (stations.isEmpty) {
      return null;
    }

    List<THSurveyNode> common = _rootFirstSurveys(stations.first);

    for (final THStationIndexEntry station in stations.skip(1)) {
      final List<THSurveyNode> surveys = _rootFirstSurveys(station);
      int shared = 0;

      while ((shared < common.length) &&
          (shared < surveys.length) &&
          identical(common[shared], surveys[shared])) {
        shared++;
      }

      common = common.sublist(0, shared);
    }

    return common.isEmpty ? null : common.last;
  }

  /// The surveys of [station], from the top down to its own.
  static List<THSurveyNode> _rootFirstSurveys(THStationIndexEntry station) =>
      THStationIndexAux.namespaceSurveysOf(station.centreline).reversed
          .toList();

  /// How [station] is named in an `equate` line inside [context] (at the
  /// top level when null): relative to it, leaf first, as `a@deep.first`.
  /// Null when [context] doesn't hold the station.
  static String? reference({
    required THStationIndexEntry station,
    required THSurveyNode? context,
  }) {
    final List<THSurveyNode> surveys = THStationIndexAux.namespaceSurveysOf(
      station.centreline,
    );
    final int contextIndex = (context == null)
        ? surveys.length
        : surveys.indexWhere((THSurveyNode s) => identical(s, context));

    if (contextIndex < 0) {
      return null;
    }

    final List<String> path = surveys
        .sublist(0, contextIndex)
        .map((THSurveyNode s) => s.survey.surveyId)
        .toList();

    if (path.isEmpty) {
      return station.name;
    }

    return '${station.name}$_stationSurveySeparator'
        '${path.join(_surveyPathSeparator)}';
  }

  /// The places that can hold an `equate` of [stations], the default
  /// first: the surveys that hold them all, deepest first, each with its
  /// `endsurvey`; then the `.th` files read outside any survey, in project
  /// order. Without a common survey, the default is the file read outside
  /// any survey that reads them all, else the first such file. With
  /// [hasTypedStations], stations typed as text that names no project
  /// station, only the top-level files: typed text is a full name from the
  /// top, which can't be made relative to a survey.
  static List<THEquatePlace> candidatePlaces({
    required List<THStationIndexEntry> stations,
    required THProjectNode? root,
    bool hasTypedStations = false,
  }) {
    final THSurveyNode? common = hasTypedStations
        ? null
        : commonSurvey(stations);
    final List<THEquatePlace> places = <THEquatePlace>[
      if (common != null)
        for (final THSurveyNode survey in <THSurveyNode>[
          common,
          ...THStationIndexAux.namespaceSurveysOf(common),
        ])
          if (survey.survey.endLineNumber > 0)
            THEquatePlace.insideSurvey(survey),
    ];
    final List<THEquatePlace> files = _topLevelFiles(root)
        .map((String path) => THEquatePlace.topLevel(path))
        .toList();

    if ((common == null) && stations.isNotEmpty && !hasTypedStations) {
      final String? reader = _topLevelFileReadingAll(stations);
      final int readerIndex = files.indexWhere(
        (THEquatePlace place) => place.filePath == reader,
      );

      if (readerIndex > 0) {
        files.insert(0, files.removeAt(readerIndex));
      }
    }

    return <THEquatePlace>[...places, ...files];
  }

  /// The canonical paths of the `.th` files read outside any survey, in
  /// project order, each once.
  static List<String> _topLevelFiles(THProjectNode? root) {
    final List<String> paths = <String>[];
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();

    void visit(THProjectNode node) {
      if (!visited.add(node)) {
        return;
      }

      final bool isTopLevelFile =
          (node is THDataFileNode) &&
          THStationIndexAux.namespaceSurveysOf(node).isEmpty;

      if (isTopLevelFile) {
        final String path = _canonical(node.absolutePath);

        if (!paths.contains(path)) {
          paths.add(path);
        }
      }

      node.children.forEach(visit);
    }

    if (root != null) {
      visit(root);
    }

    return paths;
  }

  /// The nearest `.th` file read outside any survey that reads every
  /// station of [stations], or null.
  static String? _topLevelFileReadingAll(List<THStationIndexEntry> stations) {
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();
    THProjectNode? current = stations.first.centreline.parent;

    while ((current != null) && visited.add(current)) {
      final bool isCandidate =
          (current is THDataFileNode) &&
          THStationIndexAux.namespaceSurveysOf(current).isEmpty &&
          stations.every(
            (THStationIndexEntry station) =>
                _isAncestor(current!, station.centreline),
          );

      if (isCandidate) {
        return _canonical(current.absolutePath);
      }

      current = current.parent;
    }

    return null;
  }

  static bool _isAncestor(THProjectNode ancestor, THProjectNode node) {
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();
    THProjectNode? current = node.parent;

    while ((current != null) && visited.add(current)) {
      if (identical(current, ancestor)) {
        return true;
      }
      current = current.parent;
    }

    return false;
  }

  static String _canonical(String path) =>
      THProjectPathResolver.canonicalize(path);

  /// The station [text] names, typed in the dialog: by its full name, by
  /// the start of it (`2@first` for `2@first.main`) or by its name alone,
  /// when only one station matches; among several, the one of
  /// [preferredSurvey] if it is the only one there. Null otherwise.
  static THStationIndexEntry? resolve(
    String text,
    THStationIndex index, {
    THSurveyNode? preferredSurvey,
  }) {
    final String typed = text.trim();

    if (typed.isEmpty) {
      return null;
    }

    final THStationIndexEntry? exact = index.stationByFullName(typed);

    if (exact != null) {
      return exact;
    }

    final bool hasSurvey = typed.contains(_stationSurveySeparator);
    final List<THStationIndexEntry> matches = index.stations
        .where(
          (THStationIndexEntry station) => hasSurvey
              ? station.fullName.startsWith('$typed$_surveyPathSeparator')
              : (station.name == typed),
        )
        .toList();

    if (matches.length == 1) {
      return matches.single;
    }

    final List<THStationIndexEntry> preferred = matches
        .where(
          (THStationIndexEntry station) =>
              identical(station.survey, preferredSurvey),
        )
        .toList();

    return (preferredSurvey != null) && (preferred.length == 1)
        ? preferred.single
        : null;
  }

  /// The stations matching [query], case ignored, at most
  /// [mpEquateMaxSuggestions], best first: a station named [query], then
  /// one whose full name starts with it, then one whose name starts with it, then
  /// one whose name contains it, then one that matches only through its
  /// surveys' names (a survey `cave-2R1` holds every station for `2R1`).
  /// In each group, stations of [preferredSurvey] come first, then those
  /// of its subsurveys, then the others, each in project order.
  static List<THStationIndexEntry> suggestions(
    String query,
    THStationIndex index, {
    THSurveyNode? preferredSurvey,
  }) {
    final String lowerQuery = query.trim().toLowerCase();
    final List<(int, THStationIndexEntry)> ranked =
        <(int, THStationIndexEntry)>[];

    for (final THStationIndexEntry station in index.stations) {
      final int? tier = _suggestionTier(station, lowerQuery);

      if (tier != null) {
        ranked.add((
          (tier * _suggestionTierSpan) +
              _preferenceRank(station, preferredSurvey),
          station,
        ));
      }
    }

    /// A stable sort, so each rank keeps project order.
    mergeSort(
      ranked,
      compare: ((int, THStationIndexEntry) a, (int, THStationIndexEntry) b) =>
          a.$1.compareTo(b.$1),
    );

    return ranked
        .take(mpEquateMaxSuggestions)
        .map(((int, THStationIndexEntry) entry) => entry.$2)
        .toList();
  }

  /// Ranks within a suggestion group: the number of preference ranks.
  static const int _suggestionTierSpan = 3;

  /// How well [station] matches [lowerQuery], 0 the best; null when it
  /// doesn't.
  static int? _suggestionTier(THStationIndexEntry station, String lowerQuery) {
    final String name = station.name.toLowerCase();
    final String fullName = station.fullName.toLowerCase();

    if (name == lowerQuery) {
      return 0;
    }

    if (fullName.startsWith(lowerQuery)) {
      return 1;
    }

    if (name.startsWith(lowerQuery)) {
      return 2;
    }

    if (name.contains(lowerQuery)) {
      return 3;
    }

    return fullName.contains(lowerQuery) ? 4 : null;
  }

  /// 0 for a station of [preferredSurvey], 1 for one of its subsurveys,
  /// 2 for any other.
  static int _preferenceRank(
    THStationIndexEntry station,
    THSurveyNode? preferredSurvey,
  ) {
    if (preferredSurvey == null) {
      return _suggestionTierSpan - 1;
    }

    if (identical(station.survey, preferredSurvey)) {
      return 0;
    }

    return THStationIndexAux.namespaceSurveysOf(station.centreline)
            .any((THSurveyNode survey) => identical(survey, preferredSurvey))
        ? 1
        : 2;
  }

  /// The `equate` command for [references], without indentation.
  static String equateLine(List<String> references) => <String>[
    _equateKeyword,
    ...references.map(THDirectiveLineAux.argument),
  ].join(' ');

  /// The `equate` line of [stations] at [place], in [content], the current
  /// content of [place]'s file. Null when [place] doesn't hold a known
  /// station or its survey has no `endsurvey` in [content].
  static THEquatePlan? plan({
    required List<THEquateStation> stations,
    required THEquatePlace place,
    required String content,
  }) {
    final List<String> references = <String>[];

    for (final THEquateStation station in stations) {
      final THStationIndexEntry? entry = station.entry;
      final String? reference = (entry == null)
          ? station.text.trim()
          : THEquateAux.reference(station: entry, context: place.context);

      if (reference == null) {
        return null;
      }

      references.add(reference);
    }

    final ({int? beforeLine, String indentation})? position = _position(
      place,
      content,
    );

    if (position == null) {
      return null;
    }

    final String line = '${position.indentation}${equateLine(references)}';

    return THEquatePlan(
      filePath: place.filePath,
      line: line,
      lineNumber: THProjectTextEditAux.insertedLineNumber(
        content,
        position.beforeLine,
      ),
      newContent: THProjectTextEditAux.insertLine(
        content: content,
        line: line,
        beforeLine: position.beforeLine,
      ),
    );
  }

  /// Where the line goes in [content]: before the `endsurvey` of [place]'s
  /// survey, at the indentation of its children (or of its `survey` line
  /// plus [mpNewProjectFileChildIndentation] without any), or at the end of
  /// the file without indentation at the top level.
  static ({int? beforeLine, String indentation})? _position(
    THEquatePlace place,
    String content,
  ) {
    final THSurveyNode? surveyNode = place.survey;

    if (surveyNode == null) {
      return (beforeLine: null, indentation: '');
    }

    final THDataFile file = THFileParser().parseString(
      content,
      filename: place.filePath,
    );
    final THSurvey? survey = _surveyAt(file.elements, surveyNode.lineNumber);

    if ((survey == null) || (survey.endLineNumber == 0)) {
      return null;
    }

    final List<String> lines = content.split(RegExp(r'\r?\n'));

    return (
      beforeLine: survey.endLineNumber,
      indentation: _childIndentation(survey, lines),
    );
  }

  /// The survey that starts at [lineNumber] among [elements] and their
  /// nested surveys, or null.
  static THSurvey? _surveyAt(List<THDataElement> elements, int lineNumber) {
    for (final THDataElement element in elements) {
      if (element is! THSurvey) {
        continue;
      }

      if (element.lineNumber == lineNumber) {
        return element;
      }

      final THSurvey? nested = _surveyAt(element.children, lineNumber);

      if (nested != null) {
        return nested;
      }
    }

    return null;
  }

  static String _childIndentation(THSurvey survey, List<String> lines) {
    for (final THDataElement child in survey.children) {
      final bool isEmptyLine = (child is THDataComment) && child.isEmptyLine;

      if (!isEmptyLine && (child.lineNumber <= lines.length)) {
        return GrammarUtils.leadingWhitespace(lines[child.lineNumber - 1]);
      }
    }

    final String surveyIndentation = (survey.lineNumber <= lines.length)
        ? GrammarUtils.leadingWhitespace(lines[survey.lineNumber - 1])
        : '';

    return '$surveyIndentation$mpNewProjectFileChildIndentation';
  }
}
