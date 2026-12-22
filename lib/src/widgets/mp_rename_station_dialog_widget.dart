// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/widgets/auxiliary/mp_suggestion_field.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What renaming the station to the name given changes.
typedef MPStationRenamePlanner = Future<THStationRenamePlan> Function(
  THStationIndexEntry station,
  String newName,
);

/// Renames the station to the name given.
typedef MPStationRenameApplier = Future<THStationRenameResult> Function(
  THStationIndexEntry station,
  String newName,
);

/// One line of the list of changes: where, and the text after the rename.
class _MPRenameChange {
  final String place;

  final String text;

  const _MPRenameChange(this.place, this.text);
}

/// Asks for a station and its new name, lists every change the rename makes
/// in the project's files, and renames it. Closes with true when renamed.
/// See `docs/plans/2026-12-16-rename-station.md`, step 4.
class MPRenameStationDialogWidget extends StatefulWidget {
  final THStationIndex index;

  /// The survey whose stations are suggested first, and that a bare
  /// station name prefers.
  final THSurveyNode? preferredSurvey;

  /// The station the dialog starts with, as when opened from a point.
  final THStationIndexEntry? initialStation;

  final MPStationRenamePlanner planFor;

  final MPStationRenameApplier apply;

  const MPRenameStationDialogWidget({
    super.key,
    required this.index,
    required this.planFor,
    required this.apply,
    this.preferredSurvey,
    this.initialStation,
  });

  /// Shows the dialog over [context]; true when the station was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required THStationIndex index,
    required MPStationRenamePlanner planFor,
    required MPStationRenameApplier apply,
    THSurveyNode? preferredSurvey,
    THStationIndexEntry? initialStation,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameStationDialogWidget(
        index: index,
        planFor: planFor,
        apply: apply,
        preferredSurvey: preferredSurvey,
        initialStation: initialStation,
      ),
    );
  }

  @override
  State<MPRenameStationDialogWidget> createState() =>
      _MPRenameStationDialogWidgetState();
}

class _MPRenameStationDialogWidgetState
    extends State<MPRenameStationDialogWidget> {
  final MPSuggestionField _stationField = MPSuggestionField();

  final TextEditingController _nameController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();

  THStationIndexEntry? _station;

  /// The plan of the current station and name, once computed.
  THStationRenamePlan? _plan;

  /// Counts the plans asked, so only the latest one is shown.
  int _planRequest = 0;

  /// Whether the user confirmed renaming to a name already used.
  bool _confirmedMerge = false;

  String? _applyError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();

    final THStationIndexEntry? initial = widget.initialStation;

    if (initial != null) {
      _stationField.controller.text = initial.fullName;
      _station = initial;
    }

    _stationField.controller.addListener(_onStationChanged);
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _stationField.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onStationChanged() {
    if (!mounted) {
      return;
    }

    final String text = _stationField.controller.text.trim();
    final THStationIndexEntry? station = text.isEmpty
        ? null
        : THEquateAux.resolve(
            text,
            widget.index,
            preferredSurvey: widget.preferredSurvey,
          );

    if (station?.fullName == _station?.fullName) {
      return;
    }

    _station = station;
    _replan();
  }

  void _onNameChanged() {
    if (!mounted) {
      return;
    }

    _replan();
  }

  /// Asks the plan of the current station and name; a newer request makes
  /// an older answer stale.
  void _replan() {
    final THStationIndexEntry? station = _station;
    final String name = _nameController.text.trim();
    final int request = ++_planRequest;

    setState(() {
      _plan = null;
      _confirmedMerge = false;
      _applyError = null;
    });

    if ((station == null) || name.isEmpty) {
      return;
    }

    unawaited(
      widget.planFor(station, name).then((THStationRenamePlan plan) {
        if (!mounted || (request != _planRequest)) {
          return;
        }

        setState(() {
          _plan = plan;
        });
      }),
    );
  }

  bool get _canRename {
    final THStationRenamePlan? plan = _plan;

    return !_isBusy &&
        (plan != null) &&
        plan.canRename &&
        ((plan.mergesWith == null) || _confirmedMerge);
  }

  Future<void> _rename() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THStationIndexEntry? station = _station;

    if (!_canRename || (station == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THStationRenameResult result = await widget.apply(
      station,
      _nameController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    final String file = p.basename(result.filePath ?? '');
    final String? error = switch (result.status) {
      THStationRenameStatus.renamed => null,
      THStationRenameStatus.failed => appLocalizations.renameStationFailed,
      THStationRenameStatus.projectChanged =>
        appLocalizations.projectTreeNewFileProjectChanged,
      THStationRenameStatus.th2TextHasProblems =>
        appLocalizations.renameStationTH2TextHasProblems(file),
      THStationRenameStatus.th2NotLoaded =>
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
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpRenameStationDialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        appLocalizations.renameStationDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      _buildStationField(appLocalizations),
                      const SizedBox(height: mpButtonSpace),
                      _buildNameField(appLocalizations),
                      ..._buildMessages(appLocalizations, theme),
                    ],
                  ),
                ),
              ),
              MPDialogBottomWidget(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: mpButtonSpace,
                  runSpacing: mpButtonSpace,
                  children: [
                    OutlinedButton(
                      key: const ValueKey<String>(
                        'MPRenameStationDialogCancel',
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    FilledButton(
                      key: const ValueKey<String>(
                        'MPRenameStationDialogRename',
                      ),
                      onPressed: _canRename ? () => unawaited(_rename()) : null,
                      child: Text(appLocalizations.renameStationRenameButton),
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

  /// The station field, as _Fix station…_'s: suggestions from the
  /// project's stations, and an error for text that names none of them.
  Widget _buildStationField(AppLocalizations appLocalizations) {
    final bool isUnknown =
        _stationField.controller.text.trim().isNotEmpty && (_station == null);

    return RawAutocomplete<THStationIndexEntry>(
      textEditingController: _stationField.controller,
      focusNode: _stationField.focusNode,
      displayStringForOption: (THStationIndexEntry station) => station.fullName,
      // Choosing a suggestion, by click or Enter, goes on to the new name.
      onSelected: (THStationIndexEntry station) =>
          _nameFocusNode.requestFocus(),
      optionsBuilder: (TextEditingValue value) => value.text.trim().isEmpty
          ? THEquateAux.openSuggestions(
              const <THStationIndexEntry>[],
              widget.index,
              preferredSurvey: widget.preferredSurvey,
            )
          : THEquateAux.suggestions(
              value.text,
              widget.index,
              preferredSurvey: widget.preferredSurvey,
            ),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            key: const ValueKey<String>('MPRenameStationDialogStation'),
            controller: fieldController,
            focusNode: focusNode,
            autofocus: widget.initialStation == null,
            enabled: !_isBusy,
            decoration: InputDecoration(
              labelText: appLocalizations.renameStationStationLabel,
              errorText: isUnknown
                  ? appLocalizations.renameStationUnknownStation
                  : null,
              errorMaxLines: mpFixStationErrorMaxLines,
            ),
            onTap: _stationField.refreshOpenSuggestions,
            onSubmitted: (_) => onFieldSubmitted(),
          ),
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<THStationIndexEntry> onSelected,
            Iterable<THStationIndexEntry> options,
          ) => MPAutocompleteOptionsWidget<THStationIndexEntry>(
            options: options,
            maxHeight: mpEquateSuggestionsMaxHeight,
            maxWidth: mpRenameStationDialogWidth,
            optionBuilder:
                (
                  BuildContext context,
                  THStationIndexEntry station,
                  bool isHighlighted,
                ) => ListTile(
                  key: ValueKey<String>(
                    'MPRenameStationDialogSuggestion|${station.fullName}',
                  ),
                  dense: true,
                  selected: isHighlighted,
                  title: Text(station.fullName),
                  subtitle: Text(
                    '${p.basename(station.filePath)}:${station.lineNumber}',
                  ),
                  onTap: () => onSelected(station),
                ),
          ),
    );
  }

  Widget _buildNameField(AppLocalizations appLocalizations) {
    return TextField(
      key: const ValueKey<String>('MPRenameStationDialogNewName'),
      controller: _nameController,
      focusNode: _nameFocusNode,
      autofocus: widget.initialStation != null,
      enabled: !_isBusy,
      decoration: InputDecoration(
        labelText: appLocalizations.renameStationNewNameLabel,
        helperText: appLocalizations.renameStationNewNameHelper,
        helperMaxLines: mpFixStationErrorMaxLines,
        errorText: _nameError(appLocalizations),
        errorMaxLines: mpFixStationErrorMaxLines,
      ),
      onSubmitted: (_) => unawaited(_rename()),
    );
  }

  /// Why the plan can't rename, under the new name field.
  String? _nameError(AppLocalizations appLocalizations) {
    final THStationRenamePlan? plan = _plan;

    return switch (plan?.problem) {
      null || THStationRenameProblem.empty => null,
      THStationRenameProblem.invalidName =>
        appLocalizations.renameStationInvalidName,
      THStationRenameProblem.sameName => appLocalizations.renameStationSameName,
      THStationRenameProblem.prefixMismatch =>
        appLocalizations.renameStationPrefixMismatch(
          p.basename(plan!.problemFilePath ?? ''),
        ),
      THStationRenameProblem.noReferences =>
        appLocalizations.renameStationNoReferences,
    };
  }

  /// The changes, one per line changed in a `.th` file and per option
  /// changed in a `.th2` file.
  List<_MPRenameChange> _changes(THStationRenamePlan plan) {
    final List<_MPRenameChange> changes = <_MPRenameChange>[];
    final Set<String> seenLines = <String>{};

    for (final THStationRenameTextEdit edit in plan.textEdits) {
      final String place =
          '${p.basename(edit.reference.filePath)}:${edit.reference.lineNumber}';

      if (seenLines.add(place)) {
        changes.add(_MPRenameChange(place, edit.newLine.trim()));
      }
    }

    for (final TH2StationRenameEdit edit in plan.th2Edits) {
      final String option = switch (edit.reference.optionType) {
        THCommandOptionType.station => '-name',
        THCommandOptionType.from => '-from',
        THCommandOptionType.stations => '-stations',
        _ => '',
      };

      changes.add(
        _MPRenameChange(
          p.basename(edit.reference.filePath),
          '$option ${edit.reference.word} → ${edit.newWord}',
        ),
      );
    }

    return changes;
  }

  /// The warning of a name already used and its confirmation, the list of
  /// changes, and the error of a failed _Rename_.
  List<Widget> _buildMessages(
    AppLocalizations appLocalizations,
    ThemeData theme,
  ) {
    final THStationRenamePlan? plan = _plan;
    final String? applyError = _applyError;
    final String? mergesWith = plan?.mergesWith;
    final List<_MPRenameChange> changes = ((plan != null) && plan.canRename)
        ? _changes(plan)
        : const <_MPRenameChange>[];
    final TextStyle? monospace = theme.textTheme.bodySmall?.copyWith(
      fontFamily: mpMonospaceFontFamily,
    );

    return <Widget>[
      if ((plan != null) && plan.canRename && (mergesWith != null)) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          appLocalizations.renameStationMerges(mergesWith),
          key: const ValueKey<String>('MPRenameStationDialogMerges'),
          style: TextStyle(color: theme.colorScheme.tertiary),
        ),
        CheckboxListTile(
          key: const ValueKey<String>('MPRenameStationDialogConfirmMerge'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          value: _confirmedMerge,
          title: Text(appLocalizations.renameStationConfirmMerge),
          onChanged: _isBusy
              ? null
              : (bool? value) => setState(() {
                  _confirmedMerge = value ?? false;
                }),
        ),
      ],
      if (changes.isNotEmpty) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: const ValueKey<String>('MPRenameStationDialogPreview'),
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
          key: const ValueKey<String>('MPRenameStationDialogError'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }
}
