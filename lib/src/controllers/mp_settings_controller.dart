// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/auxiliary/mp_therion_cache.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/controllers/types/mp_window_placement.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

part 'mp_settings_controller.g.dart';

class MPSettingsController = MPSettingsControllerBase
    with _$MPSettingsController;

abstract class MPSettingsControllerBase with Store {
  @readonly
  bool _isTherionAvailable = true;

  /// Set when Therion isn't available because the executable found fails to
  /// run; null when none was found.
  @readonly
  MPTherionRunFailure? _therionRunFailure;

  /// Set by [setTherionAvailableForTesting], so a later availability probe
  /// does not overwrite the test's value.
  bool _isTherionAvailabilityOverriddenForTesting = false;

  /// Overrides [isTherionAvailable] for tests, which must not depend on a
  /// Therion executable being installed.
  @visibleForTesting
  void setTherionAvailableForTesting(
    bool isAvailable, {
    MPTherionRunFailure? failure,
  }) {
    _isTherionAvailabilityOverriddenForTesting = true;
    runInAction(() {
      _isTherionAvailable = isAvailable;
      _therionRunFailure = isAvailable ? null : failure;
    });
  }

  /// Undoes [setTherionAvailableForTesting], so availability checks count
  /// again.
  @visibleForTesting
  void clearTherionAvailabilityOverrideForTesting() {
    _isTherionAvailabilityOverriddenForTesting = false;
  }

  Locale get locale {
    final String localIDSetting = getStringWithDefault(
      MPSettingID.Main_LocaleID,
    );
    final String localeID = (localIDSetting == mpDefaultLocaleID)
        ? _getSystemLocaleID()
        : localIDSetting;

    return Locale(localeID);
  }

  final Map<MPSettingID, bool> _boolSettings = {};
  final Map<MPSettingID, double> _doubleSettings = {};
  final Map<MPSettingID, Enum> _enumSettings = {};
  final Map<MPSettingID, int> _intSettings = {};
  final Map<MPSettingID, String> _stringSettings = {};
  final Map<MPSettingID, List<String>> _stringListSettings = {};

  /// The default default value for bools is mpDefaultDefaultBoolSetting. Only
  /// settings that differ from that should be included here.
  static const Map<MPSettingID, bool> _boolDefaultSettings = {
    MPSettingID.TH2Edit_EnableSnap: true,
    MPSettingID.TH2Edit_EnableSpecialBorderForIDSet: true,
    MPSettingID.TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize: true,
    MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff: true,
    MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements: true,
    MPSettingID.TH2Edit_ShowLastUsedPLATypeButtons: true,
    MPSettingID.TH2Edit_ShowLinePoints: true,
    MPSettingID.TH2Edit_ShowLoupe: true,
    MPSettingID.TH2Edit_WriteScrapIDOnEndscrap: true,
    MPSettingID.TextEditor_AutocompleteBlockEnds: true,
  };

  bool get isTherionDebugLog1Enabled {
    return getBoolWithDefault(MPSettingID.Therion_DebugLog1);
  }

  MPTH2EditVisualizationMethod get tH2EditVisualizationMethod {
    return getEnumWithDefault(MPSettingID.TH2Edit_VisualizationMethod)
        as MPTH2EditVisualizationMethod;
  }

  MPWindowPlacement get windowPlacement {
    final String storedValue = getStringWithDefault(
      MPSettingID.Internal_WindowPlacement,
    );

    return MPWindowPlacement.tryParse(storedValue) ??
        const MPWindowPlacement.maximized();
  }

  bool get isTH2EditSpecialBorderForIDSetEnabled {
    return getBoolWithDefault(MPSettingID.TH2Edit_EnableSpecialBorderForIDSet);
  }

  bool get isTH2EditSpecialBorderForSlopeLineWithoutLSizeEnabled {
    return getBoolWithDefault(
      MPSettingID.TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize,
    );
  }

  bool get isTH2EditSpecialBorderForVisibilityOffEnabled {
    return getBoolWithDefault(
      MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff,
    );
  }

  /// Whether selecting an element expands its scrap in the project tree.
  bool get expandScrapsOfSelectedElements {
    return getBoolWithDefault(
      MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements,
    );
  }

  /// Whether Mapiah adds the scrap's ID to the `endscrap` of the scraps it
  /// creates or renames.
  bool get writeScrapIDOnEndscrap {
    return getBoolWithDefault(MPSettingID.TH2Edit_WriteScrapIDOnEndscrap);
  }

  /// The font size of the text editors, clamped to
  /// [mpTextEditorMinFontSize]..[mpTextEditorMaxFontSize] so a stored value
  /// that is too small or too large can't make the editor unusable.
  double get textEditorFontSize {
    return getDoubleWithDefault(MPSettingID.TextEditor_FontSize)
        .clamp(mpTextEditorMinFontSize, mpTextEditorMaxFontSize);
  }

  /// Whether what is drawn or moved snaps to the snap targets of its file.
  bool get isSnapEnabled {
    return getBoolWithDefault(MPSettingID.TH2Edit_EnableSnap);
  }

  /// Whether the zoom loupe shows over the drawing area.
  bool get showLoupe {
    return getBoolWithDefault(MPSettingID.TH2Edit_ShowLoupe);
  }

  /// The zoom loupe's magnification, relative to the current zoom, clamped
  /// to [mpLoupeMinMagnification]..[mpLoupeMaxMagnification].
  double get loupeMagnification {
    return getDoubleWithDefault(MPSettingID.TH2Edit_LoupeMagnification)
        .clamp(mpLoupeMinMagnification, mpLoupeMaxMagnification);
  }

  /// The multiplier of how far a two-finger trackpad drag moves the
  /// drawing, clamped to [mpTwoFingerDragSpeedMin]..[mpTwoFingerDragSpeedMax]
  /// so a stored value can't stop or reverse the drag.
  double get twoFingerDragSpeed {
    final double value = getDoubleWithDefault(
      MPSettingID.TH2Edit_TwoFingerDragSpeed,
    );

    return value.isFinite
        ? value.clamp(mpTwoFingerDragSpeedMin, mpTwoFingerDragSpeedMax)
        : mpTwoFingerDragSpeedDefault;
  }

  /// Where the user put the zoom loupe, as fractions of the free room of the
  /// drawing area (see [MPLoupeAux.rect]), or null for its default place.
  Offset? get loupePositionFraction {
    return MPLoupeAux.parsePosition(
      getStringWithDefault(MPSettingID.Internal_LoupePosition),
    );
  }

  /// The opacity, in percent, of a Therion area's fill, clamped to
  /// [mpAreaPatternOpacityMinPercent]..[mpAreaPatternOpacityMaxPercent].
  int get areaPatternOpacityPercent {
    return getIntWithDefault(MPSettingID.TH2Edit_AreaPatternOpacityPercent)
        .clamp(mpAreaPatternOpacityMinPercent, mpAreaPatternOpacityMaxPercent);
  }

  /// [areaPatternOpacityPercent] as an opacity from 0.0 to 1.0.
  double get areaPatternOpacity {
    return areaPatternOpacityPercent / 100;
  }

  /// How many projects the recent projects list keeps, clamped to
  /// [mpRecentProjectsMinCount]..[mpRecentProjectsMaxCount].
  int get recentProjectsCount {
    return getIntWithDefault(MPSettingID.Main_RecentProjectsCount)
        .clamp(mpRecentProjectsMinCount, mpRecentProjectsMaxCount);
  }

  /// The minutes between auto save backups, clamped to
  /// [mpAutosaveMinIntervalMinutes]..[mpAutosaveMaxIntervalMinutes]; 0
  /// turns backups off.
  int get autosaveIntervalMinutes {
    return getIntWithDefault(MPSettingID.Main_AutoSaveIntervalMinutes)
        .clamp(mpAutosaveMinIntervalMinutes, mpAutosaveMaxIntervalMinutes);
  }

  /// When the text editors' autocomplete list opens.
  MPTextEditorAutocomplete get textEditorAutocomplete {
    return getEnumWithDefault(MPSettingID.TextEditor_Autocomplete)
        as MPTextEditorAutocomplete;
  }

  /// Whether inserting a block opener from the autocomplete list also adds
  /// the block's `end…` below it.
  bool get textEditorAutocompleteBlockEnds {
    return getBoolWithDefault(MPSettingID.TextEditor_AutocompleteBlockEnds);
  }

  /// The font family of the file text in the text editors: the stored
  /// family name, trimmed, or the bundled [mpMonospaceFontFamily] when none
  /// was chosen.
  String get textEditorFontFamily {
    final String storedValue = getStringWithDefault(
      MPSettingID.TextEditor_FontFamily,
    ).trim();

    return storedValue.isEmpty ? mpMonospaceFontFamily : storedValue;
  }

  /// The default default value for doubles is mpDefaultDefaultDoubleSetting.
  /// Only settings that differ from that should be included here.
  static const Map<MPSettingID, double> _doubleDefaultSettings = {
    MPSettingID.ProjectTree_SidebarWidth: mpProjectTreeSidebarDefaultWidth,
    MPSettingID.TH2Edit_AreaSymbolUnit: mpDefaultAreaSymbolUnitOnScreen,
    MPSettingID.TH2Edit_LineSymbolUnit: mpDefaultLineSymbolUnitOnScreen,
    MPSettingID.TH2Edit_LineThickness: mpDefaultLineThickness,
    MPSettingID.TH2Edit_LoupeMagnification: mpLoupeDefaultMagnification,
    MPSettingID.TH2Edit_NudgeFactor: mpDefaultNudgeFactor,
    MPSettingID.TH2Edit_PointRadius: mpDefaultPointRadius,
    MPSettingID.TH2Edit_PointSymbolUnit: mpDefaultPointSymbolUnitOnScreen,
    MPSettingID.TH2Edit_SelectionTolerance: mpDefaultSelectionTolerance,
    MPSettingID.TH2Edit_SnapAngle: mpDefaultSnapAngle,
    MPSettingID.TH2Edit_TwoFingerDragSpeed: mpTwoFingerDragSpeedDefault,
    MPSettingID.TextEditor_FontSize: mpTextEditorFontSize,
  };

  static final Map<MPSettingID, Enum> _enumDefaultSettings =
      <MPSettingID, Enum>{};

  /// The default default value for ints is mpDefaultDefaultIntSetting. Only
  /// settings that differ from that should be included here.
  static const Map<MPSettingID, int> _intDefaultSettings = {
    MPSettingID.Main_AutoSaveIntervalMinutes: mpAutosaveDefaultIntervalMinutes,
    MPSettingID.Main_RecentProjectsCount: mpRecentProjectsDefaultCount,
    MPSettingID.TH2Edit_AreaPatternOpacityPercent:
        mpAreaPatternOpacityDefaultPercent,
  };

  /// The default default value for strings is mpDefaultDefaultStringSetting.
  /// Only settings that differ from that should be included here.
  static const Map<MPSettingID, String> _stringDefaultSettings = {
    MPSettingID.Internal_WindowPlacement:
        MPWindowPlacement.maximizedSettingValue,
    MPSettingID.Main_LocaleID: mpDefaultLocaleID,
  };

  /// The default default value for string lists is
  /// mpDefaultDefaultStringListSetting. Only settings that differ from that
  /// should be included here.
  static const Map<MPSettingID, List<String>> _stringListDefaultSettings = {};

  final Map<MPSettingID, Observable<int>> _settingsTriggers = {
    for (final MPSettingID t in MPSettingID.values)
      t: Observable<int>(mpMinimumInt),
  };

  static const Map<MPSettingID, List<String>>
  _legacyStorageKeys = <MPSettingID, List<String>>{
    MPSettingID.Internal_LastNewVersionReportMS: <String>[
      'Internal_LastNewVersionCheckMS',
    ],
    MPSettingID.TH2Edit_LineSymbolUnit: <String>['TH2Edit_SymbolUnit'],
    MPSettingID.Therion_ExecutablePath: <String>['Main_TherionExecutablePath'],
    MPSettingID.Therion_RunParameters: <String>['Main_TherionRunParameters'],
  };

  late final SharedPreferencesWithCache prefs;
  late final Future<void> initialized;

  MPSettingsControllerBase() {
    initialized = _initializeAsync();
  }

  Future<void> _initializeAsync() async {
    // wait for both async readers to complete. With Future.wait they run in
    //parallel, which is more efficient.
    await Future.wait([_readInternalSettingsFile()]);
    // Update Therion availability after settings load.
    try {
      _updateTherionAvailability();
    } on Object {
      // ignore
    }
  }

  /// Checks again whether Therion is available, forgetting the result of the
  /// earlier check, and returns the new [isTherionAvailable]. Called when the
  /// user asks to run Therion while it is unavailable, so a Therion installed
  /// or fixed since the last check is found without restarting Mapiah.
  Future<bool> recheckTherionAvailability() async {
    if (_isTherionAvailabilityOverriddenForTesting) {
      return _isTherionAvailable;
    }

    MPTherionRunner.clearSearchedTherionExecutablePathCache();
    await _updateTherionAvailability();

    return _isTherionAvailable;
  }

  Future<void> _updateTherionAvailability() async {
    // A change of the executable path while this check runs starts a newer
    // one, whose result is the one that counts.
    final int generation = MPTherionCache.generation;

    try {
      final MPTherionAvailability availability =
          await MPTherionRunner.checkTherionAvailability();

      if (_isTherionAvailabilityOverriddenForTesting ||
          (generation != MPTherionCache.generation)) {
        return;
      }

      runInAction(() {
        _isTherionAvailable = availability.isAvailable;
        _therionRunFailure = availability.failure;
      });
    } on Object {
      if (_isTherionAvailabilityOverriddenForTesting ||
          (generation != MPTherionCache.generation)) {
        return;
      }

      runInAction(() {
        _isTherionAvailable = false;
        _therionRunFailure = null;
      });
    }
  }

  Future<void> _readInternalSettingsFile() async {
    SharedPreferencesAsyncPlatform.instance ??=
        InMemorySharedPreferencesAsync.empty();
    prefs = await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(
        allowList: <String>{
          ...MPSettingID.values.map((MPSettingID id) => id.name),
          ..._legacyStorageKeys.values.expand((List<String> ids) => ids),
        },
      ),
    );
    for (final MPSettingID id in MPSettingID.values) {
      switch (id.type()) {
        case MPSettingType.bool:
          final bool? value = _getBoolFromStorage(id);

          if (value != null) {
            setBool(id, value);
          }
        case MPSettingType.double:
          final double? value = _getDoubleFromStorage(id);

          if (value != null) {
            setDouble(id, value);
          }
        case MPSettingType.enumeration:
          final String? storedValue = _getStringFromStorage(id);

          if (storedValue != null) {
            final Enum? value = id.enumDefinition().tryParseStoredValue(
              storedValue,
            );

            if (value != null) {
              setEnum(id, value);
            } else {
              prefs.remove(id.name);
            }
          }
        case MPSettingType.int:
          final int? value = _getIntFromStorage(id);

          if (value != null) {
            setInt(id, value);
          }
        case MPSettingType.string:
          final String? value = _getStringFromStorage(id);

          if (value != null) {
            setString(id, value);
          }
        case MPSettingType.stringList:
          final List<String>? value = _getStringListFromStorage(id);

          if (value != null) {
            setStringList(id, value);
          }
        case MPSettingType.filePickerExec:
          final String? value = _getStringFromStorage(id);

          if (value != null) {
            setString(id, value);
          }
      }
    }
  }

  bool _isStringBackedType(MPSettingType type) {
    return ((type == MPSettingType.string) ||
        (type == MPSettingType.filePickerExec));
  }

  Iterable<String> _storageKeysForReading(MPSettingID id) sync* {
    yield id.name;
    yield* _legacyStorageKeys[id] ?? const <String>[];
  }

  bool? _getBoolFromStorage(MPSettingID id) {
    for (final String storageKey in _storageKeysForReading(id)) {
      final bool? value = prefs.getBool(storageKey);

      if (value != null) {
        return value;
      }
    }

    return null;
  }

  double? _getDoubleFromStorage(MPSettingID id) {
    for (final String storageKey in _storageKeysForReading(id)) {
      final double? value = prefs.getDouble(storageKey);

      if (value != null) {
        return value;
      }
    }

    return null;
  }

  int? _getIntFromStorage(MPSettingID id) {
    for (final String storageKey in _storageKeysForReading(id)) {
      final int? value = prefs.getInt(storageKey);

      if (value != null) {
        return value;
      }
    }

    return null;
  }

  String? _getStringFromStorage(MPSettingID id) {
    for (final String storageKey in _storageKeysForReading(id)) {
      final String? value = prefs.getString(storageKey);

      if (value != null) {
        return value;
      }
    }

    return null;
  }

  List<String>? _getStringListFromStorage(MPSettingID id) {
    for (final String storageKey in _storageKeysForReading(id)) {
      final List<String>? value = prefs.getStringList(storageKey);

      if (value != null) {
        return value;
      }
    }

    return null;
  }

  String _getSystemLocaleID() {
    final Locale systemLocale =
        WidgetsBinding.instance.platformDispatcher.locale;

    return systemLocale.languageCode;
  }

  bool? getBoolIfSet(MPSettingID id) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError(
        'MPSettingID $id is not of type bool at getBoolIfSet',
      );
    }

    if (_boolSettings.containsKey(id)) {
      return _boolSettings[id]!;
    }

    return null;
  }

  bool getBoolWithDefault(MPSettingID id) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError('MPSettingID $id is not of type bool at getBool');
    }

    // Prefer an explicitly stored value, then fall back to the default map,
    // and finally return a safe default of `false`.
    if (_boolSettings.containsKey(id)) {
      return _boolSettings[id]!;
    }

    return getDefaultBool(id);
  }

  bool getDefaultBool(MPSettingID id) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError(
        'MPSettingID $id is not of type bool at getDefaultBool',
      );
    }

    if (_boolDefaultSettings.containsKey(id)) {
      return _boolDefaultSettings[id]!;
    }

    return mpDefaultDefaultBoolSetting;
  }

  double? getDoubleIfSet(MPSettingID id) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError(
        'MPSettingID $id is not of type double at getDoubleIfSet',
      );
    }

    if (_doubleSettings.containsKey(id)) {
      return _doubleSettings[id]!;
    }

    return null;
  }

  double getDoubleWithDefault(MPSettingID id) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError('MPSettingID $id is not of type double at getDouble');
    }

    if (_doubleSettings.containsKey(id)) {
      return _doubleSettings[id]!;
    }

    return getDefaultDouble(id);
  }

  double getDefaultDouble(MPSettingID id) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError(
        'MPSettingID $id is not of type double at getDefaultDouble',
      );
    }

    if (_doubleDefaultSettings.containsKey(id)) {
      return _doubleDefaultSettings[id]!;
    }

    return mpDefaultDefaultDoubleSetting;
  }

  Enum? getEnumIfSet(MPSettingID id) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at getEnumIfSet',
      );
    }

    if (_enumSettings.containsKey(id)) {
      return _enumSettings[id]!;
    }

    return null;
  }

  Enum getEnumWithDefault(MPSettingID id) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at getEnum',
      );
    }

    if (_enumSettings.containsKey(id)) {
      return _enumSettings[id]!;
    }

    return getDefaultEnum(id);
  }

  Enum getDefaultEnum(MPSettingID id) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at getDefaultEnum',
      );
    }

    if (_enumDefaultSettings.containsKey(id)) {
      return _enumDefaultSettings[id]!;
    }

    return id.enumDefinition().defaultValue;
  }

  int? getIntIfSet(MPSettingID id) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError('MPSettingID $id is not of type int at getIntIfSet');
    }

    if (_intSettings.containsKey(id)) {
      return _intSettings[id]!;
    }

    return null;
  }

  int getIntWithDefault(MPSettingID id) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError('MPSettingID $id is not of type int at getInt');
    }

    if (_intSettings.containsKey(id)) {
      return _intSettings[id]!;
    }

    return getDefaultInt(id);
  }

  int getDefaultInt(MPSettingID id) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError(
        'MPSettingID $id is not of type int at getDefaultInt',
      );
    }

    if (_intDefaultSettings.containsKey(id)) {
      return _intDefaultSettings[id]!;
    }

    return mpDefaultDefaultIntSetting;
  }

  String? getStringIfSet(MPSettingID id) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at getStringIfSet',
      );
    }

    if (_stringSettings.containsKey(id)) {
      return _stringSettings[id]!;
    }

    return null;
  }

  String getStringWithDefault(MPSettingID id) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at getString',
      );
    }

    if (_stringSettings.containsKey(id)) {
      return _stringSettings[id]!;
    }

    return getDefaultString(id);
  }

  String getDefaultString(MPSettingID id) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at getDefaultString',
      );
    }

    if (id.type() == MPSettingType.filePickerExec) {
      return id.filePickerExecName();
    }

    if (_stringDefaultSettings.containsKey(id)) {
      return _stringDefaultSettings[id]!;
    }

    return mpDefaultDefaultStringSetting;
  }

  List<String>? getStringListIfSet(MPSettingID id) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at getStringListIfSet',
      );
    }

    if (_stringListSettings.containsKey(id)) {
      return _stringListSettings[id]!.toList();
    }

    return null;
  }

  List<String> getStringListWithDefault(MPSettingID id) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at getStringList',
      );
    }

    if (_stringListSettings.containsKey(id)) {
      return _stringListSettings[id]!.toList();
    }

    return getDefaultStringList(id);
  }

  List<String> getDefaultStringList(MPSettingID id) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at getDefaultStringList',
      );
    }

    if (_stringListDefaultSettings.containsKey(id)) {
      return _stringListDefaultSettings[id]!.toList();
    }

    return mpDefaultDefaultStringListSetting.toList();
  }

  void reset() {
    for (final MPSettingID id in MPSettingID.values) {
      switch (id.type()) {
        case MPSettingType.bool:
          resetBool(id);
        case MPSettingType.double:
          resetDouble(id);
        case MPSettingType.enumeration:
          resetEnum(id);
        case MPSettingType.int:
          resetInt(id);
        case MPSettingType.string:
        case MPSettingType.filePickerExec:
          resetString(id);
        case MPSettingType.stringList:
          resetStringList(id);
      }
    }
  }

  bool setBool(MPSettingID id, bool value) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError('MPSettingID $id is not of type bool at setBool');
    }

    final bool oldValue = getBoolWithDefault(id);
    final bool isChanged = (oldValue != value);

    // Always record the explicit user choice, even when the value equals the
    // implicit default. Without this, setBool(id, false) on a never-set bool
    // that defaults to false would be a no-op, leaving isBoolSet() returning
    // false as if the user had never been asked.
    _boolSettings[id] = value;
    prefs.setBool(id.name, value);

    if (isChanged) {
      trigger(id);
    }

    return isChanged;
  }

  bool isBoolSet(MPSettingID id) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError('MPSettingID $id is not of type bool at isBoolSet');
    }

    return _boolSettings.containsKey(id);
  }

  void resetBool(MPSettingID id) {
    if (id.type() != MPSettingType.bool) {
      throw ArgumentError('MPSettingID $id is not of type bool at resetBool');
    }

    if (_boolSettings.containsKey(id)) {
      _boolSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  bool setDouble(MPSettingID id, double value) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError('MPSettingID $id is not of type double at setDouble');
    }

    final double oldValue = getDoubleWithDefault(id);
    final bool isChanged = (oldValue != value);

    _doubleSettings[id] = value;
    prefs.setDouble(id.name, value);

    if (isChanged) {
      trigger(id);
    }

    return isChanged;
  }

  bool setEnum(MPSettingID id, Enum value) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at setEnum',
      );
    }

    final List<Enum> allowedValues = id.enumDefinition().values;

    if (!allowedValues.contains(value)) {
      throw ArgumentError(
        'Enum value $value is not valid for MPSettingID $id at setEnum',
      );
    }

    final Enum oldValue = getEnumWithDefault(id);
    final bool isChanged = (oldValue != value);

    _enumSettings[id] = value;
    prefs.setString(id.name, id.enumDefinition().storedValue(value));

    if (isChanged) {
      trigger(id);
    }

    return isChanged;
  }

  bool isEnumSet(MPSettingID id) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at isEnumSet',
      );
    }

    return _enumSettings.containsKey(id);
  }

  void resetEnum(MPSettingID id) {
    if (id.type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $id is not of type enumeration at resetEnum',
      );
    }

    if (_enumSettings.containsKey(id)) {
      _enumSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  bool isDoubleSet(MPSettingID id) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError(
        'MPSettingID $id is not of type double at isDoubleSet',
      );
    }

    return _doubleSettings.containsKey(id);
  }

  void resetDouble(MPSettingID id) {
    if (id.type() != MPSettingType.double) {
      throw ArgumentError(
        'MPSettingID $id is not of type double at resetDouble',
      );
    }

    if (_doubleSettings.containsKey(id)) {
      _doubleSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  bool setInt(MPSettingID id, int value) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError('MPSettingID $id is not of type int at setInt');
    }

    final int oldValue = getIntWithDefault(id);
    final bool isChanged = (oldValue != value);

    _intSettings[id] = value;
    prefs.setInt(id.name, value);

    if (isChanged) {
      trigger(id);
    }

    return isChanged;
  }

  bool isIntSet(MPSettingID id) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError('MPSettingID $id is not of type int at isIntSet');
    }

    return _intSettings.containsKey(id);
  }

  void resetInt(MPSettingID id) {
    if (id.type() != MPSettingType.int) {
      throw ArgumentError('MPSettingID $id is not of type int at resetInt');
    }

    if (_intSettings.containsKey(id)) {
      _intSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  bool setString(MPSettingID id, String value) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at setString',
      );
    }

    final String oldValue = getStringWithDefault(id);
    final bool isChanged = (oldValue != value);

    _stringSettings[id] = value;
    prefs.setString(id.name, value);

    if (isChanged) {
      trigger(id);
      if (id == MPSettingID.Therion_ExecutablePath) {
        // Clear cached probe and re-check availability asynchronously.
        MPTherionRunner.clearSearchedTherionExecutablePathCache();
        _updateTherionAvailability();
      }
    }

    return isChanged;
  }

  /// Persists the desktop window placement before the process exits.
  Future<void> setWindowPlacement(MPWindowPlacement placement) async {
    const MPSettingID id = MPSettingID.Internal_WindowPlacement;
    final String value = placement.toSettingValue();
    final String oldValue = getStringWithDefault(id);
    final bool isChanged = (oldValue != value);

    _stringSettings[id] = value;
    await prefs.setString(id.name, value);

    if (isChanged) {
      trigger(id);
    }
  }

  bool isStringSet(MPSettingID id) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at isStringSet',
      );
    }

    return _stringSettings.containsKey(id);
  }

  void resetString(MPSettingID id) {
    if (!_isStringBackedType(id.type())) {
      throw ArgumentError(
        'MPSettingID $id is not of type string/filePickerExec at resetString',
      );
    }

    if (_stringSettings.containsKey(id)) {
      _stringSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  bool setStringList(MPSettingID id, List<String> value) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at setStringList',
      );
    }

    final List<String> oldValue = getStringListWithDefault(id);
    final bool isChanged = !listEquals(oldValue, value);

    _stringListSettings[id] = value;
    prefs.setStringList(id.name, value);

    if (isChanged) {
      trigger(id);
    }

    return isChanged;
  }

  bool isStringListSet(MPSettingID id) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at isStringListSet',
      );
    }

    return _stringListSettings.containsKey(id);
  }

  void resetStringList(MPSettingID id) {
    if (id.type() != MPSettingType.stringList) {
      throw ArgumentError(
        'MPSettingID $id is not of type stringList at resetStringList',
      );
    }

    if (_stringListSettings.containsKey(id)) {
      _stringListSettings.remove(id);
      prefs.remove(id.name);
      trigger(id);
    }
  }

  int getTrigger(MPSettingID id) => _settingsTriggers[id]!.value;

  @action
  void trigger(MPSettingID id) {
    _settingsTriggers[id]!.value++;
  }
}
