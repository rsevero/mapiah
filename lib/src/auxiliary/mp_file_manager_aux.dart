// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_url_launcher.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// Runs [executable] with [arguments] to its end and gives its exit code.
typedef MPFileManagerRunner = Future<int> Function(
  String executable,
  List<String> arguments,
);

/// Starts [executable] with [arguments], without waiting for it.
typedef MPFileManagerStarter = Future<void> Function(
  String executable,
  List<String> arguments,
);

/// Shows files in the system's file manager. See
/// `docs/plans/2027-01-01-project-file-locations.md`, decision 4.
class MPFileManagerAux {
  /// The one the interface uses. Tests replace it.
  static MPFileManagerAux instance = const MPFileManagerAux();

  /// As [MPPlatform.operatingSystem] names it, or null for the current one.
  final String? operatingSystem;

  final MPFileManagerRunner run;

  final MPFileManagerStarter start;

  final Future<bool> Function(Uri uri) openUrl;

  const MPFileManagerAux({
    this.operatingSystem,
    this.run = _runProcess,
    this.start = _startProcess,
    this.openUrl = MPUrlLauncher.openUrl,
  });

  static Future<int> _runProcess(
    String executable,
    List<String> arguments,
  ) async => (await Process.run(executable, arguments)).exitCode;

  static Future<void> _startProcess(
    String executable,
    List<String> arguments,
  ) async {
    await Process.start(executable, arguments, mode: ProcessStartMode.detached);
  }

  /// Whether the folder of the file [path] exists.
  bool canOpenContainingFolder(String path) => canOpenFolder(p.dirname(path));

  bool canOpenFolder(String folder) => Directory(folder).existsSync();

  /// Opens the folder of the file [path], with the file selected where the
  /// file manager can do it. A missing file's folder is just opened. Gives
  /// whether something could open it.
  Future<bool> openContainingFolder(String path) async {
    if (File(path).existsSync() && await _selectFile(path)) {
      return true;
    }

    return openFolder(p.dirname(path));
  }

  Future<bool> _selectFile(String path) async {
    try {
      switch (operatingSystem ?? MPPlatform.operatingSystem) {
        case 'linux':
          return await run(mpGDBusExecutableName, showItemsArguments(path)) ==
              0;
        case 'macos':
          return await run('open', <String>['-R', path]) == 0;
        case 'windows':

          /// Its exit code is an error even when it works. The path is an
          /// argument of its own, so that it is quoted when it has spaces.
          await start('explorer.exe', <String>['/select,', path]);

          return true;
        default:
          return false;
      }
    } on ProcessException catch (error, stackTrace) {
      MPLocator().mpLog.w(
        'The file manager could not select a file',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  /// The arguments of `gdbus` that ask the file manager of the desktop to
  /// select the file [path]. A URI has no double quotes nor backslashes, so
  /// it needs no escaping in the list.
  static List<String> showItemsArguments(String path) => <String>[
    'call',
    '--session',
    '--timeout',
    '$mpFileManagerTimeoutSeconds',
    '--dest',
    'org.freedesktop.FileManager1',
    '--object-path',
    '/org/freedesktop/FileManager1',
    '--method',
    'org.freedesktop.FileManager1.ShowItems',
    '["${Uri.file(path)}"]',
    "''",
  ];

  /// Opens [folder]. Gives whether something could open it.
  Future<bool> openFolder(String folder) async {
    try {
      return await openUrl(Uri.directory(folder));
    } on Object catch (error, stackTrace) {
      MPLocator().mpLog.w(
        'Could not open a folder',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }
}
