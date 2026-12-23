// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';

import 'package:flutter/src/foundation/_features.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/multi_window/mp_content_sized_panel_widget.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:mapiah/src/multi_window/mp_measured_panel_widget.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_root.dart';
import 'package:mapiah/src/multi_window/mp_window_controller_platform.dart';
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
/// steps 1 to 3.
void mpRunMultiWindowApp({
  required Widget Function() buildMainWindowHome,
  required VoidCallback onResume,
}) {
  final MPLocator locator = MPLocator();
  final MPWorkspaceWindowController mainWindow =
      locator.mpGeneralController.mainWindow;
  final MPFlutterWindowHost host = MPFlutterWindowHost();
  final MPWindowControllerPlatform platformWindow = MPWindowControllerPlatform(
    secondaryControllers: () => <BaseWindowController>[
      for (final MPFlutterPanel panel in host.panels) panel.controller,
      for (final MPFlutterWindow shown in host.windows)
        if (!shown.window.isMainWindow) shown.controller,
    ],
  );
  final MPWindowPlacementController placement = MPWindowPlacementController(
    settingsController: locator.mpSettingsController,
    platformWindow: platformWindow,
    onError: (String message, Object error, StackTrace stackTrace) {
      locator.mpLog.e(message, error: error, stackTrace: stackTrace);
    },
  );

  locator.mpWindowHost = host;

  /// Quitting asks about every file with unsaved changes first, in every
  /// window, however the quit comes, as in the regular build.
  placement.confirmClose = locator.mpUnsavedChangesGuard.confirmDiscardAll;

  /// A confirmed quit no longer needs the auto save backups.
  placement.onQuitConfirmed = locator.mpAutosaveController.endSession;

  /// App exit requests (Cmd+Q and the Dock's Quit on macOS, Alt+F4) ask
  /// about unsaved files as the main window's close button does. The
  /// listener registers itself with the binding, which keeps it for the
  /// app's lifetime.
  AppLifecycleListener(
    onExitRequested: placement.handleExitRequest,
    onResume: onResume,
  );

  /// The saved size goes into the constructor, so the window doesn't
  /// change size after it shows; `initialize` then maximizes it when it was
  /// maximized.
  final WindowController controller = WindowController(
    size: MPWindowControllerPlatform.initialSizeFor(
      locator.mpSettingsController.windowPlacement,
    ),
    delegate: MPMainWindowDelegate(platformWindow),
  );

  platformWindow.mainController = controller;
  host.addMainWindow(mainWindow, controller);
  unawaited(_initializePlacement(placement));

  runWidget(
    MPMultiWindowRoot(
      host: host,
      buildWindow: (MPWorkspaceWindowController window) => MPMaterialAppWidget(
        navigatorKey: window.navigatorKey,
        home: window.isMainWindow
            ? buildMainWindowHome()
            : MPWorkspaceWindowWidget(window: window),
      ),
      buildPanel: (MPFlutterPanel panel) {
        final Widget app = MPMaterialAppWidget(
          navigatorKey: panel.navigatorKey,
          home: Builder(builder: panel.builder),
        );

        if (!panel.isContentSized) {
          return app;
        }

        final Widget sizedApp = MPContentSizedPanelWidget(child: app);
        final ValueChanged<Size>? onContentSize = panel.onContentSize;

        return (onContentSize == null)
            ? sizedApp
            : MPMeasuredPanelWidget(onSize: onContentSize, child: sizedApp);
      },
    ),
  );
}

Future<void> _initializePlacement(MPWindowPlacementController placement) async {
  try {
    await placement.initialize();
  } on Object catch (error, stackTrace) {
    MPLocator().mpLog.e(
      'Failed to restore the main window placement',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
