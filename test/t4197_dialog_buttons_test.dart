// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_unsaved_changes_dialog.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

/// The order, the default button and the keys of the dialogs on each system:
/// _Dialog buttons_ in `docs/plans/2026-12-26-platform-changes.md`.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();
  final List<String> pressed = <String>[];

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    locator.mpGeneralController.reset();
    await locator.mpSettingsController.initialized;
    pressed.clear();
  });

  bool isWindows() => defaultTargetPlatform == TargetPlatform.windows;

  MPDialogButton button(
    String label,
    MPDialogButtonRole role, {
    bool isDefault = false,
    bool isEnabled = true,
  }) => MPDialogButton(
    label: label,
    role: role,
    isDefault: isDefault,
    onPressed: isEnabled ? () => pressed.add(label) : null,
  );

  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpButtons(
    WidgetTester tester,
    List<MPDialogButton> buttons, {
    Widget? field,
    bool handlesEscape = false,
  }) => pump(
    tester,
    Scaffold(
      body: MPDialogKeysWidget(
        handlesEscape: handlesEscape,
        child: Column(
          children: <Widget>[
            ?field,
            MPDialogButtonsWidget(buttons: buttons),
          ],
        ),
      ),
    ),
  );

  /// [labels] as shown, from left to right. The font of the tests is so wide
  /// that they can take two lines.
  List<String> shownOrder(WidgetTester tester, List<String> labels) =>
      List<String>.of(labels)..sort((String a, String b) {
        final Offset offsetA = tester.getCenter(find.text(a));
        final Offset offsetB = tester.getCenter(find.text(b));

        return (offsetA.dy == offsetB.dy)
            ? offsetA.dx.compareTo(offsetB.dx)
            : offsetA.dy.compareTo(offsetB.dy);
      });

  Future<void> pressWith(
    WidgetTester tester,
    LogicalKeyboardKey modifier,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(modifier);
    await tester.pump();
  }

  testWidgets('the order of the roles', (WidgetTester tester) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Reset', MPDialogButtonRole.apart),
      button('Main', MPDialogButtonRole.main),
      button('Cancel', MPDialogButtonRole.cancel),
      button('Second', MPDialogButtonRole.other),
      button('Third', MPDialogButtonRole.other),
      button('Apply', MPDialogButtonRole.apply),
    ]);

    expect(
      shownOrder(tester, <String>[
        'Main',
        'Cancel',
        'Second',
        'Third',
        'Apply',
        'Reset',
      ]),
      isWindows()
          ? <String>['Reset', 'Main', 'Second', 'Third', 'Cancel', 'Apply']
          : <String>['Reset', 'Cancel', 'Apply', 'Third', 'Second', 'Main'],
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the unsaved changes', (WidgetTester tester) async {
    await pump(tester, const Scaffold(body: SizedBox.expand()));

    final Future<MPUnsavedChangesDecision> answer = MPUnsavedChangesDialog.show(
      tester.element(find.byType(Scaffold)),
      const MPUnsavedFile(filename: '/caves/cave.th2', isTH2: true),
      offerSaveAll: true,
    );

    await tester.pumpAndSettle();
    expect(
      shownOrder(tester, <String>['Save', 'Save all', "Don't save", 'Cancel']),
      isWindows()
          ? <String>['Save', 'Save all', "Don't save", 'Cancel']
          : <String>["Don't save", 'Cancel', 'Save all', 'Save'],
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(await answer, MPUnsavedChangesDecision.save);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the settings: order, and Esc cancels', (
    WidgetTester tester,
  ) async {
    await pump(tester, const Scaffold(body: SizedBox.expand()));
    Navigator.of(tester.element(find.byType(Scaffold))).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const MPSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      shownOrder(tester, <String>['Save & close', 'Apply', 'Cancel']),
      isWindows()
          ? <String>['Save & close', 'Cancel', 'Apply']
          : <String>['Cancel', 'Apply', 'Save & close'],
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(MPSettingsPage), findsNothing);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Return presses the main button, from a field too', (
    WidgetTester tester,
  ) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Cancel', MPDialogButtonRole.cancel),
      button('Main', MPDialogButtonRole.main),
    ], field: const TextField(autofocus: true));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    /// The tests can't simulate the numpad's Enter on Windows.
    await tester.sendKeyEvent(
      isWindows() ? LogicalKeyboardKey.enter : LogicalKeyboardKey.numpadEnter,
    );
    expect(pressed, <String>['Main', 'Main']);

    /// Not with a modifier, nor again while held.
    await pressWith(
      tester,
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.enter,
    );
    expect(pressed, hasLength(2));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(pressed, hasLength(3));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Return stays with a field that uses it', (
    WidgetTester tester,
  ) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Main', MPDialogButtonRole.main),
    ], field: TextField(autofocus: true, onSubmitted: (_) {}));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, isEmpty);
  });

  testWidgets('Return presses the safe default button, or the focused one', (
    WidgetTester tester,
  ) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Cancel', MPDialogButtonRole.cancel, isDefault: true),
      button('Main', MPDialogButtonRole.main),
    ]);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, <String>['Cancel']);

    Focus.of(tester.element(find.text('Main'))).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(pressed, <String>['Cancel', 'Main']);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Return does nothing with the default button disabled', (
    WidgetTester tester,
  ) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Cancel', MPDialogButtonRole.cancel),
      button('Main', MPDialogButtonRole.main, isEnabled: false),
    ], field: const TextField(autofocus: true));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, isEmpty);
  });

  testWidgets('Command and the period cancel only on macOS', (
    WidgetTester tester,
  ) async {
    await pumpButtons(tester, <MPDialogButton>[
      button('Cancel', MPDialogButtonRole.cancel),
      button('Main', MPDialogButtonRole.main),
    ], field: const TextField(autofocus: true));
    await pressWith(
      tester,
      MPShortcutTestAux.mainModifier,
      LogicalKeyboardKey.period,
    );
    expect(
      pressed,
      (defaultTargetPlatform == TargetPlatform.macOS)
          ? <String>['Cancel']
          : isEmpty,
    );
  }, variant: TargetPlatformVariant.desktop());
}
