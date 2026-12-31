// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_fr.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:material_ui/material_ui.dart';

/// A placeholder of an ARB message: a name right after a brace, followed by
/// the closing brace or, in a plural or select, by a comma.
final RegExp _placeholderRegExp = RegExp(r'\{(\w+)(?=[},])');

/// The start of a plural or select.
final RegExp _choiceRegExp = RegExp(r'\{(\w+), *(plural|select),');

/// The name that ends a text, such as `other` before the brace of a branch.
final RegExp _lastNameRegExp = RegExp(r'(=?\w+) *$');

/// The branches of the plurals and selects of [message], in order. Inside an
/// argument (an odd number of open braces), a name before an opening brace is
/// a branch; elsewhere, as in `in {count}`, it is text.
List<String> _branches(String message) {
  final List<String> branches = <String>[];
  int openBraces = 0;

  for (int i = 0; i < message.length; i++) {
    if (message[i] == '{') {
      if (openBraces.isOdd) {
        branches.add(
          _lastNameRegExp.firstMatch(message.substring(0, i))!.group(1)!,
        );
      }
      openBraces++;
    } else if (message[i] == '}') {
      openBraces--;
    }
  }

  return branches;
}

/// The messages of an ARB file, without the `@` metadata.
Map<String, String> _messages(String locale) {
  final Map<String, dynamic> arb = jsonDecode(
    File('lib/l10n/intl_$locale.arb').readAsStringSync(),
  ) as Map<String, dynamic>;

  return <String, String>{
    for (final MapEntry<String, dynamic> entry in arb.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

/// The names of the arguments of each message, from the English metadata.
Map<String, Set<String>> _arguments() {
  final Map<String, dynamic> arb = jsonDecode(
    File('lib/l10n/intl_en.arb').readAsStringSync(),
  ) as Map<String, dynamic>;

  return <String, Set<String>>{
    for (final MapEntry<String, dynamic> entry in arb.entries)
      if (entry.key.startsWith('@') && !entry.key.startsWith('@@'))
        entry.key.substring(1):
            (((entry.value as Map<String, dynamic>)['placeholders']
                        as Map<String, dynamic>?) ??
                    <String, dynamic>{})
                .keys
                .toSet(),
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> english = _messages('en');
  final Map<String, String> french = _messages('fr');

  // French may lag behind English: a message missing in French falls back to
  // English, so only the French messages that exist are checked.
  test('the French catalog has only English messages, none empty', () {
    expect(english.keys.toSet().containsAll(french.keys), isTrue);
    for (final MapEntry<String, String> entry in french.entries) {
      expect(entry.value.trim(), isNotEmpty, reason: entry.key);
    }
  });

  test('French messages use the arguments of the English ones', () {
    final Map<String, Set<String>> arguments = _arguments();

    Set<String> used(String key, String message) => _placeholderRegExp
        .allMatches(message)
        .map((RegExpMatch match) => match.group(1)!)
        .toSet()
        .intersection(arguments[key] ?? <String>{});

    for (final String key in french.keys) {
      expect(
        used(key, french[key]!),
        equals(used(key, english[key]!)),
        reason: key,
      );
    }
  });

  test('French plurals and selects have the English branches', () {
    for (final String key in french.keys) {
      if (_choiceRegExp.hasMatch(english[key]!)) {
        expect(
          _branches(french[key]!),
          equals(_branches(english[key]!)),
          reason: key,
        );
      }
    }
  });

  /// French uses the `one` form for 0 too, so a fixed "1" would be wrong.
  test('French counts of zero are not shown as one', () {
    final AppLocalizationsFr fr = AppLocalizationsFr();

    expect(fr.projectSearchSummary(0, 0), contains('0'));
    expect(fr.projectSearchSummary(0, 0), isNot(contains('1')));
    expect(fr.projectSearchSummary(1, 1), '1 résultat dans 1 fichier');
    expect(fr.projectSearchSummary(23, 4), '23 résultats dans 4 fichiers');
  });

  /// _Annuler_ is both Undo and Cancel, which the question that undoes the
  /// rename of a file shows side by side.
  test('French tells the undo of a file rename from Cancel', () {
    final AppLocalizationsFr fr = AppLocalizationsFr();

    expect(fr.projectUndoRenameFileDialogButton, isNot(fr.mpButtonCancel));
    expect(fr.projectRedoRenameFileDialogButton, isNot(fr.mpButtonCancel));
    expect(
      fr.projectUndoRenameFileDialogButton,
      isNot(AppLocalizationsEn().projectUndoRenameFileDialogButton),
    );
    expect(
      fr.projectRedoRenameFileDialogButton,
      isNot(AppLocalizationsEn().projectRedoRenameFileDialogButton),
    );
  });

  test('French keeps spaces with the punctuation they belong to', () {
    final RegExp breakingSpaceRegExp = RegExp('« | [:;!?»]');

    for (final MapEntry<String, String> entry in french.entries) {
      expect(
        breakingSpaceRegExp.hasMatch(entry.value),
        isFalse,
        reason: '${entry.key}: ${entry.value}',
      );
    }
  });

  group('choosing French', () {
    setUpAll(() async {
      await mpLocator.mpSettingsController.initialized;
    });

    tearDown(() {
      mpLocator.mpSettingsController.resetString(MPSettingID.Main_LocaleID);
      mpLocator.appLocalizations = AppLocalizationsEn();
    });

    testWidgets('a system in French gets the interface in French', (
      WidgetTester tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('fr', 'CH'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) =>
                Text(AppLocalizations.of(context).mpSettingsPageTitle),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Réglages'), findsOneWidget);
    });

    testWidgets('the language setting offers French', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setString(MPSettingID.Main_LocaleID, 'fr');
      mpLocator.appLocalizations = AppLocalizationsFr();
      tester.view.physicalSize = const Size(1200, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: mpLocator.mpSettingsController.locale,
          home: const MPSettingsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(mpLocator.mpSettingsController.locale, const Locale('fr'));
      expect(find.text('Réglages'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
