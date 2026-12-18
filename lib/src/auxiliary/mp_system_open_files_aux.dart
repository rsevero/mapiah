// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';

/// Called with the files the operating system asks Mapiah to open.
typedef MPSystemOpenFilesHandler = Future<void> Function(List<String> paths);

/// Called with a command line another launch sent to this Mapiah.
typedef MPReceivedCommandLineHandler = Future<void> Function(
  MPReceivedCommandLine commandLine,
);

/// A command line another launch of Mapiah sent to the running one: its
/// working directory and its arguments, unparsed. See
/// `docs/plans/2026-12-13-file-associations.md`, decision 13.
class MPReceivedCommandLine {
  final String cwd;
  final List<String> arguments;

  const MPReceivedCommandLine({required this.cwd, required this.arguments});

  static const String cwdKey = 'cwd';
  static const String argumentsKey = 'arguments';

  /// Reads the map the native side sends; `null` when it isn't one.
  static MPReceivedCommandLine? fromChannel(Object? value) {
    if (value is! Map<Object?, Object?>) {
      return null;
    }

    final Object? cwd = value[cwdKey];
    final Object? arguments = value[argumentsKey];

    if ((cwd is! String) || (arguments is! List<Object?>)) {
      return null;
    }

    return MPReceivedCommandLine(
      cwd: cwd,
      arguments: arguments.whereType<String>().toList(),
    );
  }
}

/// The files the operating system asks Mapiah to open outside its own
/// command line, over the [channel]:
/// * macOS: Finder sends them to `AppDelegate.application(_:open:)`, which
///   hands them over with [openFilesMethod] (decision 8);
/// * Linux and Windows: a later launch of Mapiah sends its command line to
///   the running Mapiah, whose native side hands it over with
///   [openCommandLineMethod] (decisions 13, 20 and 21).
///
/// See `docs/plans/2026-12-13-file-associations.md`.
class MPSystemOpenFilesAux {
  MPSystemOpenFilesAux._();

  static const String channelName = 'org.mapiah.mapiah/open_files';

  /// Dart → native (macOS): the files that arrived before Dart asked. From
  /// then on the native side sends new files at once, with
  /// [openFilesMethod].
  static const String takePendingFilesMethod = 'takePendingFiles';

  /// Native → Dart (macOS): files that arrived while Mapiah runs.
  static const String openFilesMethod = 'openFiles';

  /// Dart → native (Linux, Windows): the command lines that arrived before
  /// Dart asked. From then on the native side sends new ones at once, with
  /// [openCommandLineMethod].
  static const String takePendingCommandLinesMethod = 'takePendingCommandLines';

  /// Native → Dart (Linux, Windows): a command line that arrived while
  /// Mapiah runs, as a map with [MPReceivedCommandLine.cwdKey] and
  /// [MPReceivedCommandLine.argumentsKey].
  static const String openCommandLineMethod = 'openCommandLine';

  static const MethodChannel channel = MethodChannel(channelName);

  /// Whether the platform sends anything over the [channel]. Tests replace
  /// it.
  @visibleForTesting
  static bool Function() isSupported = () =>
      MPPlatform.isMacOS || MPPlatform.isLinux || MPPlatform.isWindows;

  /// The files that arrived before Mapiah was ready for them; empty where
  /// the platform sends none or has no native side (tests).
  static Future<List<String>> takePendingFiles() async {
    final List<Object?> values = await _takePending(takePendingFilesMethod);

    return values.whereType<String>().toList();
  }

  /// The command lines that arrived before Mapiah was ready for them.
  static Future<List<MPReceivedCommandLine>> takePendingCommandLines() async {
    final List<Object?> values = await _takePending(
      takePendingCommandLinesMethod,
    );

    return values
        .map(MPReceivedCommandLine.fromChannel)
        .whereType<MPReceivedCommandLine>()
        .toList();
  }

  static Future<List<Object?>> _takePending(String method) async {
    if (!isSupported()) {
      return const <Object?>[];
    }

    try {
      final List<Object?>? values = await channel.invokeListMethod<Object?>(
        method,
      );

      return values ?? const <Object?>[];
    } on MissingPluginException {
      /// No native side (tests), or one without [method]: macOS has no
      /// command lines, Linux and Windows no files.
      return const <Object?>[];
    } on PlatformException catch (e) {
      mpLocator.mpLog.e('Error taking what to open ($method): $e');

      return const <Object?>[];
    }
  }

  /// Calls [onOpenFiles] with the files, and [onOpenCommandLine] with the
  /// command lines, that arrive while Mapiah runs.
  static void listen(
    MPSystemOpenFilesHandler onOpenFiles, {
    MPReceivedCommandLineHandler? onOpenCommandLine,
  }) {
    if (!isSupported()) {
      return;
    }

    channel.setMethodCallHandler((MethodCall call) async {
      switch (call.method) {
        case openFilesMethod:
          final List<String> paths = (call.arguments as List<Object?>)
              .whereType<String>()
              .toList();

          await onOpenFiles(paths);
        case openCommandLineMethod:
          final MPReceivedCommandLine? commandLine =
              MPReceivedCommandLine.fromChannel(call.arguments);

          if ((commandLine == null) || (onOpenCommandLine == null)) {
            mpLocator.mpLog.w(
              'Ignoring a received command line: ${call.arguments}',
            );

            return;
          }

          await onOpenCommandLine(commandLine);
        default:
          throw MissingPluginException();
      }
    });
  }

  static void stopListening() {
    channel.setMethodCallHandler(null);
  }
}
