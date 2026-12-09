// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:intl/intl.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// How the recovery dialog was answered.
enum MPAutosaveRecoveryDecision {
  /// Recover, keep and discard each backup as its row says.
  apply,

  /// Delete every backup (confirmed).
  discardAll,

  /// Keep every backup for the next start.
  later,
}

/// The _Recover unsaved work_ dialog shown at startup after a crash: one
/// row per backed-up file, grouped by project, each with what to do with
/// it. See `docs/plans/2026-12-08-auto-save-backups.md`, decisions 7 and 11.
class MPAutosaveRecoveryDialog extends StatefulWidget {
  final MPAutosaveRecoveryModel model;

  /// _Save a copy as…_: returns whether the copy was saved, and with it
  /// the backup deleted.
  final Future<bool> Function(MPAutosaveRecoveryRow row) onSaveCopy;

  const MPAutosaveRecoveryDialog({
    super.key,
    required this.model,
    required this.onSaveCopy,
  });

  /// Shows the dialog and returns the answer. Escape decides later.
  static Future<MPAutosaveRecoveryDecision> show(
    BuildContext context,
    MPAutosaveRecoveryModel model, {
    required Future<bool> Function(MPAutosaveRecoveryRow row) onSaveCopy,
  }) async {
    final MPAutosaveRecoveryDecision? decision =
        await showDialog<MPAutosaveRecoveryDecision>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) =>
              MPAutosaveRecoveryDialog(model: model, onSaveCopy: onSaveCopy),
        );

    return decision ?? MPAutosaveRecoveryDecision.later;
  }

  @override
  State<MPAutosaveRecoveryDialog> createState() =>
      _MPAutosaveRecoveryDialogState();
}

class _MPAutosaveRecoveryDialogState extends State<MPAutosaveRecoveryDialog> {
  MPAutosaveRecoveryModel get _model => widget.model;

  void _answer(MPAutosaveRecoveryDecision decision) {
    Navigator.of(context).pop(decision);
  }

  Future<void> _confirmDiscardAll() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(appLocalizations.autosaveRecoveryDiscardAllConfirmTitle),
        content: Text(
          appLocalizations.autosaveRecoveryDiscardAllConfirmMessage,
        ),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('MPAutosaveRecoveryDiscardAllCancel'),
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(appLocalizations.mpButtonCancel),
          ),
          TextButton(
            key: const ValueKey<String>('MPAutosaveRecoveryDiscardAllConfirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(appLocalizations.autosaveRecoveryDiscardAll),
          ),
        ],
      ),
    );

    if ((isConfirmed ?? false) && mounted) {
      _answer(MPAutosaveRecoveryDecision.discardAll);
    }
  }

  Future<void> _saveCopy(MPAutosaveRecoveryRow row) async {
    if (!await widget.onSaveCopy(row) || !mounted) {
      return;
    }

    setState(() => _model.remove(row));

    if (_model.isEmpty) {
      _answer(MPAutosaveRecoveryDecision.later);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final List<MPAutosaveRecoveryRow> allRows = _model.rows;

    return AlertDialog(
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
                  if (_model.hasSeveralProjects) ...<Widget>[
                    const SizedBox(height: mpButtonSpace),
                    Text(
                      appLocalizations.autosaveRecoveryOneProjectNote,
                      key: const ValueKey<String>(
                        'MPAutosaveRecoveryOneProjectNote',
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
                    for (final MPAutosaveRecoveryGroup group in _model.groups)
                      _buildGroup(context, group, allRows),
                  ],
                ),
              ),
            ),
            MPDialogBottomWidget(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: mpButtonSpace,
                runSpacing: mpButtonSpace,
                children: <Widget>[
                  TextButton(
                    key: const ValueKey<String>('MPAutosaveRecoveryLater'),
                    onPressed: () => _answer(MPAutosaveRecoveryDecision.later),
                    child: Text(appLocalizations.autosaveRecoveryDecideLater),
                  ),
                  TextButton(
                    key: const ValueKey<String>('MPAutosaveRecoveryDiscardAll'),
                    onPressed: _confirmDiscardAll,
                    child: Text(appLocalizations.autosaveRecoveryDiscardAll),
                  ),
                  ElevatedButton(
                    key: const ValueKey<String>('MPAutosaveRecoveryApply'),
                    autofocus: true,
                    onPressed: () => _answer(MPAutosaveRecoveryDecision.apply),
                    child: Text(appLocalizations.autosaveRecoveryApply),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    MPAutosaveRecoveryGroup group,
    List<MPAutosaveRecoveryRow> allRows,
  ) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String? root = group.projectRootPath;

    return Padding(
      padding: const EdgeInsets.only(top: mpButtonSpace),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            (root == null)
                ? appLocalizations.autosaveRecoveryOutsideProject
                : appLocalizations.autosaveRecoveryProject(root),
            style: theme.textTheme.titleSmall,
          ),
          if ((root != null) && !group.isProjectAvailable)
            Text(
              appLocalizations.autosaveRecoveryProjectMissing,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          for (final MPAutosaveRecoveryRow row in group.rows)
            _buildRow(context, row, allRows.indexOf(row)),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, MPAutosaveRecoveryRow row, int index) {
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
      key: ValueKey<String>('MPAutosaveRecoveryRow|$index'),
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DropdownButton<MPAutosaveRowAction>(
            key: ValueKey<String>('MPAutosaveRecoveryAction|$index'),
            value: row.action,
            onChanged: (MPAutosaveRowAction? action) {
              if (action != null) {
                setState(() => _model.setAction(row, action));
              }
            },
            items: <DropdownMenuItem<MPAutosaveRowAction>>[
              if (row.canRecover)
                DropdownMenuItem<MPAutosaveRowAction>(
                  value: MPAutosaveRowAction.recover,
                  child: Text(appLocalizations.autosaveRecoveryActionRecover),
                ),
              DropdownMenuItem<MPAutosaveRowAction>(
                value: MPAutosaveRowAction.keep,
                child: Text(appLocalizations.autosaveRecoveryActionKeep),
              ),
              DropdownMenuItem<MPAutosaveRowAction>(
                value: MPAutosaveRowAction.discard,
                child: Text(appLocalizations.autosaveRecoveryActionDiscard),
              ),
            ],
          ),
          IconButton(
            key: ValueKey<String>('MPAutosaveRecoverySaveCopy|$index'),
            tooltip: appLocalizations.autosaveRecoverySaveCopy,
            icon: const Icon(Icons.save_as_outlined),
            onPressed: () => _saveCopy(row),
          ),
        ],
      ),
    );
  }
}
