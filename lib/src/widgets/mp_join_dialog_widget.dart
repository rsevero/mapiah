// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_autocomplete_options_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_project_command_place_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// A `join` as the dialog has it: its items and options.
typedef MPJoinRequest = ({
  List<THJoinEntry> entries,
  bool isSmooth,
  int? count,
});

/// The places that can hold a `join` of the given items, the default first.
typedef MPJoinPlacesFinder = List<THProjectCommandPlace> Function(
  List<THJoinEntry> entries,
);

/// The `join` line of the given request at the given place, or null.
typedef MPJoinPlanner = THProjectCommandPlan? Function(
  MPJoinRequest request,
  THProjectCommandPlace place,
);

/// Writes the `join` line of the given request at the given place.
typedef MPJoinApplier = Future<THProjectCommandStatus> Function(
  MPJoinRequest request,
  THProjectCommandPlace place,
);

/// Asks for two scraps, or two or more points and lines, with
/// autocompletion from the project's drawings, and writes the `join` line
/// that joins them. Closes with true when the line was added. See
/// `docs/plans/2026-12-22-join-command.md`, phase 3.
class MPJoinDialogWidget extends StatefulWidget {
  /// Gives the project's objects, reading the `.th2` files not read yet;
  /// null when the project changed meanwhile.
  final Future<THJoinIndex?> Function() loadIndex;

  /// Whether the dialog starts with the given object, as when it was opened
  /// from it.
  final bool Function(THJoinObject object) isInitial;

  /// The survey whose objects are suggested first, and that a bare name
  /// prefers.
  final THSurveyNode? preferredSurvey;

  final MPJoinPlacesFinder placesFor;

  final MPJoinPlanner planFor;

  final MPJoinApplier apply;

  const MPJoinDialogWidget({
    super.key,
    required this.loadIndex,
    required this.isInitial,
    required this.placesFor,
    required this.planFor,
    required this.apply,
    this.preferredSurvey,
  });

  @override
  State<MPJoinDialogWidget> createState() => _MPJoinDialogWidgetState();
}

/// An item field: its text, which also holds the line point, and its focus.
class _MPJoinField {
  final TextEditingController controller;

  final FocusNode focusNode = FocusNode();

  _MPJoinField(String text) : controller = TextEditingController(text: text);

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

/// What the dialog shows below its fields: why _Join_ is disabled, or the
/// places and the line it writes.
class _MPJoinState {
  final MPJoinRequest request;

  final List<THProjectCommandPlace> places;

  final THProjectCommandPlace? place;

  final THProjectCommandPlan? plan;

  final String? problem;

  const _MPJoinState({
    required this.request,
    required this.places,
    required this.place,
    required this.plan,
    required this.problem,
  });
}

class _MPJoinDialogWidgetState extends State<MPJoinDialogWidget> {
  final List<_MPJoinField> _fields = <_MPJoinField>[];

  final TextEditingController _countController = TextEditingController();

  final FocusNode _joinFocusNode = FocusNode();

  /// The project's objects; null while they are being read.
  THJoinIndex? _index;

  THProjectCommandPlace? _chosenPlace;

  bool _isSmooth = true;

  String? _error;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _countController.addListener(_onTextChanged);
    unawaited(_loadIndex());
  }

  @override
  void dispose() {
    for (final _MPJoinField field in _fields) {
      field.dispose();
    }
    _countController.dispose();
    _joinFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadIndex() async {
    final THJoinIndex? index = await widget.loadIndex();

    if (!mounted) {
      return;
    }

    setState(() {
      if (index == null) {
        _error = MPLocator().appLocalizations.projectTreeNewFileProjectChanged;

        return;
      }

      _index = index;
      index.objects
          .where(widget.isInitial)
          .forEach((THJoinObject object) => _addField(object.fullName));
      while (_fields.length < mpJoinMinimumItems) {
        _addField('');
      }
    });
  }

  void _addField(String text) {
    final _MPJoinField field = _MPJoinField(text);

    field.controller.addListener(_onTextChanged);
    _fields.add(field);
  }

  void _removeField(int position) {
    assert(_fields.length > mpJoinMinimumItems);
    setState(() {
      _fields.removeAt(position).dispose();
      _error = null;
    });
  }

  void _onTextChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _error = null;
    });
  }

  /// Choosing a suggestion, by click or Enter, goes on to the next empty
  /// field, or to _Join_ when there is none. _Join_ is enabled only once the
  /// dialog rebuilds, so the focus moves after that frame; when it is still
  /// disabled the field keeps the cursor.
  void _onObjectChosen(int position) {
    for (final _MPJoinField field in _fields) {
      if (field.controller.text.trim().isEmpty) {
        field.focusNode.requestFocus();

        return;
      }
    }

    final FocusNode fieldFocusNode = _fields[position].focusNode;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (_joinFocusNode.canRequestFocus) {
        _joinFocusNode.requestFocus();
      } else {
        fieldFocusNode.requestFocus();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  THJoinEntry _entryOf(String text, THJoinIndex index) =>
      THJoinAux.entryOf(text, index, preferredSurvey: widget.preferredSurvey);

  /// The filled fields' items, the places for them, the chosen one, its
  /// line, and why _Join_ can't be pressed, if it can't.
  _MPJoinState _state(AppLocalizations appLocalizations, THJoinIndex index) {
    final List<THJoinEntry> entries = _fields
        .map((_MPJoinField field) => field.controller.text)
        .where((String text) => text.trim().isNotEmpty)
        .map((String text) => _entryOf(text, index))
        .toList();
    final MPJoinRequest request = (
      entries: entries,
      isSmooth: _isSmooth,
      count: _joinsScraps(entries)
          ? int.tryParse(_countController.text.trim())
          : null,
    );
    final List<THProjectCommandPlace> places = widget.placesFor(entries);
    final THProjectCommandPlace? place = THProjectCommandPlaceAux.shownPlace(
      places: places,
      chosen: _chosenPlace,
      preferredSurvey: widget.preferredSurvey,
    );
    final THJoinProblem? joinProblem = THJoinAux.problemOf(
      entries,
      count: request.count,
    );
    final THProjectCommandPlan? plan = (joinProblem != null) || (place == null)
        ? null
        : widget.planFor(request, place);

    return _MPJoinState(
      request: request,
      places: places,
      place: place,
      plan: plan,
      problem: (joinProblem != null)
          ? _problemText(appLocalizations, joinProblem)
          : ((plan == null) ? appLocalizations.joinNoPlace : null),
    );
  }

  /// Whether [entries] name scraps, the only objects `-count` is for.
  static bool _joinsScraps(List<THJoinEntry> entries) =>
      entries.any((THJoinEntry entry) => entry.object?.isScrap ?? false);

  static String _problemText(
    AppLocalizations appLocalizations,
    THJoinProblem problem,
  ) => switch (problem) {
    THJoinProblem.tooFewItems => appLocalizations.joinTooFewItems,
    THJoinProblem.repeatedItems => appLocalizations.joinRepeatedItems,
    THJoinProblem.mixedProjections => appLocalizations.joinMixedProjections,
    THJoinProblem.scrapsWithOtherObjects =>
      appLocalizations.joinScrapsWithOtherObjects,
    THJoinProblem.tooManyScraps => appLocalizations.joinTooManyScraps,
    THJoinProblem.markWithoutLine => appLocalizations.joinMarkWithoutLine,
    THJoinProblem.unknownMark => appLocalizations.joinUnknownMark,
    THJoinProblem.invalidCount => appLocalizations.joinInvalidCount,
  };

  Future<void> _join() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THJoinIndex? index = _index;

    if (_isBusy || (index == null)) {
      return;
    }

    final _MPJoinState state = _state(appLocalizations, index);
    final THProjectCommandPlace? place = state.place;

    if ((state.problem != null) || (place == null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
    });

    final THProjectCommandStatus status = await widget.apply(
      state.request,
      place,
    );

    if (!mounted) {
      return;
    }

    if (status == THProjectCommandStatus.added) {
      Navigator.of(context).pop(true);

      return;
    }

    setState(() {
      _isBusy = false;
      _error = (status == THProjectCommandStatus.failed)
          ? appLocalizations.joinNoPlace
          : appLocalizations.projectTreeNewFileProjectChanged;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final THJoinIndex? index = _index;
    final _MPJoinState? state = (index == null)
        ? null
        : _state(appLocalizations, index);
    final bool canJoin = (state != null) && (state.problem == null) && !_isBusy;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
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
                        appLocalizations.joinDialogTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: mpButtonSpace),
                      if ((index != null) && (state != null))
                        ..._buildContent(appLocalizations, theme, index, state)
                      else if (_error == null)
                        const Center(
                          child: CircularProgressIndicator(
                            key: ValueKey<String>('MPJoinDialogLoading'),
                          ),
                        ),
                      if (_error != null)
                        _buildMessage(
                          _error!,
                          'MPJoinDialogError',
                          theme.colorScheme.error,
                        ),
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
                      key: const ValueKey<String>('MPJoinDialogCancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    FilledButton(
                      key: const ValueKey<String>('MPJoinDialogJoin'),
                      focusNode: _joinFocusNode,
                      onPressed: canJoin ? () => unawaited(_join()) : null,
                      child: Text(appLocalizations.joinButton),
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

  List<Widget> _buildContent(
    AppLocalizations appLocalizations,
    ThemeData theme,
    THJoinIndex index,
    _MPJoinState state,
  ) {
    final THProjectCommandPlan? plan = state.plan;

    return <Widget>[
      if (index.unreadablePaths.isNotEmpty)
        _buildMessage(
          appLocalizations.joinUnreadableFiles(
            index.unreadablePaths.map(p.basename).join(', '),
          ),
          'MPJoinDialogUnreadableFiles',
          theme.colorScheme.error,
        ),
      for (int position = 0; position < _fields.length; position++)
        _buildField(appLocalizations, index, position),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.tonalIcon(
          key: const ValueKey<String>('MPJoinDialogAddItem'),
          onPressed: _isBusy ? null : () => setState(() => _addField('')),
          icon: const Icon(Icons.add),
          label: Text(appLocalizations.joinAddItem),
        ),
      ),
      if (_joinsScraps(state.request.entries))
        TextField(
          key: const ValueKey<String>('MPJoinDialogCount'),
          controller: _countController,
          enabled: !_isBusy,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(mpJoinCountMaxDigits),
          ],
          decoration: InputDecoration(
            labelText: appLocalizations.joinCountLabel,
            helperText: appLocalizations.joinCountHelper,
          ),
        ),
      CheckboxListTile(
        key: const ValueKey<String>('MPJoinDialogSmooth'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(appLocalizations.joinSmooth),
        value: _isSmooth,
        onChanged: _isBusy
            ? null
            : (bool? isSmooth) => setState(() {
                _isSmooth = isSmooth ?? true;
                _error = null;
              }),
      ),
      if (state.places.isNotEmpty)
        MPProjectCommandPlaceWidget(
          dropdownKey: const ValueKey<String>('MPJoinDialogPlace'),
          places: state.places,
          place: state.place,
          onChanged: _isBusy
              ? null
              : (THProjectCommandPlace? place) => setState(() {
                  _chosenPlace = place;
                  _error = null;
                }),
        ),
      if (_isJoinedByTherion(state.request.entries))
        _buildMessage(
          appLocalizations.joinAutomatic,
          'MPJoinDialogAutomatic',
          null,
        ),
      if (plan != null) ...[
        _buildMessage(
          appLocalizations.projectTreeNewFileIncludeLine(
            plan.line.trim(),
            p.basename(plan.filePath),
            plan.lineNumber,
          ),
          'MPJoinDialogPreview',
          null,
        ),
        Text(
          appLocalizations.joinUnsaved(p.basename(plan.filePath)),
          style: theme.textTheme.bodySmall,
        ),
      ] else if (state.request.entries.isNotEmpty && (state.problem != null))
        _buildMessage(
          state.problem!,
          'MPJoinDialogProblem',
          theme.colorScheme.error,
        ),
    ];
  }

  /// Whether Therion joins two lines of [entries] without a `join`.
  static bool _isJoinedByTherion(List<THJoinEntry> entries) {
    final List<THJoinObject> objects = entries
        .map((THJoinEntry entry) => entry.object)
        .nonNulls
        .toList();

    for (int first = 0; first < objects.length; first++) {
      for (int second = first + 1; second < objects.length; second++) {
        if (THJoinAux.isJoinedByTherion(objects[first], objects[second])) {
          return true;
        }
      }
    }

    return false;
  }

  /// A small text, in [color] when it is an error.
  Widget _buildMessage(String text, String key, Color? color) => Padding(
    padding: const EdgeInsets.only(top: mpButtonSpace),
    child: Text(
      text,
      key: ValueKey<String>(key),
      style: (color == null)
          ? Theme.of(context).textTheme.bodySmall
          : TextStyle(color: color),
    ),
  );

  /// The item field at [position], with its suggestions, the choice of its
  /// line point when it names a line, and its remove button while there are
  /// more than [mpJoinMinimumItems] fields.
  Widget _buildField(
    AppLocalizations appLocalizations,
    THJoinIndex index,
    int position,
  ) {
    final _MPJoinField field = _fields[position];
    final String text = field.controller.text.trim();
    final THJoinEntry? entry = text.isEmpty ? null : _entryOf(text, index);
    final List<String?> marks = (entry == null)
        ? const <String?>[]
        : THJoinAux.marksFor(entry);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    String? helperText;

    if (entry != null) {
      final THJoinObject? object = entry.object;

      helperText = <String>[
        if (object == null) appLocalizations.joinUnknownItem,
        if (object?.isNewID ?? false) appLocalizations.joinNewID,
        if (THJoinAux.isPointMisreadByOldTherion(entry))
          appLocalizations.joinMisreadPoint,
      ].join(' ');

      if (helperText.isEmpty) {
        helperText = null;
      }
    }

    return Padding(
      key: ObjectKey(field),
      padding: const EdgeInsets.only(bottom: mpButtonSpace),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: RawAutocomplete<THJoinObject>(
              textEditingController: field.controller,
              focusNode: field.focusNode,
              displayStringForOption: (THJoinObject object) => object.fullName,
              onSelected: (THJoinObject object) => _onObjectChosen(position),
              optionsBuilder: (TextEditingValue value) =>
                  value.text.trim().isEmpty
                  ? const <THJoinObject>[]
                  : THJoinAux.suggestions(
                      value.text,
                      index,
                      preferredSurvey: widget.preferredSurvey,
                    ),
              fieldViewBuilder:
                  (
                    BuildContext context,
                    TextEditingController fieldController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted,
                  ) => TextField(
                    key: ValueKey<String>('MPJoinDialogField|$position'),
                    controller: fieldController,
                    focusNode: focusNode,
                    autofocus:
                        position ==
                        _fields.indexWhere(
                          (_MPJoinField f) => f.controller.text.isEmpty,
                        ),
                    enabled: !_isBusy,
                    decoration: InputDecoration(
                      labelText: appLocalizations.joinItemLabel(position + 1),
                      helperText: helperText,
                      helperMaxLines: mpJoinDialogHelperMaxLines,
                    ),
                    onSubmitted: (_) => onFieldSubmitted(),
                  ),
              optionsViewBuilder: _buildSuggestions,
            ),
          ),
          if (marks.isNotEmpty) ...[
            const SizedBox(width: mpButtonSpace),
            Expanded(
              flex: 2,
              child: _buildLinePoint(
                appLocalizations,
                field,
                position,
                entry!,
                marks,
              ),
            ),
          ],
          if (_fields.length > mpJoinMinimumItems)
            IconButton(
              key: ValueKey<String>('MPJoinDialogRemoveItem|$position'),
              tooltip: appLocalizations.joinRemoveItem,
              style: IconButton.styleFrom(
                backgroundColor: colorScheme.secondaryContainer,
                foregroundColor: colorScheme.onSecondaryContainer,
              ),
              onPressed: _isBusy ? null : () => _removeField(position),
              icon: const Icon(Icons.remove_circle_outline),
            ),
        ],
      ),
    );
  }

  /// The dropdown choosing the line point of [entry]. The field's text holds
  /// it, so typing it there and choosing it here are the same.
  Widget _buildLinePoint(
    AppLocalizations appLocalizations,
    _MPJoinField field,
    int position,
    THJoinEntry entry,
    List<String?> marks,
  ) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: appLocalizations.joinLinePointLabel,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          key: ValueKey<String>('MPJoinDialogLinePoint|$position'),
          value: entry.mark,
          isExpanded: true,
          isDense: true,
          items: <DropdownMenuItem<String?>>[
            for (final String? mark in marks)
              DropdownMenuItem<String?>(
                value: mark,
                child: Text(
                  _markLabel(appLocalizations, mark),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _isBusy
              ? null
              : (String? mark) => field.controller.text = THJoinItem.textOf(
                  THJoinItem.parse(field.controller.text.trim()).object,
                  mark,
                ),
        ),
      ),
    );
  }

  static String _markLabel(AppLocalizations appLocalizations, String? mark) =>
      switch (mark) {
        null => appLocalizations.joinLinePointNearest,
        THJoinAux.startMark => appLocalizations.joinLinePointFirst,
        THJoinAux.endMark => appLocalizations.joinLinePointLast,
        _ => mark,
      };

  /// The suggestions under a field: each object's full name, with what it
  /// is, its scrap and its file.
  Widget _buildSuggestions(
    BuildContext context,
    AutocompleteOnSelected<THJoinObject> onSelected,
    Iterable<THJoinObject> options,
  ) {
    return MPAutocompleteOptionsWidget<THJoinObject>(
      options: options,
      maxHeight: mpEquateSuggestionsMaxHeight,
      maxWidth: mpEquateStationsDialogWidth,
      optionBuilder:
          (BuildContext context, THJoinObject object, bool isHighlighted) =>
              ListTile(
                key: ValueKey<String>(
                  'MPJoinDialogSuggestion|${object.fullName}',
                ),
                dense: true,
                selected: isHighlighted,
                title: Text(object.fullName),
                subtitle: Text(
                  <String>[
                    MPTextToUser.getElementType(object.type),
                    if (!object.isScrap) object.scrapID,
                    p.basename(object.filePath),
                  ].join(', '),
                ),
                onTap: () => onSelected(object),
              ),
    );
  }
}
