// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// Longer than Flutter's native undo grouping and initial recording window.
const Duration _historyWindow = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

const Duration _idle = Duration(
  milliseconds: mpTH2TextValidationIdleMilliseconds,
);

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const String _toggleCommentEN = 'Toggle comment';

final TargetPlatformVariant _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final List<THTextEditorController> textControllers =
      <THTextEditorController>[];
  final List<TH2TextEditController> th2Controllers = <TH2TextEditController>[];
  Directory? tempDir;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  tearDown(() {
    for (final THTextEditorController controller in textControllers) {
      controller.dispose();
    }
    textControllers.clear();

    for (final TH2TextEditController controller in th2Controllers) {
      controller.dispose();
    }
    th2Controllers.clear();

    final Directory? dir = tempDir;

    if ((dir != null) && dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    tempDir = null;
  });

  /// A text controller of a file named [name] holding [content].
  Future<THTextEditorController> textController(
    WidgetTester tester,
    String name,
    String content,
  ) async {
    tempDir ??= Directory.systemTemp.createTempSync('mapiah_toggle_comment_');

    final String path = p.join(tempDir!.path, name);

    File(path).writeAsStringSync(content);

    final THTextEditorController controller = THTextEditorController(
      projectController: mpLocator.thProjectController,
    );

    textControllers.add(controller);
    await tester.runAsync(() => controller.loadFile(path));

    return controller;
  }

  TH2TextEditController th2Controller(
    String content,
    TH2TextEditFakeOwner owner,
  ) {
    final TH2TextEditController controller = th2TextEditControllerWithSession(
      owner,
      content,
    );

    th2Controllers.add(controller);

    return controller;
  }

  Future<void> pumpEditor(
    WidgetTester tester,
    THTextEditorBuffer buffer, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(body: THTextEditorWidget(controller: buffer)),
      ),
    );
    await tester.pump();
  }

  Finder editableText() => find.descendant(
    of: find.byKey(_textFieldKey),
    matching: find.byType(EditableText),
  );

  /// Pretends the clipboard holds text, so the menu offers Paste.
  void mockClipboardWithText(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        switch (call.method) {
          case 'Clipboard.hasStrings':
            return <String, dynamic>{'value': true};
          case 'Clipboard.getData':
            return <String, dynamic>{'text': 'pasted'};
        }

        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  /// Focuses the main field and lets the initial history window elapse.
  Future<void> focusField(
    WidgetTester tester,
    THTextEditorBuffer buffer,
  ) async {
    buffer.textFieldFocusNode.requestFocus();
    await tester.pump();
    await tester.pump(_historyWindow);
  }

  /// Selects [selection] as a user does, so the field creates the selection
  /// overlay that [openMenu]'s `showToolbar` needs.
  Future<void> select(WidgetTester tester, TextSelection selection) async {
    final EditableTextState editableTextState = tester.state<EditableTextState>(
      editableText(),
    );

    editableTextState.userUpdateTextEditingValue(
      editableTextState.textEditingValue.copyWith(selection: selection),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
    await tester.pump(_historyWindow);
  }

  /// Opens the field's context menu, as a right-click does, without moving
  /// the selection.
  Future<void> openMenu(WidgetTester tester) async {
    tester.state<EditableTextState>(editableText()).showToolbar();
    await tester.pump();
  }

  Future<void> chooseToggleComment(
    WidgetTester tester, {
    String label = _toggleCommentEN,
  }) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(_historyWindow);
  }

  /// Presses [key] with the platform's main modifier held, and Shift when
  /// [shift], reporting [character] as the typed character.
  Future<void> pressWithModifier(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    String? character,
    bool shift = false,
  }) async {
    final LogicalKeyboardKey modifier = MPShortcutTestAux.mainModifier;

    await tester.sendKeyDownEvent(modifier);
    if (shift) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyDownEvent(key, character: character);
    await tester.sendKeyUpEvent(key);
    if (shift) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(modifier);
    await tester.pump();
    await tester.pump(_historyWindow);
  }

  Future<void> ctrlZ(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump(_historyWindow);
  }

  group('context menu', () {
    testWidgets(
      'a right-click in a .th tab offers Toggle comment with the usual items',
      (WidgetTester tester) async {
        final THTextEditorController controller = await textController(
          tester,
          'cave.th',
          'survey cave\nendsurvey\n',
        );

        mockClipboardWithText(tester);
        await pumpEditor(tester, controller);
        await focusField(tester, controller);
        await select(
          tester,
          const TextSelection(baseOffset: 0, extentOffset: 6),
        );

        final Offset firstLine =
            tester.getTopLeft(find.byKey(_textFieldKey)) + const Offset(8, 6);

        await tester.tapAt(
          firstLine,
          buttons: kSecondaryMouseButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();

        expect(find.text(_toggleCommentEN), findsOneWidget);
        expect(find.text('Cut'), findsOneWidget);
        expect(find.text('Copy'), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);
        expect(find.text('Select all'), findsOneWidget);
      },
      variant: _linux,
    );

    testWidgets(
      'choosing it toggles the lines, dirties the tab and undoes in one step',
      (WidgetTester tester) async {
        const String original = 'survey cave\n  centreline\n  endcentreline\n';
        final THTextEditorController controller = await textController(
          tester,
          'cave.th',
          original,
        );

        await pumpEditor(tester, controller);
        await focusField(tester, controller);
        await select(
          tester,
          const TextSelection(baseOffset: 14, extentOffset: 30),
        );
        await openMenu(tester);
        await chooseToggleComment(tester);

        expect(
          controller.content,
          'survey cave\n#  centreline\n#  endcentreline\n',
        );
        expect(controller.isDirty, isTrue);
        expect(find.text(_toggleCommentEN), findsNothing);

        await ctrlZ(tester);

        expect(controller.content, original);
      },
      variant: _linux,
    );

    testWidgets(
      'in a .th2 tab in text mode it toggles and undoes through TH2 history',
      (WidgetTester tester) async {
        const String original = 'scrap s\r\npoint 1 2 station\r\nendscrap';
        final TH2TextEditFakeOwner owner = TH2TextEditFakeOwner(
          defaultLineEnding: '\r\n',
        );
        final TH2TextEditController controller = th2Controller(original, owner);

        await pumpEditor(tester, controller);
        await focusField(tester, controller);
        await select(tester, const TextSelection.collapsed(offset: 12));
        await openMenu(tester);
        await chooseToggleComment(tester);

        expect(controller.content, 'scrap s\r\n#point 1 2 station\r\nendscrap');
        expect(controller.hasTextEdits, isTrue);

        await ctrlZ(tester);

        expect(controller.content, original);
        expect(owner.canvasHistoryRequests, isEmpty);
        await tester.pump(_idle);
      },
      variant: _linux,
    );

    testWidgets(
      'which items appear follows the selection, the line and read-only',
      (WidgetTester tester) async {
        final TH2TextEditFakeOwner owner = TH2TextEditFakeOwner();
        final TH2TextEditController controller = th2Controller(
          'scrap s\n\nendscrap\n',
          owner,
        );

        mockClipboardWithText(tester);
        await pumpEditor(tester, controller);
        await focusField(tester, controller);

        /// Just a caret on a line with text.
        await select(tester, const TextSelection.collapsed(offset: 2));
        await openMenu(tester);

        expect(find.text(_toggleCommentEN), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);
        expect(find.text('Select all'), findsOneWidget);
        expect(find.text('Cut'), findsNothing);
        expect(find.text('Copy'), findsNothing);

        /// A selection adds Cut and Copy.
        await select(
          tester,
          const TextSelection(baseOffset: 0, extentOffset: 5),
        );
        await openMenu(tester);

        expect(find.text(_toggleCommentEN), findsOneWidget);
        expect(find.text('Cut'), findsOneWidget);
        expect(find.text('Copy'), findsOneWidget);

        /// A caret on an empty line: nothing to toggle.
        await select(tester, const TextSelection.collapsed(offset: 8));
        await openMenu(tester);

        expect(find.text(_toggleCommentEN), findsNothing);
        expect(find.text('Select all'), findsOneWidget);

        /// Read-only: Cut, Paste and Toggle comment are left out.
        await select(
          tester,
          const TextSelection(baseOffset: 0, extentOffset: 5),
        );
        owner.acquireBufferLock();
        await tester.pump();
        await openMenu(tester);

        expect(find.text(_toggleCommentEN), findsNothing);
        expect(find.text('Cut'), findsNothing);
        expect(find.text('Paste'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);

        /// The shortcut changes nothing either.
        await pressWithModifier(
          tester,
          LogicalKeyboardKey.slash,
          character: '/',
        );

        expect(controller.content, 'scrap s\n\nendscrap\n');
        owner.releaseBufferLock();
        await tester.pump(_idle);
      },
      variant: _linux,
    );

    testWidgets('PT strings: the item reads Alternar comentário', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'cave.th',
        'survey cave\n',
      );

      await pumpEditor(tester, controller, locale: const Locale('pt'));
      await focusField(tester, controller);
      await select(tester, const TextSelection.collapsed(offset: 2));
      await openMenu(tester);

      expect(find.text('Alternar comentário'), findsOneWidget);
      expect(find.text(_toggleCommentEN), findsNothing);
    }, variant: _linux);

    testWidgets('a thconfig tab offers it too', (WidgetTester tester) async {
      final THTextEditorController controller = await textController(
        tester,
        'thconfig',
        'source cave.th\n',
      );

      await pumpEditor(tester, controller);
      await focusField(tester, controller);
      await select(tester, const TextSelection.collapsed(offset: 2));
      await openMenu(tester);
      await chooseToggleComment(tester);

      expect(controller.content, '#source cave.th\n');
    }, variant: _linux);
  });

  group('shortcut', () {
    testWidgets(
      'the main modifier+/ toggles in .th, thconfig and .th2 text tabs',
      (WidgetTester tester) async {
        for (final String name in <String>['cave.th', 'thconfig']) {
          final THTextEditorController controller = await textController(
            tester,
            name,
            'a\nb\n',
          );

          await pumpEditor(tester, controller);
          await focusField(tester, controller);
          await select(tester, const TextSelection.collapsed(offset: 0));
          await pressWithModifier(
            tester,
            LogicalKeyboardKey.slash,
            character: '/',
          );

          expect(controller.content, '#a\nb\n', reason: name);

          await pressWithModifier(
            tester,
            LogicalKeyboardKey.slash,
            character: '/',
          );

          expect(controller.content, 'a\nb\n', reason: name);
        }

        final TH2TextEditController th2 = th2Controller(
          'scrap s\nendscrap\n',
          TH2TextEditFakeOwner(),
        );

        await pumpEditor(tester, th2);
        await focusField(tester, th2);
        await select(tester, const TextSelection.collapsed(offset: 0));
        await pressWithModifier(
          tester,
          LogicalKeyboardKey.slash,
          character: '/',
        );

        expect(th2.content, '#scrap s\nendscrap\n');
        await tester.pump(_idle);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets(
      'the keypad / and a layout where / needs Shift work, once per press',
      (WidgetTester tester) async {
        final THTextEditorController controller = await textController(
          tester,
          'cave.th',
          'a\nb\n',
        );

        await pumpEditor(tester, controller);
        await focusField(tester, controller);
        await select(tester, const TextSelection.collapsed(offset: 0));

        /// The keypad's / key.
        await pressWithModifier(
          tester,
          LogicalKeyboardKey.numpadDivide,
          character: '/',
        );

        expect(controller.content, '#a\nb\n');

        /// German layout: Shift+7 types /.
        await pressWithModifier(
          tester,
          LogicalKeyboardKey.digit7,
          character: '/',
          shift: true,
        );

        expect(controller.content, 'a\nb\n');

        /// A US / matches both the character and the key, and still
        /// toggles once.
        await pressWithModifier(
          tester,
          LogicalKeyboardKey.slash,
          character: '/',
        );

        expect(controller.content, '#a\nb\n');
      },
      variant: _linux,
    );

    testWidgets('the shortcut does nothing in the find field', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'cave.th',
        'a\nb\n',
      );

      await pumpEditor(tester, controller);
      await focusField(tester, controller);
      await select(tester, const TextSelection.collapsed(offset: 0));
      await tester.tap(
        find.byKey(const ValueKey('THTextEditorWidget|FindButton')),
      );
      await tester.pump();
      await tester.pump();
      await pressWithModifier(tester, LogicalKeyboardKey.slash, character: '/');

      expect(controller.content, 'a\nb\n');
    }, variant: _linux);
  });
}
