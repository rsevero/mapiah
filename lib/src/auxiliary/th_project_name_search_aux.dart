// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';

/// An object's name, its name from the top of the project
/// (`name@leaf.….top`) and the project tree node it is in.
typedef THProjectObjectNames = ({
  String name,
  String fullName,
  THProjectNode node,
});

/// Finds the project's objects (stations, scraps, points, lines) by the
/// names typed in the dialogs that name them, such as _Equate stations_ and
/// _Join_.
class THProjectNameSearchAux {
  const THProjectNameSearchAux._();

  static const String _objectSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  /// Ranks within a suggestion group: the number of preference ranks.
  static const int _suggestionTierSpan = 3;

  /// The object of [objects] that [text] names: by its full name
  /// ([exactMatch]), by the start of it (`2@first` for `2@first.main`) or by
  /// its name alone, when only one object matches; among several, the one of
  /// [preferredSurvey] if it is the only one there. Null otherwise.
  static T? resolve<T extends Object>({
    required String text,
    required List<T> objects,
    required THProjectObjectNames Function(T object) namesOf,
    required T? Function(String fullName) exactMatch,
    THSurveyNode? preferredSurvey,
  }) {
    final String typed = text.trim();

    if (typed.isEmpty) {
      return null;
    }

    final T? exact = exactMatch(typed);

    if (exact != null) {
      return exact;
    }

    final bool hasSurvey = typed.contains(_objectSurveySeparator);
    final List<T> matches = objects.where((T object) {
      final THProjectObjectNames names = namesOf(object);

      return hasSurvey
          ? names.fullName.startsWith('$typed$_surveyPathSeparator')
          : (names.name == typed);
    }).toList();

    if (matches.length == 1) {
      return matches.single;
    }

    if (preferredSurvey == null) {
      return null;
    }

    final List<T> preferred = matches
        .where(
          (T object) => identical(
            THStationIndexAux.namespaceSurveysOf(namesOf(object).node)
                .firstOrNull,
            preferredSurvey,
          ),
        )
        .toList();

    return (preferred.length == 1) ? preferred.single : null;
  }

  /// The objects matching [query], case ignored, at most [maxSuggestions],
  /// best first: an object named [query], then one whose full name starts
  /// with it, then one whose name starts with it, then one whose name
  /// contains it, then one that matches only through its surveys' names (a
  /// survey `cave-2R1` holds every station for `2R1`). In each group,
  /// objects of [preferredSurvey] come first, then those of its subsurveys,
  /// then the others, each in project order.
  static List<T> suggestions<T extends Object>({
    required String query,
    required List<T> objects,
    required THProjectObjectNames Function(T object) namesOf,
    required int maxSuggestions,
    THSurveyNode? preferredSurvey,
  }) {
    final String lowerQuery = query.trim().toLowerCase();
    final List<(int, T)> ranked = <(int, T)>[];

    for (final T object in objects) {
      final THProjectObjectNames names = namesOf(object);
      final int? tier = _suggestionTier(names, lowerQuery);

      if (tier != null) {
        ranked.add((
          (tier * _suggestionTierSpan) +
              _preferenceRank(names.node, preferredSurvey),
          object,
        ));
      }
    }

    /// A stable sort, so each rank keeps project order.
    mergeSort(
      ranked,
      compare: ((int, T) a, (int, T) b) => a.$1.compareTo(b.$1),
    );

    return ranked
        .take(maxSuggestions)
        .map(((int, T) entry) => entry.$2)
        .toList();
  }

  /// How well [names] matches [lowerQuery], 0 the best; null when it
  /// doesn't.
  static int? _suggestionTier(THProjectObjectNames names, String lowerQuery) {
    final String name = names.name.toLowerCase();
    final String fullName = names.fullName.toLowerCase();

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

  /// 0 for an object of [preferredSurvey], 1 for one of its subsurveys, 2
  /// for any other.
  static int _preferenceRank(
    THProjectNode node,
    THSurveyNode? preferredSurvey,
  ) {
    if (preferredSurvey == null) {
      return _suggestionTierSpan - 1;
    }

    final List<THSurveyNode> surveys = THStationIndexAux.namespaceSurveysOf(
      node,
    );

    if (identical(surveys.firstOrNull, preferredSurvey)) {
      return 0;
    }

    return surveys.any(
          (THSurveyNode survey) => identical(survey, preferredSurvey),
        )
        ? 1
        : 2;
  }
}
