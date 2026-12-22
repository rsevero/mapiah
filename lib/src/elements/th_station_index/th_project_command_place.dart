// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';

enum THProjectCommandPlaceKind {
  /// Right before a survey's `endsurvey`.
  insideSurvey,

  /// At the end of a `.th` file read outside any survey.
  topLevel,
}

/// Where a command line that names objects of the project, such as `equate`
/// or `join`, can go. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 4.
class THProjectCommandPlace {
  final THProjectCommandPlaceKind kind;

  /// The survey the line goes into, for [THProjectCommandPlaceKind.insideSurvey].
  final THSurveyNode? survey;

  /// The canonical path of the file that gets the line.
  final String filePath;

  const THProjectCommandPlace._({
    required this.kind,
    required this.survey,
    required this.filePath,
  });

  /// Right before [survey]'s `endsurvey`, in the file that holds it.
  THProjectCommandPlace.insideSurvey(THSurveyNode survey)
    : this._(
        kind: THProjectCommandPlaceKind.insideSurvey,
        survey: survey,
        filePath: survey.sourceFilePath,
      );

  /// At the end of the `.th` file at [filePath], outside any survey.
  const THProjectCommandPlace.topLevel(String filePath)
    : this._(
        kind: THProjectCommandPlaceKind.topLevel,
        survey: null,
        filePath: filePath,
      );

  /// The survey whose namespace the line's references start from;
  /// null at the top level.
  THSurveyNode? get context => survey;

  /// The place's survey as a reference names it, from the top
  /// (`first.main`); empty at the top level.
  String get surveyPath {
    final THSurveyNode? currentSurvey = survey;

    if (currentSurvey == null) {
      return '';
    }

    return <String>[
      currentSurvey.survey.surveyId,
      ...THStationIndexAux.namespaceOf(currentSurvey),
    ].join('.');
  }

  /// A plain description for tests and logs: `survey first.main` or
  /// `file <path>`.
  String get debugName => (kind == THProjectCommandPlaceKind.insideSurvey)
      ? 'survey $surveyPath'
      : 'file $filePath';

  @override
  bool operator ==(Object other) =>
      (other is THProjectCommandPlace) &&
      (other.kind == kind) &&
      (other.filePath == filePath) &&
      (other.survey?.id == survey?.id);

  @override
  int get hashCode => Object.hash(kind, filePath, survey?.id);
}

/// A command line ready to be written: the line, where, and the file's
/// content with it.
class THProjectCommandPlan {
  final String filePath;

  /// The line as written, with its indentation.
  final String line;

  /// The 1-based number the line has in [newContent].
  final int lineNumber;

  final String newContent;

  const THProjectCommandPlan({
    required this.filePath,
    required this.line,
    required this.lineNumber,
    required this.newContent,
  });
}

/// How writing a command line ended.
enum THProjectCommandStatus {
  /// The line was added, as an unsaved edit of its file.
  added,

  /// Nothing was changed: the place can't hold the line.
  failed,

  /// The project changed meanwhile; nothing was changed.
  projectChanged,
}
