// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitResponse, AppExitType;

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_placement.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';

typedef MPWindowErrorHandler = void Function(
  String message,
  Object error,
  StackTrace stackTrace,
);

/// Platform operations needed to restore and persist the desktop window.
abstract interface class MPPlatformWindow {
  /// Whether the application can read and set its window's position. False
  /// on Wayland, where only the compositor knows where windows are: there
  /// the position always reads as 0,0 and setting it does nothing.
  bool get canSetPosition;

  Future<void> ensureInitialized();

  Future<void> maximize();

  Future<void> unmaximize();

  Future<bool> isMaximized();

  Future<bool> isFullScreen();

  Future<Rect> getBounds();

  Future<List<Rect>> getDisplayBounds();

  Future<void> setBounds(Rect bounds);

  Future<void> setSize(Size size);

  Future<void> setPreventClose(bool preventClose);

  Future<void> hide();

  Future<void> closeApplication();

  void setCloseHandler(Future<void> Function() closeHandler);
}

/// Adapts the window_manager and screen_retriever native API to Mapiah's
/// window lifecycle.
class MPWindowManagerPlatform implements MPPlatformWindow {
  final Window? Function() _currentWindowProvider;
  final Future<void> Function() _exitApplication;

  @override
  final bool canSetPosition;

  Window? _window;
  Future<void> Function()? _closeHandler;
  bool _isPreventClose = false;
  bool _isClosingApplication = false;

  /// [currentWindowProvider] and [exitApplication] replace the native window
  /// lookup and the application exit in tests.
  MPWindowManagerPlatform({
    Window? Function()? currentWindowProvider,
    Future<void> Function()? exitApplication,
  }) : _currentWindowProvider =
           currentWindowProvider ?? WindowManager.instance.getCurrent,
       _exitApplication = exitApplication ?? _exitApplicationNow,
       canSetPosition =
           !(MPPlatform.isLinux && isWaylandBackend(MPPlatform.environment));

  /// Whether GTK runs on its Wayland backend with [environment], choosing
  /// as GTK does: `GDK_BACKEND`'s first entry when set, otherwise Wayland
  /// whenever `WAYLAND_DISPLAY` names a Wayland display.
  static bool isWaylandBackend(Map<String, String> environment) {
    final String firstBackend = (environment['GDK_BACKEND'] ?? '')
        .split(',')
        .first
        .trim();

    if (firstBackend == 'x11') {
      return false;
    }

    if (firstBackend == 'wayland') {
      return true;
    }

    return (environment['WAYLAND_DISPLAY'] ?? '').isNotEmpty;
  }

  static Future<void> _exitApplicationNow() async {
    await ServicesBinding.instance.exitApplication(AppExitType.required);
  }

  /// The application's window, resolved by [ensureInitialized].
  Window get _currentWindow {
    final Window? window = _window;

    if (window == null) {
      throw StateError('The desktop window is not initialized');
    }

    return window;
  }

  @override
  Future<void> ensureInitialized() async {
    if (_window != null) {
      return;
    }

    final Window? window = _currentWindowProvider();

    if (window == null) {
      throw StateError('No native desktop window is available');
    }

    _window = window;
    window
      ..addListener(_onWindowEvent)
      ..minimumSize = mpMinWindowSize.toNative();
  }

  @override
  Future<void> maximize() async => _currentWindow.maximize();

  @override
  Future<void> unmaximize() async => _currentWindow.unmaximize();

  @override
  Future<bool> isMaximized() async => _currentWindow.isMaximized;

  @override
  Future<bool> isFullScreen() async => _currentWindow.isFullScreen;

  @override
  Future<Rect> getBounds() async => _currentWindow.bounds.toRect();

  @override
  Future<List<Rect>> getDisplayBounds() async {
    final List<Display> displays = DisplayManager.instance.getAll();
    final int displayCount = math.min(
      displays.length,
      mpMaximumRestoredWindowDisplayCount,
    );
    final List<Rect> displayBounds = <Rect>[];

    try {
      for (int index = 0; index < displayCount; index++) {
        final Rect bounds = displays[index].workArea.toRect();

        if (bounds.isFinite && !bounds.isEmpty) {
          displayBounds.add(bounds);
        }
      }
    } finally {
      for (final Display display in displays) {
        display.dispose();
      }
    }

    return displayBounds;
  }

  @override
  Future<void> setBounds(Rect bounds) async {
    _currentWindow.bounds = (bounds.topLeft & _atLeastMinimum(bounds.size))
        .toNative();
  }

  @override
  Future<void> setSize(Size size) async {
    _currentWindow.setSize(_atLeastMinimum(size).toNative(), false);
  }

  /// A size saved before windows had a minimum may be smaller, and macOS
  /// only holds the user to the minimum, not the application.
  Size _atLeastMinimum(Size size) => Size(
    math.max(size.width, mpMinWindowSize.width),
    math.max(size.height, mpMinWindowSize.height),
  );

  @override
  Future<void> setPreventClose(bool preventClose) async {
    _isPreventClose = preventClose;
  }

  @override
  Future<void> hide() async => _currentWindow.hide();

  /// Closes the window past [setPreventClose], which ends the application.
  ///
  /// Exits the application directly when there is no window or the platform
  /// can't close it.
  @override
  Future<void> closeApplication() async {
    _isClosingApplication = true;

    final bool isClosing = _window?.close() ?? false;

    if (!isClosing) {
      _isClosingApplication = false;
      await _exitApplication();
    }
  }

  @override
  void setCloseHandler(Future<void> Function() closeHandler) {
    _closeHandler = closeHandler;
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is! WindowCloseRequestedEvent) {
      return;
    }

    if (_isClosingApplication) {
      _isClosingApplication = false;

      return;
    }

    if (_isPreventClose) {
      event.request.cancel();
    }

    final Future<void> Function()? closeHandler = _closeHandler;

    if (closeHandler != null) {
      unawaited(closeHandler());
    }
  }
}

/// Restores the saved window placement and persists it before native close.
class MPWindowPlacementController {
  final MPSettingsController settingsController;
  final MPPlatformWindow platformWindow;
  final MPWindowErrorHandler onError;

  /// Asks whether the application may quit, such as about unsaved changes.
  /// Quitting stops when it returns false or throws. Null quits without
  /// asking.
  Future<bool> Function()? confirmClose;

  /// Runs once a quit is confirmed, before the placement is saved and the
  /// window closes: ends the auto save session, whose backups the confirmed
  /// quit no longer needs.
  Future<void> Function()? onQuitConfirmed;

  /// A quit is being asked about: further close and exit requests are
  /// ignored or cancelled until it is answered.
  bool _isClosing = false;

  /// The quit was confirmed and the placement saved: the requests the
  /// closing itself causes go through without asking again.
  bool _isQuitConfirmed = false;

  MPWindowPlacementController({
    required this.settingsController,
    required this.platformWindow,
    required this.onError,
  });

  /// Initializes native close interception and applies the saved placement.
  Future<void> initialize() async {
    await platformWindow.ensureInitialized();
    platformWindow.setCloseHandler(saveAndClose);
    await platformWindow.setPreventClose(true);

    final MPWindowPlacement placement = settingsController.windowPlacement;

    if (placement.isMaximized) {
      await platformWindow.maximize();
    } else {
      final Rect savedBounds = placement.bounds!;
      final List<Rect> displayBounds = await platformWindow.getDisplayBounds();

      if (platformWindow.canSetPosition) {
        if (isPlacementCompatibleWithDisplays(savedBounds, displayBounds)) {
          await platformWindow.unmaximize();
          await platformWindow.setBounds(savedBounds);
        } else {
          await platformWindow.maximize();
        }
      } else {
        // The compositor places the window, so only the size must fit: check
        // it as if the window sat at the first display's corner.
        final Rect sizeOnFirstDisplay = displayBounds.isEmpty
            ? savedBounds
            : displayBounds.first.topLeft & savedBounds.size;

        if (isPlacementCompatibleWithDisplays(
          sizeOnFirstDisplay,
          displayBounds,
        )) {
          await platformWindow.unmaximize();
          await platformWindow.setSize(savedBounds.size);
        } else {
          await platformWindow.maximize();
        }
      }
    }
  }

  /// Whether saved bounds remain usable with the current display layout.
  static bool isPlacementCompatibleWithDisplays(
    Rect savedBounds,
    List<Rect> displayBounds,
  ) {
    if (!savedBounds.isFinite || savedBounds.isEmpty || displayBounds.isEmpty) {
      return false;
    }

    final int displayCount = math.min(
      displayBounds.length,
      mpMaximumRestoredWindowDisplayCount,
    );
    final List<Rect> validDisplayBounds = <Rect>[];

    for (int index = 0; index < displayCount; index++) {
      final Rect bounds = displayBounds[index];

      if (bounds.isFinite && !bounds.isEmpty) {
        validDisplayBounds.add(bounds);
      }
    }

    if (validDisplayBounds.isEmpty) {
      return false;
    }

    Rect desktopBounds = validDisplayBounds.first;

    for (int index = 1; index < validDisplayBounds.length; index++) {
      desktopBounds = desktopBounds.expandToInclude(validDisplayBounds[index]);
    }

    if ((savedBounds.width > desktopBounds.width) ||
        (savedBounds.height > desktopBounds.height)) {
      return false;
    }

    final double minimumVisibleWidth = math.min(
      savedBounds.width,
      mpMinimumRestoredWindowVisibleLength,
    );
    final double minimumVisibleHeight = math.min(
      savedBounds.height,
      mpMinimumRestoredWindowVisibleLength,
    );

    for (int index = 0; index < validDisplayBounds.length; index++) {
      final Rect intersection = savedBounds.intersect(
        validDisplayBounds[index],
      );

      if ((intersection.width >= minimumVisibleWidth) &&
          (intersection.height >= minimumVisibleHeight)) {
        return true;
      }
    }

    return false;
  }

  /// [size] at the last saved position, which can only have come from a run
  /// that could read it, or at the origin when there is none: without
  /// positioning, the position read from the window is always a made-up
  /// 0,0, and saving it would move the window to the corner on a later run
  /// that can position it.
  Rect _sizeAtLastRealPosition(Size size) {
    final Rect? savedBounds = settingsController.windowPlacement.bounds;

    return (savedBounds?.topLeft ?? Offset.zero) & size;
  }

  /// Asks [confirmClose], saves the current placement and then allows the
  /// native window to close. Called for the window's close requests.
  Future<void> saveAndClose() async {
    if (!_isQuitConfirmed && !await _confirmAndSavePlacement()) {
      return;
    }

    try {
      await platformWindow.hide();
    } on Object catch (error, stackTrace) {
      onError('Failed to hide the desktop window', error, stackTrace);
    }

    try {
      await platformWindow.closeApplication();
    } on Object catch (error, stackTrace) {
      onError('Failed to close the desktop window', error, stackTrace);
    }
  }

  /// Answers an app exit request (`AppLifecycleListener.onExitRequested`):
  /// Cmd+Q and the Dock's Quit on macOS, and on some platforms the last
  /// window closing. Asks [confirmClose] and saves the placement, unless a
  /// quit is already being asked about (cancel) or was already confirmed
  /// (exit). The platform then quits; the window isn't closed here.
  Future<AppExitResponse> handleExitRequest() async {
    if (_isQuitConfirmed) {
      return AppExitResponse.exit;
    }

    return await _confirmAndSavePlacement()
        ? AppExitResponse.exit
        : AppExitResponse.cancel;
  }

  /// Asks [confirmClose] and, when the quit is confirmed, saves the current
  /// placement. Returns whether the quit goes on. A second call while one
  /// asks returns false.
  Future<bool> _confirmAndSavePlacement() async {
    if (_isClosing) {
      return false;
    }

    _isClosing = true;

    final Future<bool> Function()? confirm = confirmClose;

    if (confirm != null) {
      bool isConfirmed;

      try {
        isConfirmed = await confirm();
      } on Object catch (error, stackTrace) {
        onError('Failed to ask whether to quit', error, stackTrace);
        isConfirmed = false;
      }

      if (!isConfirmed) {
        _isClosing = false;

        return false;
      }
    }

    _isQuitConfirmed = true;

    final Future<void> Function()? quitConfirmed = onQuitConfirmed;

    if (quitConfirmed != null) {
      try {
        await quitConfirmed();
      } on Object catch (error, stackTrace) {
        onError('Failed to end the auto save session', error, stackTrace);
      }
    }

    try {
      final bool isMaximized =
          await platformWindow.isMaximized() ||
          await platformWindow.isFullScreen();
      final MPWindowPlacement placement;

      if (isMaximized) {
        placement = const MPWindowPlacement.maximized();
      } else {
        final Rect bounds = await platformWindow.getBounds();

        placement = MPWindowPlacement.windowed(
          bounds: platformWindow.canSetPosition
              ? bounds
              : _sizeAtLastRealPosition(bounds.size),
        );
      }

      await settingsController.setWindowPlacement(placement);
    } on Object catch (error, stackTrace) {
      onError(
        'Failed to persist the desktop window placement',
        error,
        stackTrace,
      );
    }

    return true;
  }
}
