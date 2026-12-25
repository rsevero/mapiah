// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_name_search_aux.dart';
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

  /// The station [text] names, typed in the dialog, or null: see
  /// [THProjectNameSearchAux.resolve].
  static THStationIndexEntry? resolve(
    String text,
    THStationIndex index, {
    THSurveyNode? preferredSurvey,
  }) => THProjectNameSearchAux.resolve(
    text: text,
    objects: index.stations,
    namesOf: _namesOf,
    exactMatch: index.stationByFullName,
    preferredSurvey: preferredSurvey,
  );

  /// The stations matching [query], at most [mpEquateMaxSuggestions], best
  /// first: see [THProjectNameSearchAux.suggestions].
  static List<THStationIndexEntry> suggestions(
    String query,
    THStationIndex index, {
    THSurveyNode? preferredSurvey,
  }) => THProjectNameSearchAux.suggestions(
    query: query,
    objects: index.stations,
    namesOf: _namesOf,
    maxSuggestions: mpEquateMaxSuggestions,
    preferredSurvey: preferredSurvey,
  );

  /// What a station field offers before anything is typed: every station
  /// other than [chosen], those already in the other fields. Stations of
  /// surveys without a chosen one come first, as an `equate` usually joins
  /// different surveys; in each group the stations of [preferredSurvey] come
  /// first, then project order.
  static List<THStationIndexEntry> openSuggestions(
    List<THStationIndexEntry> chosen,
    THStationIndex index, {
    THSurveyNode? preferredSurvey,
  }) {
    final Set<String> chosenNames = chosen
        .map((THStationIndexEntry station) => station.fullName)
        .toSet();
    final Set<String> chosenSurveys = chosen.map(_surveyNameOf).toSet();
    final List<THStationIndexEntry> otherSurveys = <THStationIndexEntry>[];
    final List<THStationIndexEntry> sameSurveys = <THStationIndexEntry>[];

    for (final THStationIndexEntry station in index.stations) {
      if (!chosenNames.contains(station.fullName)) {
        (chosenSurveys.contains(_surveyNameOf(station))
                ? sameSurveys
                : otherSurveys)
            .add(station);
      }
    }

    return <THStationIndexEntry>[
      for (final List<THStationIndexEntry> stations
          in <List<THStationIndexEntry>>[otherSurveys, sameSurveys])
        ...THProjectNameSearchAux.suggestions(
          query: '',
          objects: stations,
          namesOf: _namesOf,
          maxSuggestions: stations.length,
          preferredSurvey: preferredSurvey,
        ),
    ];
  }

  /// What a station field offers for its [text]: [openSuggestions] while it is
  /// empty, else [suggestions]. [chosen] are the stations of the other fields.
  static List<THStationIndexEntry> fieldSuggestions(
    String text,
    THStationIndex index, {
    List<THStationIndexEntry> chosen = const <THStationIndexEntry>[],
    THSurveyNode? preferredSurvey,
  }) => text.trim().isEmpty
      ? openSuggestions(chosen, index, preferredSurvey: preferredSurvey)
      : suggestions(text, index, preferredSurvey: preferredSurvey);

  /// The part of [station]'s full name after its own: its survey's.
  static String _surveyNameOf(THStationIndexEntry station) =>
      station.fullName.substring(station.name.length);

  static THProjectObjectNames _namesOf(THStationIndexEntry station) => (
    name: station.name,
    fullName: station.fullName,
    node: station.centreline,
  );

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
