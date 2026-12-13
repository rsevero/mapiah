// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What the Mapiah Multiwindow build decides before it starts, without
/// Flutter's multi-window API. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
class MPMultiWindowAux {
  static const String _waylandDisplayVariable = 'WAYLAND_DISPLAY';
  static const String _gdkBackendVariable = 'GDK_BACKEND';
  static const String _x11Backend = 'x11';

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
