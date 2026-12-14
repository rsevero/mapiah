// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_coordinate_system_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_coordinate_systems_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Writes [outputCs] as Therion's output `cs` (null leaves it alone) and
/// each of [inputCs] as the `cs` of its group's `fix` lines.
typedef MPCoordinateSystemsApplier =
    Future<THCoordinateSystemsStatus> Function({
      required String? outputCs,
      required Map<THFixedStationGroup, String?> inputCs,
    });

/// Shows and changes the project's coordinate systems: the output `cs` of
/// the configuration file and the input `cs` of each group of fixed
/// stations, with the other `cs` of the project read only. Closes with
/// true when files were changed. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 6.
class MPCoordinateSystemsDialogWidget extends StatefulWidget {
  final THStationIndex index;

  /// Whether the project's root is a configuration file, the only place an
  /// output `cs` can go.
  final bool showOutput;

  final MPCoordinateSystemsApplier apply;

  const MPCoordinateSystemsDialogWidget({
    super.key,
    required this.index,
    required this.showOutput,
    required this.apply,
  });

  /// Shows the dialog over [context]; true when files were changed.
  static Future<bool?> show(
    BuildContext context, {
    required THStationIndex index,
    required bool showOutput,
    required MPCoordinateSystemsApplier apply,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPCoordinateSystemsDialogWidget(
        index: index,
        showOutput: showOutput,
        apply: apply,
      ),
    );
  }

  @override
  State<MPCoordinateSystemsDialogWidget> createState() =>
      _MPCoordinateSystemsDialogWidgetState();
}

class _MPCoordinateSystemsDialogWidgetState
    extends State<MPCoordinateSystemsDialogWidget> {
  late final TextEditingController _outputController;

  final FocusNode _outputFocusNode = FocusNode();

  final TextEditingController _setAllController = TextEditingController();

  final FocusNode _setAllFocusNode = FocusNode();

  late final List<TextEditingController> _rowControllers;

  late final List<FocusNode> _rowFocusNodes;

  String? _applyError;

  bool _isBusy = false;

  List<THFixedStationGroup> get _groups => widget.index.fixedStationGroups;

  String get _initialOutput =>
      widget.index.outputCsLines.lastOrNull?.system ?? '';

  @override
  void initState() {
    super.initState();
    _outputController = TextEditingController(text: _initialOutput);
    _rowControllers = <TextEditingController>[
      for (final THFixedStationGroup group in _groups)
        TextEditingController(text: group.cs ?? ''),
    ];
    _rowFocusNodes = <FocusNode>[for (final _ in _groups) FocusNode()];
    for (final TextEditingController controller in <TextEditingController>[
      _outputController,
      _setAllController,
      ..._rowControllers,
    ]) {
      controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _outputController,
      _setAllController,
      ..._rowControllers,
    ]) {
      controller.dispose();
    }
    for (final FocusNode focusNode in <FocusNode>[
      _outputFocusNode,
      _setAllFocusNode,
      ..._rowFocusNodes,
    ]) {
      focusNode.dispose();
    }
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

  /// The new output `cs`, or null when it isn't shown or didn't change.
  String? get _outputChange {
    final String text = _outputController.text.trim();

    return (widget.showOutput && (text != _initialOutput.trim())) ? text : null;
  }

  /// The groups whose field changed, with their new system.
  Map<THFixedStationGroup, String?> get _inputChanges {
    final Map<THFixedStationGroup, String?> changes =
        <THFixedStationGroup, String?>{};

    for (int index = 0; index < _groups.length; index++) {
      final THFixedStationGroup group = _groups[index];
      final String text = _rowControllers[index].text.trim();
      final bool isSame = THCoordinateSystemAux.isLocal(text)
          ? THCoordinateSystemAux.isLocal(group.cs)
          : (text == group.cs);

      if (!isSame) {
        changes[group] = THCoordinateSystemAux.isLocal(text) ? null : text;
      }
    }

    return changes;
  }

  /// The error under a field with [text], when it changed from [initial].
  String? _errorOf(
    AppLocalizations appLocalizations,
    String text,
    String initial, {
    required bool isOutput,
  }) {
    final String trimmed = text.trim();

    if ((trimmed == initial.trim()) ||
        (isOutput
            ? THCoordinateSystemAux.isNone(trimmed)
            : THCoordinateSystemAux.isLocal(trimmed))) {
      return null;
    }

    return switch (THCoordinateSystemAux.problemOf(
      trimmed,
      isOutput: isOutput,
    )) {
      null => null,
      THCoordinateSystemProblem.unknown =>
        appLocalizations.coordinateSystemsUnknown,
      THCoordinateSystemProblem.notForOutput =>
        appLocalizations.coordinateSystemsNotForOutput,
    };
  }

  bool _hasErrors(AppLocalizations appLocalizations) {
    if (widget.showOutput &&
        (_errorOf(
              appLocalizations,
              _outputController.text,
              _initialOutput,
              isOutput: true,
            ) !=
            null)) {
      return true;
    }

    for (int index = 0; index < _groups.length; index++) {
      if (_errorOf(
            appLocalizations,
            _rowControllers[index].text,
            _groups[index].cs ?? '',
            isOutput: false,
          ) !=
          null) {
        return true;
      }
    }

    return false;
  }

  /// The warnings of decision 6, for the values in the fields.
  List<String> _warnings(AppLocalizations appLocalizations) {
    final int rowsWithCs = _rowControllers
        .where(
          (TextEditingController c) => !THCoordinateSystemAux.isLocal(c.text),
        )
        .length;
    final int withCs = rowsWithCs + widget.index.otherLocationCs.length;
    final int withoutCs = _rowControllers.length - rowsWithCs;
    final bool hasOutput = !THCoordinateSystemAux.isNone(
      _outputController.text,
    );
    final int outputLines = widget.index.outputCsLines.length;

    return <String>[
      if ((withCs > 0) && (withoutCs > 0))
        appLocalizations.coordinateSystemsWarningMixed,
      if (widget.showOutput && hasOutput && (withCs == 0))
        appLocalizations.coordinateSystemsWarningOutputOnly,
      if (widget.showOutput && !hasOutput && (withCs > 0))
        appLocalizations.coordinateSystemsWarningInputOnly,
      if (outputLines > 1)
        appLocalizations.coordinateSystemsWarningSeveralOutput(outputLines),
    ];
  }

  void _setAll() {
    final String text = _setAllController.text.trim();

    for (final TextEditingController controller in _rowControllers) {
      controller.text = text;
    }
  }

  Future<void> _apply() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    if (_isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THCoordinateSystemsStatus status = await widget.apply(
      outputCs: _outputChange,
      inputCs: _inputChanges,
    );

    if (!mounted) {
      return;
    }

    switch (status) {
      case THCoordinateSystemsStatus.applied:
        Navigator.of(context).pop(true);
      case THCoordinateSystemsStatus.failed:
        setState(() {
          _isBusy = false;
          _applyError = appLocalizations.coordinateSystemsFailed;
        });
      case THCoordinateSystemsStatus.projectChanged:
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
    final bool hasChanges = (_outputChange != null) || _inputChanges.isNotEmpty;
    final bool canApply =
        hasChanges && !_isBusy && !_hasErrors(appLocalizations);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: mpCoordinateSystemsDialogWidth,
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
                        appLocalizations.coordinateSystemsDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (widget.showOutput) ...[
                        const SizedBox(height: mpButtonSpace),
                        _buildOutput(appLocalizations),
                      ],
                      ..._buildInput(appLocalizations, theme),
                      ..._buildOther(appLocalizations, theme),
                      ..._buildNotes(appLocalizations, theme, hasChanges),
                    ],
                  ),
                ),
              ),
              _buildButtons(appLocalizations, canApply),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButtons(AppLocalizations appLocalizations, bool canApply) {
    return MPDialogBottomWidget(
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: mpButtonSpace,
        runSpacing: mpButtonSpace,
        children: [
          TextButton(
            key: const ValueKey<String>('MPCoordinateSystemsDialogCancel'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(appLocalizations.mpButtonCancel),
          ),
          ElevatedButton(
            key: const ValueKey<String>('MPCoordinateSystemsDialogApply'),
            onPressed: canApply ? () => unawaited(_apply()) : null,
            child: Text(appLocalizations.mpButtonApply),
          ),
        ],
      ),
    );
  }

  Widget _buildOutput(AppLocalizations appLocalizations) {
    return _buildSystemField(
      fieldKey: 'MPCoordinateSystemsDialogOutput',
      controller: _outputController,
      focusNode: _outputFocusNode,
      isOutput: true,
      decoration: InputDecoration(
        labelText: appLocalizations.coordinateSystemsOutputLabel,
        helperText: appLocalizations.coordinateSystemsOutputHelper,
        helperMaxLines: 2,
        errorText: _errorOf(
          appLocalizations,
          _outputController.text,
          _initialOutput,
          isOutput: true,
        ),
      ),
    );
  }

  /// The fixed stations: _Set all to_ and one row per group.
  List<Widget> _buildInput(AppLocalizations appLocalizations, ThemeData theme) {
    return <Widget>[
      const SizedBox(height: mpButtonSpace * 2),
      Text(
        appLocalizations.coordinateSystemsInputTitle,
        style: theme.textTheme.titleSmall,
      ),
      const SizedBox(height: mpButtonSpace),
      if (_groups.isEmpty)
        Text(appLocalizations.coordinateSystemsNoFixedStations)
      else ...[
        if (_groups.length > 1) _buildSetAll(appLocalizations),
        for (int index = 0; index < _groups.length; index++)
          _buildRow(appLocalizations, theme, index),
      ],
    ];
  }

  Widget _buildSetAll(AppLocalizations appLocalizations) {
    return Padding(
      padding: const EdgeInsets.only(bottom: mpButtonSpace),
      child: Row(
        children: [
          Expanded(
            child: _buildSystemField(
              fieldKey: 'MPCoordinateSystemsDialogSetAll',
              controller: _setAllController,
              focusNode: _setAllFocusNode,
              isOutput: false,
              decoration: InputDecoration(
                labelText: appLocalizations.coordinateSystemsSetAllLabel,
                hintText: appLocalizations.coordinateSystemsLocalHint,
              ),
            ),
          ),
          const SizedBox(width: mpButtonSpace),
          TextButton(
            key: const ValueKey<String>(
              'MPCoordinateSystemsDialogSetAllButton',
            ),
            onPressed: _isBusy ? null : () => setState(_setAll),
            child: Text(appLocalizations.coordinateSystemsSetAllButton),
          ),
        ],
      ),
    );
  }

  /// A group of fixed stations: their names, where the first `fix` is, and
  /// its `cs` field.
  Widget _buildRow(
    AppLocalizations appLocalizations,
    ThemeData theme,
    int index,
  ) {
    final THFixedStationGroup group = _groups[index];
    final THStationIndexEntry first = group.fixedStations.first;
    final String stations = group.fixedStations
        .map((THStationIndexEntry station) => station.fullName)
        .join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: mpButtonSpace),
      child: _buildSystemField(
        fieldKey: 'MPCoordinateSystemsDialogInputRow|$index',
        controller: _rowControllers[index],
        focusNode: _rowFocusNodes[index],
        isOutput: false,
        decoration: InputDecoration(
          labelText: stations,
          hintText: appLocalizations.coordinateSystemsLocalHint,
          helperText: appLocalizations.coordinateSystemsRowPlace(
            p.basename(first.filePath),
            first.lineNumber,
          ),
          errorText: _errorOf(
            appLocalizations,
            _rowControllers[index].text,
            group.cs ?? '',
            isOutput: false,
          ),
        ),
      ),
    );
  }

  /// The `cs` of layouts, surfaces and imports, read only.
  List<Widget> _buildOther(AppLocalizations appLocalizations, ThemeData theme) {
    final List<THLocationCs> others = widget.index.otherLocationCs;

    if (others.isEmpty) {
      return const <Widget>[];
    }

    return <Widget>[
      const SizedBox(height: mpButtonSpace),
      Text(
        appLocalizations.coordinateSystemsOtherTitle,
        style: theme.textTheme.titleSmall,
      ),
      const SizedBox(height: mpButtonSpace),
      for (int index = 0; index < others.length; index++)
        Text(
          appLocalizations.coordinateSystemsOther(
            others[index].kind.name,
            others[index].system,
            p.basename(others[index].filePath),
            others[index].lineNumber,
          ),
          key: ValueKey<String>('MPCoordinateSystemsDialogOther|$index'),
          style: theme.textTheme.bodySmall,
        ),
    ];
  }

  /// The warnings, the save note once something changed, and the error of
  /// a failed _Apply_.
  List<Widget> _buildNotes(
    AppLocalizations appLocalizations,
    ThemeData theme,
    bool hasChanges,
  ) {
    final List<String> warnings = _warnings(appLocalizations);
    final String? applyError = _applyError;

    return <Widget>[
      if (warnings.isNotEmpty) ...[
        const SizedBox(height: mpButtonSpace),
        Column(
          key: const ValueKey<String>('MPCoordinateSystemsDialogWarnings'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final String warning in warnings)
              Text(
                warning,
                style: TextStyle(color: theme.colorScheme.tertiary),
              ),
          ],
        ),
      ],
      if (hasChanges) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          appLocalizations.coordinateSystemsUnsaved,
          style: theme.textTheme.bodySmall,
        ),
      ],
      if (applyError != null) ...[
        const SizedBox(height: mpButtonSpace),
        Text(
          applyError,
          key: const ValueKey<String>('MPCoordinateSystemsDialogError'),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ],
    ];
  }

  /// A `cs` field, with suggestions of the systems Therion knows (only
  /// those it can output, with [isOutput]).
  Widget _buildSystemField({
    required String fieldKey,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isOutput,
    required InputDecoration decoration,
  }) {
    return RawAutocomplete<String>(
      textEditingController: controller,
      focusNode: focusNode,
      optionsBuilder: (TextEditingValue value) =>
          THCoordinateSystemAux.suggestions(value.text, isOutput: isOutput),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode fieldFocusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            key: ValueKey<String>(fieldKey),
            controller: fieldController,
            focusNode: fieldFocusNode,
            enabled: !_isBusy,
            decoration: decoration,
            onSubmitted: (_) => onFieldSubmitted(),
          ),
      optionsViewBuilder: _buildSuggestions,
    );
  }

  Widget _buildSuggestions(
    BuildContext context,
    AutocompleteOnSelected<String> onSelected,
    Iterable<String> options,
  ) {
    final List<String> systems = options.toList();

    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 4,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: mpEquateSuggestionsMaxHeight,
            maxWidth: mpCoordinateSystemsDialogWidth,
          ),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: systems.length,
            itemBuilder: (BuildContext context, int index) => ListTile(
              key: ValueKey<String>(
                'MPCoordinateSystemsDialogSuggestion|${systems[index]}',
              ),
              dense: true,
              title: Text(systems[index]),
              onTap: () => onSelected(systems[index]),
            ),
          ),
        ),
      ),
    );
  }
}
