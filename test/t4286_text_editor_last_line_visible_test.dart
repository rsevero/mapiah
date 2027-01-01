// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

const int _lineCount = 200;

/// Row heights are rounded to whole physical pixels, so the last line may end
/// less than one pixel away from the field's bottom.
const double _maxRounding = 1.0;

/// With the last line scrolled into view, its end is inside the editor. The
/// compact density of the desktop platforms hid its last 8 pixels (#92), so
/// these tests run as each of them.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final String content = List<String>.generate(
    _lineCount,
    (int index) => '# line ${index + 1}',
  ).join('\n');

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  Future<void> expectLastLineVisible(
    WidgetTester tester,
    THTextEditorBuffer buffer,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: buffer)),
      ),
    );
    await tester.pumpAndSettle();

    final Finder field = find.byKey(
      const ValueKey<String>('THTextEditorWidget|TextField'),
    );
    final EditableTextState editable = tester.state<EditableTextState>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    final ScrollPosition position = editable.widget.scrollController!.position;

    expect(position.maxScrollExtent, greaterThan(0));
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();

    final RenderEditable renderEditable = editable.renderEditable;
    final double fieldBottom = tester.getRect(field).bottom;
    final double caretBottom = renderEditable
        .localToGlobal(
          renderEditable
              .getLocalRectForCaret(
                TextPosition(offset: editable.textEditingValue.text.length),
              )
              .bottomLeft,
        )
        .dy;

    expect(caretBottom, closeTo(fieldBottom, _maxRounding));
    expect(
      tester.getRect(find.text('$_lineCount')).bottom,
      closeTo(fieldBottom, _maxRounding),
    );
  }

  group('the last line of the text editor is fully visible', () {
    testWidgets('in a project file', (WidgetTester tester) async {
      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      addTearDown(() {
        controller.cancelPendingReparse();
        controller.dispose();
      });
      controller.setContent(content);

      await expectLastLineVisible(tester, controller);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('in the text mode of a .th2 file', (WidgetTester tester) async {
      final TH2TextEditController controller = th2TextEditControllerWithSession(
        TH2TextEditFakeOwner(),
        content,
      );

      addTearDown(controller.dispose);

      await expectLastLineVisible(tester, controller);
    }, variant: TargetPlatformVariant.desktop());
  });
}
