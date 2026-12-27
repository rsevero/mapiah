// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';

/// What Mapiah tells the desktop about its files, over a [channel] that the
/// runners of Linux (`linux/my_application.cc`) and macOS
/// (`macos/Runner/AppDelegate.swift`) answer.
class MPDesktopAux {
  MPDesktopAux._();

  static const String channelName = 'org.mapiah.mapiah/desktop';

  /// Its argument is the file's path.
  static const String addRecentFileMethod = 'addRecentFile';

  /// Its argument is a map with [isEditedKey] and [windowKey].
  static const String setDocumentEditedMethod = 'setDocumentEdited';

  static const String isEditedKey = 'isEdited';
  static const String windowKey = 'window';

  static const MethodChannel channel = MethodChannel(channelName);

  /// Adds the file [path] to the system's recent files, on Linux and macOS.
  /// Windows' list, of the taskbar icon, isn't used for now.
  static void addRecentFile(String path) {
    if ((defaultTargetPlatform == TargetPlatform.linux) ||
        (defaultTargetPlatform == TargetPlatform.macOS)) {
      unawaited(_invoke(addRecentFileMethod, path));
    }
  }

  /// Shows or hides, on macOS, the dot on the close button that tells of
  /// unsaved changes. [windowAddress] is the address of the `NSWindow`; null
  /// is the only window of the regular build.
  static void setDocumentEdited({required bool isEdited, int? windowAddress}) {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      unawaited(
        _invoke(setDocumentEditedMethod, <String, Object?>{
          isEditedKey: isEdited,
          windowKey: windowAddress,
        }),
      );
    }
  }

  static Future<void> _invoke(String method, Object arguments) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      // No native side, as in the tests.
    } on Object catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'Failed to tell the desktop: $method',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
