// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ffi' as ffi;
import 'dart:ui' show Color;

import 'package:flutter/src/widgets/_window_linux.dart'
    show BaseWindowControllerLinux, WindowDragEdge;
import 'package:mapiah/src/multi_window/mp_win32_panel_frame.dart';

/// The frame of a panel's native window on Linux, without the desktop's title
/// bar. Its content has to do what the title bar and the borders did: move the
/// window, through [startMove], and resize it, through [resize].
/// From there on the desktop does it, with the mouse button still pressed: on
/// Wayland no program can move its own windows.
///
/// Only call it on Linux with Wayland: with X11 nothing is popped out.
class MPGtkPanelFrame implements MPPanelFrame {
  /// GDK's number for the mouse's main button.
  static const int _mainButton = 1;

  /// Missing in a GTK built without Wayland.
  static const String _announceName = 'gdk_wayland_window_announce_csd';

  static final ffi.DynamicLibrary _process = ffi.DynamicLibrary.process();
  static final void Function(ffi.Pointer<ffi.Void>) _realize = _process
      .lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>)
      >('gtk_widget_realize');
  static final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>)
  _getGdkWindow = _process
      .lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>)
      >('gtk_widget_get_window');
  static final int Function() _getWaylandWindowType = _process
      .lookupFunction<ffi.Size Function(), int Function()>(
        'gdk_wayland_window_get_type',
      );
  static final int Function(ffi.Pointer<ffi.Void>, int) _isInstanceOf = _process
      .lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Size),
        int Function(ffi.Pointer<ffi.Void>, int)
      >('g_type_check_instance_is_a');
  static final void Function(ffi.Pointer<ffi.Void>) _announceOwnDecorations =
      _process.lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>)
      >(_announceName);

  final BaseWindowControllerLinux _controller;

  MPGtkPanelFrame._(this._controller);

  /// Takes the title bar off [controller]'s window, which must not be shown
  /// yet, and returns its frame.
  static MPGtkPanelFrame withoutTitleBar(BaseWindowControllerLinux controller) {
    controller.setDecorated(false);
    _refuseDesktopTitleBar(controller.windowHandle);
    makeTransparent(controller);

    return MPGtkPanelFrame._(controller);
  }

  /// Leaves transparent what the content of [controller]'s window doesn't
  /// paint, such as what is outside its rounded corners: no desktop rounds a
  /// window without its title bar.
  static void makeTransparent(BaseWindowControllerLinux controller) {
    controller.setAppPaintable(true);
    controller.setBackgroundColor(const Color(0x00000000));
  }

  /// On Wayland, GTK asks the desktop, such as KDE, for a title bar for every
  /// window that doesn't draw its own, also for one without decorations. This
  /// tells the desktop that the window draws its own.
  static void _refuseDesktopTitleBar(ffi.Pointer<ffi.Void> window) {
    if (!_process.providesSymbol(_announceName)) {
      return;
    }

    /// GTK asks when it makes the native window: this has to come later.
    _realize(window);

    final ffi.Pointer<ffi.Void> gdkWindow = _getGdkWindow(window);

    if ((gdkWindow != ffi.nullptr) &&
        (_isInstanceOf(gdkWindow, _getWaylandWindowType()) != 0)) {
      _announceOwnDecorations(gdkWindow);
    }
  }

  /// Asks the desktop for the move with the press itself, not with the first
  /// movement: the window only follows the mouse from there on.
  @override
  void startMove() {
    _controller.beginMoveDrag(button: _mainButton);
  }

  /// The desktop does it.
  @override
  void move() {}

  /// Resizes the window from [edge] with the mouse, whose button was just
  /// pressed on it.
  void resize(WindowDragEdge edge) {
    _controller.beginResizeDrag(edge: edge, button: _mainButton);
  }
}
