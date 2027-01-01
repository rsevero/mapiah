// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_uncached_text_editing_controller.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

/// The bytes of [text] that the engine compares.
List<int> _comparedBytes(String text) =>
    utf8.encode(text).sublist(0, mpParagraphCacheComparedLength);

/// Lays [text] out as the text editor does and returns its short text.
String _leadOf(String text) {
  MPUncachedTextSpan.lastLead = '';
  TextPainter(
      text: MPUncachedTextSpan(text: text),
      textDirection: TextDirection.ltr,
    )
    ..layout()
    ..dispose();

  return MPUncachedTextSpan.lastLead;
}

/// The engine keeps the layout of a text unless it starts as the last one it
/// kept. What it keeps can't be seen from Dart.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  group('MPUncachedTextSpan', () {
    test('lays out a short text with the same start just before', () {
      final String text = 'survey cave -title "Cave"\n${'line of data\n' * 50}';
      final String lead = _leadOf(text);

      expect(lead.length, lessThan(2 * mpParagraphCacheComparedLength));
      expect(_comparedBytes(lead), _comparedBytes(text));
    });

    test('never lays out the same short text twice', () {
      final String text = 'a' * 100;

      expect(_leadOf(text), isNot(_leadOf(text)));
    });

    test('keeps the compared bytes when it cuts a character in two', () {
      for (int before = 30; before <= 42; before++) {
        final String text = '${'a' * before}${'😀' * 10}é and more text';

        expect(
          _comparedBytes(_leadOf(text)),
          _comparedBytes(text),
          reason: '$before letters before the emojis',
        );
      }
    });

    test('compares the start of a text made of parts', () {
      MPUncachedTextSpan.lastLead = '';
      TextPainter(
          text: const MPUncachedTextSpan(
            children: <InlineSpan>[
              TextSpan(text: 'survey '),
              TextSpan(text: 'a cave with a name that is rather long'),
              TextSpan(text: ' and its data'),
            ],
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..dispose();

      expect(
        MPUncachedTextSpan.lastLead,
        startsWith('survey a cave with a name that is rather '),
      );
    });

    test('leaves a text too short to be compared alone', () {
      expect(_leadOf('survey cave'), isEmpty);
      expect(_leadOf(''), isEmpty);
    });
  });

  group('THTextEditorWidget', () {
    setUp(() async {
      mpLocator.appLocalizations = AppLocalizationsEn();
      await mpLocator.mpSettingsController.initialized;
      mpLocator.mpGeneralController.reset();
    });

    tearDown(() => mpLocator.mpGeneralController.reset());

    testWidgets('each key lays out the text after a new short text', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      addTearDown(controller.dispose);
      controller.setContent('survey cave\n${'  1 2 3.0 4 5\n' * 200}endsurvey');
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: THTextEditorWidget(controller: controller)),
        ),
      );
      await tester.pump();

      final EditableTextState field = tester.state<EditableTextState>(
        find.descendant(
          of: find.byKey(_textFieldKey),
          matching: find.byType(EditableText),
        ),
      );
      final Set<String> leads = <String>{MPUncachedTextSpan.lastLead};

      for (int key = 1; key <= 5; key++) {
        field.updateEditingValue(
          TextEditingValue(
            text: 'survey cave\n${'a' * key}${'  1 2 3.0 4 5\n' * 200}',
            selection: TextSelection.collapsed(offset: 12 + key),
          ),
        );
        await tester.pump();

        final RenderEditable renderEditable = field.renderEditable;
        final String lead = MPUncachedTextSpan.lastLead;

        expect(renderEditable.plainText, controller.content);
        expect(leads.add(lead), isTrue, reason: 'key $key');
        expect(_comparedBytes(lead), _comparedBytes(controller.content));
      }
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
