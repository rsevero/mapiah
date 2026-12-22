// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_windows_therion_runner.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// The folders Therion looks in for a file a data file's `input` line, or a
/// `source` line, names, when it isn't where Therion looks first
/// (`thinput::open_file`).
///
/// Therion's search path starts with the default folders below
/// (`thconfig::thconfig`); each single-line `source` line of a configuration
/// file then adds that configuration file's folder (`thconfig::load`), which
/// [THProjectParser] does. `source-path` in `therion.ini` and Therion's `-p`
/// option, which replace the default folders, aren't followed.
class THProjectSearchPath {
  static List<String>? _systemDefaultFolders;

  /// [defaultFolders] for this computer, computed once.
  static List<String> systemDefaultFolders() {
    return _systemDefaultFolders ??= List<String>.unmodifiable(
      defaultFolders(
        environment: MPPlatform.environment,
        isWindows: MPPlatform.isWindows,
        windowsInstallDirectory: MPPlatform.isWindows
            ? MPWindowsTherionRunner.probeForTherionInstallDirectory()
            : null,
      ),
    );
  }

  /// Therion's default search folders, as `thconfig::thconfig` builds them.
  ///
  /// On Linux and macOS: `$HOME/.therion`, when `HOME` is set, then
  /// `/usr/share/therion` and `/usr/local/share/therion`. On Windows: the
  /// `.therion` folder of `HOME`, or else of `HOMEDRIVE` followed by
  /// `HOMEPATH`, when either is set, then [windowsInstallDirectory], Therion's
  /// installation folder from the registry, or else
  /// `C:/Program files/Therion`.
  static List<String> defaultFolders({
    required Map<String, String> environment,
    required bool isWindows,
    String? windowsInstallDirectory,
  }) {
    final List<String> folders = <String>[];

    if (isWindows) {
      final String? home = environment[mpEnvironmentHome];
      final String? homeDrive = environment[mpEnvironmentHomeDrive];
      final String? homeBase =
          home ??
          ((homeDrive == null)
              ? null
              : '$homeDrive${environment[mpEnvironmentHomePath] ?? ''}');

      if (homeBase != null) {
        folders.add('$homeBase\\$mpTherionHomeFolderName');
      }
      folders.add(
        ((windowsInstallDirectory != null) &&
                windowsInstallDirectory.isNotEmpty)
            ? windowsInstallDirectory
            : mpTherionWindowsDefaultSearchFolder,
      );
    } else {
      final String? home = environment[mpEnvironmentHome];

      if (home != null) {
        folders.add('$home/$mpTherionHomeFolderName');
      }
      folders.addAll(mpTherionUnixDefaultSearchFolders);
    }

    return folders;
  }
}
