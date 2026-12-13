// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';

/// Called with the files the operating system asks Mapiah to open.
typedef MPSystemOpenFilesHandler = Future<void> Function(List<String> paths);

/// The files the operating system asks Mapiah to open outside its command
/// line: on macOS, Finder sends them to `AppDelegate.application(_:open:)`,
/// which hands them over the [channel]. See
/// `docs/plans/2026-12-13-file-associations.md`, decision 8.
///
/// Linux and Windows pass them as command line arguments instead, so here
/// there is nothing to take or listen to.
class MPSystemOpenFilesAux {
  MPSystemOpenFilesAux._();

  static const String channelName = 'org.mapiah.mapiah/open_files';

  /// Dart → native: the files that arrived before Dart asked. From then on
  /// the native side sends new files at once, with [openFilesMethod].
  static const String takePendingFilesMethod = 'takePendingFiles';

  /// Native → Dart: files that arrived while Mapiah runs.
  static const String openFilesMethod = 'openFiles';

  static const MethodChannel channel = MethodChannel(channelName);

  /// Whether the platform sends files over the [channel]. Tests replace it.
  @visibleForTesting
  static bool Function() isSupported = () => Platform.isMacOS;

  /// The files that arrived before Mapiah was ready for them; empty where
  /// the platform sends none or has no native side (tests).
  static Future<List<String>> takePendingFiles() async {
    if (!isSupported()) {
      return const <String>[];
    }

    try {
      final List<String>? paths = await channel.invokeListMethod<String>(
        takePendingFilesMethod,
      );

      return paths ?? const <String>[];
    } on MissingPluginException {
      return const <String>[];
    } on PlatformException catch (e) {
      mpLocator.mpLog.e('Error taking the files to open: $e');

      return const <String>[];
    }
  }

  /// Calls [onOpenFiles] with the files that arrive while Mapiah runs.
  static void listen(MPSystemOpenFilesHandler onOpenFiles) {
    if (!isSupported()) {
      return;
    }

    channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != openFilesMethod) {
        throw MissingPluginException();
      }

      final List<String> paths = (call.arguments as List<Object?>)
          .whereType<String>()
          .toList();

      await onOpenFiles(paths);
    });
  }

  static void stopListening() {
    channel.setMethodCallHandler(null);
  }
}
