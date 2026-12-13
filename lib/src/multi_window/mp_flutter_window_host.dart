// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';

/// A window shown by [MPFlutterWindowHost]: the model's window and the
/// native window that shows it.
class MPFlutterWindow {
  final MPWorkspaceWindowController window;
  final WindowController controller;

  const MPFlutterWindow({required this.window, required this.controller});
}

/// The Mapiah Multiwindow build's host: each of the model's windows is a
/// native window, a [WindowController] of Flutter's multi-window API. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
///
/// `MPMultiWindowRoot` listens to it to render the windows it shows.
class MPFlutterWindowHost extends ChangeNotifier implements MPWindowHost {
  final Map<int, MPFlutterWindow> _windows = <int, MPFlutterWindow>{};

  /// The windows shown, in the order they were opened.
  List<MPFlutterWindow> get windows =>
      List<MPFlutterWindow>.unmodifiable(_windows.values);

  /// Shows [window], the main window, in [controller], created at startup.
  void addMainWindow(
    MPWorkspaceWindowController window,
    WindowController controller,
  ) {
    _windows[window.windowID] = MPFlutterWindow(
      window: window,
      controller: controller,
    );
    notifyListeners();
  }

  /// Only the main window until secondary windows exist (phase 3A, step 2).
  @override
  bool get supportsMultipleWindows => false;

  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    throw UnsupportedError('Secondary windows come in phase 3A, step 2.');
  }

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {
    _windows[window.windowID]?.controller.setTitle(title);
  }

  @override
  void activate(MPWorkspaceWindowController window) {
    _windows[window.windowID]?.controller.activate();
  }

  @override
  void destroy(MPWorkspaceWindowController window) {
    throw UnsupportedError('Secondary windows come in phase 3A, step 2.');
  }
}
