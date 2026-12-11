// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The drawing area's content while the project tree row of a missing file
/// is selected: there is nothing to draw, so it tells that the file doesn't
/// exist and, unless it is the project root, on which line of which file it
/// is named. Goes in a [Stack] with [StackFit.expand] over the open tabs,
/// which it covers without disposing them; selecting another row or a tab
/// uncovers them.
class THMissingFileViewWidget extends StatelessWidget {
  const THMissingFileViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final THMissingFileNode? missingNode =
            mpLocator.thProjectTreeUIController.visibleMissingFileNotice;

        if (missingNode == null) {
          return const SizedBox.shrink();
        }

        return _buildView(context, missingNode);
      },
    );
  }

  Widget _buildView(BuildContext context, THMissingFileNode missingNode) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final String message = (missingNode.parent == null)
        ? appLocalizations.thProjectTreeMissingRootMessage(
            missingNode.absolutePath,
          )
        : appLocalizations.thProjectTreeMissingFileMessage(
            missingNode.absolutePath,
            p.basename(missingNode.sourceFilePath),
            missingNode.lineNumber,
          );

    return ColoredBox(
      key: const ValueKey('THMissingFileView'),
      color: colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(mpMissingFileViewPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.error_outline,
                size: mpMissingFileViewIconSize,
                color: colorScheme.error,
              ),
              const SizedBox(height: mpMissingFileViewPadding),
              SelectableText(message, textAlign: TextAlign.center),
              if ((missingNode.parent != null) &&
                  (MPNewProjectFileAux.typeOfPath(missingNode.absolutePath) !=
                      null)) ...<Widget>[
                const SizedBox(height: mpMissingFileViewPadding),
                Text(
                  appLocalizations.thProjectTreeMissingFileCreateHint,
                  key: const ValueKey('THMissingFileViewCreateHint'),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
