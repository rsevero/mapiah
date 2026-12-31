// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_help_shortcuts.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_fr.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_user_guides.dart';

void main() {
  final MPLocator mpLocator = MPLocator();

  setUp(() => mpLocator.appLocalizations = AppLocalizationsEn());

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  group('MPShortcut', () {
    test('labels on Linux and Windows: Ctrl, Alt, Shift', () {
      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.linux,
        TargetPlatform.windows,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(MPShortcut.undo.tooltip('Undo'), 'Undo (Ctrl+Z)');
        expect(MPShortcut.simplifyLinesInteractively.label, 'Ctrl+Shift+I');
        expect(MPShortcut.bringToFront.label, 'Ctrl+Shift+]');
        expect(MPShortcut.toggleTextMode.label, 'F2');
        expect(MPShortcut.remove.label, 'Del');
        expect(MPShortcut.close.label, 'Esc');
        expect(MPShortcut.zoomIn.label, '=');
        expect(MPShortcut.autocomplete.label, 'Ctrl+Space');
      }
    });

    test('labels on macOS: symbols, with Command last', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(MPShortcut.undo.tooltip('Undo'), 'Undo (⌘Z)');
      expect(MPShortcut.simplifyLinesInteractively.label, '⇧⌘I');
      expect(MPShortcut.changeImage.label, '⌥I');
      expect(MPShortcut.autocomplete.label, '⌥Esc');
      expect(MPShortcut.toggleGrids.label, '⌥⌘G');
    });

    test('the names of the keys are translated', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      mpLocator.appLocalizations = AppLocalizationsFr();
      expect(MPShortcut.redo.label, 'Ctrl+Maj+Z');
      expect(MPShortcut.close.label, 'Échap');
      expect(MPShortcut.remove.label, 'Suppr');
      mpLocator.appLocalizations = AppLocalizationsPt();
      expect(MPShortcut.autocomplete.label, 'Ctrl+Espaço');
    });

    test('the commands that repeat are the agreed ones', () {
      expect(
        MPShortcut.values.where((MPShortcut shortcut) => shortcut.isRepeating),
        unorderedEquals(<MPShortcut>[
          MPShortcut.findNext,
          MPShortcut.findPrevious,
          MPShortcut.nextTab,
          MPShortcut.previousTab,
          MPShortcut.undo,
          MPShortcut.redo,
          MPShortcut.zoomIn,
          MPShortcut.zoomOut,
          MPShortcut.bringForward,
          MPShortcut.sendBackward,
        ]),
      );
    });

    test('no message ends with its keys', () {
      final RegExp keys = RegExp(
        r'(Ctrl|Alt|Shift|Maj)\+|\((F\d|[A-Z]|[1-5]|Esc|Échap|Del|Suppr)\)$',
      );

      for (final String locale in <String>['en', 'fr', 'pt']) {
        final Map<String, dynamic> messages = jsonDecode(
          File('lib/l10n/intl_$locale.arb').readAsStringSync(),
        ) as Map<String, dynamic>;

        for (final MapEntry<String, dynamic> message in messages.entries) {
          if (!message.key.startsWith('@') &&
              !message.key.startsWith('mpKey')) {
            expect(
              keys.hasMatch(message.value as String),
              isFalse,
              reason: '$locale ${message.key}: ${message.value}',
            );
          }
        }
      }
    });
  });

  group('help pages', () {
    const String note = '<!-- keys-note -->\n\n_Note_\n\n<!-- /keys-note -->\n';

    test('show the keys written on Linux and Windows, without the note', () {
      expect(
        mpHelpForSystem(
          '$note\nCtrl+Space<!-- macos: ⌃Space --> or Ctrl+Z',
          MPHelpSystem.linux,
        ),
        'Ctrl+Space or Ctrl+Z',
      );
    });

    test('show the keys of macOS on macOS', () {
      const Map<String, String> expected = <String, String>{
        'Ctrl+Z': '⌘Z',
        '_Ctrl+Shift+Z_ redoes': '_⇧⌘Z_ redoes',
        '(Shift+Ctrl+S)': '(⇧⌘S)',
        'Ctrl+Alt+Shift+L': '⌥⇧⌘L',
        'Ctrl+] and Ctrl+[': '⌘] and ⌘[',
        '_Ctrl+/_, or': '_⌘/_, or',
        'Alt+Shift+Arrow': '⌥⇧Arrow',
        'Ctrl++ or Ctrl+-': '⌘+ or ⌘-',
        '(1 or Ctrl+0)': '(1 or ⌘0)',
        'Ctrl+click': '⌘+click',
        'Ctrl+Alt+clique': '⌥⌘+clique',
        'Ctrl+mouse wheel': '⌘+mouse wheel',
        'Hold **Ctrl**, to': 'Hold **⌘**, to',
        '_Ctrl+Maj+Z_ rétablit': '_⇧⌘Z_ rétablit',
        'Ctrl+Alt+Maj+L': '⌥⇧⌘L',
        'Alt+Maj+Flèche': '⌥⇧Flèche',
        'Maj+Échap': '⇧Échap',
        'Maj+clic': '⇧+clic',
        'Majuscules': 'Majuscules',
        'Alternar': 'Alternar',
        'Control+click': 'Control+click',
        '_Ctrl+Space<!-- macos: ⌃Space -->_': '_⌃Space_',
      };

      for (final MapEntry<String, String> entry in expected.entries) {
        expect(
          mpHelpForSystem('$note\n${entry.key}', MPHelpSystem.macos),
          entry.value,
        );
      }
    });

    test('show the keys of the system that has others', () {
      const String markdown =
          '$note\nCtrl+W<!-- windows: Ctrl+W or Ctrl+F4 --><!-- macos: ⌘W -->';

      expect(mpHelpForSystem(markdown, MPHelpSystem.linux), 'Ctrl+W');
      expect(mpHelpForSystem(markdown, MPHelpSystem.macos), '⌘W');
      expect(
        mpHelpForSystem(markdown, MPHelpSystem.windows),
        'Ctrl+W or Ctrl+F4',
      );
    });

    test('a page without the note stays as it is', () {
      expect(mpHelpForSystem('Ctrl+Z', MPHelpSystem.macos), 'Ctrl+Z');
    });

    test('every English and Portuguese page with Ctrl is converted', () {
      for (final String locale in <String>['en', 'pt']) {
        for (final File page
            in Directory('assets/help/$locale')
                .listSync()
                .whereType<File>()
                .where((File file) => file.path.endsWith('.md'))) {
          final String source = page.readAsStringSync();

          if (!source.contains('Ctrl')) {
            continue;
          }

          expect(mpHasHelpKeysNote(source), isTrue, reason: page.path);
          expect(
            mpHelpForSystem(source, MPHelpSystem.macos),
            isNot(matches(RegExp(r'Ctrl|(Alt|Shift)\+'))),
            reason: page.path,
          );
        }
      }
    });
  });

  test('the guides have the keys of macOS in a chapter of their own', () async {
    for (final MPGuideLanguage language in guideLanguages) {
      final String html = await buildGuideHtml(
        Directory.current,
        language,
        '2.0.0',
      );

      expect(html, contains('id="$macOSShortcutsID"'), reason: language.code);

      final String chapter = html.substring(
        html.indexOf('id="$macOSShortcutsID"'),
      );

      expect(chapter, contains('<td>⇧⌘Z '));
      expect(chapter, isNot(contains('Ctrl')));
      expect(chapter, isNot(contains('Maj')));
      expect(chapter, isNot(contains('F2')));
      expect(
        html,
        contains(language.code == 'fr' ? 'Ctrl+Maj+Z' : 'Ctrl+Shift+Z'),
      );
    }
  });
}
