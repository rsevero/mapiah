// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// What the Mapiah Multiwindow build decides before it starts, without
/// Flutter's multi-window API. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
class MPMultiWindowAux {
  /// The sizes a workspace window can have. A window can't be created with a
  /// size outside them: see [BoxConstraints.constrain].
  static final BoxConstraints windowConstraints = _minimum(mpMinWindowSize);

  /// The same for a popped-out overlay window the user can resize.
  static final BoxConstraints panelConstraints = _minimum(
    mpMultiWindowMinPanelSize,
  );

  static BoxConstraints _minimum(Size size) =>
      BoxConstraints(minWidth: size.width, minHeight: size.height);

  static const String _waylandDisplayVariable = 'WAYLAND_DISPLAY';
  static const String _gdkBackendVariable = 'GDK_BACKEND';
  static const String _x11Backend = 'x11';

  static const String _textInputErrorCode = 'Internal Consistency Error';
  static const String _textInputNoViewMessage =
      'Text input is not available because view with view_id=0 cannot be found';

  /// Whether [error] is Flutter's Windows embedder refusing a last text input
  /// call of a text field whose window is already closed, such as an option
  /// window closed by a click in another window. Harmless: the embedder ends
  /// the text input itself when it removes the window's view, and then looks
  /// for the view 0, which only a build with a single window has.
  static bool isTextInputOfClosedWindowError(Object error) =>
      (error is PlatformException) &&
      (error.code == _textInputErrorCode) &&
      (error.message == _textInputNoViewMessage);

  /// Runs [action], asynchronous, for a window's native event, such as a click
  /// on its close button. The system calls Dart for these events outside
  /// Flutter's event loop, which only runs what follows an `await` when
  /// something else wakes it: on macOS, quitting waited for the mouse to move.
  /// A timer wakes it.
  static void runForWindowEvent(Future<void> Function() action) {
    Timer.run(() => unawaited(action()));
  }

  /// Whether the Multiwindow build runs as a single window, under Linux X11,
  /// where Flutter's multi-window code crashes. Set at startup.
  static bool isSingleWindowFallback = false;

  /// Whether the session can show several windows. Only Linux X11 can't:
  /// without `WAYLAND_DISPLAY`, or with `GDK_BACKEND` choosing `x11` first,
  /// GTK runs under X11.
  static bool canShowMultipleWindows({
    required bool isLinux,
    required Map<String, String> environment,
  }) {
    if (!isLinux) {
      return true;
    }

    final String waylandDisplay =
        environment[_waylandDisplayVariable]?.trim() ?? '';

    if (waylandDisplay.isEmpty) {
      return false;
    }

    final String gdkBackend = environment[_gdkBackendVariable]?.trim() ?? '';
    final String firstBackend = gdkBackend.split(',').first.trim();

    return firstBackend != _x11Backend;
  }
}
