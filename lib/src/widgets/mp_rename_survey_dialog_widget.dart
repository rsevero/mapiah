// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_rename_name_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

/// What renaming the survey to the name given changes.
typedef MPSurveyRenamePlanner = Future<THSurveyRenamePlan> Function(
  THSurveyEntry survey,
  String newName,
);

/// Renames the survey to the name given.
typedef MPSurveyRenameApplier = Future<THSurveyRenameResult> Function(
  THSurveyEntry survey,
  String newName,
);

/// Asks for a survey and its new name, lists every change the rename makes
/// in the project's files, and renames it. Closes with true when renamed.
/// See `docs/plans/2026-12-21-rename-survey.md`, step 4.
class MPRenameSurveyDialogWidget extends StatelessWidget {
  /// The project's surveys, which the survey field suggests.
  final List<THSurveyEntry> surveys;

  /// The survey the dialog starts with, as when opened from a survey row.
  final THSurveyEntry? initialSurvey;

  final MPSurveyRenamePlanner planFor;

  final MPSurveyRenameApplier apply;

  const MPRenameSurveyDialogWidget({
    super.key,
    required this.surveys,
    required this.planFor,
    required this.apply,
    this.initialSurvey,
  });

  /// Shows the dialog over [context]; true when the survey was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required List<THSurveyEntry> surveys,
    required MPSurveyRenamePlanner planFor,
    required MPSurveyRenameApplier apply,
    THSurveyEntry? initialSurvey,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameSurveyDialogWidget(
        surveys: surveys,
        planFor: planFor,
        apply: apply,
        initialSurvey: initialSurvey,
      ),
    );
  }

  /// The survey of [surveys] that [text] names: the one whose full name it
  /// is, or else the only one whose id it is; null when none or several.
  static THSurveyEntry? resolve(String text, List<THSurveyEntry> surveys) =>
      MPRenameNameDialogWidget.resolve(text, surveys);

  /// The surveys of [surveys] whose full name or id starts with [text],
  /// case ignored; all of them for an empty [text].
  static List<THSurveyEntry> suggestions(
    String text,
    List<THSurveyEntry> surveys,
  ) => MPRenameNameDialogWidget.suggestions(text, surveys);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return MPRenameNameDialogWidget<THSurveyEntry>(
      entries: surveys,
      initialEntry: initialSurvey,
      keyPrefix: 'MPRenameSurveyDialog',
      entryKey: 'Survey',
      texts: (
        title: appLocalizations.renameSurveyDialogTitle,
        entryLabel: appLocalizations.renameSurveySurveyLabel,
        unknownEntry: appLocalizations.renameSurveyUnknownSurvey,
        newNameLabel: appLocalizations.renameStationNewNameLabel,
        newNameHelper: appLocalizations.renameSurveyNewNameHelper,
        failed: appLocalizations.renameSurveyFailed,
      ),
      planFor: (THSurveyEntry survey, String newName) async {
        final THSurveyRenamePlan plan = await planFor(survey, newName);

        return MPNameRenamePreview(
          textEdits: plan.textEdits,
          th2Edits: plan.th2Edits,
          canRename: plan.canRename,
          error: _errorOf(plan.problem, appLocalizations),
        );
      },
      apply: (THSurveyEntry survey, String newName) async {
        final THSurveyRenameResult result = await apply(survey, newName);

        return (status: result.status, filePath: result.filePath);
      },
    );
  }

  static String? _errorOf(
    THSurveyRenameProblem? problem,
    AppLocalizations appLocalizations,
  ) => switch (problem) {
    null || THSurveyRenameProblem.empty => null,
    THSurveyRenameProblem.invalidName =>
      appLocalizations.renameSurveyInvalidName,
    THSurveyRenameProblem.sameName => appLocalizations.renameSurveySameName,
    THSurveyRenameProblem.siblingExists =>
      appLocalizations.renameSurveySiblingExists,
    THSurveyRenameProblem.noReferences =>
      appLocalizations.renameSurveyNoReferences,
  };
}
