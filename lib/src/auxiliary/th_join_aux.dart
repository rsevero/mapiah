// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/painting.dart';
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_name_search_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';

/// Checks a `join` and writes its line. See
/// `docs/plans/2026-12-22-join-command.md`, phase 2.
class THJoinAux {
  const THJoinAux._();

  /// The line point naming a line's first point.
  static const String startMark = '0';

  /// The line point naming a line's last point.
  static const String endMark = 'end';

  static const String _joinKeyword = 'join';

  static const String _countOption = '-count';

  static const String _smoothOption = '-smooth';

  static const String _off = 'off';

  static final RegExp _indexRegExp = RegExp(r'^[0-9]+$');

  /// The lines Therion never joins by itself (`thdb2d::pp_process_joins`).
  static const Set<THLineType> _notAutomaticallyJoinedTypes = <THLineType>{
    THLineType.arrow,
    THLineType.gradient,
    THLineType.label,
    THLineType.section,
    THLineType.survey,
  };

  /// The lines a flipped scrap doesn't reverse (`thline::preprocess`).
  static const Set<THLineType> _notFlippedTypes = <THLineType>{
    THLineType.arrow,
    THLineType.gradient,
    THLineType.waterFlow,
  };

  /// Why Therion wouldn't join [entries] with [count], or null when Mapiah
  /// finds nothing wrong. Items that name no object of the project are
  /// checked only for what their text tells.
  static THJoinProblem? problemOf(List<THJoinEntry> entries, {int? count}) {
    if (entries.length < mpJoinMinimumItems) {
      return THJoinProblem.tooFewItems;
    }

    final Set<String> identities = entries
        .map((THJoinEntry entry) => entry.identity)
        .toSet();

    if (identities.length < entries.length) {
      return THJoinProblem.repeatedItems;
    }

    final List<THJoinObject> objects = _objectsOf(entries);
    final int scrapCount = objects
        .where((THJoinObject object) => object.isScrap)
        .length;

    if ((scrapCount > 0) && (scrapCount < objects.length)) {
      return THJoinProblem.scrapsWithOtherObjects;
    }

    if ((scrapCount > 0) && (entries.length > mpJoinScrapItems)) {
      return THJoinProblem.tooManyScraps;
    }

    final Set<String> projections = objects
        .map((THJoinObject object) => object.projection)
        .nonNulls
        .toSet();

    if (projections.length > 1) {
      return THJoinProblem.mixedProjections;
    }

    for (final THJoinEntry entry in entries) {
      final THJoinProblem? problem = _markProblemOf(entry);

      if (problem != null) {
        return problem;
      }
    }

    return ((count != null) && (count < mpJoinMinimumCount))
        ? THJoinProblem.invalidCount
        : null;
  }

  static List<THJoinObject> _objectsOf(List<THJoinEntry> entries) =>
      entries.map((THJoinEntry entry) => entry.object).nonNulls.toList();

  static THJoinProblem? _markProblemOf(THJoinEntry entry) {
    final THJoinObject? object = entry.object;
    final String? mark = entry.mark;

    if ((object == null) || (mark == null)) {
      return null;
    }

    final THJoinLine? line = object.line;

    if (line == null) {
      return THJoinProblem.markWithoutLine;
    }

    if ((mark == endMark) || line.marks.contains(mark)) {
      return null;
    }

    final int? index = _indexRegExp.hasMatch(mark) ? int.tryParse(mark) : null;

    return ((index != null) && (index < line.pointCount))
        ? null
        : THJoinProblem.unknownMark;
  }

  /// Whether Therion versions without the fixes of its branches
  /// `line_mark_reverse` and `line_index_flip` take another point than the
  /// one [entry] names. They reverse the points of a line, for its
  /// `-reverse` or its scrap's `-flip`, but look for marks as if they
  /// weren't reversed, and for `0`, `end` and other indexes as if only
  /// `-reverse` did it. Without a line point, every version takes the
  /// nearest end.
  static bool isPointMisreadByOldTherion(THJoinEntry entry) {
    final THJoinObject? object = entry.object;
    final THJoinLine? line = object?.line;
    final String? mark = entry.mark;

    if ((object == null) || (line == null) || (mark == null)) {
      return false;
    }

    final bool isFlipped =
        object.isScrapFlipped && !_notFlippedTypes.contains(line.type);
    final bool isPosition = (mark == endMark) || _indexRegExp.hasMatch(mark);

    return isPosition ? isFlipped : (isFlipped != line.isReversed);
  }

  /// Whether Therion joins [first] and [second] by itself: lines of
  /// different scraps of one file and projection, with an end at exactly the
  /// same coordinates.
  static bool isJoinedByTherion(THJoinObject first, THJoinObject second) {
    final THJoinLine? firstLine = first.line;
    final THJoinLine? secondLine = second.line;

    if ((firstLine == null) || (secondLine == null)) {
      return false;
    }

    final bool canBeJoined =
        (first.filePath == second.filePath) &&
        (first.scrapID != second.scrapID) &&
        (first.projection == second.projection) &&
        (first.projection != THProjectionModeType.none.name) &&
        !_notAutomaticallyJoinedTypes.contains(firstLine.type) &&
        !_notAutomaticallyJoinedTypes.contains(secondLine.type);

    if (!canBeJoined) {
      return false;
    }

    final Set<Offset> secondEnds = <Offset>{secondLine.start, secondLine.end};

    return secondEnds.contains(firstLine.start) ||
        secondEnds.contains(firstLine.end);
  }

  /// The item [text] names, typed in the dialog, with its line point: one of
  /// the project's objects, found as [THProjectNameSearchAux.resolve] does,
  /// or the text as typed.
  static THJoinEntry entryOf(
    String text,
    THJoinIndex index, {
    THSurveyNode? preferredSurvey,
  }) {
    final THJoinItem item = THJoinItem.parse(text.trim());
    final THJoinObject? object = THProjectNameSearchAux.resolve(
      text: item.object,
      objects: index.objects,
      namesOf: _namesOf,
      exactMatch: index.objectByFullName,
      preferredSurvey: preferredSurvey,
    );

    return (object == null)
        ? THJoinEntry.typed(text)
        : THJoinEntry.known(object, mark: item.mark);
  }

  /// The objects matching [query], at most [mpEquateMaxSuggestions], best
  /// first: see [THProjectNameSearchAux.suggestions]. None once [query] has
  /// a line point, as the object is already typed.
  static List<THJoinObject> suggestions(
    String query,
    THJoinIndex index, {
    THSurveyNode? preferredSurvey,
  }) => THJoinItem.hasMarkSeparator(query)
      ? const <THJoinObject>[]
      : THProjectNameSearchAux.suggestions(
          query: query,
          objects: index.objects,
          namesOf: _namesOf,
          maxSuggestions: mpEquateMaxSuggestions,
          preferredSurvey: preferredSurvey,
        );

  /// What an item field offers before anything is typed: every object that
  /// can still be joined to [others], the items already filled in. Those of
  /// other scraps come first, as most joins are between scraps; in each
  /// group the objects of [preferredSurvey] come first, then project order.
  static List<THJoinObject> openSuggestions(
    List<THJoinEntry> others,
    THJoinIndex index, {
    THSurveyNode? preferredSurvey,
  }) {
    final List<THJoinObject> joined = others
        .map((THJoinEntry entry) => entry.object)
        .nonNulls
        .toList();
    final List<THJoinObject> otherScraps = <THJoinObject>[];
    final List<THJoinObject> sameScraps = <THJoinObject>[];

    for (final THJoinObject object in index.objects) {
      if (_canStillJoin(object, joined)) {
        (joined.any((THJoinObject other) => _isSameScrap(object, other))
                ? sameScraps
                : otherScraps)
            .add(object);
      }
    }

    return <THJoinObject>[
      for (final List<THJoinObject> objects in <List<THJoinObject>>[
        otherScraps,
        sameScraps,
      ])
        ...THProjectNameSearchAux.suggestions(
          query: '',
          objects: objects,
          namesOf: _namesOf,
          maxSuggestions: objects.length,
          preferredSurvey: preferredSurvey,
        ),
    ];
  }

  /// Whether a `join` of [joined] can also have [object]: see [problemOf].
  static bool _canStillJoin(THJoinObject object, List<THJoinObject> joined) =>
      !(object.isScrap && (joined.length >= mpJoinScrapItems)) &&
      joined.every(
        (THJoinObject other) =>
            (other.fullName != object.fullName) &&
            (other.isScrap == object.isScrap) &&
            ((other.projection == null) ||
                (object.projection == null) ||
                (other.projection == object.projection)),
      );

  static bool _isSameScrap(THJoinObject a, THJoinObject b) =>
      (a.filePath == b.filePath) && (a.scrapID == b.scrapID);

  static THProjectObjectNames _namesOf(THJoinObject object) =>
      (name: object.name, fullName: object.fullName, node: object.node);

  /// The line points to offer for [entry]'s line: its nearest end (null),
  /// its first and last points and its marks, and the one [entry] already
  /// has. Empty when [entry] isn't one of the project's lines.
  static List<String?> marksFor(THJoinEntry entry) {
    final THJoinLine? line = entry.object?.line;

    if (line == null) {
      return const <String?>[];
    }

    return <String?>{
      null,
      startMark,
      endMark,
      ...line.marks,
      entry.mark,
    }.toList();
  }

  /// The places that can hold a `join` of [entries], the default first: see
  /// [THProjectCommandPlaceAux.candidatePlaces].
  static List<THProjectCommandPlace> candidatePlaces({
    required List<THJoinEntry> entries,
    required THProjectNode? root,
  }) {
    final List<THJoinObject> objects = _objectsOf(entries);

    return THProjectCommandPlaceAux.candidatePlaces(
      nodes: objects.map((THJoinObject object) => object.node).toList(),
      root: root,
      hasTypedObjects: objects.length < entries.length,
    );
  }

  /// How [entry] is written in a `join` inside [context] (at the top level
  /// when null), as `l1@side:end`; null when [context] doesn't hold its
  /// object.
  static String? reference({
    required THJoinEntry entry,
    required THSurveyNode? context,
  }) {
    final THJoinObject? object = entry.object;

    if (object == null) {
      return entry.typedText;
    }

    final String? objectReference = THProjectCommandPlaceAux.reference(
      name: object.name,
      node: object.node,
      context: context,
    );

    return (objectReference == null)
        ? null
        : THJoinItem.textOf(objectReference, entry.mark);
  }

  /// The `join` command for [references], without indentation. `-smooth` is
  /// written only when off, as Therion's default is on.
  static String joinLine(
    List<String> references, {
    bool isSmooth = true,
    int? count,
  }) => <String>[
    _joinKeyword,
    ...references.map(THDirectiveLineAux.argument),
    if (!isSmooth) ...<String>[_smoothOption, _off],
    if (count != null) ...<String>[_countOption, count.toString()],
  ].join(' ');

  /// The `join` line of [entries] at [place], in [content], the current
  /// content of [place]'s file. Null when they can't be joined
  /// ([problemOf]), or [place] doesn't hold one of them or has no
  /// `endsurvey` in [content].
  static THProjectCommandPlan? plan({
    required List<THJoinEntry> entries,
    required THProjectCommandPlace place,
    required String content,
    bool isSmooth = true,
    int? count,
  }) {
    if (problemOf(entries, count: count) != null) {
      return null;
    }

    final List<String> references = entries
        .map(
          (THJoinEntry entry) =>
              reference(entry: entry, context: place.context),
        )
        .nonNulls
        .toList();

    if (references.length < entries.length) {
      return null;
    }

    return THProjectCommandPlaceAux.plan(
      command: joinLine(references, isSmooth: isSmooth, count: count),
      place: place,
      content: content,
    );
  }
}
