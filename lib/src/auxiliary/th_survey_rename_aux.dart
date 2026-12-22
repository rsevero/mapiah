// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';

/// Plans renaming a survey: the new text of each reference
/// `THSurveyReferencesAux.findAll` found, the check of the new name, and
/// the refusal of a name a sibling survey already has. See
/// `docs/plans/2026-12-21-rename-survey.md`, step 2.
class THSurveyRenameAux {
  const THSurveyRenameAux._();

  static const String _surveyPathSeparator = '.';

  /// Characters Therion accepts anywhere in a survey id, as its
  /// `th_is_keyword` (`thparse.cxx`) does: ASCII letters, digits, `_` and
  /// `/`.
  static final RegExp _firstCharacter = RegExp(r'[A-Za-z0-9_/]');

  /// Characters Therion accepts after the first one: also `-`.
  static final RegExp _laterCharacter = RegExp(r'[A-Za-z0-9_/\-]');

  /// Whether Therion accepts [name] as a survey's id (`thsurvey.cxx` checks
  /// it with `th_is_keyword`).
  static bool isValidName(String name) {
    if (name.isEmpty) {
      return false;
    }

    for (int index = 0; index < name.length; index++) {
      final RegExp allowed = (index == 0) ? _firstCharacter : _laterCharacter;

      if (!allowed.hasMatch(name[index])) {
        return false;
      }
    }

    return true;
  }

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
    required THSurveyReferences references,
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

    final ({
      List<THSurveyRenameTextEdit> edits,
      Map<String, String> newContents,
    })
    text = _textEdits(references.th, name, contents);

    return THSurveyRenamePlan(
      textEdits: text.edits,
      th2Edits: <TH2SurveyRenameEdit>[
        for (final TH2SurveyReference reference in references.th2)
          TH2SurveyRenameEdit(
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

  /// The edits of the `.th` and thconfig files, each with its line before
  /// and after every edit on it, and the files' new contents, line endings
  /// kept.
  static ({List<THSurveyRenameTextEdit> edits, Map<String, String> newContents})
  _textEdits(
    List<THSurveyReference> references,
    String newName,
    Map<String, String> contents,
  ) {
    final Map<String, List<THSurveyReference>> byFile =
        <String, List<THSurveyReference>>{};

    for (final THSurveyReference reference in references) {
      byFile.putIfAbsent(reference.filePath, () => <THSurveyReference>[]);
      byFile[reference.filePath]!.add(reference);
    }

    final Map<THSurveyReference, THSurveyRenameTextEdit> edits =
        <THSurveyReference, THSurveyRenameTextEdit>{};
    final Map<String, String> newContents = <String, String>{};

    for (final MapEntry<String, List<THSurveyReference>> file
        in byFile.entries) {
      final List<String> lines = (contents[file.key] ?? '').split('\n');
      final Map<int, String> newLines = <int, String>{};

      // From the end of each line, so the columns of the edits still to
      // make stay right.
      final List<THSurveyReference> fromTheEnd =
          List<THSurveyReference>.of(file.value)..sort(
            (THSurveyReference a, THSurveyReference b) =>
                (a.lineNumber != b.lineNumber)
                ? a.lineNumber.compareTo(b.lineNumber)
                : b.start.compareTo(a.start),
          );

      for (final THSurveyReference reference in fromTheEnd) {
        final int index = reference.lineNumber - 1;

        if ((index < 0) || (index >= lines.length)) {
          continue;
        }

        final String line = newLines[index] ?? lines[index];

        if (reference.end > line.length) {
          continue;
        }

        newLines[index] = line.replaceRange(
          reference.start,
          reference.end,
          newName,
        );
      }

      for (final THSurveyReference reference in file.value) {
        final int index = reference.lineNumber - 1;
        final String? newLine = newLines[index];

        if (newLine == null) {
          continue;
        }

        edits[reference] = THSurveyRenameTextEdit(
          reference: reference,
          oldLine: _withoutCarriageReturn(lines[index]),
          newLine: _withoutCarriageReturn(newLine),
        );
      }

      for (final MapEntry<int, String> line in newLines.entries) {
        lines[line.key] = line.value;
      }

      newContents[file.key] = lines.join('\n');
    }

    return (
      edits: <THSurveyRenameTextEdit>[
        for (final THSurveyReference reference in references)
          if (edits.containsKey(reference)) edits[reference]!,
      ],
      newContents: newContents,
    );
  }

  static String _withoutCarriageReturn(String line) =>
      line.endsWith('\r') ? line.substring(0, line.length - 1) : line;
}
