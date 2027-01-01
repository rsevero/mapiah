// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ui' show Display, Offset, Rect, Size;

import 'package:flutter/rendering.dart' show BoxConstraints;
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';

/// A native window that exists only in the test, recording what is asked
/// of it in [calls]. As Flutter's Windows one, it tells its listeners at once
/// of a new title and of its end, and can't be asked for its state once it is
/// destroyed.
class MPFakeWindowController extends WindowController {
  Size _size;
  String _title;
  bool _isMaximized = false;
  bool isFullscreenValue = false;
  final WindowControllerDelegate? delegate;
  bool _isDestroyed = false;
  int destroyCount = 0;
  final List<String> calls = <String>[];

  /// Shared by several fakes, to see the order windows are destroyed in.
  final List<MPFakeWindowController>? destroyOrder;

  MPFakeWindowController({
    required Size size,
    String? title,
    this.delegate,
    this.destroyOrder,
  }) : _size = size,
       _title = title ?? '',
       super.empty();

  @override
  Size get contentSize => _size;

  @override
  void destroy() {
    destroyCount++;

    if (_isDestroyed) {
      return;
    }

    _isDestroyed = true;
    destroyOrder?.add(this);
    notifyListeners();
    delegate?.onWindowDestroyed();
  }

  @override
  bool get isDestroyed => _isDestroyed;

  @override
  String get title => _title;

  bool _isActivated = false;

  @override
  bool get isActivated {
    _ensureNotDestroyed();

    return _isActivated;
  }

  void _ensureNotDestroyed() {
    if (_isDestroyed) {
      throw StateError('Window has been destroyed.');
    }
  }

  /// The system activating or deactivating the window, as the native
  /// window reports it to its listeners, unless not [isReported], as on
  /// macOS.
  void simulateActivation(bool isActivated, {bool isReported = true}) {
    _isActivated = isActivated;

    if (isReported) {
      notifyListeners();
    }
  }

  @override
  bool get isMaximized => _isMaximized;

  @override
  bool get isMinimized => false;

  @override
  bool get isFullscreen => isFullscreenValue;

  @override
  void setSize(Size size) {
    calls.add('setSize $size');
    _size = size;
  }

  @override
  void setConstraints(BoxConstraints constraints) {}

  @override
  void setTitle(String title) {
    _ensureNotDestroyed();
    _title = title;
    notifyListeners();
  }

  @override
  void activate() {
    calls.add('activate');
  }

  @override
  void setMaximized(bool maximized) {
    calls.add('setMaximized $maximized');
    _isMaximized = maximized;
  }

  @override
  void setMinimized(bool minimized) {}

  @override
  void setFullscreen(bool fullscreen, {Display? display}) {}
}

/// A modeless (no parent) or modal dialog window that exists only in the
/// test. See [MPFakeWindowController].
class MPFakeDialogWindowController extends DialogWindowController {
  final Size size;
  String _title;
  @override
  final BaseWindowController? parent;
  final DialogWindowControllerDelegate? delegate;
  bool _isDestroyed = false;
  final List<String> calls = <String>[];

  MPFakeDialogWindowController({
    required this.size,
    String? title,
    this.parent,
    this.delegate,
  }) : _title = title ?? '',
       super.empty();

  @override
  Size get contentSize => size;

  @override
  void destroy() {
    if (_isDestroyed) {
      return;
    }

    _isDestroyed = true;
    calls.add('destroy');
    delegate?.onWindowDestroyed();
  }

  @override
  bool get isDestroyed => _isDestroyed;

  @override
  String get title => _title;

  bool _isActivated = false;

  @override
  bool get isActivated => _isActivated;

  /// See [MPFakeWindowController.simulateActivation].
  void simulateActivation(bool isActivated) {
    _isActivated = isActivated;
    notifyListeners();
  }

  @override
  bool get isMinimized => false;

  @override
  void setSize(Size size) {}

  @override
  void setConstraints(BoxConstraints constraints) {}

  @override
  void setTitle(String title) {
    _title = title;
  }

  @override
  void activate() {
    calls.add('activate');
  }

  @override
  void setMinimized(bool minimized) {}
}

/// A satellite window that exists only in the test. See
/// [MPFakeWindowController].
class MPFakeSatelliteWindowController extends SatelliteWindowController {
  final Size? size;
  String _title;
  BaseWindowController _parent;
  final WindowPositioner initialPositioner;
  final Rect? initialAnchorRect;
  final SatelliteWindowControllerDelegate? delegate;
  bool _isDestroyed = false;
  final List<String> calls = <String>[];

  MPFakeSatelliteWindowController({
    required BaseWindowController parent,
    required this.initialPositioner,
    this.initialAnchorRect,
    this.size,
    String? title,
    this.delegate,
  }) : _parent = parent,
       _title = title ?? '',
       super.empty();

  @override
  Size get contentSize => size ?? Size.zero;

  @override
  void destroy() {
    if (_isDestroyed) {
      return;
    }

    _isDestroyed = true;
    calls.add('destroy');
    delegate?.onWindowDestroyed();
  }

  @override
  bool get isDestroyed => _isDestroyed;

  @override
  BaseWindowController get parent => _parent;

  @override
  String get title => _title;

  @override
  bool get isActivated => false;

  @override
  void setParent(BaseWindowController parent) {
    _parent = parent;
  }

  @override
  void setSize(Size size) {}

  @override
  void setConstraints(BoxConstraints constraints) {}

  @override
  void setTitle(String title) {
    _title = title;
  }

  @override
  void activate() {
    calls.add('activate');
  }
}

/// A popup window that is never shown: it records its parent, anchor,
/// positioner and constraints (phase 3A, step 7C2).
class MPFakePopupWindowController extends PopupWindowController {
  final BaseWindowController _parent;
  Rect anchorRect;
  WindowPositioner positioner;
  BoxConstraints constraints;
  final PopupWindowControllerDelegate? delegate;
  bool _isDestroyed = false;
  final List<String> calls = <String>[];

  MPFakePopupWindowController({
    required BaseWindowController parent,
    required this.anchorRect,
    required this.positioner,
    this.constraints = const BoxConstraints(),
    this.delegate,
  }) : _parent = parent,
       super.empty();

  @override
  Size get contentSize => constraints.biggest;

  @override
  void destroy() {
    if (_isDestroyed) {
      return;
    }

    _isDestroyed = true;
    calls.add('destroy');
    delegate?.onWindowDestroyed();
  }

  @override
  bool get isDestroyed => _isDestroyed;

  @override
  BaseWindowController get parent => _parent;

  @override
  void setConstraints(BoxConstraints constraints) {
    this.constraints = constraints;
  }

  @override
  void updatePosition({Rect? anchorRect, WindowPositioner? positioner}) {
    this.anchorRect = anchorRect ?? this.anchorRect;
    this.positioner = positioner ?? this.positioner;
  }

  @override
  Offset get offsetFromParent => Offset.zero;
}
