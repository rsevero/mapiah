// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

/// The main modifier of the platform's keyboard shortcuts, and the shortcuts as
/// menus show them next to their items.
///
/// The main modifier is Cmd on macOS and Ctrl elsewhere, and only here is it
/// decided. Labels read `Ctrl+Alt+Shift+X` on Linux and Windows and `⌥⇧⌘X` on
/// macOS. They follow [defaultTargetPlatform]. [MPShortcut] has the keys.
class MPShortcutAux {
  static const String _keySeparator = '+';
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

  /// The [character] typed with the platform's main shortcut modifier, in
  /// whatever key the keyboard layout has it. It acts once while held.
  static CharacterActivator primaryCharacter(String character) {
    final bool isCupertino = _isCupertino;

    return CharacterActivator(
      character,
      control: !isCupertino,
      meta: isCupertino,
      includeRepeats: false,
    );
  }

  /// The text the tooltips and menus show for [keys].
  static String label(MPShortcutKeys keys) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final bool isCupertino = _isCupertino;
    final bool isControl = keys.control || (keys.main && !isCupertino);
    final String trigger =
        keys.character ?? _triggerLabel(keys.key!, appLocalizations);

    if (isCupertino) {
      return <String>[
        if (isControl) _symbolicControl,
        if (keys.alt) _symbolicAlt,
        if (keys.shift) _symbolicShift,
        if (keys.main) _symbolicMeta,
        trigger,
      ].join();
    }

    return <String>[
      if (isControl) appLocalizations.mpKeyCtrl,
      if (keys.alt) appLocalizations.mpKeyAlt,
      if (keys.shift) appLocalizations.mpKeyShift,
      trigger,
    ].join(_keySeparator);
  }

  /// A key that types a character shows it in upper case; any other key
  /// shows its name.
  static String _triggerLabel(
    LogicalKeyboardKey key,
    AppLocalizations appLocalizations,
  ) {
    if (key == LogicalKeyboardKey.space) {
      return appLocalizations.mpKeySpace;
    } else if (key == LogicalKeyboardKey.escape) {
      return appLocalizations.mpKeyEscape;
    } else if (key == LogicalKeyboardKey.delete) {
      return appLocalizations.mpKeyDelete;
    }

    if ((key.keyId & LogicalKeyboardKey.planeMask) == 0) {
      return String.fromCharCode(key.keyId & LogicalKeyboardKey.valueMask)
          .toUpperCase();
    }

    return key.keyLabel;
  }
}
