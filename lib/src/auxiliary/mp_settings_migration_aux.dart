// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_linux_settings_store.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:xdg_directories/xdg_directories.dart' as xdg;

/// Opens the settings of Linux, made from those of the older versions when
/// they are missing. See `docs/plans/2026-12-25-linux-guidelines.md`,
/// decision 4.
class MPSettingsMigrationAux {
  MPSettingsMigrationAux._();

  /// What the user chooses, in `$XDG_CONFIG_HOME/<application ID>/`.
  static const String settingsFileName = 'settings.json';

  /// What Mapiah remembers by itself, in `$XDG_STATE_HOME/<application ID>/`.
  static const String stateFileName = 'state.json';

  /// The file that Mapiah up to 1.7.0 kept every setting in, inside
  /// `$XDG_DATA_HOME/<application ID>/`.
  static const String oldSettingsFileName = 'shared_preferences.json';

  /// Appended to the name of a settings file that isn't valid JSON.
  static const String brokenFileSuffix = '.broken';

  /// On Linux, makes Mapiah use [MPLinuxSettingsStore]. Must run before the
  /// settings are first read. Does nothing elsewhere.
  static void useLinuxSettingsStoreIfNeeded() {
    if (!MPPlatform.isLinux) {
      return;
    }

    final Map<String, String> environment = MPPlatform.environment;
    final String home = environment['HOME'] ?? '';

    SharedPreferencesAsyncPlatform.instance = openLinuxSettings(
      configHome: MPDirectoryAux.xdgConfigHome(environment, home: home),
      stateHome: MPDirectoryAux.xdgStateHome(environment, home: home),
      dataHome: xdg.dataHome.path,
    );
  }

  /// Opens the two settings files. Each one that doesn't exist is made from
  /// the old settings, which are kept, so an older Mapiah still finds them.
  /// Never throws: when a file can't be made, its old settings are used in
  /// memory, and the next start tries again.
  static MPLinuxSettingsStore openLinuxSettings({
    required String configHome,
    required String stateHome,
    required String dataHome,
  }) {
    late final Map<String, Object> oldSettings = _readOldSettings(dataHome);

    MPLinuxSettingsFile open(
      String folder,
      String name, {
      required bool isState,
    }) {
      final File file = File(p.join(folder, mpApplicationID, name));
      final Map<String, Object>? values = _readNewFile(file);

      if (values != null) {
        return MPLinuxSettingsFile(file: file, values: values);
      }

      final MPLinuxSettingsFile migrated = MPLinuxSettingsFile(
        file: file,
        values: <String, Object>{
          for (final MapEntry<String, Object> entry in oldSettings.entries)
            if (MPLinuxSettingsStore.isStateKey(entry.key) == isState)
              entry.key: entry.value,
        },
      );

      /// A new file that exists but can't be opened is left as it is.
      if (oldSettings.isNotEmpty && !file.existsSync()) {
        try {
          migrated.write();
          MPLog.instance.i(
            'Settings of an older version copied to ${file.path}',
          );
        } on Object catch (error, stackTrace) {
          MPLog.instance.e(
            'Failed to copy the settings of an older version to ${file.path}',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }

      return migrated;
    }

    return MPLinuxSettingsStore(
      settings: open(configHome, settingsFileName, isState: false),
      state: open(stateHome, stateFileName, isState: true),
    );
  }

  /// The values in [file], or null when it doesn't exist or can't be read. One
  /// that isn't valid JSON is set aside, so the next change doesn't replace it.
  static Map<String, Object>? _readNewFile(File file) {
    if (FileSystemEntity.typeSync(file.path) == FileSystemEntityType.notFound) {
      return null;
    }

    try {
      return MPLinuxSettingsFile.read(file);
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        'Failed to read the settings in ${file.path}',
        error: error,
        stackTrace: stackTrace,
      );

      if (error is FormatException) {
        try {
          file.renameSync('${file.path}$brokenFileSuffix');
        } on Object {
          // It stays where it is.
        }
      }

      return null;
    }
  }

  /// The settings of Mapiah up to 1.7.0 or, without them, those of Mapiah 1.3
  /// and earlier, which had another application ID. Empty without any, or when
  /// they can't be read.
  static Map<String, Object> _readOldSettings(String dataHome) {
    for (final String applicationID in <String>[
      mpApplicationID,
      mpLegacyApplicationID,
    ]) {
      final File file = File(
        p.join(dataHome, applicationID, oldSettingsFileName),
      );

      if (FileSystemEntity.typeSync(file.path) ==
          FileSystemEntityType.notFound) {
        continue;
      }

      try {
        return MPLinuxSettingsFile.read(file);
      } on Object catch (error, stackTrace) {
        MPLog.instance.e(
          'Failed to read the settings of an older version in ${file.path}',
          error: error,
          stackTrace: stackTrace,
        );

        return <String, Object>{};
      }
    }

    return <String, Object>{};
  }
}
