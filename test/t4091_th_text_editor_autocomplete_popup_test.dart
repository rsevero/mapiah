// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

/// Longer than Flutter's native undo grouping and initial recording window.
const Duration _historyWindow = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const ValueKey<String> _popupKey = ValueKey<String>(
  'THTextEditorWidget|CompletionPopup',
);

Finder _item(String label) =>
    find.byKey(ValueKey<String>('THTextEditorWidget|CompletionItem|$label'));

/// Flutter can't simulate the numpad's Enter as Windows, whose key codes don't
/// tell it from the other one: its key events are simulated as Linux's.
const String _keyPlatform = 'linux';

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final List<THTextEditorController> controllers = <THTextEditorController>[];
  Directory? tempDir;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetEnum(
      MPSettingID.TextEditor_Autocomplete,
    );

    for (final THTextEditorController controller in controllers) {
      controller.dispose();
    }

    controllers.clear();

    final Directory? dir = tempDir;

    if ((dir != null) && dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }

    tempDir = null;
  });

  /// A text controller of a file named [name] holding [content].
  Future<THTextEditorController> controllerFor(
    WidgetTester tester,
    String name,
    String content,
  ) async {
    tempDir ??= Directory.systemTemp.createTempSync('mapiah_autocomplete_');

    final String path = p.join(tempDir!.path, name);

    File(path).writeAsStringSync(content);

    final THTextEditorController controller = THTextEditorController(
      projectController: mpLocator.thProjectController,
    );

    controllers.add(controller);
    await tester.runAsync(() => controller.loadFile(path));

    return controller;
  }

  Finder editableText() => find.descendant(
    of: find.byKey(_textFieldKey),
    matching: find.byType(EditableText),
  );

  EditableTextState editableState(WidgetTester tester) =>
      tester.state<EditableTextState>(editableText());

  String fieldText(WidgetTester tester) =>
      editableState(tester).textEditingValue.text;

  /// Opens an editor of [name] holding [content], focused, with the caret at
  /// [caret] (the end of the text by default).
  Future<THTextEditorController> pumpEditor(
    WidgetTester tester, {
    String name = 'cave.th',
    String content = '',
    int? caret,
    Locale locale = const Locale('en'),
  }) async {
    final THTextEditorController controller = await controllerFor(
      tester,
      name,
      content,
    );

    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    /// A new editor state for each editor of a test.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(body: THTextEditorWidget(controller: controller)),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(_textFieldKey));
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: content,
        selection: TextSelection.collapsed(offset: caret ?? content.length),
      ),
    );
    await tester.pump();

    return controller;
  }

  /// Types [characters] one at a time at the caret, as a keyboard does.
  Future<void> type(WidgetTester tester, String characters) async {
    for (final String character in characters.split('')) {
      final TextEditingValue value = editableState(tester).textEditingValue;
      final int caret = value.selection.baseOffset;

      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: value.text.replaceRange(caret, caret, character),
          selection: TextSelection.collapsed(offset: caret + 1),
        ),
      );
      await tester.pump();
    }

    /// The popup is placed after the frame that opens it.
    await tester.pump();
  }

  Future<void> pressAutocomplete(WidgetTester tester) async {
    await MPShortcutTestAux.press(tester, MPShortcut.autocomplete);
    await tester.pump();
    await tester.pump();
  }

  group('a .th tab', () {
    testWidgets('typing opens the list and Tab inserts the first item', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await pumpEditor(tester);

      await type(tester, 'surv');

      expect(find.byKey(_popupKey), findsOneWidget);
      expect(_item('survey'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      /// A block opener gets its end below, the caret after the word.
      expect(fieldText(tester), 'survey \n  \nendsurvey');
      expect(
        editableState(tester).textEditingValue.selection,
        const TextSelection.collapsed(offset: 7),
      );
      expect(controller.isDirty, isTrue);
      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('an item whose next word has suggestions reopens the list', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester, content: 'centreline\n');
      await type(tester, 'da');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(fieldText(tester), 'centreline\ndata ');
      expect(find.byKey(_popupKey), findsOneWidget);
      expect(_item('normal'), findsOneWidget);
    });

    testWidgets('clicking an item inserts it', (WidgetTester tester) async {
      await pumpEditor(tester, content: 'centreline\n');
      await type(tester, 'da');
      await tester.tap(_item('date'));
      await tester.pump();

      expect(fieldText(tester), 'centreline\ndate ');
      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('Enter and numpad Enter insert the highlighted item', (
      WidgetTester tester,
    ) async {
      for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.numpadEnter,
      ]) {
        await pumpEditor(tester);
        await type(tester, 'surv');

        expect(find.byKey(_popupKey), findsOneWidget);

        await tester.sendKeyEvent(key, platform: _keyPlatform);
        await tester.pump();

        expect(fieldText(tester), 'survey \n  \nendsurvey');
        expect(
          editableState(tester).textEditingValue.selection,
          const TextSelection.collapsed(offset: 7),
        );
        expect(find.byKey(_popupKey), findsNothing);
      }
    });

    testWidgets('Shift+Enter closes the list and breaks the line', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();

      /// Shift+Enter isn't taken by the list: the field gets its line break,
      /// which the test text input doesn't type for it.
      expect(fieldText(tester), 'su');

      await type(tester, '\n');

      expect(fieldText(tester), 'su\n');
      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('Up, Down, Page Up and Page Down move the highlight', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester, content: 'centreline\n');

      /// data, date, declination.
      await type(tester, 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldText(tester), 'centreline\ndate ');

      await pumpEditor(tester, content: 'centreline\n');
      await type(tester, 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldText(tester), 'centreline\ndeclination ');

      await pumpEditor(tester, content: 'centreline\n');
      await type(tester, 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      /// Page Down went to the last, Page Up back to the first, and three
      /// Downs wrapped to the first again.
      expect(fieldText(tester), 'centreline\ndata ');
    });

    testWidgets('Esc closes the list, then the find bar', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await pumpEditor(tester);

      controller.find.openFindBar();
      await tester.pump();
      await tester.tap(find.byKey(_textFieldKey));
      await tester.pump();
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);
      expect(controller.find.isFindBarVisible, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(controller.find.isFindBarVisible, isFalse);
    });

    testWidgets('with the list closed, Tab still indents', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester, content: 'survey cave');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldText(tester), startsWith('  survey cave'));
    });

    testWidgets('one Ctrl+Z undoes the insertion', (WidgetTester tester) async {
      await pumpEditor(tester);
      await type(tester, 'surv');
      await tester.pump(_historyWindow);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(_historyWindow);

      expect(fieldText(tester), 'survey \n  \nendsurvey');

      await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
      await tester.pump();

      expect(fieldText(tester), 'surv');
    });

    testWidgets('no list while composing or after a paste', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);

      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 's',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);

      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        ),
      );
      await tester.pump();
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'su',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      await tester.pump();
      await tester.pump();

      /// Two characters at once: a paste, not typing.
      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('Ctrl+Space opens the list with nothing typed', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);
      await pressAutocomplete(tester);

      expect(find.byKey(_popupKey), findsOneWidget);

      /// The first of the .th commands; the list scrolls for the others.
      expect(_item('centreline'), findsOneWidget);
      expect(fieldText(tester), '');
    });

    testWidgets('on macOS Option+Esc opens the list and Ctrl+Space does not', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(_popupKey), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(_popupKey), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('no list in the find field', (WidgetTester tester) async {
      final THTextEditorController controller = await pumpEditor(tester);

      await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
      await tester.pump();
      await tester.pump();

      expect(controller.find.isFindBarVisible, isTrue);

      await tester.enterText(
        find.byKey(const ValueKey<String>('THTextEditorWidget|FindField')),
        'su',
      );
      await tester.pump();
      await pressAutocomplete(tester);

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('the list closes when the caret leaves the word', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('the list closes when the field loses the focus', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await pumpEditor(tester);

      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      controller.textFieldFocusNode.unfocus();
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('the list closes when the text changes from outside', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await pumpEditor(tester);

      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      await tester.runAsync(() => controller.revert());
      await tester.pump();
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('the list closes when the text scrolls', (
      WidgetTester tester,
    ) async {
      final String content = '${List<String>.filled(100, '').join('\n')}x';

      await pumpEditor(tester, content: content, caret: 0);
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsOneWidget);

      final TestPointer pointer = TestPointer(1, PointerDeviceKind.mouse);
      final Offset center = tester.getCenter(find.byKey(_textFieldKey));

      await tester.sendEventToBinding(pointer.hover(center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 200)));
      await tester.pump();

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('the list sits below the word, or above it at the bottom', (
      WidgetTester tester,
    ) async {
      Rect wordRect(int offset) {
        final RenderEditable renderEditable = editableState(tester)
            .renderEditable;
        final Rect local = renderEditable.getLocalRectForCaret(
          TextPosition(offset: offset),
        );

        return MatrixUtils.transformRect(
          renderEditable.getTransformTo(null),
          local,
        );
      }

      await pumpEditor(tester, content: 'centreline\n    ');
      await type(tester, 'da');

      final Rect word = wordRect('centreline\n    '.length);
      final Rect popup = tester.getRect(find.byKey(_popupKey));

      expect(popup.left, moreOrLessEquals(word.left, epsilon: 1));
      expect(popup.top, moreOrLessEquals(word.bottom, epsilon: 1));

      final String lowContent =
          'centreline\n${List<String>.filled(30, '').join('\n')}';

      await pumpEditor(tester, content: lowContent);
      await type(tester, 'da');

      final Rect lowWord = wordRect(lowContent.length);
      final Rect lowPopup = tester.getRect(find.byKey(_popupKey));

      expect(lowPopup.bottom, moreOrLessEquals(lowWord.top, epsilon: 1));
    });
  });

  group('the setting', () {
    testWidgets('only with Ctrl+Space never opens by itself', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setEnum(
        MPSettingID.TextEditor_Autocomplete,
        MPTextEditorAutocomplete.manual,
      );

      await pumpEditor(tester);
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsNothing);

      await pressAutocomplete(tester);

      expect(find.byKey(_popupKey), findsOneWidget);
    });

    testWidgets('off never opens it', (WidgetTester tester) async {
      mpLocator.mpSettingsController.setEnum(
        MPSettingID.TextEditor_Autocomplete,
        MPTextEditorAutocomplete.off,
      );

      await pumpEditor(tester);
      await type(tester, 'su');

      expect(find.byKey(_popupKey), findsNothing);

      await pressAutocomplete(tester);

      expect(find.byKey(_popupKey), findsNothing);
    });

    testWidgets('block ends off inserts only the word', (
      WidgetTester tester,
    ) async {
      mpLocator.mpSettingsController.setBool(
        MPSettingID.TextEditor_AutocompleteBlockEnds,
        false,
      );
      addTearDown(
        () => mpLocator.mpSettingsController.resetBool(
          MPSettingID.TextEditor_AutocompleteBlockEnds,
        ),
      );

      await pumpEditor(tester);
      await type(tester, 'surv');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldText(tester), 'survey ');
    });

    testWidgets('an opener already closed below gets no second end', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester, content: '\nendsurvey', caret: 0);
      await type(tester, 'surv');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(fieldText(tester), 'survey \nendsurvey');
    });
  });

  testWidgets('kind labels in Portuguese', (WidgetTester tester) async {
    await pumpEditor(tester, locale: const Locale('pt'));
    await type(tester, 'su');

    expect(
      find.descendant(
        of: find.byKey(_popupKey),
        matching: find.text('palavra-chave'),
      ),
      findsWidgets,
    );
  });

  testWidgets('a thconfig tab offers its own commands', (
    WidgetTester tester,
  ) async {
    final THTextEditorController controller = await pumpEditor(
      tester,
      name: 'thconfig',
    );

    await type(tester, 'exp');

    expect(_item('export'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();

    expect(fieldText(tester), 'export ');
    expect(controller.isDirty, isTrue);
    expect(_item('map'), findsOneWidget);
  });
}
