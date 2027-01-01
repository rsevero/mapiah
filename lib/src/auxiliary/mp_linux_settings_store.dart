// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// One of the files of [MPLinuxSettingsStore], with its values in memory.
class MPLinuxSettingsFile {
  /// Appended to the file's name while it is being written.
  static const String temporaryFileSuffix = '.tmp';

  final File file;
  final Map<String, Object> values;

  MPLinuxSettingsFile({required this.file, required this.values});

  /// The values in [file]. Throws when it can't be read, and a
  /// [FormatException] when it isn't a JSON object.
  static Map<String, Object> read(File file) {
    final String content = file.readAsStringSync();

    if (content.trim().isEmpty) {
      return <String, Object>{};
    }

    final Object? decoded = json.decode(content);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The settings file is not a JSON object.');
    }

    return <String, Object>{
      for (final MapEntry<String, dynamic> entry in decoded.entries)
        if (entry.value != null) entry.key: entry.value as Object,
    };
  }

  /// Writes [values] under a temporary name that then replaces [file], so a
  /// failure never leaves a partial file. Throws when it can't.
  void write() {
    final File temporaryFile = File('${file.path}$temporaryFileSuffix');

    try {
      file.parent.createSync(recursive: true);
      temporaryFile.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(values)}\n',
      );
      temporaryFile.renameSync(file.path);
    } on Object {
      try {
        if (temporaryFile.existsSync()) {
          temporaryFile.deleteSync();
        }
      } on Object {
        // Nothing more to do: the temporary file is never read.
      }

      rethrow;
    }
  }

  /// As [write], but only logs a failure: the value stays in memory, and the
  /// next change writes it too.
  void _save() {
    try {
      write();
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        'Failed to save the settings in ${file.path}',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void setValue(String key, Object value) {
    final Object? current = values[key];
    final bool isUnchanged = ((current is List) && (value is List))
        ? listEquals<Object?>(current, value)
        : ((current.runtimeType == value.runtimeType) && (current == value));

    if (isUnchanged) {
      return;
    }

    values[key] = value;
    _save();
  }

  void clear(Set<String>? allowList) {
    final int count = values.length;

    values.removeWhere(
      (String key, _) => (allowList == null) || allowList.contains(key),
    );

    if (values.length != count) {
      _save();
    }
  }
}

/// Keeps Mapiah's settings on Linux in the folders of the XDG Base Directory
/// specification, instead of the single file in `$XDG_DATA_HOME` of the
/// `shared_preferences` package: what the user chooses in [settings], and what
/// Mapiah remembers by itself in [state]. See
/// `docs/plans/2026-12-25-linux-guidelines.md`, decision 4.
final class MPLinuxSettingsStore extends SharedPreferencesAsyncPlatform {
  static const String _internalPrefix = 'Internal_';

  /// Named as internal, but chosen by the user.
  static final Set<String> _internalKeysOfUser = <String>{
    MPSettingID.Internal_DefaultAreaOptions.name,
    MPSettingID.Internal_DefaultLineOptions.name,
    MPSettingID.Internal_DefaultPointOptions.name,
  };

  final MPLinuxSettingsFile settings;
  final MPLinuxSettingsFile state;

  MPLinuxSettingsStore({required this.settings, required this.state});

  /// Whether [key] goes to the state file. The keys that older versions of
  /// Mapiah used follow the same rule.
  static bool isStateKey(String key) =>
      key.startsWith(_internalPrefix) && !_internalKeysOfUser.contains(key);

  MPLinuxSettingsFile _fileOf(String key) => isStateKey(key) ? state : settings;

  Object? _valueOf(String key) => _fileOf(key).values[key];

  @override
  Future<void> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async => _fileOf(key).setValue(key, value);

  @override
  Future<void> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) async => _fileOf(key).setValue(key, value);

  @override
  Future<void> setDouble(
    String key,
    double value,
    SharedPreferencesOptions options,
  ) async => _fileOf(key).setValue(key, value);

  @override
  Future<void> setInt(
    String key,
    int value,
    SharedPreferencesOptions options,
  ) async => _fileOf(key).setValue(key, value);

  @override
  Future<void> setStringList(
    String key,
    List<String> value,
    SharedPreferencesOptions options,
  ) async => _fileOf(key).setValue(key, List<String>.of(value));

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async => _valueOf(key) as String?;

  @override
  Future<bool?> getBool(String key, SharedPreferencesOptions options) async =>
      _valueOf(key) as bool?;

  @override
  Future<double?> getDouble(
    String key,
    SharedPreferencesOptions options,
  ) async => _valueOf(key) as double?;

  @override
  Future<int?> getInt(String key, SharedPreferencesOptions options) async =>
      _valueOf(key) as int?;

  @override
  Future<List<String>?> getStringList(
    String key,
    SharedPreferencesOptions options,
  ) async => (_valueOf(key) as List<Object?>?)?.cast<String>().toList();

  @override
  Future<void> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async {
    settings.clear(parameters.filter.allowList);
    state.clear(parameters.filter.allowList);
  }

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async {
    final Set<String>? allowList = parameters.filter.allowList;

    return <String, Object>{
      for (final MapEntry<String, Object> entry in <MapEntry<String, Object>>[
        ...settings.values.entries,
        ...state.values.entries,
      ])
        if ((allowList == null) || allowList.contains(entry.key))
          entry.key: entry.value,
    };
  }

  @override
  Future<Set<String>> getKeys(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async => (await getPreferences(parameters, options)).keys.toSet();
}
