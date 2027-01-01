// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_rename_name_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What renaming the station to the name given changes.
typedef MPStationRenamePlanner = Future<THStationRenamePlan> Function(
  THStationIndexEntry station,
  String newName,
);

/// Renames the station to the name given.
typedef MPStationRenameApplier = Future<THStationRenameResult> Function(
  THStationIndexEntry station,
  String newName,
);

/// Asks for a station and its new name, lists every change the rename makes
/// in the project's files, and renames it. Closes with true when renamed.
/// See `docs/plans/2026-12-16-rename-station.md`, step 4.
class MPRenameStationDialogWidget extends StatelessWidget {
  final THStationIndex index;

  /// The survey whose stations are suggested first, and that a bare
  /// station name prefers.
  final THSurveyNode? preferredSurvey;

  /// The station the dialog starts with, as when opened from a point.
  final THStationIndexEntry? initialStation;

  final MPStationRenamePlanner planFor;

  final MPStationRenameApplier apply;

  const MPRenameStationDialogWidget({
    super.key,
    required this.index,
    required this.planFor,
    required this.apply,
    this.preferredSurvey,
    this.initialStation,
  });

  /// Shows the dialog over [context]; true when the station was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required THStationIndex index,
    required MPStationRenamePlanner planFor,
    required MPStationRenameApplier apply,
    THSurveyNode? preferredSurvey,
    THStationIndexEntry? initialStation,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameStationDialogWidget(
        index: index,
        planFor: planFor,
        apply: apply,
        preferredSurvey: preferredSurvey,
        initialStation: initialStation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return MPRenameNameDialogWidget<THStationIndexEntry>(
      resolveEntry: (String text) => text.trim().isEmpty
          ? null
          : THEquateAux.resolve(text, index, preferredSurvey: preferredSurvey),
      suggestionsFor: (String text) => THEquateAux.fieldSuggestions(
        text,
        index,
        preferredSurvey: preferredSurvey,
      ),
      initialEntry: initialStation,
      keyPrefix: 'MPRenameStationDialog',
      entryKey: 'Station',
      texts: (
        title: appLocalizations.renameStationDialogTitle,
        entryLabel: appLocalizations.renameStationStationLabel,
        unknownEntry: appLocalizations.renameStationUnknownStation,
        newNameLabel: appLocalizations.renameStationNewNameLabel,
        newNameHelper: appLocalizations.renameStationNewNameHelper,
        failed: appLocalizations.renameStationFailed,
      ),
      planFor: (THStationIndexEntry station, String newName) async {
        final THStationRenamePlan plan = await planFor(station, newName);
        final String? mergesWith = plan.mergesWith;

        return MPNameRenamePreview(
          textEdits: plan.textEdits,
          th2Edits: plan.th2Edits,
          canRename: plan.canRename,
          error: _errorOf(plan, appLocalizations),
          confirmation: (mergesWith == null)
              ? null
              : appLocalizations.renameStationMerges(mergesWith),
        );
      },
      apply: (THStationIndexEntry station, String newName) async {
        final THStationRenameResult result = await apply(station, newName);

        return (status: result.status, filePath: result.filePath);
      },
    );
  }

  static String? _errorOf(
    THStationRenamePlan plan,
    AppLocalizations appLocalizations,
  ) {
    final String file = p.basename(plan.problemFilePath ?? '');

    return switch (plan.problem) {
      null || THStationRenameProblem.empty => null,
      THStationRenameProblem.invalidName =>
        appLocalizations.renameStationInvalidName,
      THStationRenameProblem.sameName => appLocalizations.renameStationSameName,
      THStationRenameProblem.prefixMismatch =>
        appLocalizations.renameStationPrefixMismatch(file),
      THStationRenameProblem.noReferences =>
        appLocalizations.renameStationNoReferences,
      THStationRenameProblem.th2NotLoaded =>
        appLocalizations.renameStationTH2NotLoaded(file),
    };
  }
}
