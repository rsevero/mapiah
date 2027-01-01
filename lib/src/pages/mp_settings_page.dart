// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/help_button_widget.dart';
import 'package:mapiah/src/widgets/inputs/mp_decimal_separator_formatter.dart';
import 'package:mapiah/src/widgets/inputs/mp_int_spin_box_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_telemetry_consent_dialog.dart';
import 'package:material_ui/material_ui.dart';

class MPSettingsPage extends StatefulWidget {
  const MPSettingsPage({super.key});

  @override
  State<MPSettingsPage> createState() => _MPSettingsPageState();
}

class _MPSettingsPageState extends State<MPSettingsPage> {
  final Map<MPSettingID, dynamic> _draftValues = {};
  final Map<MPSettingID, String?> _errors = {};
  final Map<MPSettingID, int> _fieldRebuildCounters = {};

  final TextEditingController _textEditorFontController =
      TextEditingController();

  /// The field rebuild counter of the font setting when the font field's
  /// text was last set from the draft.
  int? _textEditorFontControllerRebuildCounter;

  bool _isSyncingTextEditorFontController = false;

  @override
  void initState() {
    super.initState();
    _reloadDraftFromController();
    // Usually already done, started when the app opened. Checking fonts
    // here, before the first frame, made the page take 0.7 s to appear.
    unawaited(MPFontAux.findMonospacedFamilies());
    _textEditorFontController.addListener(_onTextEditorFontTextChanged);
  }

  @override
  void dispose() {
    _textEditorFontController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final List<String> sections = _sortedSections(appLocalizations);

    return MPDialogKeysWidget(
      handlesEscape: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(appLocalizations.mpSettingsPageTitle),
          actions: [
            MPHelpButtonWidget(
              context,
              mpHelpPageSettings,
              appLocalizations.mpSettingsPageHelpDialogTitle,
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(mpSettingsPageOuterPadding),
                children: [
                  for (final String section in sections) ...[
                    _buildSectionCard(
                      appLocalizations: appLocalizations,
                      section: section,
                    ),
                    const SizedBox(height: mpSettingsPageSectionSpacing),
                  ],
                ],
              ),
            ),
            MPDialogBottomWidget(
              child: SafeArea(
                top: false,
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      label: appLocalizations.mpButtonSaveAndClose,
                      onPressed: _closeAndSave,
                      role: MPDialogButtonRole.main,
                      style: MPDialogButtonStyle.elevated,
                    ),
                    MPDialogButton(
                      label: appLocalizations.mpButtonApply,
                      onPressed: _applyChanges,
                      role: MPDialogButtonRole.apply,
                      style: MPDialogButtonStyle.elevated,
                    ),
                    MPDialogButton(
                      label: appLocalizations.mpButtonCancel,
                      onPressed: _cancelChanges,
                      role: MPDialogButtonRole.cancel,
                      style: MPDialogButtonStyle.elevated,
                    ),
                    MPDialogButton(
                      label: appLocalizations.mpButtonResetAllSettings,
                      onPressed: _resetAllSettings,
                      role: MPDialogButtonRole.apart,
                      style: MPDialogButtonStyle.elevated,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required AppLocalizations appLocalizations,
    required String section,
  }) {
    final List<MPSettingID> types = _sortedSettingsInSection(
      appLocalizations,
      section,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(mpSettingsPageCardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _localizedSectionName(appLocalizations, section),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: mpSettingsPageFieldSpacing),
            for (final MPSettingID type in types) ...[
              _buildSettingField(appLocalizations, type),
              const SizedBox(height: mpSettingsPageFieldSpacing),
              if (type == MPSettingID.Main_TelemetryConsent) ...[
                TextButton(
                  onPressed: _reviewTelemetryConsent,
                  child: Text(appLocalizations.telemetrySettingsReviewLink),
                ),
                const SizedBox(height: mpSettingsPageFieldSpacing),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// Asks for the telemetry consent again. The answer is saved at once, so the
  /// draft follows it: saving the settings must not bring the old one back.
  Future<void> _reviewTelemetryConsent() async {
    await MPTelemetryConsentDialog.show(context);

    if (!mounted) {
      return;
    }

    setState(() {
      _draftValues[MPSettingID.Main_TelemetryConsent] = mpLocator
          .mpSettingsController
          .getBoolWithDefault(MPSettingID.Main_TelemetryConsent);
    });
  }

  /// Whether [type] can't be changed, since another setting being changed
  /// makes it useless: the block ends of an autocomplete that is off.
  bool _isSettingDisabled(MPSettingID type) {
    switch (type) {
      case MPSettingID.TextEditor_AutocompleteBlockEnds:
        return _draftValues[MPSettingID.TextEditor_Autocomplete] ==
            MPTextEditorAutocomplete.off;
      default:
        return false;
    }
  }

  Widget _buildSettingField(
    AppLocalizations appLocalizations,
    MPSettingID type,
  ) {
    final String settingLabel = _localizedSettingName(appLocalizations, type);

    switch (type.type()) {
      case MPSettingType.bool:
        final TextStyle? switchLabelStyle = Theme.of(context)
            .inputDecorationTheme
            .labelStyle;

        return _buildSettingFieldWithReset(
          appLocalizations: appLocalizations,
          type: type,
          field: _constrainedEditableField(
            SwitchListTile(
              value: (_draftValues[type] as bool?) ?? false,
              title: Text(settingLabel, style: switchLabelStyle),
              onChanged: _isSettingDisabled(type)
                  ? null
                  : (bool value) {
                      setState(() {
                        _draftValues[type] = value;
                      });
                    },
              contentPadding: EdgeInsets.zero,
            ),
          ),
        );
      case MPSettingType.enumeration:
        final List<Enum> enumValues = type
            .enumDefinition()
            .values
            .where(type.enumDefinition().isEnabled)
            .toList();
        final Enum defaultValue = type.enumDefinition().defaultValue;
        final Enum currentValue = enumValues.contains(_draftValues[type])
            ? _draftValues[type] as Enum
            : defaultValue;

        return _buildSettingFieldWithReset(
          appLocalizations: appLocalizations,
          type: type,
          field: _constrainedEditableField(
            _buildDropdownField<Enum>(
              type: type,
              settingLabel: settingLabel,
              currentValue: currentValue,
              labels: <Enum, String>{
                for (final Enum value in enumValues)
                  value: type.enumDefinition().localizedLabel(
                    appLocalizations,
                    value,
                  ),
              },
              onChanged: (Enum? value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _draftValues[type] = value;
                  _errors[type] = null;
                });
              },
            ),
          ),
        );
      case MPSettingType.filePickerExec:
        return _buildSettingFieldWithReset(
          appLocalizations: appLocalizations,
          type: type,
          field: _constrainedEditableField(
            TextFormField(
              key: ValueKey<int>(_fieldRebuildCounters[type] ?? 0),
              initialValue: (_draftValues[type] as String?) ?? '',
              readOnly: true,
              decoration: InputDecoration(
                labelText: settingLabel,
                errorText: _errors[type],
                suffixIcon: IconButton(
                  icon: const Icon(Icons.folder_open),
                  onPressed: () => _pickExecutableForSetting(type),
                ),
              ),
              onTap: () => _pickExecutableForSetting(type),
            ),
          ),
        );
      case MPSettingType.double:
      case MPSettingType.int:
      case MPSettingType.string:
      case MPSettingType.stringList:
        if (type == MPSettingID.TextEditor_FontFamily) {
          return _buildTextEditorFontFamilyField(
            appLocalizations,
            type,
            settingLabel,
          );
        }

        if (type == MPSettingID.Main_LocaleID) {
          final List<String> localeIDs = [
            mpDefaultLocaleID,
            ...AppLocalizations.supportedLocales.map(
              (locale) => locale.languageCode,
            ),
          ];

          final String currentValue =
              (_draftValues[type] as String?) ?? mpDefaultLocaleID;

          return _buildSettingFieldWithReset(
            appLocalizations: appLocalizations,
            type: type,
            field: _constrainedEditableField(
              _buildDropdownField<String>(
                type: type,
                settingLabel: settingLabel,
                currentValue: localeIDs.contains(currentValue)
                    ? currentValue
                    : mpDefaultLocaleID,
                labels: <String, String>{
                  for (final String localeID in localeIDs)
                    localeID: appLocalizations.languageName(localeID),
                },
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _draftValues[type] = value;
                    _errors[type] = null;
                  });
                },
              ),
            ),
          );
        }

        final ({int min, int max})? intRange = MPSettingID.intRanges[type];

        if ((type.type() == MPSettingType.int) && (intRange != null)) {
          return _buildSettingFieldWithReset(
            appLocalizations: appLocalizations,
            type: type,
            field: _constrainedEditableField(
              MPIntSpinBoxWidget(
                key: ValueKey<int>(_fieldRebuildCounters[type] ?? 0),
                label: settingLabel,
                initialText: (_draftValues[type] as String?) ?? '',
                min: intRange.min,
                max: intRange.max,
                errorText: _errors[type],
                onChanged: (String value) {
                  setState(() {
                    _draftValues[type] = value;
                    _errors[type] = _validateTextDraftValue(
                      appLocalizations,
                      type,
                      value,
                    );
                  });
                },
              ),
            ),
          );
        }

        return _buildSettingFieldWithReset(
          appLocalizations: appLocalizations,
          type: type,
          field: _constrainedEditableField(
            TextFormField(
              key: ValueKey<int>(_fieldRebuildCounters[type] ?? 0),
              initialValue: (_draftValues[type] as String?) ?? '',
              decoration: InputDecoration(
                labelText: settingLabel,
                errorText: _errors[type],
              ),
              inputFormatters: (type.type() == MPSettingType.double)
                  ? const <TextInputFormatter>[MPDecimalSeparatorFormatter()]
                  : null,
              onChanged: (String value) {
                setState(() {
                  _draftValues[type] = value;
                  _errors[type] = _validateTextDraftValue(
                    appLocalizations,
                    type,
                    value,
                  );
                });
              },
            ),
          ),
        );
    }
  }

  /// The text editor font: a text field that suggests the installed
  /// monospaced fonts, a preview line drawn in the font, and a warning when
  /// the font isn't installed or isn't monospaced. The built-in font is
  /// shown by its label and stored as [mpTextEditorBuiltInFontFamilySetting].
  Widget _buildTextEditorFontFamilyField(
    AppLocalizations appLocalizations,
    MPSettingID type,
    String settingLabel,
  ) {
    final String builtInLabel =
        appLocalizations.mpSettingsTextEditorFontBuiltIn;
    final String draft =
        (_draftValues[type] as String?)?.trim() ??
        mpTextEditorBuiltInFontFamilySetting;
    final String family = draft.isEmpty ? mpMonospaceFontFamily : draft;
    final String? warning = _textEditorFontWarning(appLocalizations, family);

    String optionLabel(String option) =>
        (option == mpMonospaceFontFamily) ? builtInLabel : option;

    _syncTextEditorFontController(
      _fieldRebuildCounters[type] ?? 0,
      draft.isEmpty ? builtInLabel : draft,
    );

    return _buildSettingFieldWithReset(
      appLocalizations: appLocalizations,
      type: type,
      field: _constrainedEditableField(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The installed fonts are added as they are found.
            ValueListenableBuilder<List<String>>(
              valueListenable: MPFontAux.monospacedFamilies,
              builder:
                  (
                    BuildContext context,
                    List<String> fontFamilies,
                    Widget? child,
                  ) => DropdownMenu<String>(
                    key: const ValueKey<String>(
                      'MPSettingsPage|TextEditorFontFamily',
                    ),
                    controller: _textEditorFontController,
                    label: Text(settingLabel),
                    // The app's field look, as the other dropdowns have,
                    // instead of DropdownMenu's own outlined border.
                    inputDecorationTheme: Theme.of(context)
                        .inputDecorationTheme,
                    // Editable, to type any installed font; the list filters
                    // only as the user types, so the arrow always lists
                    // every font.
                    requestFocusOnTap: true,
                    enableFilter: true,
                    menuHeight: mpSettingsTextEditorFontMenuHeight,
                    dropdownMenuEntries: [
                      for (final String option in fontFamilies)
                        DropdownMenuEntry<String>(
                          value: option,
                          label: optionLabel(option),
                        ),
                    ],
                  ),
            ),
            const SizedBox(height: mpSettingsPageFieldSpacing),
            Text(
              mpTextEditorFontPreviewText,
              key: const ValueKey<String>(
                'MPSettingsPage|TextEditorFontFamilyPreview',
              ),
              style: TextStyle(
                fontFamily: family,
                fontFamilyFallback: MPFontAux.fallbackFor(family),
                fontSize: _draftTextEditorFontSize(),
              ),
            ),
            if (warning != null) ...[
              const SizedBox(height: mpSettingsPageFieldSpacing),
              Text(
                warning,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Shows [text] in the font field when the draft was reloaded or reset,
  /// that is, when [rebuildCounter] changed, without treating it as typing.
  void _syncTextEditorFontController(int rebuildCounter, String text) {
    if (rebuildCounter == _textEditorFontControllerRebuildCounter) {
      return;
    }

    _textEditorFontControllerRebuildCounter = rebuildCounter;
    _isSyncingTextEditorFontController = true;
    _textEditorFontController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _isSyncingTextEditorFontController = false;
  }

  /// Typing in the font field, or choosing a font, sets the draft: the
  /// built-in font's label is stored as
  /// [mpTextEditorBuiltInFontFamilySetting].
  void _onTextEditorFontTextChanged() {
    if (_isSyncingTextEditorFontController) {
      return;
    }

    final String trimmed = _textEditorFontController.text.trim();
    final String draft =
        (trimmed == mpLocator.appLocalizations.mpSettingsTextEditorFontBuiltIn)
        ? mpTextEditorBuiltInFontFamilySetting
        : trimmed;

    if (draft == _draftValues[MPSettingID.TextEditor_FontFamily]) {
      return;
    }

    setState(() {
      _draftValues[MPSettingID.TextEditor_FontFamily] = draft;
    });
  }

  String? _textEditorFontWarning(
    AppLocalizations appLocalizations,
    String family,
  ) {
    if (family == mpMonospaceFontFamily) {
      return null;
    }

    if (!MPFontAux.isFontFamilyAvailable(family)) {
      return appLocalizations.mpSettingsTextEditorFontNotFound;
    }

    if (!MPFontAux.isMonospaced(family)) {
      return appLocalizations.mpSettingsTextEditorFontNotMonospaced;
    }

    return null;
  }

  /// The font size typed in the draft, for the font preview; the saved size
  /// while the draft isn't a number.
  double _draftTextEditorFontSize() {
    final double? draftSize = double.tryParse(
      (_draftValues[MPSettingID.TextEditor_FontSize] as String?)?.trim() ?? '',
    );

    if (draftSize == null) {
      return mpLocator.mpSettingsController.textEditorFontSize;
    }

    return draftSize.clamp(mpTextEditorMinFontSize, mpTextEditorMaxFontSize);
  }

  Future<void> _pickExecutableForSetting(MPSettingID type) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String dialogTitle = _localizedSettingName(appLocalizations, type);
    final String? pickedPath = await MPDialogAux.pickExecutableFilePath(
      context,
      dialogTitle: dialogTitle,
    );

    if (!mounted || (pickedPath == null)) {
      return;
    }

    setState(() {
      _draftValues[type] = pickedPath;
      _errors[type] = null;
      _incrementFieldRebuildCounter(type);
    });
  }

  Widget _buildSettingFieldWithReset({
    required AppLocalizations appLocalizations,
    required MPSettingID type,
    required Widget field,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: field),
        const SizedBox(width: mpSettingsPageButtonSpacing),
        IconButton(
          onPressed: () => _resetSingleSetting(type),
          tooltip: appLocalizations.thMultipleChoicePlaceDefault,
          icon: const Icon(Icons.restart_alt),
        ),
      ],
    );
  }

  String? _validateTextDraftValue(
    AppLocalizations appLocalizations,
    MPSettingID type,
    String value,
  ) {
    final String raw = value.trim();

    switch (type.type()) {
      case MPSettingType.double:
        return double.tryParse(raw) == null
            ? appLocalizations.mpSettingsInvalidNumber
            : null;
      case MPSettingType.enumeration:
        return null;
      case MPSettingType.int:
        final int? intValue = int.tryParse(raw);

        if (intValue == null) {
          return appLocalizations.mpSettingsInvalidInteger;
        }

        final ({int min, int max})? range = MPSettingID.intRanges[type];

        if ((range != null) &&
            ((intValue < range.min) || (intValue > range.max))) {
          return appLocalizations.mpSettingsIntegerOutOfRange(
            range.min,
            range.max,
          );
        }

        return null;
      case MPSettingType.bool:
      case MPSettingType.string:
      case MPSettingType.stringList:
      case MPSettingType.filePickerExec:
        return null;
    }
  }

  /// A menu of [labels]. Where the window is narrower than the chosen label,
  /// the field cuts it, and the open menu shows it whole, on more lines.
  Widget _buildDropdownField<T>({
    required MPSettingID type,
    required String settingLabel,
    required T currentValue,
    required Map<T, String> labels,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      key: ValueKey<int>(_fieldRebuildCounters[type] ?? 0),
      initialValue: currentValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: settingLabel),
      items: <DropdownMenuItem<T>>[
        for (final MapEntry<T, String> entry in labels.entries)
          DropdownMenuItem<T>(value: entry.key, child: Text(entry.value)),
      ],
      selectedItemBuilder: (BuildContext context) => <Widget>[
        for (final String label in labels.values)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _constrainedEditableField(Widget child) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minWidth = mpSettingsEditableFieldMinWidth;
        final double maxWidth = constraints.maxWidth;

        return Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: minWidth <= maxWidth ? minWidth : maxWidth,
              maxWidth: maxWidth,
            ),
            child: IntrinsicWidth(child: child),
          ),
        );
      },
    );
  }

  void _reloadDraftFromController() {
    final settingsController = mpLocator.mpSettingsController;

    _draftValues.clear();
    _errors.clear();

    for (final MPSettingID type in MPSettingID.values) {
      if (!type.isInSettingsPage) {
        continue;
      }

      switch (type.type()) {
        case MPSettingType.bool:
          _draftValues[type] = settingsController.getBoolWithDefault(type);
        case MPSettingType.double:
          _draftValues[type] = settingsController
              .getDoubleWithDefault(type)
              .toString();
        case MPSettingType.enumeration:
          _draftValues[type] = settingsController.getEnumWithDefault(type);
        case MPSettingType.int:
          _draftValues[type] = settingsController
              .getIntWithDefault(type)
              .toString();
        case MPSettingType.string:
          _draftValues[type] = settingsController.getStringWithDefault(type);
        case MPSettingType.stringList:
          _draftValues[type] = settingsController
              .getStringListWithDefault(type)
              .join(mpSettingsStringListSeparator);
        case MPSettingType.filePickerExec:
          _draftValues[type] = settingsController.getStringWithDefault(type);
      }

      _incrementFieldRebuildCounter(type);
    }
  }

  void _resetSingleSetting(MPSettingID type) {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    setState(() {
      switch (type.type()) {
        case MPSettingType.bool:
          _draftValues[type] = settingsController.getDefaultBool(type);
        case MPSettingType.double:
          _draftValues[type] = settingsController
              .getDefaultDouble(type)
              .toString();
        case MPSettingType.enumeration:
          _draftValues[type] = settingsController.getDefaultEnum(type);
        case MPSettingType.int:
          _draftValues[type] = settingsController
              .getDefaultInt(type)
              .toString();
        case MPSettingType.string:
          _draftValues[type] = settingsController.getDefaultString(type);
        case MPSettingType.stringList:
          _draftValues[type] = settingsController
              .getDefaultStringList(type)
              .join(mpSettingsStringListSeparator);
        case MPSettingType.filePickerExec:
          _draftValues[type] = settingsController.getDefaultString(type);
      }

      _errors[type] = null;
      _incrementFieldRebuildCounter(type);
    });
  }

  void _resetAllSettings() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    setState(() {
      _errors.clear();

      for (final MPSettingID type in MPSettingID.values) {
        if (!type.isInSettingsPage) {
          continue;
        }

        switch (type.type()) {
          case MPSettingType.bool:
            _draftValues[type] = settingsController.getDefaultBool(type);
          case MPSettingType.double:
            _draftValues[type] = settingsController
                .getDefaultDouble(type)
                .toString();
          case MPSettingType.enumeration:
            _draftValues[type] = settingsController.getDefaultEnum(type);
          case MPSettingType.int:
            _draftValues[type] = settingsController
                .getDefaultInt(type)
                .toString();
          case MPSettingType.string:
            _draftValues[type] = settingsController.getDefaultString(type);
          case MPSettingType.stringList:
            _draftValues[type] = settingsController
                .getDefaultStringList(type)
                .join(mpSettingsStringListSeparator);
          case MPSettingType.filePickerExec:
            _draftValues[type] = settingsController.getDefaultString(type);
        }

        _incrementFieldRebuildCounter(type);
      }
    });

    mpLocator.mpGeneralController.triggerAllOpenTH2FilesRedraw();
  }

  void _incrementFieldRebuildCounter(MPSettingID type) {
    final int current = _fieldRebuildCounters[type] ?? mpMinimumInt;

    _fieldRebuildCounters[type] = current + 1;
  }

  void _cancelChanges() {
    Navigator.of(context).pop();
  }

  void _closeAndSave() {
    final bool isApplied = _applyChanges();

    if (isApplied) {
      Navigator.of(context).pop();
    }
  }

  bool _applyChanges() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final Map<MPSettingID, String?> newErrors = {};

    for (final MPSettingID type in MPSettingID.values) {
      if (!type.isInSettingsPage) {
        continue;
      }

      switch (type.type()) {
        case MPSettingType.bool:
          final bool boolValue = (_draftValues[type] as bool?) ?? false;

          if (type == MPSettingID.Main_TelemetryConsent) {
            /// Only a changed choice is an answer: each one is sent to the
            /// server, and the first question is asked until it has one.
            if (boolValue != settingsController.getBoolWithDefault(type)) {
              mpLocator.mpTelemetryController.setConsent(boolValue);
            }
          } else {
            settingsController.setBool(type, boolValue);
          }
        case MPSettingType.double:
          final String raw = (_draftValues[type] as String?)?.trim() ?? '';
          final String? error = _validateTextDraftValue(
            appLocalizations,
            type,
            raw,
          );

          if (error != null) {
            newErrors[type] = error;
            continue;
          }

          final double? value = double.tryParse(raw);

          if (value == null) {
            continue;
          }

          settingsController.setDouble(type, value);
        case MPSettingType.enumeration:
          final Enum? value = _draftValues[type] as Enum?;

          if (value == null) {
            continue;
          }

          settingsController.setEnum(type, value);
        case MPSettingType.int:
          final String raw = (_draftValues[type] as String?)?.trim() ?? '';
          final String? error = _validateTextDraftValue(
            appLocalizations,
            type,
            raw,
          );

          if (error != null) {
            newErrors[type] = error;
            continue;
          }

          final int? value = int.tryParse(raw);

          if (value == null) {
            continue;
          }

          settingsController.setInt(type, value);
        case MPSettingType.string:
          settingsController.setString(
            type,
            (_draftValues[type] as String?) ?? '',
          );
        case MPSettingType.stringList:
          final String raw = (_draftValues[type] as String?) ?? '';
          final List<String> values = raw
              .split(',')
              .map((String entry) => entry.trim())
              .where((String entry) => entry.isNotEmpty)
              .toList();
          settingsController.setStringList(type, values);
        case MPSettingType.filePickerExec:
          settingsController.setString(
            type,
            (_draftValues[type] as String?) ?? '',
          );
      }
    }

    setState(() {
      _errors
        ..clear()
        ..addAll(newErrors);
    });

    final bool isApplied = newErrors.isEmpty;

    if (isApplied) {
      mpLocator.mpRecentProjectsController.trimToCount();
      mpLocator.mpGeneralController.triggerAllOpenTH2FilesRedraw();
    }

    return isApplied;
  }

  List<String> _sortedSections(AppLocalizations appLocalizations) {
    final Set<String> sectionSet = MPSettingID.values
        .where((MPSettingID type) => type.isInSettingsPage)
        .map((MPSettingID type) => type.section())
        .toSet();

    final List<String> sections = sectionSet.toList();

    sections.sort((String a, String b) {
      if ((a == mpSettingsMainSection) && (b != mpSettingsMainSection)) {
        return -1;
      }
      if ((a != mpSettingsMainSection) && (b == mpSettingsMainSection)) {
        return 1;
      }

      final String localizedA = _localizedSectionName(appLocalizations, a);
      final String localizedB = _localizedSectionName(appLocalizations, b);

      return localizedA.toLowerCase().compareTo(localizedB.toLowerCase());
    });

    return sections;
  }

  List<MPSettingID> _sortedSettingsInSection(
    AppLocalizations appLocalizations,
    String section,
  ) {
    final List<MPSettingID> settings = MPSettingID.values
        .where(
          (MPSettingID type) =>
              type.isInSettingsPage && (type.section() == section),
        )
        .toList();

    settings.sort((MPSettingID a, MPSettingID b) {
      final String localizedA = _localizedSettingName(appLocalizations, a);
      final String localizedB = _localizedSettingName(appLocalizations, b);

      return localizedA.toLowerCase().compareTo(localizedB.toLowerCase());
    });

    return settings;
  }

  String _localizedSectionName(
    AppLocalizations appLocalizations,
    String section,
  ) {
    switch (section) {
      case mpSettingsMainSection:
        return appLocalizations.mpSettingsSectionMain;
      case mpSettingsTherionSection:
        return appLocalizations.mpSettingsSectionTherion;
      case mpSettingsTH2EditSection:
        return appLocalizations.mpSettingsSectionTH2Edit;
      case mpSettingsTextEditorSection:
        return appLocalizations.mpSettingsSectionTextEditor;
      case mpSettingsProjectTreeSection:
        return appLocalizations.mpSettingsSectionProjectTree;
      default:
        return _camelCaseToLabel(section);
    }
  }

  String _localizedSettingName(
    AppLocalizations appLocalizations,
    MPSettingID type,
  ) {
    final String name = type.name;

    if (name.startsWith("${mpSettingsInternalSection}_")) {
      return _camelCaseToLabel(type.id());
    }

    switch (type) {
      case MPSettingID.Main_AutoSaveIntervalMinutes:
        return appLocalizations.mpSettingsSettingMainAutoSaveIntervalMinutes;
      case MPSettingID.Main_LocaleID:
        return appLocalizations.mpSettingsSettingMainLocaleID;
      case MPSettingID.Main_RecentProjectsCount:
        return appLocalizations.mpSettingsSettingMainRecentProjectsCount;
      case MPSettingID.Main_TelemetryConsent:
        return appLocalizations.telemetrySettingsToggleLabel;
      case MPSettingID.ProjectTree_DefaultView:
        return appLocalizations.mpSettingsSettingProjectTreeDefaultView;
      case MPSettingID.ProjectTree_SidebarWidth:
        return appLocalizations.mpSettingsSettingProjectTreeSidebarWidth;
      case MPSettingID.Therion_DebugLog1:
        return appLocalizations.mpSettingsSettingTherionDebugLog1;
      case MPSettingID.Therion_ExecutablePath:
        return appLocalizations.mpSettingsSettingMainTherionExecutablePath;
      case MPSettingID.Therion_RunParameters:
        return appLocalizations.mpSettingsSettingMainTherionRunParameters;
      case MPSettingID.TH2Edit_AreaPatternOpacityPercent:
        return appLocalizations
            .mpSettingsSettingTH2EditAreaPatternOpacityPercent;
      case MPSettingID.TH2Edit_AreaSymbolUnit:
        return appLocalizations.mpSettingsSettingTH2EditAreaSymbolUnit;
      case MPSettingID.TH2Edit_EnableElementTransforms:
        return appLocalizations.mpSettingsSettingTH2EditEnableElementTransforms;
      case MPSettingID.TH2Edit_EnableSnap:
        return appLocalizations.mpSettingsSettingTH2EditEnableSnap;
      case MPSettingID.TH2Edit_EnableSpecialBorderForIDSet:
        return appLocalizations
            .mpSettingsSettingTH2EditEnableSpecialBorderForIDSet;
      case MPSettingID.TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize:
        return appLocalizations
            .mpSettingsSettingTH2EditEnableSpecialBorderForSlopeLineWithoutLSize;
      case MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff:
        return appLocalizations
            .mpSettingsSettingTH2EditEnableSpecialBorderForVisibilityOff;
      case MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements:
        return appLocalizations
            .mpSettingsSettingTH2EditExpandScrapsOfSelectedElements;
      case MPSettingID.TH2Edit_KeepJunkLines:
        return appLocalizations.mpSettingsSettingTH2EditKeepJunkLines;
      case MPSettingID.TH2Edit_LineThickness:
        return appLocalizations.mpSettingsSettingTH2EditLineThickness;
      case MPSettingID.TH2Edit_LoupeMagnification:
        return appLocalizations.mpSettingsSettingTH2EditLoupeMagnification;
      case MPSettingID.TH2Edit_NewLineCreationMethod:
        return appLocalizations.mpSettingsSettingTH2EditNewLineCreationMethod;
      case MPSettingID.TH2Edit_NudgeFactor:
        return appLocalizations.mpSettingsSettingTH2EditNudgeFactor;
      case MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode:
        return appLocalizations
            .mpSettingsSettingTH2EditOpenFilesWithWarningsInTextMode;
      case MPSettingID.TH2Edit_PanMouseButton:
        return appLocalizations.mpSettingsSettingTH2EditPanMouseButton;
      case MPSettingID.TH2Edit_PointRadius:
        return appLocalizations.mpSettingsSettingTH2EditPointRadius;
      case MPSettingID.TH2Edit_PointSymbolUnit:
        return appLocalizations.mpSettingsSettingTH2EditPointSymbolUnit;
      case MPSettingID.TH2Edit_SelectionTolerance:
        return appLocalizations.mpSettingsSettingTH2EditSelectionTolerance;
      case MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines:
        return appLocalizations
            .mpSettingsSettingTH2EditShowDirectionTicksOnNonSelectedLines;
      case MPSettingID.TH2Edit_ShowLastUsedPLATypeButtons:
        return appLocalizations
            .mpSettingsSettingTH2EditShowLastUsedPLATypeButtons;
      case MPSettingID.TH2Edit_ShowLinePoints:
        return appLocalizations.mpSettingsSettingTH2EditShowLinePoints;
      case MPSettingID.TH2Edit_ShowLoupe:
        return appLocalizations.mpSettingsSettingTH2EditShowLoupe;
      case MPSettingID.TH2Edit_SnapAngle:
        return appLocalizations.mpSettingsSettingTH2EditSnapAngle;
      case MPSettingID.TH2Edit_TwoFingerDragSpeed:
        return appLocalizations.mpSettingsSettingTH2EditTwoFingerDragSpeed;
      case MPSettingID.TH2Edit_LineSymbolUnit:
        return appLocalizations.mpSettingsSettingTH2EditLineSymbolUnit;
      case MPSettingID.TH2Edit_VisualizationMethod:
        return appLocalizations.mpSettingsSettingTH2EditVisualizationMethod;
      case MPSettingID.TH2Edit_WriteScrapIDOnEndscrap:
        return appLocalizations.mpSettingsSettingTH2EditWriteScrapIDOnEndscrap;
      case MPSettingID.TextEditor_Autocomplete:
        return appLocalizations.mpSettingsSettingTextEditorAutocomplete;
      case MPSettingID.TextEditor_AutocompleteBlockEnds:
        return appLocalizations
            .mpSettingsSettingTextEditorAutocompleteBlockEnds;
      case MPSettingID.TextEditor_FontFamily:
        return appLocalizations.mpSettingsSettingTextEditorFontFamily;
      case MPSettingID.TextEditor_FontSize:
        return appLocalizations.mpSettingsSettingTextEditorFontSize;
      default:
        throw UnimplementedError(
          'At MPSettingsPage._localizedSettingName(): no localized name defined for setting type "$type"',
        );
    }
  }

  String _camelCaseToLabel(String value) {
    final String separated = value
        .replaceAll('_', ' ')
        .replaceAllMapped(
          RegExp(r'(?<!^)([A-Z])'),
          (Match m) => ' ${m.group(1)}',
        );

    if (separated.isEmpty) {
      return separated;
    }

    return '${separated[0].toUpperCase()}${separated.substring(1)}';
  }
}
