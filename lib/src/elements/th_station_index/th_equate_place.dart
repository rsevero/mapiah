// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';

enum THEquatePlaceKind {
  /// Right before a survey's `endsurvey`.
  insideSurvey,

  /// At the end of a `.th` file read outside any survey.
  topLevel,
}

/// Where an `equate` line can go. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 4.
class THEquatePlace {
  final THEquatePlaceKind kind;

  /// The survey the line goes into, for [THEquatePlaceKind.insideSurvey].
  final THSurveyNode? survey;

  /// The canonical path of the file that gets the line.
  final String filePath;

  const THEquatePlace._({
    required this.kind,
    required this.survey,
    required this.filePath,
  });

  /// Right before [survey]'s `endsurvey`, in the file that holds it.
  THEquatePlace.insideSurvey(THSurveyNode survey)
    : this._(
        kind: THEquatePlaceKind.insideSurvey,
        survey: survey,
        filePath: survey.sourceFilePath,
      );

  /// At the end of the `.th` file at [filePath], outside any survey.
  const THEquatePlace.topLevel(String filePath)
    : this._(
        kind: THEquatePlaceKind.topLevel,
        survey: null,
        filePath: filePath,
      );

  /// The survey whose namespace the line's station references start from;
  /// null at the top level.
  THSurveyNode? get context => survey;

  /// The place's survey as a station reference names it, from the top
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
  String get debugName => (kind == THEquatePlaceKind.insideSurvey)
      ? 'survey $surveyPath'
      : 'file $filePath';

  @override
  bool operator ==(Object other) =>
      (other is THEquatePlace) &&
      (other.kind == kind) &&
      (other.filePath == filePath) &&
      (other.survey?.id == survey?.id);

  @override
  int get hashCode => Object.hash(kind, filePath, survey?.id);
}

/// A station of the _Equate stations_ dialog: one of the project's, or text
/// that names none of them, written as typed.
class THEquateStation {
  final THStationIndexEntry? entry;

  final String text;

  THEquateStation.known(THStationIndexEntry this.entry) : text = entry.fullName;

  const THEquateStation.typed(this.text) : entry = null;

  /// What tells two stations apart: the full name of a known one, the text
  /// of a typed one.
  String get identity => entry?.fullName ?? text;
}

/// An `equate` line ready to be written: the line, where, and the file's
/// content with it.
class THEquatePlan {
  final String filePath;

  /// The line as written, with its indentation.
  final String line;

  /// The 1-based number the line has in [newContent].
  final int lineNumber;

  final String newContent;

  const THEquatePlan({
    required this.filePath,
    required this.line,
    required this.lineNumber,
    required this.newContent,
  });
}

/// How writing an `equate` line ended.
enum THEquateStatus {
  /// The line was added, as an unsaved edit of its file.
  added,

  /// Nothing was changed: the place can't hold the line.
  failed,

  /// The project changed meanwhile; nothing was changed.
  projectChanged,
}
