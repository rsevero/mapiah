// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  THTextEditorController? activeController;

  THTextEditorController buildController(String content) {
    final THTextEditorController controller = THTextEditorController(
      projectController: THProjectController(),
    );

    activeController = controller;
    controller.setContent(content);

    return controller;
  }

  Widget buildTestApp(THTextEditorController controller) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: THTextEditorWidget(controller: controller)),
    );
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  tearDown(() {
    activeController?.dispose();
    activeController = null;
  });

  group('THTextEditorController findMatches', () {
    test('is empty for an empty query', () {
      final THTextEditorController controller = buildController(
        'survey one\nendsurvey',
      );

      controller.setFindQuery('');

      expect(controller.findMatches, isEmpty);
    });

    test('is empty when there are no matches', () {
      final THTextEditorController controller = buildController(
        'survey one\nendsurvey',
      );

      controller.setFindQuery('nonexistent');

      expect(controller.findMatches, isEmpty);
    });

    test('is empty when the query is longer than the content', () {
      final THTextEditorController controller = buildController('short');

      controller.setFindQuery('this is a much longer query than the content');

      expect(controller.findMatches, isEmpty);
    });

    test('finds non-overlapping, left-to-right matches', () {
      final THTextEditorController controller = buildController('aaaa');

      controller.setFindQuery('aa');

      expect(controller.findMatches, <TextRange>[
        const TextRange(start: 0, end: 2),
        const TextRange(start: 2, end: 4),
      ]);
    });

    test('is case-insensitive by default', () {
      final THTextEditorController controller = buildController(
        'Survey One\nEndsurvey',
      );

      controller.setFindQuery('survey');

      expect(controller.findMatches, hasLength(2));
    });

    test('is case-sensitive when findCaseSensitive is true', () {
      final THTextEditorController controller = buildController(
        'Survey One\nendsurvey',
      );

      controller.setFindQuery('survey');
      controller.setFindCaseSensitive(true);

      expect(controller.findMatches, hasLength(1));
      expect(
        controller.findMatches.single,
        const TextRange(start: 14, end: 20),
      );
    });
  });

  group('THTextEditorController findNext/findPrevious', () {
    test('findNext selects the first match, then wraps around', () {
      final THTextEditorController controller = buildController('a.a.a');

      // Setting a query with matches auto-selects the first one.
      controller.setFindQuery('a');
      expect(controller.activeMatchIndex, 0);

      controller.findNext();
      expect(controller.activeMatchIndex, 1);

      controller.findNext();
      expect(controller.activeMatchIndex, 2);

      controller.findNext();
      expect(controller.activeMatchIndex, 0);
    });

    test('findPrevious wraps around to the last match', () {
      final THTextEditorController controller = buildController('a.a.a');

      controller.setFindQuery('a');

      controller.findPrevious();
      expect(controller.activeMatchIndex, 2);

      controller.findPrevious();
      expect(controller.activeMatchIndex, 1);
    });

    test('findNext/findPrevious are no-ops with no matches', () {
      final THTextEditorController controller = buildController('abc');

      controller.setFindQuery('zzz');
      controller.findNext();

      expect(controller.activeMatchIndex, isNull);

      controller.findPrevious();

      expect(controller.activeMatchIndex, isNull);
    });
  });

  group('THTextEditorController replaceActiveMatch', () {
    test('replaces only the active match', () {
      final THTextEditorController controller = buildController('a.a.a');

      // setFindQuery auto-selects match 0; one findNext moves to match 1.
      controller.setFindQuery('a');
      controller.setReplaceQuery('X');
      controller.findNext();
      expect(controller.activeMatchIndex, 1);

      controller.replaceActiveMatch();

      expect(controller.content, 'a.X.a');
    });

    test('re-syncs findMatches against the new content', () {
      final THTextEditorController controller = buildController('a.a.a');

      // setFindQuery auto-selects match 0, so no findNext() call is needed.
      controller.setFindQuery('a');
      controller.setReplaceQuery('bb');
      controller.replaceActiveMatch();

      expect(controller.content, 'bb.a.a');
      expect(controller.findMatches, hasLength(2));
    });

    test('does nothing when there is no active match (no matches at all)', () {
      final THTextEditorController controller = buildController('a.a.a');

      controller.setFindQuery('zzz');
      controller.setReplaceQuery('X');
      expect(controller.activeMatchIndex, isNull);

      controller.replaceActiveMatch();

      expect(controller.content, 'a.a.a');
    });
  });

  group('THTextEditorController replaceAllMatches', () {
    test('replaces every match in one call', () {
      final THTextEditorController controller = buildController('a.a.a');

      controller.setFindQuery('a');
      controller.setReplaceQuery('X');

      controller.replaceAllMatches();

      expect(controller.content, 'X.X.X');
      expect(controller.activeMatchIndex, isNull);
    });

    test('does nothing when there are no matches', () {
      final THTextEditorController controller = buildController('abc');

      controller.setFindQuery('zzz');
      controller.setReplaceQuery('X');

      controller.replaceAllMatches();

      expect(controller.content, 'abc');
    });
  });

  group('THTextEditorController find bar visibility', () {
    test('openFindBar shows the bar and selects the first match', () {
      final THTextEditorController controller = buildController('a.a.a');

      controller.setFindQuery('a');
      controller.openFindBar();

      expect(controller.isFindBarVisible, isTrue);
      expect(controller.activeMatchIndex, 0);
    });

    test('closeFindBar hides the bar and clears find/replace state', () {
      final THTextEditorController controller = buildController('a.a.a');

      controller.setFindQuery('a');
      controller.setReplaceQuery('X');
      controller.openFindBar();

      controller.closeFindBar();

      expect(controller.isFindBarVisible, isFalse);
      expect(controller.findQuery, isEmpty);
      expect(controller.replaceQuery, isEmpty);
      expect(controller.activeMatchIndex, isNull);
    });
  });

  group('THTextEditorWidget find bar', () {
    THTextEditorController buildWidgetTestController(String content) {
      final THTextEditorController controller = buildController(content);

      // setContent starts a debounced reparseFile Timer that these tests
      // don't need; cancel it immediately (without disposing the rest of
      // the controller, since the widget these tests build still needs its
      // textEditorFocusNode) so testWidgets doesn't fail its end-of-test
      // "no pending Timer" invariant.
      controller.cancelPendingReparse();

      return controller;
    }

    testWidgets('the find button opens the find bar', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildWidgetTestController(
        'survey one\nendsurvey',
      );

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      expect(
        find.byKey(const ValueKey('THTextEditorWidget|FindField')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey('THTextEditorWidget|FindButton')),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('THTextEditorWidget|FindField')),
        findsOneWidget,
      );
      expect(controller.isFindBarVisible, isTrue);
    });

    testWidgets('typing in the find field filters matches', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildWidgetTestController(
        'survey one\nendsurvey',
      );

      controller.openFindBar();
      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('THTextEditorWidget|FindField')),
        'survey',
      );
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );

      expect(controller.findQuery, 'survey');
      expect(controller.findMatches, hasLength(2));
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('typing fast in the find field searches once, after a pause', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildWidgetTestController(
        'line\nlinear\nlink\nlist\n',
      );

      controller.openFindBar();
      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      final Finder findField = find.byKey(
        const ValueKey('THTextEditorWidget|FindField'),
      );
      const Duration keystroke = Duration(milliseconds: 60);

      for (final String typed in <String>['l', 'li', 'lin', 'line']) {
        await tester.enterText(findField, typed);
        await tester.pump(keystroke);

        /// No search while typing, and the field keeps what was typed.
        expect(controller.findQuery, '');
        expect(tester.widget<TextField>(findField).controller!.text, typed);
      }

      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );

      expect(controller.findQuery, 'line');
      expect(controller.findMatches, hasLength(2));

      /// Enter searches at once, without waiting for the pause.
      await tester.enterText(findField, 'lin');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(controller.findQuery, 'lin');
      expect(controller.findMatches, hasLength(3));

      /// Emptying the field clears the search at once.
      await tester.enterText(findField, '');
      await tester.pump();
      expect(controller.findQuery, '');
    });

    TextEditingController mainFieldController(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('THTextEditorWidget|TextField')),
            matching: find.byType(EditableText),
          ),
        )
        .controller;

    testWidgets('typing the find term selects its first match', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildWidgetTestController(
        'xa.ab.ab',
      );

      controller.openFindBar();
      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      final Finder findField = find.byKey(
        const ValueKey('THTextEditorWidget|FindField'),
      );

      await tester.enterText(findField, 'a');
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      await tester.pump();

      expect(
        mainFieldController(tester).selection,
        const TextSelection(baseOffset: 1, extentOffset: 2),
      );

      // The active match stays the first one, but it moved.
      await tester.enterText(findField, 'ab');
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      await tester.pump();

      expect(controller.activeMatchIndex, 0);
      expect(
        mainFieldController(tester).selection,
        const TextSelection(baseOffset: 3, extentOffset: 5),
      );
    });

    testWidgets('changing the find term goes back to its first match', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildWidgetTestController(
        'ab.a.ab',
      );

      controller.openFindBar();
      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      final Finder findField = find.byKey(
        const ValueKey('THTextEditorWidget|FindField'),
      );

      await tester.enterText(findField, 'a');
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      controller.findNext();
      controller.findNext();
      await tester.pump();
      await tester.pump();

      expect(controller.activeMatchIndex, 2);

      await tester.enterText(findField, 'ab');
      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      await tester.pump();

      expect(controller.activeMatchIndex, 0);
      expect(
        mainFieldController(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 2),
      );
    });

    /// Presses F3 and Shift+F3, or Command+G and Shift+Command+G on macOS.
    Future<void> pressFind(
      WidgetTester tester, {
      bool isPrevious = false,
      int repeats = 0,
    }) async {
      final bool isMacOS = defaultTargetPlatform == TargetPlatform.macOS;
      final LogicalKeyboardKey key = isMacOS
          ? LogicalKeyboardKey.keyG
          : LogicalKeyboardKey.f3;
      final List<LogicalKeyboardKey> modifiers = <LogicalKeyboardKey>[
        if (isMacOS) LogicalKeyboardKey.metaLeft,
        if (isPrevious) LogicalKeyboardKey.shiftLeft,
      ];

      for (final LogicalKeyboardKey modifier in modifiers) {
        await tester.sendKeyDownEvent(modifier);
      }
      await tester.sendKeyDownEvent(key);
      for (int i = 0; i < repeats; i++) {
        await tester.sendKeyRepeatEvent(key);
      }
      await tester.sendKeyUpEvent(key);
      for (final LogicalKeyboardKey modifier in modifiers.reversed) {
        await tester.sendKeyUpEvent(modifier);
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    final Finder findField = find.byKey(
      const ValueKey('THTextEditorWidget|FindField'),
    );
    final Finder replaceField = find.byKey(
      const ValueKey('THTextEditorWidget|ReplaceField'),
    );

    bool hasFocus(WidgetTester tester, Finder field) =>
        tester.widget<TextField>(field).focusNode!.hasFocus;

    testWidgets('the find keys go to the next and previous match', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildController('a a a a');

      await tester.pumpWidget(buildTestApp(controller));
      await tester.tap(
        find.byKey(const ValueKey('THTextEditorWidget|TextField')),
      );
      await tester.pump(const Duration(seconds: 1));

      /// With nothing to find yet, they open the find bar.
      await pressFind(tester);
      expect(controller.isFindBarVisible, isTrue);
      expect(hasFocus(tester, findField), isTrue);

      await tester.enterText(findField, 'a');
      await tester.pump(const Duration(seconds: 1));
      expect(controller.activeMatchIndex, 0);

      await pressFind(tester);
      expect(controller.activeMatchIndex, 1);
      await pressFind(tester, repeats: 1);
      expect(controller.activeMatchIndex, 3);
      await pressFind(tester, isPrevious: true);
      expect(controller.activeMatchIndex, 2);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the replace keys open the replace field', (
      WidgetTester tester,
    ) async {
      final bool isMacOS = defaultTargetPlatform == TargetPlatform.macOS;
      final THTextEditorController controller = buildController('a a');

      Future<void> pressReplace() async {
        final List<LogicalKeyboardKey> modifiers = <LogicalKeyboardKey>[
          MPShortcutTestAux.mainModifier,
          if (isMacOS) LogicalKeyboardKey.altLeft,
        ];

        for (final LogicalKeyboardKey modifier in modifiers) {
          await tester.sendKeyDownEvent(modifier);
        }
        await tester.sendKeyEvent(
          isMacOS ? LogicalKeyboardKey.keyF : LogicalKeyboardKey.keyH,
        );
        for (final LogicalKeyboardKey modifier in modifiers.reversed) {
          await tester.sendKeyUpEvent(modifier);
        }
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await tester.pumpWidget(buildTestApp(controller));
      await tester.tap(
        find.byKey(const ValueKey('THTextEditorWidget|TextField')),
      );
      await tester.pump(const Duration(seconds: 1));

      await pressReplace();
      expect(replaceField, findsOneWidget);
      expect(hasFocus(tester, findField), isTrue);

      await tester.enterText(findField, 'a');
      await tester.pump(const Duration(seconds: 1));
      await pressReplace();
      expect(hasFocus(tester, replaceField), isTrue);
      expect(controller.content, 'a a');
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('closing the find bar clears it', (WidgetTester tester) async {
      final THTextEditorController controller = buildWidgetTestController(
        'survey one\nendsurvey',
      );

      controller.setFindQuery('survey');
      controller.openFindBar();
      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey('THTextEditorWidget|FindCloseButton')),
      );
      await tester.pump();

      expect(controller.isFindBarVisible, isFalse);
      expect(
        find.byKey(const ValueKey('THTextEditorWidget|FindField')),
        findsNothing,
      );
    });
  });
}
