// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ui' show AppExitResponse, AppExitType;

import 'package:flutter/services.dart' show ServicesBinding;
import 'package:flutter/src/foundation/_features.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_root.dart';
import 'package:mapiah/src/widgets/mp_material_app_widget.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Turns Flutter's multi-window code on. Must run before the widgets
/// binding is initialized, which creates the windowing owner.
void mpEnableWindowing() {
  isWindowingEnabled = true;
}

/// Starts the Mapiah Multiwindow build: the main window is a native window
/// of Flutter's multi-window API, started through `runWidget`, with
/// [buildMainWindowHome] as the home of its `MaterialApp`. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`,
/// step 1.
void mpRunMultiWindowApp({
  required Widget Function() buildMainWindowHome,
  required VoidCallback onResume,
}) {
  final MPLocator locator = MPLocator();
  final MPWorkspaceWindowController mainWindow =
      locator.mpGeneralController.mainWindow;
  final MPFlutterWindowHost host = MPFlutterWindowHost();
  final _MPMultiWindowQuit quit = _MPMultiWindowQuit();

  locator.mpWindowHost = host;

  /// App exit requests (Cmd+Q and the Dock's Quit on macOS, Alt+F4) ask
  /// about unsaved files as the main window's close button does. The
  /// listener registers itself with the binding, which keeps it for the
  /// app's lifetime.
  AppLifecycleListener(
    onExitRequested: quit.handleExitRequest,
    onResume: onResume,
  );

  final WindowController controller = WindowController(
    size: mpMultiWindowMainWindowSize,
    delegate: _MPMainWindowDelegate(quit),
  );

  host.addMainWindow(mainWindow, controller);

  runWidget(
    MPMultiWindowRoot(
      host: host,
      buildWindow: (MPWorkspaceWindowController window) => MPMaterialAppWidget(
        navigatorKey: window.navigatorKey,
        home: window.isMainWindow
            ? buildMainWindowHome()
            : MPWorkspaceWindowWidget(window: window),
      ),
    ),
  );
}

/// Asks about unsaved files once, however the quit comes, then ends the
/// auto save session. Phase 3A, step 3 moves this into
/// `MPWindowPlacementController`, which also saves the window's size.
class _MPMultiWindowQuit {
  bool _isAsking = false;
  bool _isQuitConfirmed = false;

  Future<bool> _confirmQuit() async {
    if (_isQuitConfirmed) {
      return true;
    }

    if (_isAsking) {
      return false;
    }

    _isAsking = true;

    try {
      final MPLocator locator = MPLocator();
      bool isConfirmed;

      try {
        isConfirmed = await locator.mpUnsavedChangesGuard.confirmDiscardAll();
      } on Object catch (error, stackTrace) {
        locator.mpLog.e(
          'Failed to ask whether to quit',
          error: error,
          stackTrace: stackTrace,
        );
        isConfirmed = false;
      }

      if (!isConfirmed) {
        return false;
      }

      _isQuitConfirmed = true;

      try {
        await locator.mpAutosaveController.endSession();
      } on Object catch (error, stackTrace) {
        locator.mpLog.e(
          'Failed to end the auto save session',
          error: error,
          stackTrace: stackTrace,
        );
      }

      return true;
    } finally {
      _isAsking = false;
    }
  }

  Future<AppExitResponse> handleExitRequest() async =>
      await _confirmQuit() ? AppExitResponse.exit : AppExitResponse.cancel;

  Future<void> handleCloseRequested(WindowController controller) async {
    if (await _confirmQuit()) {
      controller.destroy();
    }
  }
}

/// Closing the main window quits Mapiah, after asking about unsaved files.
class _MPMainWindowDelegate with WindowControllerDelegate {
  final _MPMultiWindowQuit quit;

  _MPMainWindowDelegate(this.quit);

  @override
  void onWindowCloseRequested(WindowController controller) {
    unawaited(quit.handleCloseRequested(controller));
  }

  @override
  void onWindowDestroyed() {
    super.onWindowDestroyed();
    unawaited(ServicesBinding.instance.exitApplication(AppExitType.required));
  }
}
