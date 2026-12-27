// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:intl/intl.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// How the recovery dialog was answered: one decision for every listed
/// backup.
enum MPAutosaveRecoveryDecision {
  /// Bring back all the listed files' unsaved work.
  recover,

  /// Delete all the listed backups (confirmed).
  discard,
}

/// The _Recover unsaved work_ dialog shown at startup after a crash: the
/// backed-up files of one crashed project and of the files outside any
/// project, and one decision for all of them, _Recover_ or _Discard_. See
/// `docs/plans/2026-12-08-auto-save-backups.md`, decisions 7 and 11.
class MPAutosaveRecoveryDialog extends StatelessWidget {
  final MPAutosaveRecoveryModel model;

  const MPAutosaveRecoveryDialog({super.key, required this.model});

  /// Shows the dialog and returns the answer. The user can't dismiss it
  /// without one; null only when its route is removed from outside.
  static Future<MPAutosaveRecoveryDecision?> show(
    BuildContext context,
    MPAutosaveRecoveryModel model,
  ) {
    return showDialog<MPAutosaveRecoveryDecision>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) =>
          MPAutosaveRecoveryDialog(model: model),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(appLocalizations.autosaveRecoveryDiscardConfirmTitle),
          content: Text(appLocalizations.autosaveRecoveryDiscardConfirmMessage),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  key: const ValueKey<String>(
                    'MPAutosaveRecoveryDiscardCancel',
                  ),
                  label: appLocalizations.mpButtonCancel,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  role: MPDialogButtonRole.cancel,
                  isDefault: true,
                ),
                MPDialogButton(
                  key: const ValueKey<String>(
                    'MPAutosaveRecoveryDiscardConfirm',
                  ),
                  label: appLocalizations.autosaveRecoveryDiscard,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if ((isConfirmed ?? false) && context.mounted) {
      Navigator.of(context).pop(MPAutosaveRecoveryDecision.discard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String? root = model.projectRootPath;

    return PopScope(
      canPop: false,
      child: MPDialogKeysWidget(
        child: AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: mpAutosaveRecoveryDialogWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        appLocalizations.autosaveRecoveryDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      Text(appLocalizations.autosaveRecoveryDialogMessage),
                      if (model.otherProjectCount > 0) ...<Widget>[
                        const SizedBox(height: mpButtonSpace),
                        Text(
                          appLocalizations.autosaveRecoveryOtherProjects,
                          key: const ValueKey<String>(
                            'MPAutosaveRecoveryOtherProjects',
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (root != null) ...<Widget>[
                          _buildHeading(
                            context,
                            appLocalizations.autosaveRecoveryProject(root),
                          ),
                          if (!model.isProjectAvailable)
                            Text(
                              appLocalizations.autosaveRecoveryProjectMissing,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          for (final MPAutosaveRecoveryRow row
                              in model.projectRows)
                            _buildRow(context, row),
                        ],
                        if (model.outsideRows.isNotEmpty) ...<Widget>[
                          _buildHeading(
                            context,
                            appLocalizations.autosaveRecoveryOutsideProject,
                          ),
                          for (final MPAutosaveRecoveryRow row
                              in model.outsideRows)
                            _buildRow(context, row),
                        ],
                      ],
                    ),
                  ),
                ),
                MPDialogBottomWidget(
                  child: MPDialogButtonsWidget(
                    buttons: <MPDialogButton>[
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPAutosaveRecoveryDiscard',
                        ),
                        label: appLocalizations.autosaveRecoveryDiscard,
                        onPressed: () => _confirmDiscard(context),
                        role: MPDialogButtonRole.discard,
                      ),
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPAutosaveRecoveryRecover',
                        ),
                        label: appLocalizations.autosaveRecoveryRecover,
                        onPressed: () =>
                            Navigator.of(context)
                                .pop(MPAutosaveRecoveryDecision.recover),
                        role: MPDialogButtonRole.main,
                        style: MPDialogButtonStyle.elevated,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeading(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: mpButtonSpace),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }

  Widget _buildRow(BuildContext context, MPAutosaveRecoveryRow row) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String originalPath = row.entry.originalPath;
    final String backupTime = DateFormat.yMd(appLocalizations.localeName)
        .add_Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(row.entry.backupTimeMS));
    final String? warning = switch (row.originalState) {
      MPAutosaveOriginalState.changed =>
        appLocalizations.autosaveRecoveryOriginalChanged,
      MPAutosaveOriginalState.missing =>
        appLocalizations.autosaveRecoveryOriginalMissing,
      _ => null,
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(row.entry.displayName),
      subtitle: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            originalPath.isEmpty
                ? appLocalizations.autosaveRecoveryNewFile
                : p.dirname(originalPath),
          ),
          Text(appLocalizations.autosaveRecoveryBackupTime(backupTime)),
          if (warning != null)
            Text(warning, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
    );
  }
}
