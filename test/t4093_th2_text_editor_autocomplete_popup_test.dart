// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// The autocomplete list in `.th2` text tabs, from
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 3.

/// Longer than Flutter's native undo grouping and initial recording window.
const Duration _historyWindow = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

/// Lets the text validation that follows an edit run, so no timer is left.
const Duration _idle = Duration(
  milliseconds: mpTH2TextValidationIdleMilliseconds,
);

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const ValueKey<String> _popupKey = ValueKey<String>(
  'THTextEditorWidget|CompletionPopup',
);

Finder _item(String label) =>
    find.byKey(ValueKey<String>('THTextEditorWidget|CompletionItem|$label'));

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final List<TH2TextEditController> controllers = <TH2TextEditController>[];

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetEnum(
      MPSettingID.TextEditor_Autocomplete,
    );

    for (final TH2TextEditController controller in controllers) {
      controller.dispose();
    }

    controllers.clear();
  });

  Finder editableText() => find.descendant(
    of: find.byKey(_textFieldKey),
    matching: find.byType(EditableText),
  );

  EditableTextState editableState(WidgetTester tester) =>
      tester.state<EditableTextState>(editableText());

  String fieldText(WidgetTester tester) =>
      editableState(tester).textEditingValue.text;

  /// Opens a `.th2` text editor of [owner] holding [content], focused, with
  /// the caret at [caret] and the initial history window elapsed.
  Future<TH2TextEditController> pumpEditor(
    WidgetTester tester, {
    required String content,
    required int caret,
    TH2TextEditFakeOwner? owner,
  }) async {
    final TH2TextEditController controller = th2TextEditControllerWithSession(
      owner ?? TH2TextEditFakeOwner(),
      content,
    );

    controllers.add(controller);
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: controller)),
      ),
    );
    await tester.pump();
    controller.textFieldFocusNode.requestFocus();
    await tester.pump();
    editableState(tester).userUpdateTextEditingValue(
      TextEditingValue(
        text: content,
        selection: TextSelection.collapsed(offset: caret),
      ),
      SelectionChangedCause.tap,
    );
    await tester.pump();
    await tester.pump(_historyWindow);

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

  Future<void> pressCtrl(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('po shows point; Tab inserts point and a space', (
    WidgetTester tester,
  ) async {
    const String content = 'scrap s1\n\nendscrap\n';

    await pumpEditor(tester, content: content, caret: 9);
    await type(tester, '  po');

    expect(find.byKey(_popupKey), findsOneWidget);
    expect(_item('point'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();

    expect(fieldText(tester), 'scrap s1\n  point \nendscrap\n');

    /// The coordinates come next, which have no suggestions.
    expect(find.byKey(_popupKey), findsNothing);

    await tester.pump(_idle);
  });

  testWidgets('line reopens the list with the line types', (
    WidgetTester tester,
  ) async {
    await pumpEditor(tester, content: 'scrap s1\n\nendscrap\n', caret: 9);
    await type(tester, '  li');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();

    expect(fieldText(tester), 'scrap s1\n  line \n    \n  endline\nendscrap\n');
    expect(find.byKey(_popupKey), findsOneWidget);
    expect(_item('arrow'), findsOneWidget);

    await tester.pump(_idle);
  });

  testWidgets('an option reopens the list with its values', (
    WidgetTester tester,
  ) async {
    const String content = 'scrap s1\n  point 1 2 label\nendscrap\n';

    await pumpEditor(tester, content: content, caret: 26);
    await type(tester, ' -visi');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();

    expect(
      fieldText(tester),
      'scrap s1\n  point 1 2 label -visibility \nendscrap\n',
    );
    expect(_item('off'), findsOneWidget);
    expect(_item('on'), findsOneWidget);

    await tester.pump(_idle);
  });

  testWidgets('Enter inserts the highlighted item', (
    WidgetTester tester,
  ) async {
    const String content = 'scrap s1\r\n\r\nendscrap\r\n';

    await pumpEditor(
      tester,
      content: content,
      caret: 10,
      owner: TH2TextEditFakeOwner(defaultLineEnding: '\r\n'),
    );
    await type(tester, '  poi');

    expect(_item('point'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();

    expect(fieldText(tester), startsWith('scrap s1\r\n  point '));
    expect(fieldText(tester), isNot(contains('poi\r\n')));

    await tester.pump(_idle);
  });

  testWidgets('Shift+Enter closes the list and breaks the line, keeping CRLF', (
    WidgetTester tester,
  ) async {
    const String content = 'scrap s1\r\n\r\nendscrap\r\n';

    await pumpEditor(
      tester,
      content: content,
      caret: 10,
      owner: TH2TextEditFakeOwner(defaultLineEnding: '\r\n'),
    );
    await type(tester, '  po');

    expect(find.byKey(_popupKey), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.pump();

    expect(fieldText(tester), 'scrap s1\r\n  po\r\n  \r\nendscrap\r\n');
    expect(find.byKey(_popupKey), findsNothing);

    await tester.pump(_idle);
  });

  testWidgets('area gets endarea with CRLF; one Ctrl+Z undoes both', (
    WidgetTester tester,
  ) async {
    const String content = 'scrap s1\r\n\r\nendscrap\r\n';

    await pumpEditor(
      tester,
      content: content,
      caret: 10,
      owner: TH2TextEditFakeOwner(defaultLineEnding: '\r\n'),
    );
    await type(tester, 'are');
    await tester.pump(_historyWindow);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(_historyWindow);

    expect(
      fieldText(tester),
      'scrap s1\r\narea \r\n  \r\nendarea\r\nendscrap\r\n',
    );
    expect(
      editableState(tester).textEditingValue.selection,
      const TextSelection.collapsed(offset: 15),
    );

    await pressCtrl(tester, LogicalKeyboardKey.keyZ);

    expect(fieldText(tester), 'scrap s1\r\nare\r\nendscrap\r\n');

    await tester.pump(_idle);
  });

  testWidgets('one Ctrl+Z undoes an inserted word', (
    WidgetTester tester,
  ) async {
    await pumpEditor(tester, content: 'scrap s1\n\nendscrap\n', caret: 9);
    await type(tester, '  po');
    await tester.pump(_historyWindow);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(_historyWindow);

    expect(fieldText(tester), 'scrap s1\n  point \nendscrap\n');

    await pressCtrl(tester, LogicalKeyboardKey.keyZ);

    expect(fieldText(tester), 'scrap s1\n  po\nendscrap\n');

    await tester.pump(_idle);
  });

  testWidgets('no list in a read-only buffer; it closes on a lock', (
    WidgetTester tester,
  ) async {
    final TH2TextEditFakeOwner owner = TH2TextEditFakeOwner();

    await pumpEditor(
      tester,
      content: 'scrap s1\n  \nendscrap\n',
      caret: 11,
      owner: owner,
    );
    await pressCtrl(tester, LogicalKeyboardKey.space);

    expect(find.byKey(_popupKey), findsOneWidget);

    owner.acquireBufferLock();
    await tester.pump();
    await tester.pump();

    expect(find.byKey(_popupKey), findsNothing);

    await pressCtrl(tester, LogicalKeyboardKey.space);

    expect(find.byKey(_popupKey), findsNothing);

    owner.releaseBufferLock();

    await tester.pump(_idle);
  });

  testWidgets('it closes when the canvas changes the text', (
    WidgetTester tester,
  ) async {
    final TH2TextEditController controller = await pumpEditor(
      tester,
      content: 'scrap s1\n  \nendscrap\n',
      caret: 11,
    );

    await pressCtrl(tester, LogicalKeyboardKey.space);

    expect(find.byKey(_popupKey), findsOneWidget);
    expect(controller.hasTextEdits, isFalse);

    controller.installBaseline(
      TH2TextEditBaseline(
        content: 'scrap s1\n  point 1 2 station\nendscrap\n',
        lineMap: th2EmptyTextLineMap(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(_popupKey), findsNothing);

    await tester.pump(_idle);
  });
}
