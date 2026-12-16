// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:material_ui/material_ui.dart';

/// Marks an overlay window's widget as shown in a panel, a native window of
/// its own, instead of in the drawing area: its `MPOverlayWindowWidget` then
/// fills the panel, without the place, the clamping and the right-button
/// drag it has in the drawing area. See phase 3A, step 7C, of
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
class MPPoppedOutOverlayWindowScope extends InheritedWidget {
  final MPWindowType type;

  const MPPoppedOutOverlayWindowScope({
    super.key,
    required this.type,
    required super.child,
  });

  /// The scope [context] is in, or null in the drawing area.
  static MPPoppedOutOverlayWindowScope? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MPPoppedOutOverlayWindowScope>();

  /// The type of the popped-out overlay window [context] is in, or null in
  /// the drawing area. Without a dependency: for event handlers.
  static MPWindowType? typeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<MPPoppedOutOverlayWindowScope>()
      ?.type;

  @override
  bool updateShouldNotify(MPPoppedOutOverlayWindowScope oldWidget) =>
      type != oldWidget.type;
}

/// Tells an overlay window's widget which overlay window it is: the factory
/// puts it around every overlay window it creates, for the pop out, put back
/// and close buttons of `MPOverlayWindowWidget` (phase 3A, step 7D).
class MPOverlayWindowTypeScope extends InheritedWidget {
  final MPWindowType type;

  const MPOverlayWindowTypeScope({
    super.key,
    required this.type,
    required super.child,
  });

  /// The type of the overlay window [context] is in, or null.
  static MPWindowType? typeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MPOverlayWindowTypeScope>()?.type;

  @override
  bool updateShouldNotify(MPOverlayWindowTypeScope oldWidget) =>
      type != oldWidget.type;
}
