// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';

/// Creates the native window of a secondary window. Tests give a fake one.
typedef MPWindowControllerFactory = WindowController Function({
  required Size size,
  String? title,
  required WindowControllerDelegate delegate,
});

WindowController _mpCreateWindowController({
  required Size size,
  String? title,
  required WindowControllerDelegate delegate,
}) => WindowController(size: size, title: title, delegate: delegate);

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

  final MPWindowControllerFactory _createController;

  MPFlutterWindowHost({MPWindowControllerFactory? createController})
    : _createController = createController ?? _mpCreateWindowController;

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

  @override
  bool get supportsMultipleWindows => true;

  /// Shows [window] in a new native window, [size] or the size of the
  /// active window, titled as the Multiwindow build. Closing it closes its
  /// tabs, asking about unsaved files; _Cancel_ keeps it.
  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    final MPLocator locator = MPLocator();
    final WindowController controller = _createController(
      size: size ?? _activeWindowSize(),
      title: locator.appLocalizations.appTitleMultiWindow,
      delegate: _MPSecondaryWindowDelegate(host: this, window: window),
    );

    _windows[window.windowID] = MPFlutterWindow(
      window: window,
      controller: controller,
    );
    notifyListeners();

    return Future<void>.value();
  }

  /// The size of the active window, or of the main one when it isn't shown,
  /// or the default size.
  Size _activeWindowSize() {
    final MPLocator locator = MPLocator();

    return (_windows[locator.mpGeneralController.activeWindow.windowID] ??
                _windows[locator.mpGeneralController.mainWindow.windowID])
            ?.controller
            .contentSize ??
        mpMultiWindowMainWindowSize;
  }

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {
    _windows[window.windowID]?.controller.setTitle(title);
  }

  @override
  void activate(MPWorkspaceWindowController window) {
    _windows[window.windowID]?.controller.activate();
  }

  /// Closes [window]'s native window, unless the system already did.
  @override
  void destroy(MPWorkspaceWindowController window) {
    final MPFlutterWindow? shown = _forget(window);

    if ((shown != null) && !shown.controller.isDestroyed) {
      shown.controller.destroy();
    }
  }

  MPFlutterWindow? _forget(MPWorkspaceWindowController window) {
    final MPFlutterWindow? shown = _windows.remove(window.windowID);

    if (shown != null) {
      notifyListeners();
    }

    return shown;
  }
}

/// A secondary window's native window: its close button closes the
/// window's tabs, through the model, which then asks the host to destroy
/// it. The default close isn't called, so _Cancel_ keeps the window.
class _MPSecondaryWindowDelegate with WindowControllerDelegate {
  final MPFlutterWindowHost host;
  final MPWorkspaceWindowController window;

  _MPSecondaryWindowDelegate({required this.host, required this.window});

  @override
  void onWindowCloseRequested(WindowController controller) {
    unawaited(MPLocator().mpGeneralController.closeWorkspaceWindow(window));
  }

  /// The native window is gone, by the model's request or the system's:
  /// it is no longer shown.
  @override
  void onWindowDestroyed() {
    host._forget(window);
  }
}
