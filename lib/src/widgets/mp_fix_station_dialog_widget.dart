// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/widgets/auxiliary/mp_suggestion_field.dart';
import 'package:mapiah/src/widgets/inputs/mp_decimal_separator_formatter.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_coordinate_system_aux.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What the station's centreline says about fixing it, or null.
typedef MPFixInfoReader = THFixStationInfo? Function(
  THStationIndexEntry station,
);

/// The `cs` and `fix` lines fixing the station at the given coordinates in
/// the given system, or null.
typedef MPFixPlanner = THFixPlan? Function(
  THStationIndexEntry station,
  String x,
  String y,
  String z,
  String system,
);

/// Writes the lines of [MPFixPlanner].
typedef MPFixApplier = Future<THFixStatus> Function(
  THStationIndexEntry station,
  String x,
  String y,
  String z,
  String system,
);

/// Asks for a station, its X, Y and Z and its coordinate system, and writes
/// its `fix` line with a `cs` line right before it; for a station already
/// fixed, edits that line instead. Closes with true when the lines were
/// written. See `docs/plans/2026-12-16-fix-station-dialog.md`, decisions 2
/// to 6.
class MPFixStationDialogWidget extends StatefulWidget {
  final THStationIndex index;

  /// The survey whose stations are suggested first, and that a bare
  /// station name prefers.
  final THSurveyNode? preferredSurvey;

  final MPFixInfoReader infoFor;

  final MPFixPlanner planFor;

  final MPFixApplier apply;

  const MPFixStationDialogWidget({
    super.key,
    required this.index,
    required this.infoFor,
    required this.planFor,
    required this.apply,
    this.preferredSurvey,
  });

  /// Shows the dialog over [context]; true when a `fix` was written.
  static Future<bool?> show(
    BuildContext context, {
    required THStationIndex index,
    required MPFixInfoReader infoFor,
    required MPFixPlanner planFor,
    required MPFixApplier apply,
    THSurveyNode? preferredSurvey,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPFixStationDialogWidget(
        index: index,
        infoFor: infoFor,
        planFor: planFor,
        apply: apply,
        preferredSurvey: preferredSurvey,
      ),
    );
  }

  @override
  State<MPFixStationDialogWidget> createState() =>
      _MPFixStationDialogWidgetState();
}

class _MPFixStationDialogWidgetState extends State<MPFixStationDialogWidget> {
  final MPSuggestionField _stationField = MPSuggestionField();

  final TextEditingController _xController = TextEditingController();

  final FocusNode _xFocusNode = FocusNode();

  final TextEditingController _yController = TextEditingController();

  final TextEditingController _zController = TextEditingController();

  final TextEditingController _systemController = TextEditingController();

  final FocusNode _systemFocusNode = FocusNode();

  /// The station the station field names, and what its centreline says.
  THStationIndexEntry? _station;

  THFixStationInfo? _info;

  /// Whether the coordinates hold the values of [_station]'s `fix` line.
  bool _hasFixValues = false;

  String? _applyError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _systemController.text = _startingSystem(null);
    _stationField.controller.addListener(_onStationChanged);
    for (final TextEditingController controller in <TextEditingController>[
      _xController,
      _yController,
      _zController,
      _systemController,
    ]) {
      controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _stationField.dispose();
    _xFocusNode.dispose();
    _xController.dispose();
    _yController.dispose();
    _zController.dispose();
    _systemController.dispose();
    _systemFocusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _applyError = null;
    });
  }

  /// Follows the station field: a station already fixed fills the fields
  /// with its `fix` line (decision 5); another one gets the starting system
  /// of decision 3, and loses the values of a station shown before.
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
      _onTextChanged();

      return;
    }

    final THFixStationInfo? info = (station == null)
        ? null
        : widget.infoFor(station);
    final ({String x, String y, String z})? values = info?.values;

    _station = station;
    _info = info;

    if (values != null) {
      _xController.text = values.x;
      _yController.text = values.y;
      _zController.text = values.z;
      _hasFixValues = true;
    } else if (_hasFixValues) {
      _xController.clear();
      _yController.clear();
      _zController.clear();
      _hasFixValues = false;
    }

    _systemController.text = _startingSystem(info);
    _onTextChanged();
  }

  /// Decision 3: the `cs` in effect where the line goes, or the one all the
  /// project's `fix` lines share, or `local`.
  String _startingSystem(THFixStationInfo? info) {
    final String? inEffect = info?.cs;

    if ((inEffect != null) && inEffect.trim().isNotEmpty) {
      return inEffect.trim();
    }

    final Set<String?> projectSystems = widget.index.fixedStationGroups
        .map((THFixedStationGroup group) => group.cs?.trim())
        .toSet();
    final String? shared = (projectSystems.length == 1)
        ? projectSystems.first
        : null;

    return ((shared == null) || shared.isEmpty)
        ? mpFixStationLocalSystem
        : shared;
  }

  String? _coordinateError(AppLocalizations appLocalizations, String text) {
    final String trimmed = text.trim();

    return (trimmed.isEmpty || (double.tryParse(trimmed) != null))
        ? null
        : appLocalizations.fixStationNotANumber;
  }

  String? _systemError(AppLocalizations appLocalizations) {
    final String system = _systemController.text.trim();

    if (system.isEmpty) {
      return appLocalizations.fixStationSystemEmpty;
    }

    return (THCoordinateSystemAux.problemOf(system, isOutput: false) == null)
        ? null
        : appLocalizations.coordinateSystemsUnknown;
  }

  bool get _hasCoordinates => <TextEditingController>[
    _xController,
    _yController,
    _zController,
  ].every((TextEditingController c) => double.tryParse(c.text.trim()) != null);

  /// The lines _Fix_ writes, when every field is valid.
  THFixPlan? _plan(AppLocalizations appLocalizations) {
    final THStationIndexEntry? station = _station;

    if ((station == null) ||
        !_hasCoordinates ||
        (_systemError(appLocalizations) != null)) {
      return null;
    }

    return widget.planFor(
      station,
      _xController.text.trim(),
      _yController.text.trim(),
      _zController.text.trim(),
      _systemController.text.trim(),
    );
  }

  /// The warnings of decision 6, against the project's other `fix` lines.
  List<String> _warnings(AppLocalizations appLocalizations) {
    final String? station = _station?.fullName;
    final List<String?> others = <String?>[
      for (final THFixedStationGroup group in widget.index.fixedStationGroups)
        for (final THStationIndexEntry fixed in group.fixedStations)
          if (fixed.fullName != station) group.cs,
    ];
    final String system = _systemController.text.trim();

    if (system.isEmpty) {
      return const <String>[];
    }

    final bool isLocal = THCoordinateSystemAux.isLocal(system);
    final bool hasOthersWithoutCs = others.any(
      (String? cs) => THCoordinateSystemAux.isNone(cs),
    );
    final bool isMixed = others
        .where((String? cs) => !THCoordinateSystemAux.isNone(cs))
        .any((String? cs) => THCoordinateSystemAux.isLocal(cs) != isLocal);

    return <String>[
      if (hasOthersWithoutCs) appLocalizations.fixStationWarningNoCs,
      if (isMixed) appLocalizations.fixStationWarningMixed,
    ];
  }

  Future<void> _fix() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THStationIndexEntry? station = _station;

    if (_isBusy || (station == null) || (_plan(appLocalizations) == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THFixStatus status = await widget.apply(
      station,
      _xController.text.trim(),
      _yController.text.trim(),
      _zController.text.trim(),
      _systemController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    switch (status) {
      case THFixStatus.added:
      case THFixStatus.updated:
        Navigator.of(context).pop(true);
      case THFixStatus.failed:
        setState(() {
          _isBusy = false;
          _applyError = appLocalizations.fixStationFailed;
        });
      case THFixStatus.projectChanged:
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
    final THFixPlan? plan = _plan(appLocalizations);
    final bool canFix = (plan != null) && !_isBusy;
    final bool isUpdate = _info?.isFixed ?? false;

    return MPSuggestionsDialogDismissWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpFixStationDialogWidth,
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
                        appLocalizations.fixStationDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      _buildStationField(appLocalizations),
                      ..._buildFixedNotice(appLocalizations, theme),
                      const SizedBox(height: mpButtonSpace),
                      _buildCoordinates(appLocalizations),
                      const SizedBox(height: mpButtonSpace),
                      _buildSystemField(appLocalizations),
                      ..._buildMessages(appLocalizations, theme, plan),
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
                      key: const ValueKey<String>('MPFixStationDialogCancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    FilledButton(
                      key: const ValueKey<String>('MPFixStationDialogFix'),
                      onPressed: canFix ? () => unawaited(_fix()) : null,
                      child: Text(
                        isUpdate
                            ? appLocalizations.fixStationUpdateButton
                            : appLocalizations.fixStationFixButton,
                      ),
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

  /// The station field, with suggestions from the project's stations and
  /// an error for text that names none of them.
  Widget _buildStationField(AppLocalizations appLocalizations) {
    final bool isUnknown =
        _stationField.controller.text.trim().isNotEmpty && (_station == null);

    return RawAutocomplete<THStationIndexEntry>(
      textEditingController: _stationField.controller,
      focusNode: _stationField.focusNode,
      displayStringForOption: (THStationIndexEntry station) => station.fullName,
      // Choosing a suggestion, by click or Enter, goes on to the coordinates.
      onSelected: (THStationIndexEntry station) => _xFocusNode.requestFocus(),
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
            key: const ValueKey<String>('MPFixStationDialogStation'),
            controller: fieldController,
            focusNode: focusNode,
            autofocus: true,
            enabled: !_isBusy,
            decoration: InputDecoration(
              labelText: appLocalizations.fixStationStationLabel,
              errorText: isUnknown
                  ? appLocalizations.fixStationUnknownStation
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
            maxWidth: mpFixStationDialogWidth,
            optionBuilder:
                (
                  BuildContext context,
                  THStationIndexEntry station,
                  bool isHighlighted,
                ) => ListTile(
                  key: ValueKey<String>(
                    'MPFixStationDialogSuggestion|${station.fullName}',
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

  /// Decision 5's notice: the station's `fix` line, edited by _Update_.
  List<Widget> _buildFixedNotice(
    AppLocalizations appLocalizations,
    ThemeData theme,
  ) {
    final THStationIndexEntry? station = _station;
    final THFixStationInfo? info = _info;
    final int? fixLineNumber = info?.fixLineNumber;

    if ((station == null) || (info == null) || (fixLineNumber == null)) {
      return const <Widget>[];
    }

    return <Widget>[
      const SizedBox(height: mpButtonSpace),
      Text(
        appLocalizations.fixStationAlreadyFixed(
          station.fullName,
          p.basename(station.filePath),
          fixLineNumber,
        ),
        key: const ValueKey<String>('MPFixStationDialogAlreadyFixed'),
        style: theme.textTheme.bodySmall,
      ),
      if (info.fixCount > 1)
        Text(
          appLocalizations.fixStationFixedMoreTimes(info.fixCount),
          key: const ValueKey<String>('MPFixStationDialogFixedMoreTimes'),
          style: theme.textTheme.bodySmall,
        ),
    ];
  }

  Widget _buildCoordinates(AppLocalizations appLocalizations) {
    Widget field(
      String key,
      TextEditingController controller,
      String label, {
      FocusNode? focusNode,
    }) {
      return Expanded(
        child: TextField(
          key: ValueKey<String>('MPFixStationDialog$key'),
          controller: controller,
          focusNode: focusNode,
          enabled: !_isBusy,
          inputFormatters: const <TextInputFormatter>[
            MPDecimalSeparatorFormatter(),
          ],
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          decoration: InputDecoration(
            labelText: label,
            errorText: _coordinateError(appLocalizations, controller.text),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field(
              'X',
              _xController,
              appLocalizations.fixStationXLabel,
              focusNode: _xFocusNode,
            ),
            const SizedBox(width: mpButtonSpace),
            field('Y', _yController, appLocalizations.fixStationYLabel),
            const SizedBox(width: mpButtonSpace),
            field('Z', _zController, appLocalizations.fixStationZLabel),
          ],
        ),
        const SizedBox(height: mpFixStationHelperSpace),
        Text(
          appLocalizations.fixStationCoordinatesHelper,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  /// The coordinate system field, with suggestions of the systems Therion
  /// knows.
  Widget _buildSystemField(AppLocalizations appLocalizations) {
    return RawAutocomplete<String>(
      textEditingController: _systemController,
      focusNode: _systemFocusNode,
      optionsBuilder: (TextEditingValue value) =>
          THCoordinateSystemAux.suggestions(value.text, isOutput: false),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            key: const ValueKey<String>('MPFixStationDialogSystem'),
            controller: fieldController,
            focusNode: focusNode,
            enabled: !_isBusy,
            decoration: InputDecoration(
              labelText: appLocalizations.fixStationSystemLabel,
              errorText: _systemError(appLocalizations),
              errorMaxLines: mpFixStationErrorMaxLines,
            ),
            onSubmitted: (_) => onFieldSubmitted(),
          ),
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<String> onSelected,
            Iterable<String> options,
          ) => MPAutocompleteOptionsWidget<String>(
            options: options,
            maxHeight: mpEquateSuggestionsMaxHeight,
            maxWidth: mpFixStationDialogWidth,
            optionBuilder:
                (BuildContext context, String system, bool isHighlighted) =>
                    ListTile(
                      key: ValueKey<String>(
                        'MPFixStationDialogSystemSuggestion|$system',
                      ),
                      dense: true,
                      selected: isHighlighted,
                      title: Text(system),
                      onTap: () => onSelected(system),
                    ),
          ),
    );
  }

  /// The warnings, the lines _Fix_ writes and where, and the error of a
  /// failed _Fix_.
  List<Widget> _buildMessages(
    AppLocalizations appLocalizations,
    ThemeData theme,
    THFixPlan? plan,
  ) {
    final List<String> warnings = _warnings(appLocalizations);
    final String? applyError = _applyError;

    return <Widget>[
      for (final String warning in warnings) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          warning,
          key: const ValueKey<String>('MPFixStationDialogWarning'),
          style: TextStyle(color: theme.colorScheme.tertiary),
        ),
      ],
      if (plan != null) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: const ValueKey<String>('MPFixStationDialogPreview'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appLocalizations.fixStationPreview(
                p.basename(plan.filePath),
                plan.fixLineNumber - 1,
              ),
              style: theme.textTheme.bodySmall,
            ),
            for (final String line in plan.lines)
              Text(
                line.trim(),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: mpMonospaceFontFamily,
                ),
              ),
            Text(
              appLocalizations.fixStationUnsaved(p.basename(plan.filePath)),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
      if (applyError != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          applyError,
          key: const ValueKey<String>('MPFixStationDialogError'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }
}
