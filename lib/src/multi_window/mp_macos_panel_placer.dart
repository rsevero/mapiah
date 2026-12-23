// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_macos.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';

/// Puts the windows of popped-out overlay windows in their place, where
/// Flutter's multi-window API can't. Positions are in the content of the
/// parent's window.
abstract interface class MPPanelPlacer {
  /// Moves [panel]'s window so its content starts at [topLeft].
  void placePanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset topLeft,
  });

  /// Takes the title bar off [panel]'s window and keeps it invisible until
  /// its first [fitSubPanel].
  void hideSubPanel(BaseWindowController panel);

  /// Gives [panel]'s window [size], its content's. The first time, it also
  /// shows it with its left edge's middle at [anchor], attached to [parent]:
  /// above it and moving with it.
  void fitSubPanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset anchor,
    required Size size,
  });
}

/// The macOS placer: `AppDelegate.swift` moves the windows.
class MPMacOSPanelPlacer implements MPPanelPlacer {
  static const MethodChannel channel = MethodChannel(
    'org.mapiah.mapiah/panel_windows',
  );

  const MPMacOSPanelPlacer();

  @override
  void placePanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset topLeft,
  }) {
    _invoke('placePanel', <String, Object>{
      'panel': _handle(panel),
      'parent': _handle(parent),
      'x': topLeft.dx,
      'y': topLeft.dy,
    });
  }

  @override
  void hideSubPanel(BaseWindowController panel) {
    _invoke('hideSubPanel', <String, Object>{'panel': _handle(panel)});
  }

  @override
  void fitSubPanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset anchor,
    required Size size,
  }) {
    _invoke('fitSubPanel', <String, Object>{
      'panel': _handle(panel),
      'parent': _handle(parent),
      'x': anchor.dx,
      'y': anchor.dy,
      'width': size.width,
      'height': size.height,
    });
  }

  /// The address of the `NSWindow`, which `AppDelegate` only compares with
  /// those of the app's windows, as the window may be gone by then.
  int _handle(BaseWindowController controller) =>
      (controller as BaseWindowControllerMacOS).windowHandle.address;

  void _invoke(String method, Map<String, Object> arguments) {
    unawaited(_invokeLoggingErrors(method, arguments));
  }

  Future<void> _invokeLoggingErrors(
    String method,
    Map<String, Object> arguments,
  ) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on Object catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'Failed to place a popped-out window: $method',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
