// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The answer to [MPOpenAnotherProjectDialog].
enum MPOpenAnotherProjectDecision { replace, newWindow, cancel }

/// Asks what to do with a project file the operating system sent while
/// another project is open: replace the open project, open it in a new
/// Mapiah window, or nothing. See
/// `docs/plans/2026-12-13-file-associations.md`, decision 15.
///
/// _Replace the open project_ has the focus, so Enter replaces; Escape
/// cancels.
class MPOpenAnotherProjectDialog extends StatelessWidget {
  final String openProjectName;
  final String newProjectName;

  /// Whether to offer _Open in a new Mapiah window_: not on macOS
  /// (decision 16).
  final bool offerNewWindow;

  const MPOpenAnotherProjectDialog({
    super.key,
    required this.openProjectName,
    required this.newProjectName,
    required this.offerNewWindow,
  });

  /// Shows the dialog over [context] and returns the answer. Dismissing it
  /// without an answer, such as with Escape, cancels.
  static Future<MPOpenAnotherProjectDecision> show(
    BuildContext context, {
    required String openProjectName,
    required String newProjectName,
    required bool offerNewWindow,
  }) async {
    final MPOpenAnotherProjectDecision? decision =
        await showDialog<MPOpenAnotherProjectDecision>(
          context: context,
          builder: (BuildContext dialogContext) => MPOpenAnotherProjectDialog(
            openProjectName: openProjectName,
            newProjectName: newProjectName,
            offerNewWindow: offerNewWindow,
          ),
        );

    return decision ?? MPOpenAnotherProjectDecision.cancel;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);

    void answer(MPOpenAnotherProjectDecision decision) {
      Navigator.of(context).pop(decision);
    }

    return MPDialogKeysWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpOpenAnotherProjectDialogWidth,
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
                      appLocalizations.openAnotherProjectDialogTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: mpButtonSpace),
                    Text(
                      appLocalizations.openAnotherProjectDialogMessage(
                        openProjectName,
                        newProjectName,
                      ),
                    ),
                  ],
                ),
              ),
              MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPOpenAnotherProjectDialogCancel',
                      ),
                      label: appLocalizations.mpButtonCancel,
                      onPressed: () =>
                          answer(MPOpenAnotherProjectDecision.cancel),
                      role: MPDialogButtonRole.cancel,
                    ),
                    if (offerNewWindow)
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPOpenAnotherProjectDialogNewWindow',
                        ),
                        label:
                            appLocalizations.openAnotherProjectDialogNewWindow,
                        onPressed: () =>
                            answer(MPOpenAnotherProjectDecision.newWindow),
                        role: MPDialogButtonRole.other,
                        style: MPDialogButtonStyle.elevated,
                      ),
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPOpenAnotherProjectDialogReplace',
                      ),
                      label: appLocalizations.openAnotherProjectDialogReplace,
                      onPressed: () =>
                          answer(MPOpenAnotherProjectDecision.replace),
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
