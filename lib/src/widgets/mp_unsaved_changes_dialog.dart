// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether to save one file's unsaved changes before they would be
/// dropped. See `docs/plans/2026-12-07-unsaved-changes-guard.md`, 3.1.
///
/// _Save_ has the focus, so Enter saves; Escape cancels.
class MPUnsavedChangesDialog extends StatelessWidget {
  final MPUnsavedFile file;

  /// Whether to offer _Save all_, when other files are still to be asked
  /// about after this one.
  final bool offerSaveAll;

  const MPUnsavedChangesDialog({
    super.key,
    required this.file,
    required this.offerSaveAll,
  });

  /// Shows the dialog over [context] and returns the answer. Dismissing it
  /// without an answer, such as with Escape, cancels.
  static Future<MPUnsavedChangesDecision> show(
    BuildContext context,
    MPUnsavedFile file, {
    required bool offerSaveAll,
  }) async {
    final MPUnsavedChangesDecision? decision =
        await showDialog<MPUnsavedChangesDecision>(
          context: context,
          builder: (BuildContext dialogContext) =>
              MPUnsavedChangesDialog(file: file, offerSaveAll: offerSaveAll),
        );

    return decision ?? MPUnsavedChangesDecision.cancel;
  }

  /// The unsaved-changes guard's prompt in the app: the dialog, shown in the
  /// window of the file it asks about, through that window's navigator,
  /// since the guarded actions don't all have a `BuildContext`. Without a navigator nothing can be asked, so it cancels.
  static Future<MPUnsavedChangesDecision> prompt(
    MPUnsavedFile file, {
    required bool offerSaveAll,
  }) async {
    final BuildContext? context = MPLocator().mpGeneralController
        .navigatorKeyForFile(file.filename)
        .currentContext;

    if ((context == null) || !context.mounted) {
      MPLocator().mpLog.w(
        'No window to ask about the unsaved changes to ${file.filename}: '
        'the action is cancelled',
      );

      return MPUnsavedChangesDecision.cancel;
    }

    return show(context, file, offerSaveAll: offerSaveAll);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);

    void answer(MPUnsavedChangesDecision decision) {
      Navigator.of(context).pop(decision);
    }

    return MPDialogKeysWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      appLocalizations.unsavedChangesDialogTitle(
                        file.displayName,
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: mpButtonSpace),
                    Text(appLocalizations.unsavedChangesDialogMessage),
                  ],
                ),
              ),
              MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPUnsavedChangesDialogDontSave',
                      ),
                      label: appLocalizations.unsavedChangesDialogDontSave,
                      onPressed: () => answer(MPUnsavedChangesDecision.discard),
                      role: MPDialogButtonRole.discard,
                    ),
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPUnsavedChangesDialogCancel',
                      ),
                      label: appLocalizations.mpButtonCancel,
                      onPressed: () => answer(MPUnsavedChangesDecision.cancel),
                      role: MPDialogButtonRole.cancel,
                    ),
                    if (offerSaveAll)
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPUnsavedChangesDialogSaveAll',
                        ),
                        label: appLocalizations.unsavedChangesDialogSaveAll,
                        onPressed: () =>
                            answer(MPUnsavedChangesDecision.saveAll),
                        role: MPDialogButtonRole.other,
                        style: MPDialogButtonStyle.elevated,
                      ),
                    MPDialogButton(
                      key: const ValueKey<String>('MPUnsavedChangesDialogSave'),
                      label: appLocalizations.mpButtonSave,
                      onPressed: () => answer(MPUnsavedChangesDecision.save),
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
