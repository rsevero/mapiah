// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_unsaved_changes_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Unsaved-changes guard plan, phase 2 (§4.3): the dialog asked about one
/// file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MPLocator locator = MPLocator();
  const MPUnsavedFile file = MPUnsavedFile(
    filename: '/caves/cave.th2',
    isTH2: true,
  );

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
  });

  /// Opens the dialog and returns the future of its answer.
  Future<Future<MPUnsavedChangesDecision>> open(
    WidgetTester tester, {
    required bool offerSaveAll,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );

    final Future<MPUnsavedChangesDecision> answer = MPUnsavedChangesDialog.show(
      tester.element(find.byType(Scaffold)),
      file,
      offerSaveAll: offerSaveAll,
    );

    await tester.pumpAndSettle();

    return answer;
  }

  Finder button(String name) =>
      find.byKey(ValueKey<String>('MPUnsavedChangesDialog$name'));

  testWidgets('shows the file name, the explanation and three buttons', (
    WidgetTester tester,
  ) async {
    await open(tester, offerSaveAll: false);

    expect(find.text('Save changes to "cave"?'), findsOneWidget);
    expect(
      find.text("Your changes will be lost if you don't save them."),
      findsOneWidget,
    );
    expect(button('DontSave'), findsOneWidget);
    expect(button('Cancel'), findsOneWidget);
    expect(button('Save'), findsOneWidget);
    expect(button('SaveAll'), findsNothing);
    expect(find.text("Don't save"), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('offers Save all when more files follow', (
    WidgetTester tester,
  ) async {
    await open(tester, offerSaveAll: true);

    expect(button('SaveAll'), findsOneWidget);
    expect(find.text('Save all'), findsOneWidget);
  });

  for (final (String name, MPUnsavedChangesDecision decision)
      in <(String, MPUnsavedChangesDecision)>[
        ('Save', MPUnsavedChangesDecision.save),
        ('SaveAll', MPUnsavedChangesDecision.saveAll),
        ('DontSave', MPUnsavedChangesDecision.discard),
        ('Cancel', MPUnsavedChangesDecision.cancel),
      ]) {
    testWidgets('the $name button answers ${decision.name}', (
      WidgetTester tester,
    ) async {
      final Future<MPUnsavedChangesDecision> answer = await open(
        tester,
        offerSaveAll: true,
      );

      await tester.tap(button(name));
      await tester.pumpAndSettle();

      expect(await answer, decision);
      expect(find.byType(MPUnsavedChangesDialog), findsNothing);
    });
  }

  testWidgets('Enter saves', (WidgetTester tester) async {
    final Future<MPUnsavedChangesDecision> answer = await open(
      tester,
      offerSaveAll: false,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(await answer, MPUnsavedChangesDecision.save);
  });

  testWidgets('Escape cancels', (WidgetTester tester) async {
    final Future<MPUnsavedChangesDecision> answer = await open(
      tester,
      offerSaveAll: false,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(await answer, MPUnsavedChangesDecision.cancel);
  });

  testWidgets('the prompt cancels when there is no navigator', (
    WidgetTester tester,
  ) async {
    expect(
      locator.mpGeneralController.mainWindow.navigatorKey.currentContext,
      isNull,
    );
    expect(
      await MPUnsavedChangesDialog.prompt(file, offerSaveAll: false),
      MPUnsavedChangesDecision.cancel,
    );
  });
}
