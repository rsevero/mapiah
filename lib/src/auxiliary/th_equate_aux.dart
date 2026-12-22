// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';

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
  static THSurveyNode? commonSurvey(List<THStationIndexEntry> stations) =>
      THProjectCommandPlaceAux.commonSurvey(_nodesOf(stations));

  static List<THProjectNode> _nodesOf(List<THStationIndexEntry> stations) =>
      stations
          .map<THProjectNode>((THStationIndexEntry s) => s.centreline)
          .toList();

  /// How [station] is named in an `equate` line inside [context] (at the
  /// top level when null): relative to it, leaf first, as `a@deep.first`.
  /// Null when [context] doesn't hold the station.
  static String? reference({
    required THStationIndexEntry station,
    required THSurveyNode? context,
  }) => THProjectCommandPlaceAux.reference(
    name: station.name,
    node: station.centreline,
    context: context,
  );

  /// The places that can hold an `equate` of [stations], the default first:
  /// see [THProjectCommandPlaceAux.candidatePlaces].
  static List<THProjectCommandPlace> candidatePlaces({
    required List<THStationIndexEntry> stations,
    required THProjectNode? root,
    bool hasTypedStations = false,
  }) => THProjectCommandPlaceAux.candidatePlaces(
    nodes: _nodesOf(stations),
    root: root,
    hasTypedObjects: hasTypedStations,
  );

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
  static THProjectCommandPlan? plan({
    required List<THEquateStation> stations,
    required THProjectCommandPlace place,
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

    return THProjectCommandPlaceAux.plan(
      command: equateLine(references),
      place: place,
      content: content,
    );
  }
}
