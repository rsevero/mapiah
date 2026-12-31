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

  /// The names between which the command's file is renamed, for one that
  /// renamed a file: it can't be undone in only one file.
  final ({String from, String to})? fileRename;

  /// Whether it can be done only in the file where it was asked for. For a
  /// rename asked for in the renamed file, that undoes, or redoes, the file's
  /// next change instead.
  final bool canChooseOnlyHere;

  final bool redo;

  const MPProjectUndoDialog({
    super.key,
    required this.commandName,
    required this.fileNames,
    this.fileRename,
    required this.canChooseOnlyHere,
    required this.redo,
  });

  static Future<MPProjectUndoDecision> show(
    BuildContext context, {
    required String commandName,
    required List<String> fileNames,
    ({String from, String to})? fileRename,
    required bool canChooseOnlyHere,
    required bool redo,
  }) async {
    final MPProjectUndoDecision? decision =
        await showDialog<MPProjectUndoDecision>(
          context: context,
          builder: (BuildContext dialogContext) => MPProjectUndoDialog(
            commandName: commandName,
            fileNames: fileNames,
            fileRename: fileRename,
            canChooseOnlyHere: canChooseOnlyHere,
            redo: redo,
          ),
        );

    return decision ?? MPProjectUndoDecision.cancel;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final ({String from, String to})? fileRename = this.fileRename;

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
                      Text(switch ((redo, fileRename != null)) {
                        (true, true) =>
                          appLocalizations.projectRedoRenameFileDialogTitle(
                            commandName,
                          ),
                        (true, false) =>
                          appLocalizations.projectRedoDialogTitle(commandName),
                        (false, true) =>
                          appLocalizations.projectUndoRenameFileDialogTitle(
                            commandName,
                          ),
                        (false, false) =>
                          appLocalizations.projectUndoDialogTitle(commandName),
                      }, style: theme.textTheme.titleMedium),
                      const SizedBox(height: mpButtonSpace),
                      if (fileRename != null) ...<Widget>[
                        Text(
                          appLocalizations.projectUndoDialogFileRename(
                            fileRename.from,
                            fileRename.to,
                          ),
                        ),
                        const SizedBox(height: mpButtonSpace),
                      ],
                      if (fileNames.isNotEmpty)
                        Text(
                          (fileRename != null)
                              ? appLocalizations.projectUndoDialogUnsavedFiles
                              : appLocalizations.projectUndoDialogFiles(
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
                    if (canChooseOnlyHere)
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPProjectUndoDialogOnlyHere',
                        ),
                        label: (fileRename == null)
                            ? appLocalizations.projectUndoDialogOnlyHere
                            : redo
                            ? appLocalizations.projectRedoDialogNextChange
                            : appLocalizations.projectUndoDialogPreviousChange,
                        onPressed: () =>
                            answer(MPProjectUndoDecision.onlyThisFile),
                        role: MPDialogButtonRole.other,
                      ),
                    MPDialogButton(
                      key: const ValueKey<String>('MPProjectUndoDialogAll'),
                      label: switch ((redo, fileRename != null)) {
                        (true, true) =>
                          appLocalizations.projectRedoRenameFileDialogButton,
                        (true, false) => appLocalizations.projectRedoDialogAll(
                          fileNames.length,
                        ),
                        (false, true) =>
                          appLocalizations.projectUndoRenameFileDialogButton,
                        (false, false) => appLocalizations.projectUndoDialogAll(
                          fileNames.length,
                        ),
                      },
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
