// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_rename_aux.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';

/// Plans renaming a survey: the new text of each reference
/// `THSurveyReferencesAux.findAll` found, the check of the new name, and
/// the refusal of a name a sibling survey already has. See
/// `docs/plans/2026-12-21-rename-survey.md`, step 2.
class THSurveyRenameAux {
  const THSurveyRenameAux._();

  static const String _surveyPathSeparator = '.';

  /// Whether Therion accepts [name] as a survey's id (`thsurvey.cxx` checks
  /// it with `th_is_keyword`).
  static bool isValidName(String name) => THIDAux.isKeyword(name);

  /// The full name Therion gives the survey whose full path, nearest first,
  /// is [surveyFullPath]: `main.cave`.
  static String fullNameOf(List<String> surveyFullPath) =>
      surveyFullPath.join(_surveyPathSeparator);

  /// [surveyFullPath] with the survey's own id changed to [newName].
  static List<String> renamedFullPath(
    List<String> surveyFullPath,
    String newName,
  ) => <String>[newName, ...surveyFullPath.skip(1)];

  /// Renaming the survey [surveyFullPath] (nearest first), named at
  /// [references], to [newName]. [contents] gives the current text of each
  /// `.th` and thconfig file of the references; [existingFullNames], the
  /// full names of the project's surveys (`main.cave`), as [fullNameOf]
  /// writes them.
  static THSurveyRenamePlan plan({
    required List<String> surveyFullPath,
    required String newName,
    required THNameReferences references,
    required Map<String, String> contents,
    required Set<String> existingFullNames,
  }) {
    final String name = newName.trim();

    if (name.isEmpty) {
      return const THSurveyRenamePlan.failed(THSurveyRenameProblem.empty);
    }
    if (!isValidName(name)) {
      return const THSurveyRenamePlan.failed(THSurveyRenameProblem.invalidName);
    }
    if (surveyFullPath.isNotEmpty && (name == surveyFullPath.first)) {
      return const THSurveyRenamePlan.failed(THSurveyRenameProblem.sameName);
    }
    if (existingFullNames.contains(
      fullNameOf(renamedFullPath(surveyFullPath, name)),
    )) {
      return const THSurveyRenamePlan.failed(
        THSurveyRenameProblem.siblingExists,
      );
    }
    if (surveyFullPath.isEmpty || references.isEmpty) {
      return const THSurveyRenamePlan.failed(
        THSurveyRenameProblem.noReferences,
      );
    }

    final ({List<THNameRenameTextEdit> edits, Map<String, String> newContents})
    text = THNameRenameAux.textEdits(
      references: references.th,
      contents: contents,
      changeOf: (THNameReference reference, String line) =>
          (start: reference.start, end: reference.end, text: name),
    );

    return THSurveyRenamePlan(
      textEdits: text.edits,
      th2Edits: <TH2NameRenameEdit>[
        for (final TH2NameReference reference in references.th2)
          TH2NameRenameEdit(
            reference: reference,
            newWord: reference.word.replaceRange(
              reference.start,
              reference.end,
              name,
            ),
          ),
      ],
      newContents: text.newContents,
    );
  }
}
