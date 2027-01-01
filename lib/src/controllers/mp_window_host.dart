// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show Rect, Size, VoidCallback;

import 'package:flutter/widgets.dart' show WidgetBuilder;

import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_window_title.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:window_manager/window_manager.dart';

/// What shows the workspace windows: a thin layer between the model
/// (`MPGeneralController`'s windows) and the platform, so the model can be
/// tested with a fake and the experimental multi-window API is touched in
/// one place. See section 4.3 of `docs/plans/2026-12-07-detachable-tabs.md`.
abstract interface class MPWindowHost {
  /// Whether a window other than the main one can be shown. When `false`,
  /// detaching a tab and closing a window do nothing.
  bool get supportsMultipleWindows;

  /// Shows [window], a new window of the model, with an optional [size].
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size});

  /// Shows [window]'s active file and unsaved mark in its title: see
  /// `MPWindowTitleAux`.
  void updateTitle(MPWorkspaceWindowController window);

  /// Brings [window] to the front.
  void activate(MPWorkspaceWindowController window);

  /// Shows [window] in full screen, or as it was before.
  void toggleFullScreen(MPWorkspaceWindowController window);

  /// Closes [window], already removed from the model.
  void destroy(MPWorkspaceWindowController window);

  /// Whether [openPanel] can show a panel in a native window of its own:
  /// an overlay window popped out of the drawing area (phase 3A, steps 7B to
  /// 7F of `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`).
  bool get supportsDetachedPanels;

  /// Shows [builder]'s widget in a native window of its own, next to
  /// [owner], titled [title], of [size]; [anchorRect], in [owner]'s
  /// coordinates, is where it opens, where the platform lets it.
  ///
  /// [onClosed] is called once if the panel goes away by itself: its owner
  /// window closing, or the system closing it. Closing it through the
  /// returned handle doesn't call it.
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  });

  /// Whether [openSubPanel] can show a second-level window of a panel
  /// (phase 3A, step 7C2).
  bool get supportsSubPanels;

  /// Shows [builder]'s widget in a native window of its own, a child of
  /// [parent], with its left edge's middle at [anchorRect]'s center, in
  /// [parent]'s coordinates: a second-level window (an option's choices,
  /// the element types) opened from a row of a popped-out overlay window.
  /// It is attached to [parent]: it moves and closes with it, and can't be
  /// moved by itself. [onClosed] as in [openPanel].
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  });
}

/// A panel shown by [MPWindowHost.openPanel].
abstract interface class MPPanelHandle {
  /// Closes the panel, if it is still shown. Calling it again does nothing.
  void close();

  /// Whether the panel's window has no title bar of the system's, so its
  /// content moves it, with [startMove] and [move].
  bool get isMovedByContent;

  /// Starts moving the panel's window with the mouse, whose button was just
  /// pressed on it.
  void startMove();

  /// Moves the panel's window along with the mouse, after [startMove].
  void move();
}

/// The host of a single window, the main one: Mapiah's regular build.
class MPSingleWindowHost implements MPWindowHost {
  const MPSingleWindowHost();

  @override
  bool get supportsMultipleWindows => false;

  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    throw UnsupportedError('A single window host opens no other window.');
  }

  @override
  void updateTitle(MPWorkspaceWindowController window) {
    unawaited(mpSetWindowTitleIfAvailable(MPWindowTitleAux.titleFor(window)));
    MPDesktopAux.setDocumentEdited(
      isEdited: MPWindowTitleAux.stateOf(window).hasUnsavedFiles,
    );
  }

  /// The only window is always the one in front.
  @override
  void activate(MPWorkspaceWindowController window) {}

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {
    final Window? nativeWindow = WindowManager.instance.getCurrent();

    if (nativeWindow != null) {
      nativeWindow.isFullScreen = !nativeWindow.isFullScreen;
    }
  }

  @override
  void destroy(MPWorkspaceWindowController window) {
    throw UnsupportedError('A single window host closes no window.');
  }

  /// Overlay windows stay in the drawing area.
  @override
  bool get supportsDetachedPanels => false;

  @override
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnsupportedError('A single window host shows no panel.');
  }

  @override
  bool get supportsSubPanels => false;

  @override
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnsupportedError('A single window host shows no panel.');
  }
}
