// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show AppExitType, Offset;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';

/// What macOS does itself, for the items of the menu bar. The names are the
/// ones `macos/Runner/AppDelegate.swift` reads.
enum MPSystemMenuAction {
  bringAllToFront,
  hide,
  hideOthers,
  minimize,
  showAll,
  toggleFullScreen,
  zoom,
}

/// What Mapiah tells the desktop, over a [channel] that the runners of Linux
/// (`linux/my_application.cc`), macOS (`macos/Runner/AppDelegate.swift`) and,
/// only for [movePointer], Windows (`windows/runner/flutter_window.cpp`)
/// answer.
class MPDesktopAux {
  MPDesktopAux._();

  static const String channelName = 'org.mapiah.mapiah/desktop';

  /// Its argument is the file's path.
  static const String addRecentFileMethod = 'addRecentFile';

  /// Its argument is a map with [isEditedKey] and [windowKey].
  static const String setDocumentEditedMethod = 'setDocumentEdited';

  /// Its argument is the name of a [MPSystemMenuAction].
  static const String performSystemMenuActionMethod = 'performSystemMenuAction';

  /// Its argument is a map with [windowMenuKey] and [helpMenuKey].
  static const String setMenuRolesMethod = 'setMenuRoles';

  /// Its argument is a map with [pointerXKey] and [pointerYKey].
  static const String movePointerMethod = 'movePointer';

  static const String windowMenuKey = 'windowMenu';
  static const String helpMenuKey = 'helpMenu';
  static const String isEditedKey = 'isEdited';
  static const String windowKey = 'window';
  static const String pointerXKey = 'x';
  static const String pointerYKey = 'y';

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

  /// Has macOS do [action], as the program or on the window in use.
  static void performSystemMenuAction(MPSystemMenuAction action) {
    unawaited(_invoke(performSystemMenuActionMethod, action.name));
  }

  /// Tells macOS which menus of the menu bar are _Window_, where it lists the
  /// windows, and _Help_, where it puts a search field. Call it after each
  /// time the menus are sent: it also keeps the keys without a modifier, such
  /// as R, from acting from the menu bar.
  static void setMenuRoles({
    required int windowMenuIndex,
    required int helpMenuIndex,
  }) {
    unawaited(
      _invoke(setMenuRolesMethod, <String, Object?>{
        windowMenuKey: windowMenuIndex,
        helpMenuKey: helpMenuIndex,
      }),
    );
  }

  /// Moves the mouse pointer to [position], in logical pixels from the top
  /// left corner of the regular build's window. Nothing happens where the
  /// system doesn't let a program do it, as in some Wayland desktops, nor in
  /// the Mapiah Multiwindow build.
  static void movePointer(Offset position) {
    unawaited(
      _invoke(movePointerMethod, <String, Object?>{
        pointerXKey: position.dx,
        pointerYKey: position.dy,
      }),
    );
  }

  /// Asks the system to quit Mapiah, which asks first about unsaved changes.
  static void quit() {
    unawaited(ServicesBinding.instance.exitApplication(AppExitType.cancelable));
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
