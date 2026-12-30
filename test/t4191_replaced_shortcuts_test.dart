// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'mp_shortcut_test_aux.dart';

typedef _Replaced = ({MPShortcut shortcut, MPShortcutKeys old, String label});

/// The keys that changed on every system.
const List<_Replaced> _everywhere = <_Replaced>[
  (
    shortcut: MPShortcut.toggleLoupe,
    old: MPShortcutKeys(LogicalKeyboardKey.keyZ, main: true, alt: true),
    label: 'Z',
  ),
  (
    shortcut: MPShortcut.toggleDirectionTicks,
    old: MPShortcutKeys(LogicalKeyboardKey.keyR, main: true, alt: true),
    label: 'D',
  ),
  (
    shortcut: MPShortcut.createMapConnectionLines,
    old: MPShortcutKeys(LogicalKeyboardKey.keyX, main: true, alt: true),
    label: 'M',
  ),
  (
    shortcut: MPShortcut.mergeAreas,
    old: MPShortcutKeys(LogicalKeyboardKey.keyM, main: true, alt: true),
    label: 'Ctrl+Shift+A',
  ),
  (
    shortcut: MPShortcut.saveAll,
    old: MPShortcutKeys(LogicalKeyboardKey.keyS, main: true, alt: true),
    label: 'Ctrl+Shift+E',
  ),
  (
    shortcut: MPShortcut.simplifyLinesToBezier,
    old: MPShortcutKeys(LogicalKeyboardKey.keyL, main: true, alt: true),
    label: 'B',
  ),
  (
    shortcut: MPShortcut.simplifyLinesInteractively,
    old: MPShortcutKeys(
      LogicalKeyboardKey.keyL,
      main: true,
      alt: true,
      shift: true,
    ),
    label: 'Ctrl+Shift+I',
  ),
  (
    shortcut: MPShortcut.simplifyLinesToStraight,
    old: MPShortcutKeys(LogicalKeyboardKey.keyL, main: true, shift: true),
    label: 'Shift+B',
  ),
  (
    shortcut: MPShortcut.toggleBorder,
    old: MPShortcutKeys(LogicalKeyboardKey.keyB),
    label: 'Ctrl+B',
  ),
];

/// The keys that changed only on macOS.
const List<_Replaced> _onlyOnMacOS = <_Replaced>[
  (
    shortcut: MPShortcut.toggleHidden,
    old: MPShortcutKeys(LogicalKeyboardKey.keyH, main: true),
    label: '⇧⌘H',
  ),
  (
    shortcut: MPShortcut.mirrorVertically,
    old: MPShortcutKeys(LogicalKeyboardKey.keyM, main: true),
    label: '⇧⌘M',
  ),
  (
    shortcut: MPShortcut.toggleGrids,
    old: MPShortcutKeys(LogicalKeyboardKey.keyG, main: true),
    label: '⌥⌘G',
  ),
  (
    shortcut: MPShortcut.joinLines,
    old: MPShortcutKeys(LogicalKeyboardKey.keyJ, main: true),
    label: '⇧⌘J',
  ),
  (
    shortcut: MPShortcut.autocomplete,
    old: MPShortcutKeys(LogicalKeyboardKey.space, control: true),
    label: '⌥Esc',
  ),
];

void main() {
  final MPLocator mpLocator = MPLocator();

  setUp(() => mpLocator.appLocalizations = AppLocalizationsEn());

  tearDown(() => MPInteractionAux.debugPressedKeysOverride = null);

  /// Whether pressing [keys] is [shortcut].
  bool press(MPShortcut shortcut, MPShortcutKeys keys) {
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      if (keys.main) MPShortcutTestAux.mainModifier,
      if (keys.control) LogicalKeyboardKey.controlLeft,
      if (keys.alt) LogicalKeyboardKey.altLeft,
      if (keys.shift) LogicalKeyboardKey.shiftLeft,
    };

    return shortcut.matches(
      KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: keys.key!,
        timeStamp: Duration.zero,
      ),
    );
  }

  testWidgets('the new keys work and the old ones no longer do', (
    WidgetTester tester,
  ) async {
    final bool isMacOS = defaultTargetPlatform == TargetPlatform.macOS;

    for (final _Replaced replaced in <_Replaced>[
      ..._everywhere,
      if (isMacOS) ..._onlyOnMacOS,
    ]) {
      final MPShortcut shortcut = replaced.shortcut;

      expect(
        shortcut.label,
        isMacOS
            ? replaced.label
                  .replaceFirst('Ctrl+Shift+', '⇧⌘')
                  .replaceFirst('Ctrl+', '⌘')
                  .replaceFirst('Shift+', '⇧')
            : replaced.label,
      );
      expect(press(shortcut, shortcut.keys.first), isTrue);
      expect(press(shortcut, replaced.old), isFalse, reason: shortcut.name);
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'the keys that only macOS keeps for itself stay on the others',
    (WidgetTester tester) async {
      for (final _Replaced replaced in _onlyOnMacOS) {
        expect(
          press(replaced.shortcut, replaced.old),
          isTrue,
          reason: replaced.shortcut.name,
        );
      }
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );

  testWidgets('no key has two commands in the same place', (
    WidgetTester tester,
  ) async {
    final Map<String, MPShortcut> commandByLabel = <String, MPShortcut>{};

    for (final MPShortcut shortcut in MPShortcut.values) {
      /// Those of a state or a dialog of their own share keys on purpose.
      if (const <MPShortcut>{
        MPShortcut.lastSegmentToStraight,
        MPShortcut.lastSegmentToCurve,
        MPShortcut.mirrorHorizontallyWhileRotating,
        MPShortcut.mirrorVerticallyWhileRotating,
        MPShortcut.openGeneratedFiles,

        /// In the text editors, where hiding elements doesn't exist.
        MPShortcut.replace,
      }.contains(shortcut)) {
        continue;
      }

      for (final MPShortcutKeys keys in shortcut.keys) {
        /// A command may list the same keys twice, by key and by character.
        expect(
          commandByLabel.putIfAbsent(keys.label, () => shortcut),
          shortcut,
        );
      }
    }
  }, variant: TargetPlatformVariant.desktop());
}
