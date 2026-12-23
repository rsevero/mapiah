// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ffi' as ffi;

import 'package:flutter/src/widgets/_window.dart' show BaseWindowController;
import 'package:flutter/src/widgets/_window_linux.dart'
    show BaseWindowControllerLinux;

/// Tells the desktop, on Linux, that a panel belongs to its owner's window.
///
/// No program can place its windows on Wayland. A window without a parent
/// goes wherever the desktop finds room, often a corner of the screen; one
/// with a parent opens over it, and stays in front of it.
///
/// Flutter only gives a dialog window a parent together with making it modal,
/// which would block the drawing.
class MPGtkPanelParent {
  static final void Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>)
  _setTransientFor = ffi.DynamicLibrary.process()
      .lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>)
      >('gtk_window_set_transient_for');

  /// Makes [parent] the parent of [panel], which must not be shown yet.
  /// Does nothing for windows that aren't Linux ones.
  static void setParent({
    required BaseWindowController panel,
    required BaseWindowController parent,
  }) {
    final Object panelWindow = panel;
    final Object parentWindow = parent;

    if ((panelWindow is BaseWindowControllerLinux) &&
        (parentWindow is BaseWindowControllerLinux)) {
      _setTransientFor(panelWindow.windowHandle, parentWindow.windowHandle);
    }
  }
}
