// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_autosave_recovery_dialog.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The startup side of auto save recovery: finds the crashed sessions'
/// backups, asks what to do with them and does it. See
/// `docs/plans/2026-12-08-auto-save-backups.md`, step 5.4.
class MPAutosaveRecoveryAux {
  /// Offers the backups of crashed sessions, if any, and recovers or
  /// discards them all, as the user decides. Returns the project the
  /// recovery opened, or null. Call before the command line's files and
  /// project are opened.
  static Future<String?> runAtStartup(BuildContext context) async {
    final MPLocator locator = MPLocator();
    final List<MPAutosaveRecoverable> recoverables = await locator
        .mpAutosaveController
        .findRecoverable();

    if (recoverables.isEmpty) {
      return null;
    }

    final MPAutosaveRecoveryModel model = await MPAutosaveRecoveryModel.build(
      recoverables,
    );
    final MPAutosaveRecoverer recoverer = MPAutosaveRecoverer(
      autosaveController: locator.mpAutosaveController,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
    );

    if (model.isEmpty || !context.mounted) {
      await recoverer.release(model);

      return null;
    }

    final MPAutosaveRecoveryDecision? decision =
        await MPAutosaveRecoveryDialog.show(context, model);

    switch (decision) {
      case null:
        await recoverer.release(model);

        return null;
      case MPAutosaveRecoveryDecision.discard:
        await recoverer.discard(model);

        return null;
      case MPAutosaveRecoveryDecision.recover:
        break;
    }

    final MPAutosaveRecoveryResult result = await recoverer.recover(model);
    final AppLocalizations appLocalizations = locator.appLocalizations;

    if (result.writtenCopies.isNotEmpty && context.mounted) {
      await showMessage(
        context,
        appLocalizations.autosaveRecoveryCopiesWritten(
          result.writtenCopies.join('\n'),
        ),
      );
    }

    if (result.failed.isNotEmpty && context.mounted) {
      await showMessage(
        context,
        appLocalizations.autosaveRecoveryFailed(
          result.failed
              .map((MPAutosaveRecoveryRow row) => row.entry.displayName)
              .join('\n'),
        ),
      );
    }

    return result.openedProjectRootPath;
  }

  /// The command line's project [commandLineProject], canonical, when it
  /// isn't [recoveredProjectRootPath], the project the recovery opened: it
  /// isn't opened, and a message names it. Null when it is the same
  /// project, already open.
  static String? skippedCommandLineProject(
    String commandLineProject,
    String recoveredProjectRootPath,
  ) {
    final String canonicalPath = THProjectPathResolver.canonicalize(
      p.absolute(commandLineProject),
    );

    return (canonicalPath == recoveredProjectRootPath) ? null : canonicalPath;
  }

  /// A message with an OK button.
  static Future<void> showMessage(BuildContext context, String message) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          content: Text(message),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  key: const ValueKey<String>('MPAutosaveRecoveryMessageOK'),
                  label: MPLocator().appLocalizations.mpButtonOK,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
