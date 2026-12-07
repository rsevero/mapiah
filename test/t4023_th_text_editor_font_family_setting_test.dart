// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_number_gutter_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_test_font_aux.dart';
import 'th_test_aux.dart';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const ValueKey<String> _overlayKey = ValueKey<String>(
  'THTextEditorWidget|SyntaxOverlay',
);

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final List<THTextEditorController> controllers = <THTextEditorController>[];

  final Object noRoboto = (MPTestFontAux.robotoPath() == null)
      ? 'Roboto not found in the Flutter SDK'
      : false;

  MPSettingsController settings() => mpLocator.mpSettingsController;

  setUpAll(() async {
    await MPTestFontAux.loadBundledMonospaceFont();
    await MPTestFontAux.loadTestMonospaceFont();
    await MPTestFontAux.loadTestProportionalFont();
  });

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await settings().initialized;
    settings().resetString(MPSettingID.TextEditor_FontFamily);
  });

  tearDown(() {
    settings().resetString(MPSettingID.TextEditor_FontFamily);
    for (final THTextEditorController controller in controllers) {
      controller.cancelPendingReparse();
      controller.dispose();
    }
    controllers.clear();
    mpLocator.thProjectController.closeProject();
  });

  Future<void> pumpEditor(WidgetTester tester) async {
    final THTextEditorController controller = THTextEditorController(
      projectController: mpLocator.thProjectController,
    );

    controller.setContent('survey s1\n  centreline\n  endcentreline\n');
    controllers.add(controller);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: controller)),
      ),
    );
    await tester.pump();
  }

  TextStyle fieldStyle(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(_textFieldKey),
          matching: find.byType(EditableText),
        ),
      )
      .style;

  TextStyle overlayStyle(WidgetTester tester) => tester
      .widget<RichText>(
        find.descendant(
          of: find.byKey(_overlayKey),
          matching: find.byType(RichText),
        ),
      )
      .text
      .style!;

  THTextEditorLineNumberGutterWidget gutter(WidgetTester tester) =>
      tester.widget<THTextEditorLineNumberGutterWidget>(
        find.byType(THTextEditorLineNumberGutterWidget),
      );

  TextStyle gutterStyle(WidgetTester tester) => tester
      .widget<Text>(
        find
            .descendant(
              of: find.byType(THTextEditorLineNumberGutterWidget),
              matching: find.byType(Text),
            )
            .first,
      )
      .style!;

  group('TextEditor_FontFamily setting', () {
    test('defaults to the bundled font', () {
      expect(
        settings().getDefaultString(MPSettingID.TextEditor_FontFamily),
        mpTextEditorBuiltInFontFamilySetting,
      );
      expect(settings().textEditorFontFamily, mpMonospaceFontFamily);
    });

    test('a blank value means the bundled font', () {
      settings().setString(MPSettingID.TextEditor_FontFamily, '   ');
      expect(settings().textEditorFontFamily, mpMonospaceFontFamily);
    });

    test('a family name is trimmed', () {
      settings().setString(MPSettingID.TextEditor_FontFamily, '  Hack ');
      expect(settings().textEditorFontFamily, 'Hack');
    });

    test('belongs to the Text editor section', () {
      expect(
        MPSettingID.TextEditor_FontFamily.section(),
        mpSettingsTextEditorSection,
      );
      expect(MPSettingID.TextEditor_FontFamily.type(), MPSettingType.string);
    });

    testWidgets('the editor uses the bundled font by default', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);

      expect(fieldStyle(tester).fontFamily, mpMonospaceFontFamily);
      expect(
        fieldStyle(tester).fontFamilyFallback,
        mpMonospaceFontFamilyFallback,
      );
    });

    testWidgets('the chosen font is used by the file text only', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);

      settings().setString(
        MPSettingID.TextEditor_FontFamily,
        mpTestMonospaceFontFamily,
      );
      await tester.pump();

      for (final TextStyle style in <TextStyle>[
        fieldStyle(tester),
        overlayStyle(tester),
      ]) {
        expect(style.fontFamily, mpTestMonospaceFontFamily);
        expect(style.fontFamilyFallback, <String>[
          mpMonospaceFontFamily,
          ...mpMonospaceFontFamilyFallback,
        ]);
      }

      expect(gutterStyle(tester).fontFamily, mpMonospaceFontFamily);
    });

    testWidgets('an unknown font falls back to the bundled font', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester);

      settings().setString(
        MPSettingID.TextEditor_FontFamily,
        'Mapiah No Such Font 12345',
      );
      await tester.pump();

      expect(fieldStyle(tester).fontFamily, 'Mapiah No Such Font 12345');
      expect(
        fieldStyle(tester).fontFamilyFallback!.first,
        mpMonospaceFontFamily,
      );
    });

    testWidgets(
      'with another font the gutter rows stay as tall as the text rows',
      (WidgetTester tester) async {
        await pumpEditor(tester);

        double fieldRowHeight() => tester
            .state<EditableTextState>(find.byType(EditableText).first)
            .renderEditable
            .preferredLineHeight;

        expect(gutter(tester).lineHeight, fieldRowHeight());

        settings().setString(
          MPSettingID.TextEditor_FontFamily,
          mpTestProportionalFontFamily,
        );
        await tester.pump();

        expect(fieldStyle(tester).fontFamily, mpTestProportionalFontFamily);
        expect(gutter(tester).lineHeight, fieldRowHeight());
        expect(gutterStyle(tester).fontFamily, mpMonospaceFontFamily);
      },
      skip: noRoboto != false,
    );
  });
}
