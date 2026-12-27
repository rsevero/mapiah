// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

enum MPProjectUndoDecision { allFiles, onlyThisFile, cancel }

/// Asks whether to undo, or redo, a project command in all the files it
/// changed or only in one. See `docs/plans/2026-12-26-project-undo.md`,
/// decision 3.
///
/// Enter chooses all the files, and Escape cancels.
class MPProjectUndoDialog extends StatelessWidget {
  /// The command's name, as the interface shows it.
  final String commandName;

  final List<String> fileNames;

  final bool redo;

  const MPProjectUndoDialog({
    super.key,
    required this.commandName,
    required this.fileNames,
    required this.redo,
  });

  static Future<MPProjectUndoDecision> show(
    BuildContext context, {
    required String commandName,
    required List<String> fileNames,
    required bool redo,
  }) async {
    final MPProjectUndoDecision? decision =
        await showDialog<MPProjectUndoDecision>(
          context: context,
          builder: (BuildContext dialogContext) => MPProjectUndoDialog(
            commandName: commandName,
            fileNames: fileNames,
            redo: redo,
          ),
        );

    return decision ?? MPProjectUndoDecision.cancel;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);

    void answer(MPProjectUndoDecision decision) {
      Navigator.of(context).pop(decision);
    }

    return MPDialogKeysWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpProjectUndoDialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        redo
                            ? appLocalizations.projectRedoDialogTitle(
                                commandName,
                              )
                            : appLocalizations.projectUndoDialogTitle(
                                commandName,
                              ),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      Text(
                        appLocalizations.projectUndoDialogFiles(
                          fileNames.length,
                        ),
                      ),
                      for (final String fileName in fileNames) Text(fileName),
                    ],
                  ),
                ),
              ),
              MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      key: const ValueKey<String>('MPProjectUndoDialogCancel'),
                      label: appLocalizations.mpButtonCancel,
                      onPressed: () => answer(MPProjectUndoDecision.cancel),
                      role: MPDialogButtonRole.cancel,
                    ),
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPProjectUndoDialogOnlyHere',
                      ),
                      label: appLocalizations.projectUndoDialogOnlyHere,
                      onPressed: () =>
                          answer(MPProjectUndoDecision.onlyThisFile),
                      role: MPDialogButtonRole.other,
                    ),
                    MPDialogButton(
                      key: const ValueKey<String>('MPProjectUndoDialogAll'),
                      label: redo
                          ? appLocalizations.projectRedoDialogAll(
                              fileNames.length,
                            )
                          : appLocalizations.projectUndoDialogAll(
                              fileNames.length,
                            ),
                      onPressed: () => answer(MPProjectUndoDecision.allFiles),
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
    );
  }
}
