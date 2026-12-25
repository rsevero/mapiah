// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/widgets/auxiliary/mp_suggestion_field.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What renaming the survey to the name given changes.
typedef MPSurveyRenamePlanner = Future<THSurveyRenamePlan> Function(
  THSurveyEntry survey,
  String newName,
);

/// Renames the survey to the name given.
typedef MPSurveyRenameApplier = Future<THSurveyRenameResult> Function(
  THSurveyEntry survey,
  String newName,
);

/// One line of the list of changes: where, and the text after the rename.
class _MPRenameChange {
  final String place;

  final String text;

  const _MPRenameChange(this.place, this.text);
}

/// Asks for a survey and its new name, lists every change the rename makes
/// in the project's files, and renames it. Closes with true when renamed.
/// See `docs/plans/2026-12-21-rename-survey.md`, step 4.
class MPRenameSurveyDialogWidget extends StatefulWidget {
  /// The project's surveys, which the survey field suggests.
  final List<THSurveyEntry> surveys;

  /// The survey the dialog starts with, as when opened from a survey row.
  final THSurveyEntry? initialSurvey;

  final MPSurveyRenamePlanner planFor;

  final MPSurveyRenameApplier apply;

  const MPRenameSurveyDialogWidget({
    super.key,
    required this.surveys,
    required this.planFor,
    required this.apply,
    this.initialSurvey,
  });

  /// Shows the dialog over [context]; true when the survey was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required List<THSurveyEntry> surveys,
    required MPSurveyRenamePlanner planFor,
    required MPSurveyRenameApplier apply,
    THSurveyEntry? initialSurvey,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameSurveyDialogWidget(
        surveys: surveys,
        planFor: planFor,
        apply: apply,
        initialSurvey: initialSurvey,
      ),
    );
  }

  /// The survey of [surveys] that [text] names: the one whose full name it
  /// is, or else the only one whose id it is; null when none or several.
  static THSurveyEntry? resolve(String text, List<THSurveyEntry> surveys) {
    final String name = text.trim();

    for (final THSurveyEntry survey in surveys) {
      if (survey.fullName == name) {
        return survey;
      }
    }

    final List<THSurveyEntry> byId = <THSurveyEntry>[
      for (final THSurveyEntry survey in surveys)
        if (survey.id == name) survey,
    ];

    return (byId.length == 1) ? byId.single : null;
  }

  /// The surveys of [surveys] whose full name or id starts with [text],
  /// case ignored; all of them for an empty [text].
  static List<THSurveyEntry> suggestions(
    String text,
    List<THSurveyEntry> surveys,
  ) {
    final String start = text.trim().toLowerCase();

    return <THSurveyEntry>[
      for (final THSurveyEntry survey in surveys)
        if (survey.fullName.toLowerCase().startsWith(start) ||
            survey.id.toLowerCase().startsWith(start))
          survey,
    ];
  }

  @override
  State<MPRenameSurveyDialogWidget> createState() =>
      _MPRenameSurveyDialogWidgetState();
}

class _MPRenameSurveyDialogWidgetState
    extends State<MPRenameSurveyDialogWidget> {
  final MPSuggestionField _surveyField = MPSuggestionField();

  final TextEditingController _nameController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();

  THSurveyEntry? _survey;

  /// The plan of the current survey and name, once computed.
  THSurveyRenamePlan? _plan;

  /// Counts the plans asked, so only the latest one is shown.
  int _planRequest = 0;

  String? _applyError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();

    final THSurveyEntry? initial = widget.initialSurvey;

    if (initial != null) {
      _surveyField.controller.text = initial.fullName;
      _survey = initial;
    }

    _surveyField.controller.addListener(_onSurveyChanged);
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _surveyField.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onSurveyChanged() {
    if (!mounted) {
      return;
    }

    final THSurveyEntry? survey = MPRenameSurveyDialogWidget.resolve(
      _surveyField.controller.text,
      widget.surveys,
    );

    if (survey?.fullName == _survey?.fullName) {
      return;
    }

    _survey = survey;
    _replan();
  }

  void _onNameChanged() {
    if (!mounted) {
      return;
    }

    _replan();
  }

  /// Asks the plan of the current survey and name; a newer request makes
  /// an older answer stale.
  void _replan() {
    final THSurveyEntry? survey = _survey;
    final String name = _nameController.text.trim();
    final int request = ++_planRequest;

    setState(() {
      _plan = null;
      _applyError = null;
    });

    if ((survey == null) || name.isEmpty) {
      return;
    }

    unawaited(
      widget.planFor(survey, name).then((THSurveyRenamePlan plan) {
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
    final THSurveyRenamePlan? plan = _plan;

    return !_isBusy && (plan != null) && plan.canRename;
  }

  Future<void> _rename() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THSurveyEntry? survey = _survey;

    if (!_canRename || (survey == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THSurveyRenameResult result = await widget.apply(
      survey,
      _nameController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    final String file = p.basename(result.filePath ?? '');
    final String? error = switch (result.status) {
      THNameRenameStatus.renamed => null,
      THNameRenameStatus.failed => appLocalizations.renameSurveyFailed,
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
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpRenameSurveyDialogWidth,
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
                        appLocalizations.renameSurveyDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      _buildSurveyField(appLocalizations),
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
                      key: const ValueKey<String>('MPRenameSurveyDialogCancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    FilledButton(
                      key: const ValueKey<String>('MPRenameSurveyDialogRename'),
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

  /// The survey field: suggestions from the project's surveys, and an
  /// error for text that names none of them.
  Widget _buildSurveyField(AppLocalizations appLocalizations) {
    final bool isUnknown =
        _surveyField.controller.text.trim().isNotEmpty && (_survey == null);

    return RawAutocomplete<THSurveyEntry>(
      textEditingController: _surveyField.controller,
      focusNode: _surveyField.focusNode,
      displayStringForOption: (THSurveyEntry survey) => survey.fullName,
      // Choosing a suggestion, by click or Enter, goes on to the new name.
      onSelected: (THSurveyEntry survey) => _nameFocusNode.requestFocus(),
      optionsBuilder: (TextEditingValue value) =>
          MPRenameSurveyDialogWidget.suggestions(value.text, widget.surveys),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            key: const ValueKey<String>('MPRenameSurveyDialogSurvey'),
            controller: fieldController,
            focusNode: focusNode,
            autofocus: widget.initialSurvey == null,
            enabled: !_isBusy,
            decoration: InputDecoration(
              labelText: appLocalizations.renameSurveySurveyLabel,
              errorText: isUnknown
                  ? appLocalizations.renameSurveyUnknownSurvey
                  : null,
              errorMaxLines: mpFixStationErrorMaxLines,
            ),
            onTap: _surveyField.refreshOpenSuggestions,
            onSubmitted: (_) => onFieldSubmitted(),
          ),
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<THSurveyEntry> onSelected,
            Iterable<THSurveyEntry> options,
          ) => MPAutocompleteOptionsWidget<THSurveyEntry>(
            options: options,
            maxHeight: mpEquateSuggestionsMaxHeight,
            maxWidth: mpRenameSurveyDialogWidth,
            optionBuilder:
                (
                  BuildContext context,
                  THSurveyEntry survey,
                  bool isHighlighted,
                ) => ListTile(
                  key: ValueKey<String>(
                    'MPRenameSurveyDialogSuggestion|${survey.fullName}',
                  ),
                  dense: true,
                  selected: isHighlighted,
                  title: Text(survey.fullName),
                  subtitle: Text(
                    '${p.basename(survey.filePath)}:${survey.lineNumber}',
                  ),
                  onTap: () => onSelected(survey),
                ),
          ),
    );
  }

  Widget _buildNameField(AppLocalizations appLocalizations) {
    return TextField(
      key: const ValueKey<String>('MPRenameSurveyDialogNewName'),
      controller: _nameController,
      focusNode: _nameFocusNode,
      autofocus: widget.initialSurvey != null,
      enabled: !_isBusy,
      decoration: InputDecoration(
        labelText: appLocalizations.renameStationNewNameLabel,
        helperText: appLocalizations.renameSurveyNewNameHelper,
        helperMaxLines: mpFixStationErrorMaxLines,
        errorText: _nameError(appLocalizations),
        errorMaxLines: mpFixStationErrorMaxLines,
      ),
      onSubmitted: (_) => unawaited(_rename()),
    );
  }

  /// Why the plan can't rename, under the new name field.
  String? _nameError(AppLocalizations appLocalizations) {
    return switch (_plan?.problem) {
      null || THSurveyRenameProblem.empty => null,
      THSurveyRenameProblem.invalidName =>
        appLocalizations.renameSurveyInvalidName,
      THSurveyRenameProblem.sameName => appLocalizations.renameSurveySameName,
      THSurveyRenameProblem.siblingExists =>
        appLocalizations.renameSurveySiblingExists,
      THSurveyRenameProblem.noReferences =>
        appLocalizations.renameSurveyNoReferences,
    };
  }

  /// The changes, one per line changed in a `.th` or thconfig file and per
  /// option changed in a `.th2` file.
  List<_MPRenameChange> _changes(THSurveyRenamePlan plan) {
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
        null => 'join',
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

  /// The list of changes and the error of a failed _Rename_.
  List<Widget> _buildMessages(
    AppLocalizations appLocalizations,
    ThemeData theme,
  ) {
    final THSurveyRenamePlan? plan = _plan;
    final String? applyError = _applyError;
    final List<_MPRenameChange> changes = ((plan != null) && plan.canRename)
        ? _changes(plan)
        : const <_MPRenameChange>[];
    final TextStyle? monospace = theme.textTheme.bodySmall?.copyWith(
      fontFamily: mpMonospaceFontFamily,
    );

    return <Widget>[
      if (changes.isNotEmpty) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: const ValueKey<String>('MPRenameSurveyDialogPreview'),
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
          key: const ValueKey<String>('MPRenameSurveyDialogError'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }
}
