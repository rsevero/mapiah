// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ffi' as ffi;

import 'package:flutter/src/widgets/_window.dart' show BaseWindowController;
import 'package:flutter/src/widgets/_window_linux.dart'
    show BaseWindowControllerLinux;
import 'package:mapiah/src/constants/mp_constants.dart';

/// Closes windows without the crash of Flutter's Linux embedder when a key
/// closes the window it was pressed in, such as Esc or Ctrl+Z in a popped-out
/// overlay window.
///
/// Flutter ends the handling of a key after Dart did, in `handle_key_event`
/// of `fl_view.cc`. There it uses the window's view before it sees that the
/// view was destroyed, when its memory may already be used for something else.
/// So the view is kept in memory, closed, for [mpClosedWindowKeepDuration].
class MPGtkWindowCloser {
  static final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>) _ref =
      ffi.DynamicLibrary.process().lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>),
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Void>)
      >('g_object_ref');
  static final void Function(ffi.Pointer<ffi.Void>) _unref =
      ffi.DynamicLibrary.process().lookupFunction<
        ffi.Void Function(ffi.Pointer<ffi.Void>),
        void Function(ffi.Pointer<ffi.Void>)
      >('g_object_unref');

  /// Destroys [controller]'s window, on any platform, unless it already is.
  static void destroy(BaseWindowController controller) {
    if (controller.isDestroyed) {
      return;
    }

    final Object window = controller;

    if (window is! BaseWindowControllerLinux) {
      controller.destroy();

      return;
    }

    final ffi.Pointer<ffi.Void> view = window.flutterViewHandle;

    _ref(view);
    controller.destroy();
    Timer(mpClosedWindowKeepDuration, () => _unref(view));
  }
}
