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
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';

/// Where a command that names objects of the project goes, how those objects
/// are named there, and the file's content with its line. Shared by `equate`
/// (`docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 4
/// and 5) and `join` (`docs/plans/2026-12-22-join-command.md`).
class THProjectCommandPlaceAux {
  const THProjectCommandPlaceAux._();

  static const String _objectSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  /// The deepest survey that holds every node of [nodes] (each
  /// node's own survey or one of its parents), counting only surveys
  /// that make a namespace; null when they share none or [nodes] is
  /// empty.
  static THSurveyNode? commonSurvey(List<THProjectNode> nodes) {
    if (nodes.isEmpty) {
      return null;
    }

    List<THSurveyNode> common = _rootFirstSurveys(nodes.first);

    for (final THProjectNode node in nodes.skip(1)) {
      final List<THSurveyNode> surveys = _rootFirstSurveys(node);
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

  /// The surveys of [node], from the top down to its own.
  static List<THSurveyNode> _rootFirstSurveys(THProjectNode node) =>
      THStationIndexAux.namespaceSurveysOf(node).reversed.toList();

  /// How the object [name] of [node] is named in a command inside [context]
  /// (at the top level when null): relative to it, leaf first, as
  /// `a@deep.first`.
  /// Null when [context] doesn't hold it.
  static String? reference({
    required String name,
    required THProjectNode node,
    required THSurveyNode? context,
  }) {
    final List<THSurveyNode> surveys = THStationIndexAux.namespaceSurveysOf(
      node,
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
      return name;
    }

    return '$name$_objectSurveySeparator'
        '${path.join(_surveyPathSeparator)}';
  }

  /// The places that can hold a command naming objects of [nodes], the default
  /// first: the surveys that hold them all, deepest first, each with its
  /// `endsurvey`; then the `.th` files read outside any survey, in project
  /// order. Without a common survey, the default is the file read outside
  /// any survey that reads them all, else the first such file. With
  /// [hasTypedObjects], objects typed as text that names none of the
  /// project, only the top-level files: typed text is a full name from the
  /// top, which can't be made relative to a survey.
  static List<THProjectCommandPlace> candidatePlaces({
    required List<THProjectNode> nodes,
    required THProjectNode? root,
    bool hasTypedObjects = false,
  }) {
    final THSurveyNode? common = hasTypedObjects ? null : commonSurvey(nodes);
    final List<THProjectCommandPlace> places = <THProjectCommandPlace>[
      if (common != null)
        for (final THSurveyNode survey in <THSurveyNode>[
          common,
          ...THStationIndexAux.namespaceSurveysOf(common),
        ])
          if (survey.survey.endLineNumber > 0)
            THProjectCommandPlace.insideSurvey(survey),
    ];
    final List<THProjectCommandPlace> files = _topLevelFiles(root)
        .map((String path) => THProjectCommandPlace.topLevel(path))
        .toList();

    if ((common == null) && nodes.isNotEmpty && !hasTypedObjects) {
      final String? reader = _topLevelFileReadingAll(nodes);
      final int readerIndex = files.indexWhere(
        (THProjectCommandPlace place) => place.filePath == reader,
      );

      if (readerIndex > 0) {
        files.insert(0, files.removeAt(readerIndex));
      }
    }

    return <THProjectCommandPlace>[...places, ...files];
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
  /// node of [nodes], or null.
  static String? _topLevelFileReadingAll(List<THProjectNode> nodes) {
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();
    THProjectNode? current = nodes.first.parent;

    while ((current != null) && visited.add(current)) {
      final bool isCandidate =
          (current is THDataFileNode) &&
          THStationIndexAux.namespaceSurveysOf(current).isEmpty &&
          nodes.every((THProjectNode node) => _isAncestor(current!, node));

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

  /// The place a dialog shows as chosen among [places]: [chosen] while it is
  /// among them, else the one inside [preferredSurvey], the survey the
  /// dialog was opened from, as the user's own choice of survey comes before
  /// the deepest common one, else the first.
  static THProjectCommandPlace? shownPlace({
    required List<THProjectCommandPlace> places,
    required THProjectCommandPlace? chosen,
    required THSurveyNode? preferredSurvey,
  }) {
    if (places.contains(chosen)) {
      return chosen;
    }

    return places.firstWhereOrNull(
          (THProjectCommandPlace place) =>
              (preferredSurvey != null) &&
              identical(place.survey, preferredSurvey),
        ) ??
        places.firstOrNull;
  }

  /// The line of [command], without indentation, at [place] in [content],
  /// the current content of [place]'s file. Null when [place]'s survey has
  /// no `endsurvey` in [content].
  static THProjectCommandPlan? plan({
    required String command,
    required THProjectCommandPlace place,
    required String content,
  }) {
    final ({int? beforeLine, String indentation})? position = _position(
      place,
      content,
    );

    if (position == null) {
      return null;
    }

    final String line = '${position.indentation}$command';

    return THProjectCommandPlan(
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
    THProjectCommandPlace place,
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
