// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// How to start a second Mapiah: the program and its arguments.
class MPNewInstanceCommand {
  final String executable;
  final List<String> arguments;

  const MPNewInstanceCommand(this.executable, this.arguments);
}

/// Starts [command] so that it outlives this Mapiah.
typedef MPNewInstanceStarter = Future<void> Function(
  MPNewInstanceCommand command,
);

/// Starts a second Mapiah, on its own, for _Open in a new Mapiah window_.
/// See `docs/plans/2026-12-13-file-associations.md`, decision 16.
class MPNewInstanceAux {
  MPNewInstanceAux._();

  /// The environment variable the AppImage runtime sets to the path of the
  /// `.AppImage` file.
  static const String appImageEnvironmentVariable = 'APPIMAGE';

  /// The Flatpak portal's client: it starts a new sandbox of the same app.
  static const String flatpakSpawnExecutable = 'flatpak-spawn';

  /// Where the Flatpak manifest installs Mapiah.
  static const String flatpakMapiahExecutable = '/app/bin/mapiah';

  /// Whether this platform can start a second Mapiah. Not macOS: a second
  /// copy of a sandboxed Mac app can't read the file Finder gave the first.
  static bool get isSupported => MPPlatform.isLinux || MPPlatform.isWindows;

  /// Starts the command detached, so the new Mapiah outlives this one.
  static const MPNewInstanceStarter defaultStarter = _startDetached;

  /// Tests replace it.
  @visibleForTesting
  static MPNewInstanceStarter starter = defaultStarter;

  /// The command that starts a second Mapiah, which opens [arguments]
  /// itself (`--new_instance` keeps it from sending them back here), or
  /// `null` where none can be started (macOS, or an AppImage without its
  /// file's path).
  static MPNewInstanceCommand? commandFor(
    List<String> arguments, {
    required String operatingSystem,
    required bool isFlatpak,
    required bool isAppImage,
    required Map<String, String> environment,
    required String resolvedExecutable,
  }) {
    final List<String> mapiahArguments = <String>[
      MPCommandLineAux.newInstanceFlag,
      ...arguments,
    ];

    switch (operatingSystem) {
      case 'linux':
        if (isFlatpak) {
          return MPNewInstanceCommand(flatpakSpawnExecutable, <String>[
            flatpakMapiahExecutable,
            ...mapiahArguments,
          ]);
        }

        if (isAppImage) {
          final String? appImage = environment[appImageEnvironmentVariable];

          if ((appImage == null) || appImage.isEmpty) {
            return null;
          }

          return MPNewInstanceCommand(appImage, mapiahArguments);
        }

        return MPNewInstanceCommand(resolvedExecutable, mapiahArguments);
      case 'windows':
        return MPNewInstanceCommand(resolvedExecutable, mapiahArguments);
      default:
        return null;
    }
  }

  /// Starts a second Mapiah with [arguments]. Returns whether it could.
  static Future<bool> start(List<String> arguments) async {
    final MPNewInstanceCommand? command = commandFor(
      arguments,
      operatingSystem: MPPlatform.operatingSystem,
      isFlatpak: mpIsFlatpak,
      isAppImage: mpIsAppImage,
      environment: MPPlatform.environment,
      resolvedExecutable: MPPlatform.resolvedExecutable,
    );

    if (command == null) {
      return false;
    }

    try {
      await starter(command);
    } on Exception {
      return false;
    }

    return true;
  }

  static Future<void> _startDetached(MPNewInstanceCommand command) async {
    await Process.start(
      command.executable,
      command.arguments,
      mode: ProcessStartMode.detached,
    );
  }
}
