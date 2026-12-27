// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// Names in the autocomplete list, from
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 4.

/// Longer than Flutter's native undo grouping and initial recording window.
const Duration _historyWindow = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

/// Lets the text validation that follows an edit run, so no timer is left.
const Duration _idle = Duration(
  milliseconds: mpTH2TextValidationIdleMilliseconds,
);

/// Real time for one step of a read from disk.
const Duration _diskStepTime = Duration(milliseconds: 20);

/// Steps enough for a folder listing to arrive.
const int _diskSteps = 20;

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
  final List<VoidCallback> disposers = <VoidCallback>[];
  Directory? tempDir;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetEnum(
      MPSettingID.TextEditor_Autocomplete,
    );

    for (final VoidCallback dispose in disposers) {
      dispose();
    }

    disposers.clear();

    final Directory? dir = tempDir;

    if ((dir != null) && dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }

    tempDir = null;
  });

  Finder editableText() => find.descendant(
    of: find.byKey(_textFieldKey),
    matching: find.byType(EditableText),
  );

  EditableTextState editableState(WidgetTester tester) =>
      tester.state<EditableTextState>(editableText());

  String fieldText(WidgetTester tester) =>
      editableState(tester).textEditingValue.text;

  Future<void> pumpApp(WidgetTester tester, Widget editor) async {
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: editor),
      ),
    );
    await tester.pump();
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

    await tester.pump();
  }

  Future<void> pressCtrlSpace(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump();
  }

  /// Lets the background reads finish, then the frames they ask for. A
  /// read started in the test's fake time goes on in steps, each needing
  /// real time and then the fake time's turn.
  Future<void> waitForDisk(WidgetTester tester) async {
    for (int step = 0; step < _diskSteps; step++) {
      await tester.runAsync(() => Future<void>.delayed(_diskStepTime));
      await tester.pump();
    }

    await tester.pump();
  }

  group('file paths in a .th tab', () {
    /// A `.th` editor of `cave.th` in a folder that also holds `side.th`,
    /// `notes.txt` and a `caves` folder with `deep.th`, focused, with the
    /// caret at the end of [content].
    Future<void> pumpTHEditor(WidgetTester tester, String content) async {
      tempDir = Directory.systemTemp.createTempSync('mapiah_names_popup_');

      final String path = p.join(tempDir!.path, 'cave.th');

      File(path).writeAsStringSync(content);
      File(p.join(tempDir!.path, 'side.th')).writeAsStringSync('');
      File(p.join(tempDir!.path, 'notes.txt')).writeAsStringSync('');
      Directory(p.join(tempDir!.path, 'caves')).createSync();
      File(p.join(tempDir!.path, 'caves', 'deep.th')).writeAsStringSync('');

      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      disposers.add(controller.dispose);
      await tester.runAsync(() => controller.loadFile(path));
      await pumpApp(tester, THTextEditorWidget(controller: controller));
      await tester.tap(find.byKey(_textFieldKey));
      await tester.pump();
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: content,
          selection: TextSelection.collapsed(offset: content.length),
        ),
      );
      await tester.pump();
    }

    testWidgets('the list opens when the folder listing arrives', (
      WidgetTester tester,
    ) async {
      await pumpTHEditor(tester, 'input ');
      await pressCtrlSpace(tester);
      await waitForDisk(tester);

      expect(find.byKey(_popupKey), findsOneWidget);
      expect(_item('side.th'), findsOneWidget);
      expect(_item('caves/'), findsOneWidget);
      expect(_item('notes.txt'), findsOneWidget);

      /// The edited file itself is not offered.
      expect(_item('cave.th'), findsNothing);
    });

    testWidgets('a folder reopens the list with its own files', (
      WidgetTester tester,
    ) async {
      await pumpTHEditor(tester, 'input ');
      await type(tester, 'ca');
      await waitForDisk(tester);

      expect(_item('caves/'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await waitForDisk(tester);

      expect(fieldText(tester), 'input caves/');
      expect(find.byKey(_popupKey), findsOneWidget);
      expect(_item('caves/deep.th'), findsOneWidget);
    });

    testWidgets('after join, the lines of the drawings, then after : their '
        'points', (WidgetTester tester) async {
      await pumpTHEditor(tester, 'input drawing.th2\n');
      File(p.join(tempDir!.path, 'thconfig'))
          .writeAsStringSync('source cave.th\n');
      File(p.join(tempDir!.path, 'drawing.th2')).writeAsStringSync(
        'encoding utf-8\n'
        'scrap s1\n'
        'line wall -id w1\n'
        '  0 0\n'
        '  mark corner\n'
        '  5 5\n'
        'endline\n'
        'line wall\n'
        '  0 0\n'
        '  5 5\n'
        'endline\n'
        'endscrap\n',
      );
      addTearDown(mpLocator.thProjectController.closeProject);
      await tester.runAsync(
        () => mpLocator.thProjectController.openProject(
          p.join(tempDir!.path, 'thconfig'),
        ),
      );
      await tester.pump();
      await type(tester, 'join w');
      await waitForDisk(tester);

      expect(_item('w1'), findsOneWidget);
      expect(_item('w1:0'), findsOneWidget);

      await type(tester, '1');

      expect(find.byKey(_popupKey), findsNothing);

      await type(tester, ':');
      await waitForDisk(tester);

      expect(_item('w1:0'), findsOneWidget);
      expect(_item('w1:end'), findsOneWidget);
      expect(_item('w1:corner'), findsOneWidget);
    });

    testWidgets('a listing that arrives after the text changed opens nothing', (
      WidgetTester tester,
    ) async {
      await pumpTHEditor(tester, 'input ');
      await pressCtrlSpace(tester);

      /// A space closes the list without asking again; the listing would
      /// still fit after it.
      await type(tester, ' ');
      await waitForDisk(tester);

      expect(find.byKey(_popupKey), findsNothing);
    });
  });

  group('names in a .th2 text tab', () {
    testWidgets('an area block offers the IDs of the scrap\'s lines', (
      WidgetTester tester,
    ) async {
      const String content =
          'scrap s1\n'
          '  line wall -id w1\n'
          '    0 0\n'
          '    1 1\n'
          '  endline\n'
          '  area water\n'
          '\n'
          '  endarea\n'
          'endscrap\n';
      final int caret = content.indexOf('\n  endarea');
      final TH2TextEditController controller = th2TextEditControllerWithSession(
        TH2TextEditFakeOwner(),
        content,
      );

      disposers.add(controller.dispose);
      await pumpApp(tester, THTextEditorWidget(controller: controller));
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
      await type(tester, '    w');

      expect(find.byKey(_popupKey), findsOneWidget);
      expect(_item('w1'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        fieldText(tester),
        content.replaceFirst('  area water\n\n', '  area water\n    w1\n'),
      );

      await tester.pump(_idle);
    });
  });
}
