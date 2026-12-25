// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_rename_name_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What renaming the scrap to the ID given changes.
typedef MPScrapRenamePlanner = Future<THScrapRenamePlan> Function(
  THScrapEntry scrap,
  String newID,
);

/// Renames the scrap to the ID given.
typedef MPScrapRenameApplier = Future<THScrapRenameResult> Function(
  THScrapEntry scrap,
  String newID,
);

/// Asks for a scrap and its new ID, lists every change the rename makes in
/// the project's files, and renames it. Closes with true when renamed. See
/// `docs/plans/2026-12-25-rename-scrap.md`, step 8.
class MPRenameScrapDialogWidget extends StatelessWidget {
  /// The project's scraps, which the scrap field suggests, in order.
  final List<THScrapEntry> scraps;

  /// The scrap the dialog starts with, as when opened from a scrap row.
  final THScrapEntry? initialScrap;

  final MPScrapRenamePlanner planFor;

  final MPScrapRenameApplier apply;

  const MPRenameScrapDialogWidget({
    super.key,
    required this.scraps,
    required this.planFor,
    required this.apply,
    this.initialScrap,
  });

  /// Shows the dialog over [context]; true when the scrap was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required List<THScrapEntry> scraps,
    required MPScrapRenamePlanner planFor,
    required MPScrapRenameApplier apply,
    THScrapEntry? initialScrap,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameScrapDialogWidget(
        scraps: scraps,
        planFor: planFor,
        apply: apply,
        initialScrap: initialScrap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return MPRenameNameDialogWidget<THScrapEntry>(
      resolveEntry: (String text) =>
          MPRenameNameDialogWidget.resolve(text, scraps),
      suggestionsFor: (String text) =>
          MPRenameNameDialogWidget.suggestions(text, scraps),
      initialEntry: initialScrap,
      keyPrefix: 'MPRenameScrapDialog',
      entryKey: 'Scrap',
      texts: (
        title: appLocalizations.renameScrapDialogTitle,
        entryLabel: appLocalizations.renameScrapScrapLabel,
        unknownEntry: appLocalizations.renameScrapUnknownScrap,
        newNameLabel: appLocalizations.renameScrapNewIDLabel,
        newNameHelper: appLocalizations.renameScrapNewIDHelper,
        failed: appLocalizations.renameScrapFailed,
      ),
      planFor: (THScrapEntry scrap, String newID) async {
        final THScrapRenamePlan plan = await planFor(scrap, newID);

        return MPNameRenamePreview(
          textEdits: plan.textEdits,
          th2Edits: plan.th2Edits,
          canRename: plan.canRename,
          error: _errorOf(plan, appLocalizations),
          warning: plan.removesEndscrapID
              ? appLocalizations.renameScrapEndscrapWarning
              : null,
        );
      },
      apply: (THScrapEntry scrap, String newID) async {
        final THScrapRenameResult result = await apply(scrap, newID);

        return (status: result.status, filePath: result.filePath);
      },
    );
  }

  static String? _errorOf(
    THScrapRenamePlan plan,
    AppLocalizations appLocalizations,
  ) {
    final THObjectWithID? taken = plan.objectWithID;

    return switch (plan.problem) {
      null || THScrapRenameProblem.empty => null,
      THScrapRenameProblem.invalidID => appLocalizations.renameScrapInvalidID,
      THScrapRenameProblem.sameID => appLocalizations.renameScrapSameID,
      THScrapRenameProblem.idTaken => appLocalizations.renameScrapIDTaken(
        taken?.kind.name ?? '',
        (taken == null)
            ? ''
            : MPRenameNameDialogWidget.placeOf(
                taken.filePath,
                taken.lineNumber,
              ),
      ),
      THScrapRenameProblem.noReferences =>
        appLocalizations.renameScrapNoReferences,
      THScrapRenameProblem.th2NotLoaded =>
        appLocalizations.renameStationTH2NotLoaded(
          p.basename(plan.filePath ?? ''),
        ),
    };
  }
}
