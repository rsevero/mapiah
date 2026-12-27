// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';

import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_typing_pause.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_renameable_entry.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/auxiliary/mp_suggestion_field.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_project_command_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What a rename changes, as the dialog shows it.
class MPNameRenamePreview {
  final List<THNameRenameTextEdit> textEdits;

  final List<TH2NameRenameEdit> th2Edits;

  final bool canRename;

  /// Why it can't rename, under the new name field.
  final String? error;

  /// What the user should know before renaming.
  final String? warning;

  /// What the user must confirm, with a checkbox, before renaming.
  final String? confirmation;

  const MPNameRenamePreview({
    required this.textEdits,
    required this.th2Edits,
    required this.canRename,
    this.error,
    this.warning,
    this.confirmation,
  });
}

/// The texts of a rename dialog that depend on what it renames.
typedef MPRenameNameDialogTexts = ({
  String title,
  String entryLabel,
  String unknownEntry,
  String newNameLabel,
  String newNameHelper,
  String failed,
});

/// One line of the list of changes: where, and the text after the rename.
class _MPRenameChange {
  final String place;

  final String text;

  const _MPRenameChange(this.place, this.text);
}

/// Asks for an entry and its new name, lists every change the rename
/// makes in the project's files, and renames it. Closes with true when
/// renamed. The dialog of _Rename station…_, _Rename survey…_ and
/// _Rename scrap…_.
class MPRenameNameDialogWidget<T extends THRenameableEntry>
    extends StatefulWidget {
  /// The entry the text of the entry field names; null when none.
  final T? Function(String text) resolveEntry;

  /// What the entry field suggests for its text, in order.
  final List<T> Function(String text) suggestionsFor;

  /// What the dialog starts with, as when opened from its row.
  final T? initialEntry;

  final MPRenameNameDialogTexts texts;

  /// The start of the keys of the dialog's widgets.
  final String keyPrefix;

  /// The end of the key of the entry field.
  final String entryKey;

  final Future<MPNameRenamePreview> Function(T entry, String newName) planFor;

  final Future<({THNameRenameStatus status, String? filePath})> Function(
    T entry,
    String newName,
  )
  apply;

  const MPRenameNameDialogWidget({
    super.key,
    required this.resolveEntry,
    required this.suggestionsFor,
    required this.texts,
    required this.keyPrefix,
    required this.entryKey,
    required this.planFor,
    required this.apply,
    this.initialEntry,
  });

  /// The one of [entries] that [text] names: the one whose full name it is,
  /// or else the only one whose id it is; null when none or several.
  static E? resolve<E extends THRenameableEntry>(String text, List<E> entries) {
    final String name = text.trim();

    for (final E entry in entries) {
      if (entry.fullName == name) {
        return entry;
      }
    }

    final List<E> byId = <E>[
      for (final E entry in entries)
        if (entry.id == name) entry,
    ];

    return (byId.length == 1) ? byId.single : null;
  }

  /// Those of [entries] whose full name or id starts with [text], case
  /// ignored; all of them for an empty [text].
  static List<E> suggestions<E extends THRenameableEntry>(
    String text,
    List<E> entries,
  ) {
    final String start = text.trim().toLowerCase();

    return <E>[
      for (final E entry in entries)
        if (entry.fullName.toLowerCase().startsWith(start) ||
            entry.id.toLowerCase().startsWith(start))
          entry,
    ];
  }

  /// `cave.th:3`, or just the file's name without a line.
  static String placeOf(String filePath, int? lineNumber) {
    final String name = p.basename(filePath);

    return (lineNumber == null) ? name : '$name:$lineNumber';
  }

  @override
  State<MPRenameNameDialogWidget<T>> createState() =>
      _MPRenameNameDialogWidgetState<T>();
}

class _MPRenameNameDialogWidgetState<T extends THRenameableEntry>
    extends State<MPRenameNameDialogWidget<T>> {
  final MPSuggestionField _entryField = MPSuggestionField();

  final TextEditingController _nameController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();

  T? _entry;

  /// The new name typed, without the spaces around it.
  String _newName = '';

  /// The plan of the current entry and name, once computed.
  MPNameRenamePreview? _plan;

  /// Counts the plans asked, so only the latest one is shown.
  int _planRequest = 0;

  /// Whether the plan is being made. In a big project, looking for what
  /// names the entry takes a while.
  bool _isPlanning = false;

  /// Waits for the whole name of the entry, so typing `101` doesn't also
  /// look for `1` and `10`.
  final MPTypingPause _entryPause = MPTypingPause();

  /// Whether the user confirmed what the plan asks to confirm.
  bool _isConfirmed = false;

  String? _applyError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();

    final T? initial = widget.initialEntry;

    if (initial != null) {
      _entryField.controller.text = initial.fullName;
      _entry = initial;
    }

    _entryField.controller.addListener(_onEntryChanged);
    _entryField.focusNode.addListener(_onEntryFocusChanged);
    _nameController.addListener(_onNameChanged);
    unawaited(_makePlan());
  }

  @override
  void dispose() {
    _entryPause.dispose();
    _entryField.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onEntryChanged() {
    if (!mounted) {
      return;
    }

    final T? entry = widget.resolveEntry(_entryField.controller.text);

    if (entry?.fullName == _entry?.fullName) {
      return;
    }

    _entry = entry;
    _forgetPlan();
    _entryPause.schedule(_replan);
  }

  /// Leaving the field shows whether its text names no entry.
  void _onEntryFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onNameChanged() {
    final String name = _nameController.text.trim();

    /// The selection also changes, as when the field gets the focus.
    if (!mounted || (name == _newName)) {
      return;
    }

    _newName = name;
    _replan();
  }

  /// Drops the plan, and the answer of one being made.
  void _forgetPlan() {
    _planRequest++;

    setState(() {
      _plan = null;
      _isPlanning = false;
      _isConfirmed = false;
      _applyError = null;
    });
  }

  /// Asks the plan of the current entry and name; a newer request makes
  /// an older answer stale.
  void _replan() {
    _entryPause.cancel();
    _forgetPlan();
    unawaited(_makePlan());
  }

  /// Without a new name yet, the plan already looks for what names the
  /// entry, so it is ready sooner once there is one.
  Future<void> _makePlan() async {
    final T? entry = _entry;

    if (entry == null) {
      return;
    }

    final int request = _planRequest;

    bool isCurrent() => mounted && (request == _planRequest);

    _isPlanning = true;

    try {
      final MPNameRenamePreview plan = await widget.planFor(entry, _newName);

      if (isCurrent()) {
        _plan = plan;
      }
    } on Object catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'Failed to look for what a rename changes',
        error: error,
        stackTrace: stackTrace,
      );

      if (isCurrent()) {
        _applyError = widget.texts.failed;
      }
    } finally {
      if (isCurrent()) {
        setState(() {
          _isPlanning = false;
        });
      }
    }
  }

  bool get _canRename {
    final MPNameRenamePreview? plan = _plan;

    return !_isBusy &&
        (plan != null) &&
        plan.canRename &&
        ((plan.confirmation == null) || _isConfirmed);
  }

  Future<void> _rename() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final T? entry = _entry;

    if (!_canRename || (entry == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final ({THNameRenameStatus status, String? filePath}) result = await widget
        .apply(entry, _nameController.text.trim());

    if (!mounted) {
      return;
    }

    final String file = p.basename(result.filePath ?? '');
    final String? error = switch (result.status) {
      THNameRenameStatus.renamed => null,
      THNameRenameStatus.failed => widget.texts.failed,
      THNameRenameStatus.projectChanged =>
        appLocalizations.projectTreeNewFileProjectChanged,
      THNameRenameStatus.th2TextHasProblems =>
        appLocalizations.renameStationTH2TextHasProblems(file),
      THNameRenameStatus.th2NotLoaded =>
        appLocalizations.renameStationTH2NotLoaded(file),
    };

    if (error == null) {
      Navigator.of(context).pop(true);

      return;
    }

    setState(() {
      _isBusy = false;
      _applyError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);

    return MPSuggestionsDialogDismissWidget(
      child: MPProjectCommandDialogWidget(
        width: mpRenameNameDialogWidth,
        title: widget.texts.title,
        cancelKey: ValueKey<String>('${widget.keyPrefix}Cancel'),
        actionButton: MPDialogButton(
          key: ValueKey<String>('${widget.keyPrefix}Rename'),
          label: appLocalizations.renameStationRenameButton,
          onPressed: _canRename ? () => unawaited(_rename()) : null,
          role: MPDialogButtonRole.main,
          style: MPDialogButtonStyle.filled,
        ),
        children: [
          const SizedBox(height: mpButtonSpace),
          _buildEntryField(appLocalizations),
          const SizedBox(height: mpButtonSpace),
          _buildNameField(appLocalizations),
          ..._buildMessages(appLocalizations, theme),
        ],
      ),
    );
  }

  /// The entry field, with its suggestions, and an
  /// error for text that names none of them.
  Widget _buildEntryField(AppLocalizations appLocalizations) {
    final bool isUnknown =
        _entryField.controller.text.trim().isNotEmpty && (_entry == null);

    return RawAutocomplete<T>(
      textEditingController: _entryField.controller,
      focusNode: _entryField.focusNode,
      displayStringForOption: (T entry) => entry.fullName,
      // Choosing a suggestion, by click or Enter, goes on to the new name.
      onSelected: (T entry) => _nameFocusNode.requestFocus(),
      optionsBuilder: (TextEditingValue value) =>
          widget.suggestionsFor(value.text),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            key: ValueKey<String>('${widget.keyPrefix}${widget.entryKey}'),
            controller: fieldController,
            focusNode: focusNode,
            autofocus: widget.initialEntry == null,
            enabled: !_isBusy,
            decoration: InputDecoration(
              labelText: widget.texts.entryLabel,
              errorText: isUnknown ? widget.texts.unknownEntry : null,
              errorMaxLines: mpFixStationErrorMaxLines,
            ),
            onTap: _entryField.refreshOpenSuggestions,
            onSubmitted: (_) => onFieldSubmitted(),
          ),
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<T> onSelected,
            Iterable<T> options,
          ) => MPAutocompleteOptionsWidget<T>(
            options: options,
            maxHeight: mpEquateSuggestionsMaxHeight,
            maxWidth: mpRenameNameDialogWidth,
            optionBuilder:
                (BuildContext context, T entry, bool isHighlighted) => ListTile(
                  key: ValueKey<String>(
                    '${widget.keyPrefix}Suggestion|${entry.fullName}',
                  ),
                  dense: true,
                  selected: isHighlighted,
                  title: Text(entry.fullName),
                  subtitle: Text(
                    MPRenameNameDialogWidget.placeOf(
                      entry.filePath,
                      entry.lineNumber,
                    ),
                  ),
                  onTap: () => onSelected(entry),
                ),
          ),
    );
  }

  Widget _buildNameField(AppLocalizations appLocalizations) {
    return TextField(
      key: ValueKey<String>('${widget.keyPrefix}NewName'),
      controller: _nameController,
      focusNode: _nameFocusNode,
      autofocus: widget.initialEntry != null,
      enabled: !_isBusy,
      decoration: InputDecoration(
        labelText: widget.texts.newNameLabel,
        helperText: widget.texts.newNameHelper,
        helperMaxLines: mpFixStationErrorMaxLines,
        errorText: _plan?.error,
        errorMaxLines: mpFixStationErrorMaxLines,
      ),
      onSubmitted: (_) => unawaited(_rename()),
    );
  }

  /// The changes, one per line changed in a `.th` or thconfig file and per
  /// option changed in a `.th2` file.
  List<_MPRenameChange> _changes(MPNameRenamePreview plan) {
    final List<_MPRenameChange> changes = <_MPRenameChange>[];
    final Set<String> seenLines = <String>{};

    for (final THNameRenameTextEdit edit in plan.textEdits) {
      final String place =
          '${p.basename(edit.reference.filePath)}:${edit.reference.lineNumber}';

      if (seenLines.add(place)) {
        changes.add(_MPRenameChange(place, edit.newLine.trim()));
      }
    }

    for (final TH2NameRenameEdit edit in plan.th2Edits) {
      final String option = switch (edit.reference.optionType) {
        THCommandOptionType.scrap => '-scrap',
        THCommandOptionType.station => '-name',
        THCommandOptionType.from => '-from',
        THCommandOptionType.stations => '-stations',
        THCommandOptionType.stationNames => '-station-names',
        null => switch (edit.reference.elementType) {
          THElementType.scrap => 'scrap',
          THElementType.endscrap => 'endscrap',
          _ => 'join',
        },
        _ => '',
      };
      final bool isScrapLine =
          (edit.reference.optionType == null) &&
          (edit.reference.elementType != THElementType.join);
      final String oldText = '$option ${edit.reference.word}'.trim();
      // The lines of a scrap are shown whole, as `endscrap` may have no ID.
      final String newText = isScrapLine
          ? '$option ${edit.newWord}'.trim()
          : edit.newWord;

      changes.add(
        _MPRenameChange(
          p.basename(edit.reference.filePath),
          '$oldText → $newText',
        ),
      );
    }

    return changes;
  }

  /// The search in progress, the warning, what to confirm, the list of changes, and the error of a
  /// failed _Rename_.
  List<Widget> _buildMessages(
    AppLocalizations appLocalizations,
    ThemeData theme,
  ) {
    final MPNameRenamePreview? plan = _plan;
    final String? applyError = _applyError;
    final List<_MPRenameChange> changes = ((plan != null) && plan.canRename)
        ? _changes(plan)
        : const <_MPRenameChange>[];
    final TextStyle? monospace = theme.textTheme.bodySmall?.copyWith(
      fontFamily: mpMonospaceFontFamily,
    );

    final String? warning = plan?.warning;
    final String? confirmation = plan?.confirmation;

    return <Widget>[
      if (_isPlanning) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          appLocalizations.renameLookingForChanges,
          key: ValueKey<String>('${widget.keyPrefix}Planning'),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: mpButtonSpace),
        const LinearProgressIndicator(),
      ],
      if (warning != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          warning,
          key: ValueKey<String>('${widget.keyPrefix}Warning'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
      if (confirmation != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          confirmation,
          key: ValueKey<String>('${widget.keyPrefix}Confirmation'),
          style: TextStyle(color: theme.colorScheme.tertiary),
        ),
        CheckboxListTile(
          key: ValueKey<String>('${widget.keyPrefix}Confirm'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          value: _isConfirmed,
          title: Text(appLocalizations.renameStationConfirmMerge),
          onChanged: _isBusy
              ? null
              : (bool? value) => setState(() {
                  _isConfirmed = value ?? false;
                }),
        ),
      ],
      if (changes.isNotEmpty) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: ValueKey<String>('${widget.keyPrefix}Preview'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appLocalizations.renameStationPreview(changes.length),
              style: theme.textTheme.bodySmall,
            ),
            for (final _MPRenameChange change in changes)
              Text('${change.place}  ${change.text}', style: monospace),
            Text(
              appLocalizations.renameStationUnsaved,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
      if (applyError != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          applyError,
          key: ValueKey<String>('${widget.keyPrefix}Error'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }
}
