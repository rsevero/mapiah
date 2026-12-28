// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const int _pointCount = 200;

/// The 0-based line of the first point.
const int _firstPointLine = 2;

/// Long enough to take several rows of the text field.
const int _longNameLength = 1500;

/// A scrap with [_pointCount] points, `p0` first. With [hasLongLines], every
/// other line is too long for the window.
String _text({bool hasLongLines = false}) {
  final StringBuffer text = StringBuffer('encoding utf-8\nscrap s1\n');

  for (int index = 0; index < _pointCount; index++) {
    final String name = (hasLongLines && index.isOdd)
        ? ' -name ${'x' * _longNameLength}'
        : '';

    text.write('  point $index $index station -id p$index$name\n');
  }
  text.write('endscrap\n');

  return text.toString();
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  setUp(TH2TextModeTestAux.setUp);

  Future<TH2FileEditController> open(WidgetTester tester, String text) async {
    late TH2FileEditController controller;

    await tester.runAsync(() async {
      controller = await TH2TextModeTestAux.open(text);
    });
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  /// Selects the point [thID] on the canvas and enters text mode.
  Future<void> enterWithSelected(
    WidgetTester tester,
    TH2FileEditController controller,
    String thID,
  ) async {
    final THElement point = controller.th2File.elementByTHID(thID);

    controller.setActiveScrap(point.parentMPID);
    controller.selectionController.setSelectedElements(<THElement>[
      point,
    ], setState: true);
    await tester.pump();
    await tester.runAsync(controller.enterTextMode);
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  RenderEditable renderEditable(WidgetTester tester) => tester
      .state<EditableTextState>(
        find.descendant(
          of: find.byKey(
            const ValueKey<String>('THTextEditorWidget|TextField'),
          ),
          matching: find.byType(EditableText),
        ),
      )
      .renderEditable;

  /// Whether the first row of the 0-based [line] is wholly in view.
  bool isLineInView(WidgetTester tester, String text, int line) {
    final RenderEditable editable = renderEditable(tester);
    final int offset = text
        .split('\n')
        .take(line)
        .fold(0, (int length, String row) => length + row.length + 1);
    final Rect caret = editable.getLocalRectForCaret(
      TextPosition(offset: offset),
    );

    return (caret.top >= -1) && (caret.bottom <= editable.size.height + 1);
  }

  testWidgets('entering text mode shows the selected element with the lines '
      'before and after it', (WidgetTester tester) async {
    final String text = _text();
    final TH2FileEditController controller = await open(tester, text);

    /// The second time, the text was already scrolled elsewhere.
    for (final int index in const <int>[100, 30, 150]) {
      final int line = _firstPointLine + index;

      await enterWithSelected(tester, controller, 'p$index');
      expect(controller.textEditController!.cursorLine, line);

      for (
        int shown = line - mpTextEditorContextLines;
        shown <= line + mpTextEditorContextLines;
        shown++
      ) {
        expect(
          isLineInView(tester, text, shown),
          isTrue,
          reason: 'line $shown, with line $line selected',
        );
      }

      await tester.runAsync(controller.leaveTextMode);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('an element near the start or the end of the file is shown with '
      'the lines there are', (WidgetTester tester) async {
    final String text = _text();
    final TH2FileEditController controller = await open(tester, text);

    await enterWithSelected(tester, controller, 'p0');
    expect(isLineInView(tester, text, 0), isTrue);
    expect(isLineInView(tester, text, _firstPointLine), isTrue);
    await tester.runAsync(controller.leaveTextMode);
    await tester.pumpAndSettle();

    await enterWithSelected(tester, controller, 'p${_pointCount - 1}');

    final int line = _firstPointLine + _pointCount - 1;

    expect(isLineInView(tester, text, line), isTrue);
    expect(isLineInView(tester, text, line + 1), isTrue);
  });

  testWidgets('lines too long for the window before the selected element '
      'don\'t push it out of view', (WidgetTester tester) async {
    final String text = _text(hasLongLines: true);
    final TH2FileEditController controller = await open(tester, text);

    await enterWithSelected(tester, controller, 'p100');

    expect(isLineInView(tester, text, _firstPointLine + 100), isTrue);
  });
}
