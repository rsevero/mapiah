// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Asks whether to load a file the IDE changed on disk, dropping its unsaved
/// changes in Mapiah, or to keep them. Styled as the unsaved-changes
/// question. See `docs/plans/2026-12-10-ide-bridge.md`.
///
/// _Keep my changes_ has the focus, so Enter keeps them; Escape keeps them
/// too.
class MPIDEBridgeReloadDialog extends StatelessWidget {
  final String filename;
  final String peerName;

  const MPIDEBridgeReloadDialog({
    super.key,
    required this.filename,
    required this.peerName,
  });

  /// The IDE bridge's reload question in the app, shown in the window of
  /// the file it asks about, through that window's navigator. True loads
  /// the file from disk. Without a navigator nothing can be asked, so the
  /// changes are kept.
  static Future<bool> prompt({
    required String filename,
    required String peerName,
  }) async {
    final BuildContext? context = MPLocator().mpGeneralController
        .navigatorKeyForFile(filename)
        .currentContext;

    if ((context == null) || !context.mounted) {
      MPLocator().mpLog.w(
        'IDE bridge: no window to ask about reloading $filename: its '
        'unsaved changes are kept',
      );

      return false;
    }

    final bool? loadsFromDisk = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) =>
          MPIDEBridgeReloadDialog(filename: filename, peerName: peerName),
    );

    return loadsFromDisk ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);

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
                      appLocalizations.ideBridgeReloadDialogTitle(
                        p.basenameWithoutExtension(filename),
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: mpButtonSpace),
                    Text(
                      appLocalizations.ideBridgeReloadDialogMessage(peerName),
                    ),
                  ],
                ),
              ),
              MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPIDEBridgeReloadDialogLoadFromDisk',
                      ),
                      label: appLocalizations.ideBridgeReloadDialogLoadFromDisk,
                      onPressed: () => Navigator.of(context).pop(true),
                      role: MPDialogButtonRole.discard,
                    ),
                    MPDialogButton(
                      key: const ValueKey<String>(
                        'MPIDEBridgeReloadDialogKeepMine',
                      ),
                      label: appLocalizations.ideBridgeReloadDialogKeepMine,
                      onPressed: () => Navigator.of(context).pop(false),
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
