// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';

/// The modifiers of the platform a test runs as, set with
/// `TargetPlatformVariant`.
class MPShortcutTestAux {
  static bool get _isMacOS => defaultTargetPlatform == TargetPlatform.macOS;

  /// Command on macOS, Ctrl on the others.
  static LogicalKeyboardKey get mainModifier =>
      _isMacOS ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;

  /// The one that isn't the main modifier: Control on macOS, and Super or the
  /// Windows key on the others.
  static LogicalKeyboardKey get otherModifier =>
      _isMacOS ? LogicalKeyboardKey.controlLeft : LogicalKeyboardKey.metaLeft;

  /// The modifiers held for the keys [shortcut] shows.
  static Set<LogicalKeyboardKey> modifiersOf(MPShortcut shortcut) {
    final MPShortcutKeys keys = shortcut.keys.first;

    return <LogicalKeyboardKey>{
      if (keys.main) mainModifier,
      if (keys.control) LogicalKeyboardKey.controlLeft,
      if (keys.alt) LogicalKeyboardKey.altLeft,
      if (keys.shift) LogicalKeyboardKey.shiftLeft,
    };
  }

  /// Presses and releases the keys [shortcut] shows, without a frame after
  /// them.
  static Future<void> press(WidgetTester tester, MPShortcut shortcut) async {
    final Set<LogicalKeyboardKey> modifiers = modifiersOf(shortcut);

    for (final LogicalKeyboardKey modifier in modifiers) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(shortcut.keys.first.key!);
    for (final LogicalKeyboardKey modifier in modifiers.toList().reversed) {
      await tester.sendKeyUpEvent(modifier);
    }
  }
}
