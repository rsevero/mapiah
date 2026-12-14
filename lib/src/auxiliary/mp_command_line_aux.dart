// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// A command line Mapiah was started with, or that another launch sent to
/// the running Mapiah. See `docs/plans/2026-12-13-file-associations.md`,
/// decision 14.
class MPCommandLine {
  /// Files given without a flag, as file managers pass them.
  final List<String> positionalFiles;

  /// Files given with `--th2`.
  final List<String> th2Files;

  /// The file given with `--thconfig`: opened as the project, and Therion
  /// runs.
  final String? thConfigFile;

  /// The value of `--therion_run_parameters`.
  final String? therionRunParameters;

  /// Whether `--new_instance` was given: the native side then starts this
  /// Mapiah on its own (decision 16). Dart only accepts it.
  final bool isNewInstance;

  const MPCommandLine({
    this.positionalFiles = const <String>[],
    this.th2Files = const <String>[],
    this.thConfigFile,
    this.therionRunParameters,
    this.isNewInstance = false,
  });
}

/// A command line Mapiah can't read; [message] says why.
class MPCommandLineException implements Exception {
  final String message;

  const MPCommandLineException(this.message);

  @override
  String toString() => message;
}

class MPCommandLineAux {
  MPCommandLineAux._();

  static const String th2Flag = '--th2';
  static const String thConfigFlag = '--thconfig';
  static const String therionRunParametersFlag = '--therion_run_parameters';
  static const String newInstanceFlag = '--new_instance';

  /// Reads [arguments]. With [cwd], relative paths are taken from it, as
  /// for a command line another launch sent (decision 14); without it they
  /// stay as given, relative to this process's working directory.
  ///
  /// Positional files are ignored when `--th2` is given. Throws
  /// [MPCommandLineException] when a flag misses its value or `--thconfig`
  /// is given twice.
  static MPCommandLine parse(List<String> arguments, {String? cwd}) {
    final List<String> positionalFiles = <String>[];
    final List<String> th2Files = <String>[];
    String? thConfigFile;
    String? therionRunParameters;
    bool isNewInstance = false;

    String resolve(String path) => ((cwd == null) || p.isAbsolute(path))
        ? path
        : p.normalize(p.join(cwd, path));

    String valueOf(int index, String errorMessage) {
      if ((index + 1) >= arguments.length) {
        throw MPCommandLineException(errorMessage);
      }

      return arguments[index + 1];
    }

    for (int i = 0; i < arguments.length; i++) {
      final String argument = arguments[i];

      switch (argument) {
        case thConfigFlag:
          if (thConfigFile != null) {
            throw const MPCommandLineException(
              'Error: Multiple --thconfig parameters provided. '
              'Only one is allowed.',
            );
          }
          thConfigFile = resolve(
            valueOf(i, 'Error: --thconfig requires a file path.'),
          );
          i++;
        case th2Flag:
          th2Files.add(
            resolve(valueOf(i, 'Error: --th2 requires a file path.')),
          );
          i++;
        case therionRunParametersFlag:
          therionRunParameters = valueOf(
            i,
            'Error: --therion_run_parameters requires a value.',
          );
          i++;
        case newInstanceFlag:
          isNewInstance = true;
        case mpIDEBridgeOption:
          // Its value, the IDE's endpoint, is read by
          // MPIDEBridgeEndpoint.optionValue: skipped here so it isn't taken
          // for a file. The native side runs such a launch on its own.
          i++;
        default:
          if (!argument.startsWith('-')) {
            positionalFiles.add(resolve(argument));
          }
      }
    }

    return MPCommandLine(
      positionalFiles: th2Files.isEmpty ? positionalFiles : const <String>[],
      th2Files: th2Files,
      thConfigFile: thConfigFile,
      therionRunParameters: therionRunParameters,
      isNewInstance: isNewInstance,
    );
  }
}
