// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Lists every file the project doesn't read, with a filter and a checkbox
/// each, to pick the ones to include: the last entry of an _Include
/// existing file_ submenu. Closes with the checked files' paths, in list
/// order, or null. See
/// `docs/plans/2026-12-13-unincluded-project-files.md`, decision 7, and
/// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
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

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> paths,
    required String projectFolder,
  }) {
    return showDialog<List<String>>(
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

  final Set<String> _checked = <String>{};

  /// The checked files, in list order, shown or not.
  List<String> get _picked => widget.paths.where(_checked.contains).toList();

  void _include() {
    if (_checked.isEmpty) {
      return;
    }

    Navigator.of(context).pop(_picked);
  }

  void _toggle(String path) {
    setState(() {
      if (!_checked.remove(path)) {
        _checked.add(path);
      }
    });
  }

  /// Checks every shown file, or unchecks them when all are checked.
  void _toggleAllShown(List<String> shown) {
    setState(() {
      if (shown.every(_checked.contains)) {
        _checked.removeAll(shown);
      } else {
        _checked.addAll(shown);
      }
    });
  }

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
    final int shownChecked = shown.where(_checked.contains).length;
    final bool? allShownChecked = (shownChecked == 0)
        ? false
        : ((shownChecked == shown.length) ? true : null);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: MPDialogKeysWidget(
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
                      Row(
                        children: <Widget>[
                          Tooltip(
                            message: appLocalizations
                                .projectTreeIncludeExistingPickerSelectAll,
                            child: Checkbox(
                              key: const ValueKey<String>(
                                'MPUnincludedFilePickerSelectAll',
                              ),
                              tristate: true,
                              value: allShownChecked,
                              onChanged: shown.isEmpty
                                  ? null
                                  : (bool? _) => _toggleAllShown(shown),
                            ),
                          ),
                          Expanded(
                            child: TextField(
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
                              onSubmitted: (String _) => _include(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String path = shown[index];

                      return CheckboxListTile(
                        key: ValueKey<String>('MPUnincludedFilePicker|$path'),
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _checked.contains(path),
                        title: Text(
                          THProjectUnincludedFilesAux.relativeLabel(
                            widget.projectFolder,
                            path,
                          ),
                        ),
                        onChanged: (bool? _) => _toggle(path),
                      );
                    },
                  ),
                ),
                MPDialogBottomWidget(
                  child: MPDialogButtonsWidget(
                    buttons: <MPDialogButton>[
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPUnincludedFilePickerCancel',
                        ),
                        label: appLocalizations.mpButtonCancel,
                        onPressed: () => Navigator.of(context).pop(),
                        role: MPDialogButtonRole.cancel,
                      ),
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPUnincludedFilePickerInclude',
                        ),
                        label: appLocalizations
                            .projectTreeIncludeExistingPickerInclude(
                              _checked.length,
                            ),
                        onPressed: _checked.isEmpty ? null : _include,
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
      ),
    );
  }
}
