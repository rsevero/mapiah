// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;
import 'package:xdg_directories/xdg_directories.dart' as xdg;

/// What [MPSettingsMigrationAux.migrateLinuxSettings] did.
enum MPLinuxSettingsMigrationResult {
  /// The old settings file was copied to the new folder.
  migrated,

  /// The new settings file already exists: nothing was touched.
  alreadyMigrated,

  /// There is no old settings file: nothing was created.
  nothingToMigrate,

  /// The copy failed; Mapiah starts with default settings.
  failed,
}

/// Moves settings stored under the old application ID to the current one's
/// location. See `docs/plans/2026-12-08-single-app-id.md`, decision 2.
class MPSettingsMigrationAux {
  /// The file `shared_preferences_linux` keeps every setting in, inside
  /// `$XDG_DATA_HOME/<application ID>/`.
  static const String linuxSettingsFileName = 'shared_preferences.json';

  /// Appended to the new file's name while it is being written.
  static const String temporaryFileSuffix = '.tmp';

  /// On Linux, copies the settings file from the old application ID's
  /// folder in the XDG data folder to [mpApplicationID]'s, once. Must run
  /// before the settings are first read. Does nothing elsewhere.
  static MPLinuxSettingsMigrationResult? migrateLinuxSettingsIfNeeded() {
    if (!MPPlatform.isLinux) {
      return null;
    }

    final MPLinuxSettingsMigrationResult result = migrateLinuxSettings(
      dataHome: xdg.dataHome,
    );

    if (result == MPLinuxSettingsMigrationResult.migrated) {
      MPLog.instance.i(
        'Settings copied from $mpLegacyApplicationID to $mpApplicationID',
      );
    }

    return result;
  }

  /// Copies `<dataHome>/<mpLegacyApplicationID>/shared_preferences.json` to
  /// `<dataHome>/<mpApplicationID>/` when the new file doesn't exist and the
  /// old one does. The old file is kept, so an older Mapiah still finds its
  /// settings. The new file is written under a temporary name and then
  /// renamed, so a failure never leaves a partial settings file. Never
  /// throws: a failure is logged and reported as
  /// [MPLinuxSettingsMigrationResult.failed].
  static MPLinuxSettingsMigrationResult migrateLinuxSettings({
    required Directory dataHome,
  }) {
    final File oldFile = File(
      p.join(dataHome.path, mpLegacyApplicationID, linuxSettingsFileName),
    );
    final File newFile = File(
      p.join(dataHome.path, mpApplicationID, linuxSettingsFileName),
    );

    if (newFile.existsSync()) {
      return MPLinuxSettingsMigrationResult.alreadyMigrated;
    }

    /// Anything else at the old path, such as a folder, goes on to the copy,
    /// which then fails and is logged.
    if (FileSystemEntity.typeSync(oldFile.path) ==
        FileSystemEntityType.notFound) {
      return MPLinuxSettingsMigrationResult.nothingToMigrate;
    }

    final File temporaryFile = File('${newFile.path}$temporaryFileSuffix');

    try {
      final List<int> content = oldFile.readAsBytesSync();

      newFile.parent.createSync(recursive: true);
      temporaryFile.writeAsBytesSync(content, flush: true);
      temporaryFile.renameSync(newFile.path);

      return MPLinuxSettingsMigrationResult.migrated;
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        'Failed to copy the settings from $mpLegacyApplicationID to '
        '$mpApplicationID',
        error: error,
        stackTrace: stackTrace,
      );

      try {
        if (temporaryFile.existsSync()) {
          temporaryFile.deleteSync();
        }
      } on Object {
        // Nothing more to do: the temporary file is never read.
      }

      return MPLinuxSettingsMigrationResult.failed;
    }
  }
}
