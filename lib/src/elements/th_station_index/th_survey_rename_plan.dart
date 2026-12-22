// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';

/// Why a survey can't be renamed to the name typed.
enum THSurveyRenameProblem {
  /// No name typed.
  empty,

  /// Characters Therion doesn't accept in a survey id, such as a space,
  /// `@` or `.`.
  invalidName,

  /// The survey's own name.
  sameName,

  /// Another survey with the same parent already has the name (decision 3).
  siblingExists,

  /// Nothing names the survey, not even its `survey` line: the files read
  /// don't have it.
  noReferences,
}

/// A line of a `.th` or thconfig file to rewrite: [oldLine] becomes
/// [newLine], the line after every edit on it.
class THSurveyRenameTextEdit {
  final THSurveyReference reference;

  final String oldLine;

  final String newLine;

  const THSurveyRenameTextEdit({
    required this.reference,
    required this.oldLine,
    required this.newLine,
  });
}

/// An option of a `.th2` file to rewrite with [newWord].
class TH2SurveyRenameEdit {
  final TH2SurveyReference reference;

  final String newWord;

  const TH2SurveyRenameEdit({required this.reference, required this.newWord});
}

/// What renaming a survey changes, or why it can't be done. See
/// `docs/plans/2026-12-21-rename-survey.md`, step 2.
class THSurveyRenamePlan {
  /// One per reference, in the order of the references.
  final List<THSurveyRenameTextEdit> textEdits;

  final List<TH2SurveyRenameEdit> th2Edits;

  final THSurveyRenameProblem? problem;

  /// The new contents of the `.th` and thconfig files with [textEdits], by
  /// path.
  final Map<String, String> newContents;

  const THSurveyRenamePlan({
    required this.textEdits,
    required this.th2Edits,
    required this.newContents,
    this.problem,
  });

  const THSurveyRenamePlan.failed(this.problem)
    : textEdits = const <THSurveyRenameTextEdit>[],
      th2Edits = const <TH2SurveyRenameEdit>[],
      newContents = const <String, String>{};

  bool get canRename => problem == null;
}

/// How applying a survey rename ended.
enum THSurveyRenameStatus {
  renamed,

  /// The plan had a problem.
  failed,

  projectChanged,

  /// A `.th2` file in text mode has text with problems, so it can't leave
  /// text mode to be renamed ([THSurveyRenameResult.filePath]).
  th2TextHasProblems,

  /// A `.th2` file couldn't be read ([THSurveyRenameResult.filePath]).
  th2NotLoaded,
}

class THSurveyRenameResult {
  final THSurveyRenameStatus status;

  final String? filePath;

  /// The plan's problem, when [status] is [THSurveyRenameStatus.failed].
  final THSurveyRenameProblem? problem;

  const THSurveyRenameResult(this.status, {this.filePath, this.problem});
}
