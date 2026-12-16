// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show ChangeNotifier, VoidCallback;
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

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

/// What the host keeps up for a shown window: its activation listener and
/// its title reaction.
class _MPWindowWatch {
  final VoidCallback onControllerChanged;
  bool wasActivated;
  ReactionDisposer? disposeTitle;

  _MPWindowWatch({
    required this.onControllerChanged,
    required this.wasActivated,
  });
}

/// The Mapiah Multiwindow build's host: each of the model's windows is a
/// native window, a [WindowController] of Flutter's multi-window API. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
///
/// `MPMultiWindowRoot` listens to it to render the windows it shows.
class MPFlutterWindowHost extends ChangeNotifier implements MPWindowHost {
  final Map<int, MPFlutterWindow> _windows = <int, MPFlutterWindow>{};

  final Map<int, _MPWindowWatch> _watches = <int, _MPWindowWatch>{};

  /// Whether the windows' titles follow their active files: from the first
  /// [setTitle], the main window page's first build, once the localized
  /// strings are known.
  bool _areTitlesFollowed = false;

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
    _show(window, controller);
  }

  void _show(MPWorkspaceWindowController window, WindowController controller) {
    _windows[window.windowID] = MPFlutterWindow(
      window: window,
      controller: controller,
    );

    final _MPWindowWatch watch = _MPWindowWatch(
      onControllerChanged: () => _onControllerChanged(window),
      wasActivated: controller.isActivated,
    );

    _watches[window.windowID] = watch;
    controller.addListener(watch.onControllerChanged);

    if (_areTitlesFollowed) {
      _followTitle(window);
    }

    notifyListeners();
  }

  /// A window the system activates becomes the active window, with its tab
  /// focused, so the next key acts on it (decision 7).
  void _onControllerChanged(MPWorkspaceWindowController window) {
    final MPFlutterWindow? shown = _windows[window.windowID];
    final _MPWindowWatch? watch = _watches[window.windowID];

    if ((shown == null) || (watch == null)) {
      return;
    }

    final bool isActivated = shown.controller.isActivated;

    if (isActivated && !watch.wasActivated) {
      MPLocator().mpGeneralController.setActiveWindow(window);
      window.requestTabFocus();
    }

    watch.wasActivated = isActivated;
  }

  /// Keeps [window]'s title on its active file (decision 8).
  void _followTitle(MPWorkspaceWindowController window) {
    final _MPWindowWatch? watch = _watches[window.windowID];

    if ((watch == null) || (watch.disposeTitle != null)) {
      return;
    }

    watch.disposeTitle = reaction<String?>(
      (_) => window.activeFilename,
      (String? _) => _updateTitle(window),
      fireImmediately: true,
    );
  }

  void _updateTitle(MPWorkspaceWindowController window) {
    _windows[window.windowID]?.controller.setTitle(
      _titleFor(window.activeFilename),
    );
  }

  /// "`<file name>` — Mapiah Multiwindow (experimental)", or the build's name
  /// with no tab.
  String _titleFor(String? filename) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return (filename == null)
        ? appLocalizations.appTitleMultiWindow
        : appLocalizations.appTitleMultiWindowWithFile(p.basename(filename));
  }

  @override
  bool get supportsMultipleWindows => true;

  /// Shows [window] in a new native window, [size] or the size of the
  /// active window, titled as the Multiwindow build. Closing it closes its
  /// tabs, asking about unsaved files; _Cancel_ keeps it.
  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    final WindowController controller = _createController(
      size: size ?? _activeWindowSize(),
      title: _areTitlesFollowed
          ? _titleFor(window.activeFilename)
          : MPLocator().appLocalizations.appTitleMultiWindow,
      delegate: _MPSecondaryWindowDelegate(host: this, window: window),
    );

    _show(window, controller);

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

  /// The host titles its windows itself, from their active files, so
  /// [title] isn't used: the main window page's call, from its build, only
  /// tells that the localized strings are ready, and updates [window]'s
  /// title, also after a language change.
  @override
  void setTitle(MPWorkspaceWindowController window, String title) {
    if (!_areTitlesFollowed) {
      _areTitlesFollowed = true;

      for (final MPFlutterWindow shown in _windows.values) {
        _followTitle(shown.window);
      }
    }

    _updateTitle(window);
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
    final _MPWindowWatch? watch = _watches.remove(window.windowID);

    if (watch != null) {
      shown?.controller.removeListener(watch.onControllerChanged);
      watch.disposeTitle?.call();
    }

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
