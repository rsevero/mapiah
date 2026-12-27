// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Lists the `join` lines of the project, or of one of its surveys: those of
/// `.th` files to edit or remove each, then those of `.th2` files, read-only.
/// See `docs/plans/2026-12-22-join-command.md`, phases 5 and 6.
class MPJoinsDialogWidget extends StatefulWidget {
  /// The name of the survey whose lines are listed; null for the project.
  final String? surveyName;

  /// The lines of `.th` files as they are now: asked again after each change.
  final List<THWrittenJoin> Function() joins;

  /// The lines of `.th2` files, whose files may have to be loaded, with the
  /// files that couldn't be read.
  final Future<({List<THWrittenJoin> joins, List<String> unreadablePaths})>
  Function()
  loadTH2Joins;

  /// Lets the user edit the given line.
  final Future<void> Function(BuildContext context, THWrittenJoin written)
  onEdit;

  /// Removes the given line; false when its file no longer has it.
  final Future<bool> Function(THWrittenJoin written) onRemove;

  /// Shows the given line in its file, once the dialog closed.
  final void Function(THWrittenJoin written) onShow;

  const MPJoinsDialogWidget({
    super.key,
    required this.surveyName,
    required this.joins,
    required this.loadTH2Joins,
    required this.onEdit,
    required this.onRemove,
    required this.onShow,
  });

  @override
  State<MPJoinsDialogWidget> createState() => _MPJoinsDialogWidgetState();
}

class _MPJoinsDialogWidgetState extends State<MPJoinsDialogWidget> {
  bool _isBusy = false;

  /// What the last action did, or why it failed.
  String? _message;

  bool _isError = false;

  /// The lines of `.th2` files; null while they are loading.
  List<THWrittenJoin>? _th2Joins;

  List<String> _unreadablePaths = const <String>[];

  @override
  void initState() {
    super.initState();
    unawaited(_loadTH2Joins());
  }

  Future<void> _loadTH2Joins() async {
    final ({List<THWrittenJoin> joins, List<String> unreadablePaths}) loaded =
        await widget.loadTH2Joins();

    if (mounted) {
      setState(() {
        _th2Joins = loaded.joins;
        _unreadablePaths = loaded.unreadablePaths;
      });
    }
  }

  Future<void> _edit(THWrittenJoin written) async {
    setState(() => _message = null);
    await widget.onEdit(context, written);

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _remove(THWrittenJoin written) async {
    if (_isBusy) {
      return;
    }

    setState(() => _isBusy = true);

    final bool isRemoved = await widget.onRemove(written);

    if (!mounted) {
      return;
    }

    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    setState(() {
      _isBusy = false;
      _isError = !isRemoved;
      _message = isRemoved
          ? appLocalizations.joinsRemoved(p.basename(written.filePath))
          : appLocalizations.joinsRemoveFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final List<THWrittenJoin>? th2Joins = _th2Joins;
    final List<THWrittenJoin> joins = <THWrittenJoin>[
      ...widget.joins(),
      ...?th2Joins,
    ];
    final String? surveyName = widget.surveyName;
    final String? message = _message;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: MPDialogKeysWidget(
          child: AlertDialog(
            contentPadding: EdgeInsets.zero,
            content: SizedBox(
              width: mpJoinsDialogWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      24,
                      24,
                      mpButtonSpace,
                    ),
                    child: Text(
                      (surveyName == null)
                          ? appLocalizations.joinsDialogTitle
                          : appLocalizations.joinsDialogTitleSurvey(surveyName),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Flexible(
                    child: joins.isEmpty && (th2Joins != null)
                        ? Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              appLocalizations.joinsNone,
                              key: const ValueKey<String>('MPJoinsDialogNone'),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: joins.length,
                            itemBuilder: (BuildContext context, int index) =>
                                _buildJoin(
                                  appLocalizations,
                                  joins[index],
                                  index,
                                ),
                          ),
                  ),
                  if (th2Joins == null)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, mpButtonSpace, 24, 0),
                      child: LinearProgressIndicator(
                        key: ValueKey<String>('MPJoinsDialogLoading'),
                      ),
                    ),
                  if (_unreadablePaths.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        24,
                        mpButtonSpace,
                        24,
                        0,
                      ),
                      child: Text(
                        appLocalizations.joinsUnreadableFiles(
                          _unreadablePaths.map(p.basename).join(', '),
                        ),
                        key: const ValueKey<String>('MPJoinsDialogUnreadable'),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        24,
                        mpButtonSpace,
                        24,
                        0,
                      ),
                      child: Text(
                        message,
                        key: const ValueKey<String>('MPJoinsDialogMessage'),
                        style: _isError
                            ? TextStyle(color: theme.colorScheme.error)
                            : theme.textTheme.bodySmall,
                      ),
                    ),
                  MPDialogBottomWidget(
                    child: MPDialogButtonsWidget(
                      buttons: <MPDialogButton>[
                        MPDialogButton(
                          key: const ValueKey<String>('MPJoinsDialogClose'),
                          label: appLocalizations.buttonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          role: MPDialogButtonRole.main,
                          style: MPDialogButtonStyle.outlined,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A line with its file and line number, which a click on it shows, and
  /// its _Edit_ and _Remove_ buttons, or a mark on a read-only one.
  Widget _buildJoin(
    AppLocalizations appLocalizations,
    THWrittenJoin written,
    int index,
  ) {
    final int lineNumber = written.join.lineNumber;
    final String fileName = p.basename(written.filePath);
    final String location = (lineNumber > 0)
        ? '$fileName:$lineNumber'
        : fileName;

    return ListTile(
      key: ValueKey<String>('MPJoinsDialogJoin|$index'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        <String>[
          ...written.join.items.map((item) => item.text),
          ...written.join.rawOptions,
        ].join(' '),
      ),
      subtitle: Text(
        written.namespace.isEmpty
            ? location
            : '${written.namespace.join('.')}, $location',
      ),
      onTap: _isBusy
          ? null
          : () {
              Navigator.of(context).pop();
              widget.onShow(written);
            },
      trailing: written.isReadOnly
          ? Tooltip(
              key: ValueKey<String>('MPJoinsDialogReadOnly|$index'),
              message: appLocalizations.joinsReadOnly,
              child: const Icon(Icons.edit_off_outlined),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey<String>('MPJoinsDialogEdit|$index'),
                  tooltip: appLocalizations.joinsEdit,
                  onPressed: _isBusy ? null : () => unawaited(_edit(written)),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: ValueKey<String>('MPJoinsDialogRemove|$index'),
                  tooltip: appLocalizations.joinsRemove,
                  onPressed: _isBusy ? null : () => unawaited(_remove(written)),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
    );
  }
}
