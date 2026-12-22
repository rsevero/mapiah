// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Lists the `join` lines of the project, or of one of its surveys, to edit
/// or remove each. See `docs/plans/2026-12-22-join-command.md`, phase 5.
class MPJoinsDialogWidget extends StatefulWidget {
  /// The name of the survey whose lines are listed; null for the project.
  final String? surveyName;

  /// The lines as they are now: asked again after each change.
  final List<THWrittenJoin> Function() joins;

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
    final List<THWrittenJoin> joins = widget.joins();
    final String? surveyName = widget.surveyName;
    final String? message = _message;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: mpJoinsDialogWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, mpButtonSpace),
                  child: Text(
                    (surveyName == null)
                        ? appLocalizations.joinsDialogTitle
                        : appLocalizations.joinsDialogTitleSurvey(surveyName),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Flexible(
                  child: joins.isEmpty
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
                              _buildJoin(appLocalizations, joins[index], index),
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
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton(
                      key: const ValueKey<String>('MPJoinsDialogClose'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.buttonClose),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A line with its file and line number, which a click on it shows, and
  /// its _Edit_ and _Remove_ buttons.
  Widget _buildJoin(
    AppLocalizations appLocalizations,
    THWrittenJoin written,
    int index,
  ) {
    final String location =
        '${p.basename(written.filePath)}:${written.join.lineNumber}';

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
      trailing: Row(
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
