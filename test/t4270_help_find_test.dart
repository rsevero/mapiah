// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_help_find_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_help_find_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    // A page cached by another test would wait for the clock of that test.
    rootBundle.clear();
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setString(MPSettingID.Main_LocaleID, 'en');
  });

  group('the text of a page', () {
    test('is the one displayed, a line for each piece', () {
      final MPHelpPageText page = MPHelpPageText.fromMarkdown('''
# Title

Press **Ctrl+F** to [find](#title) `code`.

* One
  * Inner
* Two

| A | B |
| - | - |
| _c_ | d |

```
first line
second line
```
''');

      expect(
        page.text,
        'Title\nPress Ctrl+F to find code.\nOne\nInner\nTwo\n'
        'A\nB\nc\nd\nfirst line\nsecond line\n',
      );
      expect(page.blockAt(0), 0);
      expect(page.blockAt(page.text.indexOf('Ctrl')), 1);
      expect(page.blockAt(page.text.indexOf('Inner')), 2);
      expect(page.blockAt(page.text.indexOf('d\n')), 3);
      expect(page.blockAt(page.text.indexOf('second')), 4);
    });

    test('is read from every help page', () {
      for (final String locale in <String>['en', 'fr', 'pt']) {
        for (final File file
            in Directory(p.join('assets', 'help', locale))
                .listSync()
                .whereType<File>()
                .where((File file) => file.path.endsWith('.md'))) {
          final String markdown = file.readAsStringSync();

          expect(
            MPHelpPageText.fromMarkdown(markdown).text,
            isNotEmpty,
            reason: file.path,
          );
        }
      }
    });
  });

  test('the matches go around, also over formatted text', () {
    final MPHelpFindController find = MPHelpFindController(
      MPHelpPageText.fromMarkdown('Press **Ctrl** now\n\nand press ctrl NOW'),
    );

    find.openFindBar();
    find.setFindQuery('ctrl now');
    expect(find.findMatches, hasLength(2));
    expect(find.activeMatchIndex, 0);
    expect(find.activeMatchBlock, 0);
    find.findNext();
    expect(find.activeMatchBlock, 1);
    find.findNext();
    expect(find.activeMatchIndex, 0);
    find.findPrevious();
    expect(find.activeMatchIndex, 1);
    find.setFindCaseSensitive(true);
    expect(find.findMatches, isEmpty);
    expect(find.activeMatchBlock, isNull);
  });

  group('the help dialog', () {
    final Finder field = find.byKey(
      const ValueKey<String>('MPHelpDialogWidget|FindField'),
    );
    final Finder dialog = find.byType(MPHelpDialogWidget);

    Future<void> openHelp(
      WidgetTester tester,
      String page, {
      bool compact = false,
    }) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late BuildContext context;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext builderContext) {
              context = builderContext;

              return const SizedBox.expand();
            },
          ),
        ),
      );
      MPDialogAux.showHelpDialog(context, page, 'Help', compact: compact);
      await tester.pump();

      // The page is read for real, outside of the fake clock.
      for (
        int attempt = 0;
        (attempt < 100) &&
            find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
        attempt++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pumpAndSettle();
    }

    /// Removes the dialog and lets the timer of the page, which checks what is
    /// visible, run out.
    Future<void> removeHelp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> pressFind(WidgetTester tester) async {
      await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(field, query);
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      await tester.pumpAndSettle();
    }

    String count(WidgetTester tester) => tester
        .widget<Text>(
          find.byKey(
            const ValueKey<String>('MPHelpDialogWidget|FindMatchCountLabel'),
          ),
        )
        .data!;

    /// Where the active match is on the screen, and its text.
    (Rect, String)? activeMatch(WidgetTester tester) {
      (Rect, String)? found;

      for (final RenderParagraph paragraph
          in tester.allRenderObjects.whereType<RenderParagraph>()) {
        int offset = 0;

        paragraph.text.visitChildren((InlineSpan span) {
          final int length = (span is TextSpan) ? (span.text?.length ?? 0) : 1;

          if ((length > 0) &&
              (span.style?.backgroundColor == mpActiveFindMatchColor)) {
            final Rect rect = paragraph
                .getBoxesForSelection(
                  TextSelection(
                    baseOffset: offset,
                    extentOffset: offset + length,
                  ),
                )
                .first
                .toRect();

            found = (
              rect.shift(paragraph.localToGlobal(Offset.zero)),
              (span as TextSpan).text!,
            );
          }
          offset += length;

          return true;
        });
      }

      return found;
    }

    void expectActiveMatchShown(WidgetTester tester, String text) {
      final (Rect, String)? match = activeMatch(tester);
      final Rect page = tester.getRect(find.byType(MarkdownWidget));

      expect(match, isNotNull);
      expect(match!.$2, text);
      expect(match.$1.top, greaterThanOrEqualTo(page.top));
      expect(match.$1.bottom, lessThanOrEqualTo(page.bottom));
    }

    testWidgets('finds, highlights and scrolls to each match', (
      WidgetTester tester,
    ) async {
      await openHelp(tester, mpHelpPageMapiahHome);
      expect(field, findsNothing);
      await pressFind(tester);
      expect(field, findsOneWidget);

      await search(tester, '--ide_bridge');
      expect(count(tester), startsWith('1/'));

      final int total = int.parse(count(tester).split('/').last);

      expect(total, greaterThan(1));
      for (int match = 1; match <= total; match++) {
        expect(count(tester), '$match/$total');
        expectActiveMatchShown(tester, '--ide_bridge');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }
      expect(count(tester), '1/$total');

      await tester.tap(
        find.byKey(
          const ValueKey<String>('MPHelpDialogWidget|FindPreviousButton'),
        ),
      );
      await tester.pumpAndSettle();
      expect(count(tester), '$total/$total');
      expectActiveMatchShown(tester, '--ide_bridge');
      await removeHelp(tester);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('scrolls to a row inside of a long table', (
      WidgetTester tester,
    ) async {
      await openHelp(tester, mpHelpPageKeyboardShortcutsEdit);
      await pressFind(tester);
      await search(tester, 'save file as');
      expectActiveMatchShown(tester, 'Save file as');
      await removeHelp(tester);
    });

    testWidgets('highlights a match in a link', (WidgetTester tester) async {
      await openHelp(tester, mpHelpPageMapiahHome);
      await pressFind(tester);
      await search(tester, 'crash recovery');
      expectActiveMatchShown(tester, 'Crash recovery');
      await removeHelp(tester);
    });

    testWidgets('F3 and Shift+F3 go to the next and previous match', (
      WidgetTester tester,
    ) async {
      await openHelp(tester, mpHelpPageMapiahHome);
      await tester.sendKeyEvent(LogicalKeyboardKey.f3);
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);
      await search(tester, 'survey');
      await tester.sendKeyEvent(LogicalKeyboardKey.f3);
      await tester.pumpAndSettle();
      expect(count(tester), startsWith('2/'));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(count(tester), startsWith('1/'));
      await removeHelp(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('Esc closes the find bar and then the dialog', (
      WidgetTester tester,
    ) async {
      await openHelp(tester, mpHelpPageMapiahHome);
      await tester.tap(
        find.byKey(const ValueKey<String>('MPHelpDialogWidget|FindButton')),
      );
      await tester.pumpAndSettle();
      await search(tester, 'survey');
      expect(activeMatch(tester), isNotNull);

      // A click on the page leaves the keys working.
      await tester.tapAt(tester.getTopLeft(find.byType(MarkdownWidget)));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(activeMatch(tester), isNull);
      expect(dialog, findsOneWidget);

      await pressFind(tester);
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      await removeHelp(tester);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a compact one has no find bar', (WidgetTester tester) async {
      await openHelp(tester, mpHelpPageNoTherionFound, compact: true);
      await pressFind(tester);
      expect(dialog, findsOneWidget);
      expect(field, findsNothing);
      expect(
        find.byKey(const ValueKey<String>('MPHelpDialogWidget|FindButton')),
        findsNothing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      await removeHelp(tester);
    });
  });
}
