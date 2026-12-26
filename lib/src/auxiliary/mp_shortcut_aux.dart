// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The main modifier of the platform's keyboard shortcuts, and the shortcuts as
/// menus show them next to their items.
///
/// The main modifier is Cmd on macOS and Ctrl elsewhere, and only here is it
/// decided. Labels read as Flutter's
/// [MenuItemButton.shortcut] shows them: `Ctrl+Shift+X` on Linux and
/// Windows, `⇧ ⌘ X` on macOS. They follow [defaultTargetPlatform].
class MPShortcutAux {
  static const String _keySeparator = '+';
  static const String _symbolicKeySeparator = ' ';
  static const String _symbolicAlt = '⌥';
  static const String _symbolicControl = '⌃';
  static const String _symbolicMeta = '⌘';
  static const String _symbolicShift = '⇧';

  /// Whether the platform shows modifiers as symbols and uses Cmd as its
  /// main shortcut modifier.
  static bool get _isCupertino =>
      (defaultTargetPlatform == TargetPlatform.macOS) ||
      (defaultTargetPlatform == TargetPlatform.iOS);

  /// Whether the main shortcut modifier is Meta (Cmd) instead of Ctrl.
  static bool get isMetaMainModifier => _isCupertino;

  /// [key] with the platform's main shortcut modifier, Cmd on macOS and Ctrl
  /// elsewhere, plus Alt when [alt] and Shift when [shift].
  static SingleActivator primary(
    LogicalKeyboardKey key, {
    bool alt = false,
    bool shift = false,
  }) {
    final bool isCupertino = _isCupertino;

    return SingleActivator(
      key,
      control: !isCupertino,
      meta: isCupertino,
      alt: alt,
      shift: shift,
    );
  }

  /// The [character] typed with the platform's main shortcut modifier, in
  /// whatever key the keyboard layout has it.
  static CharacterActivator primaryCharacter(String character) {
    final bool isCupertino = _isCupertino;

    return CharacterActivator(
      character,
      control: !isCupertino,
      meta: isCupertino,
    );
  }

  /// The text a menu shows for [activator].
  static String label(
    SingleActivator activator,
    MaterialLocalizations localizations,
  ) {
    final bool isCupertino = _isCupertino;
    final List<String> parts = isCupertino
        ? <String>[
            if (activator.control) _symbolicControl,
            if (activator.alt) _symbolicAlt,
            if (activator.shift) _symbolicShift,
            if (activator.meta) _symbolicMeta,
          ]
        : <String>[
            if (activator.alt) localizations.keyboardKeyAlt,
            if (activator.control) localizations.keyboardKeyControl,
            if (activator.meta)
              (defaultTargetPlatform == TargetPlatform.windows)
                  ? localizations.keyboardKeyMetaWindows
                  : localizations.keyboardKeyMeta,
            if (activator.shift) localizations.keyboardKeyShift,
          ];

    parts.add(_triggerLabel(activator.trigger));

    return parts.join(isCupertino ? _symbolicKeySeparator : _keySeparator);
  }

  /// A key that types a character shows it in upper case; any other key
  /// shows its key label.
  static String _triggerLabel(LogicalKeyboardKey key) {
    if ((key.keyId & LogicalKeyboardKey.planeMask) == 0) {
      return String.fromCharCode(key.keyId & LogicalKeyboardKey.valueMask)
          .toUpperCase();
    }

    return key.keyLabel;
  }
}
