// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ffi' as ffi;

import 'package:flutter/src/widgets/_window.dart' show PopupWindowController;
import 'package:flutter/src/widgets/_window_linux.dart'
    show PopupWindowControllerLinux;

/// Hides and shows a popup's window on Linux, keeping its content, which
/// Flutter's multi-window API can't do.
class MPGtkPopupVisibility {
  static final void Function(ffi.Pointer<ffi.Void>) _hide = _gtkFunction(
    'gtk_widget_hide',
  );
  static final void Function(ffi.Pointer<ffi.Void>) _show = _gtkFunction(
    'gtk_widget_show',
  );
  static final void Function(ffi.Pointer<ffi.Void>) _unmap = _gtkFunction(
    'gtk_widget_unmap',
  );
  static final void Function(ffi.Pointer<ffi.Void>) _map = _gtkFunction(
    'gtk_widget_map',
  );

  static void Function(ffi.Pointer<ffi.Void>) _gtkFunction(String name) =>
      ffi.DynamicLibrary.process().lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>)
      >(name);

  /// Does nothing for a window that isn't a Linux popup.
  static void setVisible(
    PopupWindowController popup, {
    required bool isVisible,
  }) {
    if (popup is! PopupWindowControllerLinux) {
      return;
    }

    if (isVisible) {
      /// A popup shown again is a new one for the desktop: it needs its place.
      popup.updatePosition();
      _show(popup.windowHandle);

      /// GTK gives a window shown again a new surface, but only after mapping
      /// what is in it, and Flutter's view looks for it just when it is
      /// mapped: without mapping it again, now that the surface exists, it
      /// would stay black.
      _unmap(popup.flutterViewHandle);
      _map(popup.flutterViewHandle);
    } else {
      _hide(popup.windowHandle);
    }
  }
}
