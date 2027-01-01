// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/widgets/interfaces/mp_actuator_interface.dart';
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
/// puts it around every overlay window it creates, for `MPOverlayWindowWidget`
/// to open in a panel and for its close button (phase 3A, step 7D).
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

/// Sends the keys a popped-out overlay window doesn't use to its file's
/// drawing, as the drawing area's own key handling does (phase 3A, step 7E,
/// question 4): drawing shortcuts keep working while a panel, a window of
/// its own, has the keyboard. Keys typed in a text field stay there. Delete
/// and Backspace don't go to the drawing, where they would delete its selected
/// elements, nor does the Esc that [onEscape] takes.
class MPPanelKeyForwardingWidget extends StatelessWidget {
  final MPActuatorInterface actuator;

  /// Called on Esc, and on the keys that close a tab: true when it closed the
  /// overlay window. Null in the drawing area.
  final bool Function()? onEscape;

  /// Called on Ctrl+K or Command+K. The main window handles these keys in
  /// its own widget, which a panel isn't inside of.
  final VoidCallback? onKeyboardShortcuts;

  /// Whether it takes the focus as it is shown.
  final bool autofocus;
  final Widget child;

  const MPPanelKeyForwardingWidget({
    super.key,
    required this.actuator,
    this.onEscape,
    this.onKeyboardShortcuts,
    this.autofocus = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: autofocus,
      canRequestFocus: autofocus,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        /// The window with the focus is this one, not the file's: its tab
        /// stays open, also while typing in a field.
        if ((onEscape != null) &&
            (event is KeyDownEvent) &&
            MPShortcut.closeTab.matches(event)) {
          onEscape!();

          return KeyEventResult.handled;
        }

        if (MPInteractionAux.isTextInputFocused()) {
          return KeyEventResult.ignored;
        }

        /// They scroll the window, and don't change the drawing order.
        if ((event.logicalKey == LogicalKeyboardKey.pageUp) ||
            (event.logicalKey == LogicalKeyboardKey.pageDown)) {
          return KeyEventResult.ignored;
        }

        if ((event.logicalKey == LogicalKeyboardKey.delete) ||
            (event.logicalKey == LogicalKeyboardKey.backspace) ||
            ((event is KeyDownEvent) &&
                (event.logicalKey == LogicalKeyboardKey.escape) &&
                !MPInteractionAux.isAnyModifierPressed() &&
                (onEscape?.call() ?? false))) {
          return KeyEventResult.handled;
        }

        if ((event is KeyDownEvent) &&
            MPShortcut.keyboardShortcuts.matches(event)) {
          onKeyboardShortcuts?.call();

          return KeyEventResult.handled;
        }

        bool isUsed = false;

        if (event is KeyDownEvent) {
          isUsed = actuator.onKeyDownEvent(event);
        } else if (event is KeyRepeatEvent) {
          isUsed = actuator.onKeyRepeatEvent(event);
        } else if (event is KeyUpEvent) {
          isUsed = actuator.onKeyUpEvent(event);
        }

        if (isUsed) {
          return KeyEventResult.handled;
        }

        /// As in the drawing area: the arrow keys, which pan, stop here.
        return switch (event.logicalKey) {
          LogicalKeyboardKey.arrowLeft ||
          LogicalKeyboardKey.arrowRight ||
          LogicalKeyboardKey.arrowUp ||
          LogicalKeyboardKey.arrowDown => KeyEventResult.handled,
          _ => KeyEventResult.ignored,
        };
      },
      child: child,
    );
  }
}
