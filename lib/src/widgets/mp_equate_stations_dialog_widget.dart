// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/widgets/auxiliary/mp_suggestion_field.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_project_command_place_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The places that can hold an `equate` of the given known stations, and of
/// stations typed as text when [hasTypedStations], the default first.
typedef MPEquatePlacesFinder = List<THProjectCommandPlace> Function(
  List<THStationIndexEntry> stations, {
  required bool hasTypedStations,
});

/// The `equate` line of the given stations at the given place, or null.
typedef MPEquatePlanner = THProjectCommandPlan? Function(
  List<THEquateStation> stations,
  THProjectCommandPlace place,
);

/// Writes the `equate` line of the given stations at the given place.
typedef MPEquateApplier = Future<THProjectCommandStatus> Function(
  List<THEquateStation> stations,
  THProjectCommandPlace place,
);

/// Asks for two or more stations, with autocompletion from the project's
/// stations, and writes the `equate` line that makes them one. Closes with
/// true when the line was added. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 3.
class MPEquateStationsDialogWidget extends StatefulWidget {
  final THStationIndex index;

  /// The survey whose stations are suggested first, and that a bare
  /// station name prefers.
  final THSurveyNode? preferredSurvey;

  final MPEquatePlacesFinder placesFor;

  final MPEquatePlanner planFor;

  final MPEquateApplier apply;

  const MPEquateStationsDialogWidget({
    super.key,
    required this.index,
    required this.placesFor,
    required this.planFor,
    required this.apply,
    this.preferredSurvey,
  });

  /// Shows the dialog over [context]; true when an `equate` was added.
  static Future<bool?> show(
    BuildContext context, {
    required THStationIndex index,
    required MPEquatePlacesFinder placesFor,
    required MPEquatePlanner planFor,
    required MPEquateApplier apply,
    THSurveyNode? preferredSurvey,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPEquateStationsDialogWidget(
        index: index,
        placesFor: placesFor,
        planFor: planFor,
        apply: apply,
        preferredSurvey: preferredSurvey,
      ),
    );
  }

  @override
  State<MPEquateStationsDialogWidget> createState() =>
      _MPEquateStationsDialogWidgetState();
}

/// What the dialog shows below its fields: why _Equate_ is disabled, or
/// the places and the line it writes.
class _MPEquateState {
  final List<THEquateStation> stations;

  final List<THProjectCommandPlace> places;

  final THProjectCommandPlace? place;

  final THProjectCommandPlan? plan;

  final String? problem;

  const _MPEquateState({
    required this.stations,
    required this.places,
    required this.place,
    required this.plan,
    required this.problem,
  });
}

class _MPEquateStationsDialogWidgetState
    extends State<MPEquateStationsDialogWidget> {
  final List<MPSuggestionField> _fields = <MPSuggestionField>[];

  final FocusNode _equateFocusNode = FocusNode();

  THProjectCommandPlace? _chosenPlace;

  String? _applyError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _addField();
    _addField();
  }

  @override
  void dispose() {
    for (final MPSuggestionField field in _fields) {
      field.dispose();
    }
    _equateFocusNode.dispose();
    super.dispose();
  }

  void _addField() {
    final MPSuggestionField field = MPSuggestionField();

    field.controller.addListener(_onTextChanged);
    _fields.add(field);
  }

  void _removeField(int index) {
    assert(_fields.length > mpEquateMinStations);
    setState(() {
      _fields.removeAt(index).dispose();
      _applyError = null;
    });
  }

  /// Choosing a suggestion, by click or Enter, goes on to the next station
  /// field, or from the last one to _Equate_. _Equate_ is enabled only once
  /// the dialog rebuilds with the chosen station, so the focus moves after
  /// that frame; when it is still disabled the field keeps the cursor, which
  /// Enter would otherwise leave nowhere.
  void _onStationChosen(int index) {
    if (index + 1 < _fields.length) {
      _fields[index + 1].focusNode.requestFocus();

      return;
    }

    final FocusNode field = _fields[index].focusNode;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (_equateFocusNode.canRequestFocus) {
        _equateFocusNode.requestFocus();
      } else {
        field.requestFocus();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _onTextChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _applyError = null;
    });
  }

  /// The station a field's [text] names: a project station when it
  /// resolves to one, else the text as typed.
  THEquateStation _stationOf(String text) {
    final THStationIndexEntry? entry = THEquateAux.resolve(
      text,
      widget.index,
      preferredSurvey: widget.preferredSurvey,
    );

    return (entry == null)
        ? THEquateStation.typed(text.trim())
        : THEquateStation.known(entry);
  }

  /// The project's stations named in the fields other than [field].
  List<THStationIndexEntry> _otherStations(MPSuggestionField field) => _fields
      .where((MPSuggestionField other) => !identical(other, field))
      .map((MPSuggestionField other) => other.controller.text)
      .where((String text) => text.trim().isNotEmpty)
      .map((String text) => _stationOf(text).entry)
      .nonNulls
      .toList();

  /// The stations of the filled fields, the places for them, the chosen
  /// one, its line, and why _Equate_ can't be pressed, if it can't.
  _MPEquateState _state(AppLocalizations appLocalizations) {
    final List<THEquateStation> stations = _fields
        .map((MPSuggestionField field) => field.controller.text)
        .where((String text) => text.trim().isNotEmpty)
        .map(_stationOf)
        .toList();
    final List<THProjectCommandPlace> places = widget.placesFor(
      <THStationIndexEntry>[
        for (final THEquateStation station in stations)
          if (station.entry != null) station.entry!,
      ],
      hasTypedStations: stations.any(
        (THEquateStation station) => station.entry == null,
      ),
    );
    final THProjectCommandPlace? place = THProjectCommandPlaceAux.shownPlace(
      places: places,
      chosen: _chosenPlace,
      preferredSurvey: widget.preferredSurvey,
    );
    final Set<String> identities = stations
        .map((THEquateStation s) => s.identity)
        .toSet();
    String? problem;
    THProjectCommandPlan? plan;

    if (stations.length < mpEquateMinStations) {
      problem = appLocalizations.equateStationsTooFew;
    } else if (identities.length < stations.length) {
      problem = appLocalizations.equateStationsDuplicate;
    } else {
      plan = (place == null) ? null : widget.planFor(stations, place);
      problem = (plan == null) ? appLocalizations.equateStationsNoPlace : null;
    }

    return _MPEquateState(
      stations: stations,
      places: places,
      place: place,
      plan: plan,
      problem: problem,
    );
  }

  Future<void> _equate() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final _MPEquateState state = _state(appLocalizations);
    final THProjectCommandPlace? place = state.place;

    if (_isBusy || (state.problem != null) || (place == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THProjectCommandStatus status = await widget.apply(
      state.stations,
      place,
    );

    if (!mounted) {
      return;
    }

    switch (status) {
      case THProjectCommandStatus.added:
        Navigator.of(context).pop(true);
      case THProjectCommandStatus.failed:
        setState(() {
          _isBusy = false;
          _applyError = appLocalizations.equateStationsNoPlace;
        });
      case THProjectCommandStatus.projectChanged:
        setState(() {
          _isBusy = false;
          _applyError = appLocalizations.projectTreeNewFileProjectChanged;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final _MPEquateState state = _state(appLocalizations);
    final bool hasText = _fields.any(
      (MPSuggestionField field) => field.controller.text.trim().isNotEmpty,
    );
    final bool canEquate = (state.problem == null) && !_isBusy;

    return MPSuggestionsDialogDismissWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpEquateStationsDialogWidth,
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
                        appLocalizations.equateStationsDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      for (int index = 0; index < _fields.length; index++)
                        _buildField(appLocalizations, index),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.tonalIcon(
                          key: const ValueKey<String>(
                            'MPEquateStationsDialogAddStation',
                          ),
                          onPressed: _isBusy ? null : () => setState(_addField),
                          icon: const Icon(Icons.add),
                          label: Text(
                            appLocalizations.equateStationsAddStation,
                          ),
                        ),
                      ),
                      if (state.places.isNotEmpty) ...[
                        const SizedBox(height: mpButtonSpace),
                        MPProjectCommandPlaceWidget(
                          dropdownKey: const ValueKey<String>(
                            'MPEquateStationsDialogPlace',
                          ),
                          places: state.places,
                          place: state.place,
                          onChanged: _isBusy
                              ? null
                              : (THProjectCommandPlace? place) => setState(() {
                                  _chosenPlace = place;
                                  _applyError = null;
                                }),
                        ),
                      ],
                      ..._buildPreview(appLocalizations, theme, state, hasText),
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
                        'MPEquateStationsDialogCancel',
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    FilledButton(
                      key: const ValueKey<String>(
                        'MPEquateStationsDialogEquate',
                      ),
                      focusNode: _equateFocusNode,
                      onPressed: canEquate ? () => unawaited(_equate()) : null,
                      child: Text(appLocalizations.equateStationsEquateButton),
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

  /// The station field [index], with its suggestions, its warning for text
  /// that names no project station, and its remove button while there are
  /// more than [mpEquateMinStations] fields.
  Widget _buildField(AppLocalizations appLocalizations, int index) {
    final MPSuggestionField field = _fields[index];
    final String text = field.controller.text.trim();
    final bool isUnknown =
        text.isNotEmpty &&
        (THEquateAux.resolve(
              text,
              widget.index,
              preferredSurvey: widget.preferredSurvey,
            ) ==
            null);

    return Padding(
      padding: const EdgeInsets.only(bottom: mpButtonSpace),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RawAutocomplete<THStationIndexEntry>(
              textEditingController: field.controller,
              focusNode: field.focusNode,
              displayStringForOption: (THStationIndexEntry station) =>
                  station.fullName,
              onSelected: (THStationIndexEntry station) =>
                  _onStationChosen(index),
              optionsBuilder: (TextEditingValue value) =>
                  value.text.trim().isEmpty
                  ? THEquateAux.openSuggestions(
                      _otherStations(field),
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
                    key: ValueKey<String>('MPEquateStationsDialogField|$index'),
                    controller: fieldController,
                    focusNode: focusNode,
                    autofocus: index == 0,
                    enabled: !_isBusy,
                    decoration: InputDecoration(
                      labelText: appLocalizations.equateStationsStationLabel(
                        index + 1,
                      ),
                      helperText: isUnknown
                          ? appLocalizations.equateStationsUnknownStation
                          : null,
                    ),
                    onTap: field.refreshOpenSuggestions,
                    onSubmitted: (_) => onFieldSubmitted(),
                  ),
              optionsViewBuilder: _buildSuggestions,
            ),
          ),
          if (_fields.length > mpEquateMinStations)
            IconButton(
              key: ValueKey<String>(
                'MPEquateStationsDialogRemoveStation|$index',
              ),
              tooltip: appLocalizations.equateStationsRemoveStation,
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .secondaryContainer,
                foregroundColor: Theme.of(context)
                    .colorScheme
                    .onSecondaryContainer,
              ),
              onPressed: _isBusy ? null : () => _removeField(index),
              icon: const Icon(Icons.remove_circle_outline),
            ),
        ],
      ),
    );
  }

  /// The suggestions under a field: each station's full name, with its file
  /// and line; the arrow keys move the highlight and Enter picks it.
  Widget _buildSuggestions(
    BuildContext context,
    AutocompleteOnSelected<THStationIndexEntry> onSelected,
    Iterable<THStationIndexEntry> options,
  ) {
    return MPAutocompleteOptionsWidget<THStationIndexEntry>(
      options: options,
      maxHeight: mpEquateSuggestionsMaxHeight,
      maxWidth: mpEquateStationsDialogWidth,
      optionBuilder:
          (
            BuildContext context,
            THStationIndexEntry station,
            bool isHighlighted,
          ) => ListTile(
            key: ValueKey<String>(
              'MPEquateStationsDialogSuggestion|${station.fullName}',
            ),
            dense: true,
            selected: isHighlighted,
            title: Text(station.fullName),
            subtitle: Text(
              '${p.basename(station.filePath)}:${station.lineNumber}',
            ),
            onTap: () => onSelected(station),
          ),
    );
  }

  /// The line and where it goes, or why it can't be written, once a field
  /// has text; and the error of a failed _Equate_.
  List<Widget> _buildPreview(
    AppLocalizations appLocalizations,
    ThemeData theme,
    _MPEquateState state,
    bool hasText,
  ) {
    final THProjectCommandPlan? plan = state.plan;
    final String? applyError = _applyError;

    return <Widget>[
      if (plan != null) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: const ValueKey<String>('MPEquateStationsDialogPreview'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appLocalizations.projectTreeNewFileIncludeLine(
                plan.line.trim(),
                p.basename(plan.filePath),
                plan.lineNumber,
              ),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              appLocalizations.equateStationsUnsaved(p.basename(plan.filePath)),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ] else if (hasText && (state.problem != null)) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          state.problem!,
          key: const ValueKey<String>('MPEquateStationsDialogProblem'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
      if (applyError != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          applyError,
          key: const ValueKey<String>('MPEquateStationsDialogError'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }
}
