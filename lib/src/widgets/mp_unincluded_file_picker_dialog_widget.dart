// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Lists every file the project doesn't read, with a filter, to pick one to
/// include: the _More…_ entry of an _Include existing file_ submenu. Closes
/// with the picked file's path, or null. See
/// `docs/plans/2026-12-13-unincluded-project-files.md`, decision 7.
class MPUnincludedFilePickerDialogWidget extends StatefulWidget {
  /// The canonical paths to list.
  final List<String> paths;

  /// The project folder the paths are shown relative to.
  final String projectFolder;

  const MPUnincludedFilePickerDialogWidget({
    super.key,
    required this.paths,
    required this.projectFolder,
  });

  static Future<String?> show(
    BuildContext context, {
    required List<String> paths,
    required String projectFolder,
  }) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) =>
          MPUnincludedFilePickerDialogWidget(
            paths: paths,
            projectFolder: projectFolder,
          ),
    );
  }

  @override
  State<MPUnincludedFilePickerDialogWidget> createState() =>
      _MPUnincludedFilePickerDialogWidgetState();
}

class _MPUnincludedFilePickerDialogWidgetState
    extends State<MPUnincludedFilePickerDialogWidget> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String filter = _filter.toLowerCase();
    final List<String> shown = widget.paths
        .where(
          (String path) => THProjectUnincludedFilesAux.relativeLabel(
            widget.projectFolder,
            path,
          ).toLowerCase().contains(filter),
        )
        .toList();

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpProjectUnincludedPickerWidth,
          height: mpProjectUnincludedPickerHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      appLocalizations.projectTreeIncludeExistingPickerTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: mpButtonSpace),
                    TextField(
                      key: const ValueKey<String>(
                        'MPUnincludedFilePickerFilter',
                      ),
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: appLocalizations
                            .projectTreeIncludeExistingPickerFilterHint,
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (String value) =>
                          setState(() => _filter = value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (BuildContext context, int index) {
                    final String path = shown[index];

                    return ListTile(
                      key: ValueKey<String>('MPUnincludedFilePicker|$path'),
                      dense: true,
                      title: Text(
                        THProjectUnincludedFilesAux.relativeLabel(
                          widget.projectFolder,
                          path,
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(path),
                    );
                  },
                ),
              ),
              MPDialogBottomWidget(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey<String>('MPUnincludedFilePickerCancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(appLocalizations.mpButtonCancel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
