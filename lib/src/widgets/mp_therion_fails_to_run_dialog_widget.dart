// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Tells that the Therion executable Mapiah found stops with an error when
/// started, and shows Therion's own message, such as a missing shared
/// library. Shown in place of the "No Therion found" help dialog then.
class MPTherionFailsToRunDialogWidget extends StatelessWidget {
  final MPTherionRunFailure failure;
  final VoidCallback onPressedClose;

  const MPTherionFailsToRunDialogWidget({
    super.key,
    required this.failure,
    required this.onPressedClose,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final ThemeData theme = Theme.of(context);
    final double maxDialogWidth =
        MediaQuery.sizeOf(context).width -
        (mpOverlayWindowOutsidePadding * 2) -
        (mpOverlayWindowPadding * 2);
    final double dialogWidth = math.max(
      mpOverlayWindowMinWidth,
      math.min(maxDialogWidth, mpCompactHelpDialogMaxWidth),
    );
    final bool hasOutput = failure.output.isNotEmpty;

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              onPressedClose();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: SizedBox(
            width: dialogWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Text(
                    appLocalizations.mpTherionFailsToRun,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          appLocalizations.mpTherionFailsToRunMessage(
                            failure.executable,
                            failure.exitCode,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DecoratedBox(
                          key: const ValueKey<String>(
                            'MPTherionFailsToRunOutput',
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              mpOverlayWindowBlockCornerRadius / 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              mpOverlayWindowBlockPadding,
                            ),
                            child: SelectableText(
                              hasOutput
                                  ? failure.output
                                  : appLocalizations
                                        .mpTherionFailsToRunNoOutput,
                              style: hasOutput
                                  ? const TextStyle(
                                      fontFamily: mpMonospaceFontFamily,
                                      fontFamilyFallback:
                                          mpMonospaceFontFamilyFallback,
                                    )
                                  : const TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(appLocalizations.mpTherionFailsToRunAdvice),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                MPDialogBottomWidget(
                  child: MPDialogButtonsWidget(
                    autofocusDefault: false,
                    buttons: <MPDialogButton>[
                      MPDialogButton(
                        label: appLocalizations.buttonClose,
                        onPressed: onPressedClose,
                        role: MPDialogButtonRole.main,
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
}
