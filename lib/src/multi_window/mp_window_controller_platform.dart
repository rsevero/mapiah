// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ui' show AppExitType, Display, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show ServicesBinding;
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/multi_window/mp_gtk_window_closer.dart';
import 'package:mapiah/src/auxiliary/mp_display_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_placement.dart';
import 'package:mapiah/src/multi_window/mp_macos_panel_placer.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_aux.dart';
import 'package:material_ui/material_ui.dart';

/// The Mapiah Multiwindow build's main window as `MPWindowPlacementController`
/// sees it: a [WindowController] of Flutter's multi-window API, which has a
/// size and a maximized state but no position. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`,
/// decision 5 and step 3.
class MPWindowControllerPlatform implements MPPlatformWindow {
  /// The secondary windows and the panels, destroyed before the main one
  /// on quit.
  final List<BaseWindowController> Function() _secondaryControllers;
  final List<Rect> Function() _displayBounds;
  final Future<void> Function() _exitApplication;
  final Future<void> Function() _hideApplication;

  /// The main window, set once it is created with a [MPMainWindowDelegate]
  /// of this platform.
  late WindowController mainController;

  Future<void> Function()? _closeHandler;
  bool _isExiting = false;

  /// [displayBounds], [exitApplication] and [hideApplication] replace
  /// Flutter's displays, the application exit and the runner in tests.
  MPWindowControllerPlatform({
    required List<BaseWindowController> Function() secondaryControllers,
    List<Rect> Function()? displayBounds,
    Future<void> Function()? exitApplication,
    Future<void> Function()? hideApplication,
  }) : _secondaryControllers = secondaryControllers,
       _displayBounds = displayBounds ?? _flutterDisplayBounds,
       _exitApplication = exitApplication ?? _exitApplicationNow,
       _hideApplication =
           hideApplication ?? const MPMacOSPanelPlacer().hideApplication;

  /// The main window's size at startup: the saved one, or the default when
  /// the window was maximized, which [MPWindowPlacementController.initialize]
  /// then maximizes. A size saved before windows had a minimum may be too
  /// small to create one with.
  static Size initialSizeFor(MPWindowPlacement placement) {
    return MPMultiWindowAux.windowConstraints.constrain(
      placement.bounds?.size ?? mpMultiWindowMainWindowSize,
    );
  }

  /// The displays Flutter knows, in logical pixels, at the origin: their
  /// positions aren't known, and only the size of a window is restored.
  static List<Rect> _flutterDisplayBounds() {
    return <Rect>[
      for (final Display display in PlatformDispatcher.instance.displays)
        Offset.zero & MPDisplayAux.logicalSize(display),
    ];
  }

  static Future<void> _exitApplicationNow() async {
    await ServicesBinding.instance.exitApplication(AppExitType.required);
  }

  /// `WindowController` can't set or read a position.
  @override
  bool get canSetPosition => false;

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<void> maximize() async => mainController.setMaximized(true);

  @override
  Future<void> unmaximize() async => mainController.setMaximized(false);

  @override
  Future<bool> isMaximized() async => mainController.isMaximized;

  @override
  Future<bool> isFullScreen() async => mainController.isFullscreen;

  @override
  Future<Rect> getBounds() async => Offset.zero & mainController.contentSize;

  @override
  Future<List<Rect>> getDisplayBounds() async => _displayBounds();

  @override
  Future<void> setBounds(Rect bounds) async =>
      mainController.setSize(bounds.size);

  @override
  Future<void> setSize(Size size) async => mainController.setSize(size);

  /// The main window's delegate always intercepts its close button.
  @override
  Future<void> setPreventClose(bool preventClose) async {}

  /// Called when the quit is confirmed. On macOS, closing a window waits for
  /// its drawing to end, which can take seconds, so the runner hides them all
  /// first. `WindowController` can't hide a window: elsewhere, closing follows
  /// at once.
  @override
  Future<void> hide() async {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      await _hideApplication();
    }
  }

  /// Destroys every panel and secondary window, then the main one, then
  /// exits. They go first: on macOS a window left to take the focus while
  /// the engine shuts down crashes it.
  @override
  Future<void> closeApplication() async {
    for (final BaseWindowController controller in List<BaseWindowController>.of(
      _secondaryControllers(),
    )) {
      MPGtkWindowCloser.destroy(controller);
    }

    MPGtkWindowCloser.destroy(mainController);
    await _exit();
  }

  @override
  void setCloseHandler(Future<void> Function() closeHandler) {
    _closeHandler = closeHandler;
  }

  /// The main window's close button: asks the close handler, which quits
  /// only when the quit is confirmed.
  void requestClose() {
    final Future<void> Function()? closeHandler = _closeHandler;

    if (closeHandler != null) {
      unawaited(closeHandler());
    }
  }

  /// The main window is gone, by [closeApplication] or the system: the
  /// application exits, once.
  void onMainWindowDestroyed() {
    unawaited(_exit());
  }

  Future<void> _exit() async {
    if (_isExiting) {
      return;
    }

    _isExiting = true;
    await _exitApplication();
  }
}

/// The main window's delegate: its close button goes to the window
/// placement controller's close handler, through [platform], instead of
/// closing the window.
class MPMainWindowDelegate with WindowControllerDelegate {
  final MPWindowControllerPlatform platform;

  MPMainWindowDelegate(this.platform);

  @override
  void onWindowCloseRequested(WindowController controller) {
    platform.requestClose();
  }

  @override
  void onWindowDestroyed() {
    platform.onMainWindowDestroyed();
  }
}
