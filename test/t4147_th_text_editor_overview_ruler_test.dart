// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_diagnostic_marker_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_marks_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_measures.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_number_gutter_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th2_text_apply_test_aux.dart';
import 'th_project_controller_test_aux.dart';
import 'th_test_aux.dart';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const Duration _idle = Duration(
  milliseconds: mpTH2TextValidationIdleMilliseconds,
);

const String _th2BaseText =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const String _th2InvalidText =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n';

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
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    mpLocator.mpGeneralController.reset();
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

  Future<THTextEditorController> textController(
    WidgetTester tester,
    String content, {
    String name = 'cave.th',
    THTextEditorController? textEditorController,
  }) async {
    tempDir ??= Directory.systemTemp.createTempSync('mapiah_overview_ruler_');

    final String path = p.join(tempDir!.path, name);

    File(path).writeAsStringSync(content);

    final THTextEditorController controller =
        textEditorController ??
        THTextEditorController(
          projectController: mpLocator.thProjectController,
        );

    textControllers.add(controller);
    await tester.runAsync(() => controller.loadFile(path));

    return controller;
  }

  Future<void> pumpEditor(
    WidgetTester tester,
    THTextEditorBuffer buffer,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: buffer)),
      ),
    );
    await tester.pump();
  }

  Finder ruler() => find.byType(THTextEditorOverviewRulerWidget);

  THTextEditorOverviewRulerWidget rulerWidget(WidgetTester tester) =>
      tester.widget<THTextEditorOverviewRulerWidget>(ruler());

  THTextEditorOverviewRulerMarks marks(WidgetTester tester) =>
      rulerWidget(tester).marks;

  Future<void> select(WidgetTester tester, TextSelection selection) async {
    final EditableTextState editableTextState = tester.state<EditableTextState>(
      find.descendant(
        of: find.byKey(_textFieldKey),
        matching: find.byType(EditableText),
      ),
    );

    editableTextState.userUpdateTextEditingValue(
      editableTextState.textEditingValue.copyWith(selection: selection),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
  }

  ScrollPosition textScrollPosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byKey(_textFieldKey),
          matching: find.byType(Scrollable),
        ),
      )
      .position;

  group('overview ruler', () {
    testWidgets('sits at the right edge of the editor', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'a\nb\nc\n',
      );

      await pumpEditor(tester, controller);

      expect(ruler(), findsOneWidget);
      expect(tester.getSize(ruler()).width, mpTextEditorOverviewRulerWidth);
      expect(
        tester.getTopRight(ruler()).dx,
        tester.getTopRight(find.byType(THTextEditorWidget)).dx,
      );
      expect(marks(tester).lineCount, 4);
    });

    testWidgets('marks the lines changed since the last save', (
      WidgetTester tester,
    ) async {
      const String saved = 'a\nb\nc\nd\n';
      final THTextEditorController controller = await textController(
        tester,
        saved,
      );

      await pumpEditor(tester, controller);
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);
      expect(marks(tester).removalLines, isEmpty);

      controller.setContent('a\nB\nc\nd\nE\n');
      await tester.pump();
      expect(marks(tester).modifiedLines, <THTextLineRange>[
        const THTextLineRange(1, 2),
      ]);
      expect(marks(tester).addedLines, <THTextLineRange>[
        const THTextLineRange(4, 5),
      ]);

      controller.setContent('a\nc\nd\n');
      await tester.pump();
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);
      expect(marks(tester).removalLines, <int>[1]);

      /// Back to the saved text: no change left.
      controller.setContent(saved);
      await tester.pump();
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);
      expect(marks(tester).removalLines, isEmpty);
    });

    testWidgets('a large file compares only after typing pauses', (
      WidgetTester tester,
    ) async {
      final List<String> lines = <String>[
        for (
          int line = 0;
          line <= mpTextEditorOverviewRulerDiffDebounceLineCount;
          line++
        )
          'line $line',
      ];
      final THTextEditorController controller = await textController(
        tester,
        lines.join('\n'),
      );

      await pumpEditor(tester, controller);

      lines[3] = 'changed';
      controller.setContent(lines.join('\n'));
      await tester.pump();
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);

      await tester.pump(
        const Duration(milliseconds: mpTextEditorReparseDebounceMilliseconds),
      );
      await tester.pump();
      expect(marks(tester).modifiedLines, <THTextLineRange>[
        const THTextLineRange(3, 4),
      ]);
    });

    testWidgets('marks the selected lines, not a caret', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'a\nb\nc\nd\n',
      );

      await pumpEditor(tester, controller);
      expect(marks(tester).selectionLines, isNull);

      await select(tester, const TextSelection.collapsed(offset: 2));
      expect(marks(tester).selectionLines, isNull);

      await select(tester, const TextSelection(baseOffset: 3, extentOffset: 5));
      expect(marks(tester).selectionLines, const THTextLineRange(1, 3));

      /// A selection ending at column 0 leaves that line out.
      await select(tester, const TextSelection(baseOffset: 2, extentOffset: 6));
      expect(marks(tester).selectionLines, const THTextLineRange(1, 3));

      /// Backwards selections mark the same lines.
      await select(tester, const TextSelection(baseOffset: 5, extentOffset: 1));
      expect(marks(tester).selectionLines, const THTextLineRange(0, 3));
    });

    testWidgets('marks find matches while the find bar is open', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'a\nbb\nc\nb\nd\n',
      );

      await pumpEditor(tester, controller);
      controller.find.setFindQuery('b');
      await tester.pump();
      expect(marks(tester).findMatchLines, isEmpty);

      controller.find.openFindBar();
      controller.find.setFindQuery('b');
      await tester.pump();
      expect(marks(tester).findMatchLines, <THTextLineRange>[
        const THTextLineRange(1, 2),
        const THTextLineRange(3, 4),
      ]);
      expect(marks(tester).activeFindMatchLines, const THTextLineRange(1, 2));

      controller.find.findNext();
      controller.find.findNext();
      await tester.pump();
      expect(marks(tester).activeFindMatchLines, const THTextLineRange(3, 4));

      /// A match across a line ending marks both lines.
      controller.find.setFindQuery('c\nb');
      await tester.pump();
      expect(marks(tester).findMatchLines, <THTextLineRange>[
        const THTextLineRange(2, 4),
      ]);

      controller.find.closeFindBar();
      await tester.pump();
      expect(marks(tester).findMatchLines, isEmpty);
      expect(marks(tester).activeFindMatchLines, isNull);
    });

    testWidgets('in .th2 text mode, compares with the session baseline', (
      WidgetTester tester,
    ) async {
      final TH2TextEditFakeOwner owner = TH2TextEditFakeOwner();
      final TH2TextEditController controller = th2TextEditControllerWithSession(
        owner,
        _th2BaseText,
      );

      th2Controllers.add(controller);
      await pumpEditor(tester, controller);
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);

      controller.setContent(_th2BaseText.replaceFirst('p1', 'p2'));
      await tester.pump();
      expect(marks(tester).modifiedLines, <THTextLineRange>[
        const THTextLineRange(2, 3),
      ]);

      /// A new baseline, as after saving in text mode, is the new saved text.
      controller.installBaseline(
        TH2TextEditBaseline(
          content: controller.content,
          lineMap: th2EmptyTextLineMap(),
        ),
      );
      await tester.pump();
      expect(controller.savedContent, controller.content);
      expect(marks(tester).addedLines, isEmpty);
      expect(marks(tester).modifiedLines, isEmpty);
      await tester.pump(_idle);
    });

    testWidgets('marks the lines with diagnostics, as the gutter does', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController file = await TH2TextApplyTestAux.load(
        _th2BaseText,
      );
      final TH2TextEditFakeOwner owner = TH2TextEditFakeOwner.of(file);
      final (String text, _) = file.serializeForTextMode();
      final TH2TextEditController controller = th2TextEditControllerWithSession(
        owner,
        text,
      );

      th2Controllers.add(controller);
      await pumpEditor(tester, controller);

      controller.setContent(_th2InvalidText);
      await tester.pump(_idle);
      await tester.pump();

      final List<THTextEditorDiagnostic> lineDiagnostics = controller
          .diagnostics
          .where((THTextEditorDiagnostic diagnostic) => diagnostic.line != null)
          .toList();

      expect(lineDiagnostics, isNotEmpty);
      expect(
        marks(tester).diagnosticLines,
        thTextEditorDiagnosticLines(controller.diagnostics),
      );
    });

    testWidgets('a click or drag on the ruler scrolls the text there', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        <String>[for (int line = 0; line < 200; line++) 'line $line']
            .join('\n'),
      );

      await pumpEditor(tester, controller);

      final ScrollPosition position = textScrollPosition(tester);

      expect(position.pixels, 0);
      expect(position.maxScrollExtent, greaterThan(0));

      await tester.tapAt(tester.getBottomLeft(ruler()) + const Offset(4, -1));
      await tester.pump();
      expect(position.pixels, position.maxScrollExtent);

      await tester.tapAt(tester.getCenter(ruler()));
      await tester.pump();

      final double middle = position.pixels;

      expect(middle, greaterThan(0));
      expect(middle, lessThan(position.maxScrollExtent));

      await tester.dragFrom(
        tester.getCenter(ruler()),
        Offset(0, -tester.getSize(ruler()).height),
      );
      await tester.pump();
      expect(position.pixels, 0);
    });

    testWidgets('the syntax overlay lays out only the lines around the view', (
      WidgetTester tester,
    ) async {
      final String content = <String>[
        for (int line = 0; line < 3000; line++) 'line $line',
      ].join('\n');
      final THTextEditorController controller = await textController(
        tester,
        content,
      );

      await pumpEditor(tester, controller);
      await tester.pump();

      final Finder overlayText = find.descendant(
        of: find.byKey(
          const ValueKey<String>('THTextEditorWidget|SyntaxOverlay'),
        ),
        matching: find.byType(RichText),
      );

      String laidOut() =>
          tester.widget<RichText>(overlayText).text.toPlainText();

      expect(laidOut(), startsWith('line 0\n'));
      expect(laidOut().length, lessThan(content.length ~/ 10));
      expect(laidOut(), isNot(contains('line 2500')));

      final ScrollPosition position = textScrollPosition(tester);

      position.jumpTo(position.maxScrollExtent * 2500 / 3000);
      await tester.pump();

      expect(laidOut(), contains('line 2500\n'));
      expect(laidOut(), isNot(startsWith('line 0\n')));
      expect(laidOut().length, lessThan(content.length ~/ 10));
    });

    testWidgets('places lines from the field layout, wrapped lines included', (
      WidgetTester tester,
    ) async {
      final String longLine = List<String>.filled(400, 'word').join(' ');
      final THTextEditorController controller = await textController(
        tester,
        'short\n$longLine\nshort\nshort\n',
      );

      await pumpEditor(tester, controller);

      final THTextEditorOverviewRulerGeometry geometry = rulerWidget(tester)
          .geometry();

      /// A small file has every line measured in the field's layout.
      expect(geometry, isA<THTextEditorSampledLineGeometry>());

      final double lineHeight = geometry.lineTop(1);

      expect(lineHeight, greaterThan(0));
      expect(geometry.lineTop(3) - geometry.lineTop(2), closeTo(lineHeight, 1));

      /// The long line takes several rows.
      expect(
        geometry.lineTop(2) - geometry.lineTop(1),
        greaterThan(lineHeight * 2),
      );
      expect(geometry.textHeight, closeTo(geometry.lineTop(4) + lineHeight, 1));
    });
  });

  group('lanes of the overview ruler', () {
    testWidgets('changes, matches and selection, and diagnostics', (
      WidgetTester tester,
    ) async {
      const double lane = mpTextEditorOverviewRulerWidth / 3;
      final ScrollController scrollController = ScrollController();

      addTearDown(scrollController.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              height: 100,
              child: THTextEditorOverviewRulerWidget(
                marks: const THTextEditorOverviewRulerMarks(
                  lineCount: 10,
                  addedLines: <THTextLineRange>[THTextLineRange(1, 2)],
                  modifiedLines: <THTextLineRange>[THTextLineRange(0, 1)],
                  removalLines: <int>[5],
                  findMatchLines: <THTextLineRange>[THTextLineRange(0, 1)],
                  activeFindMatchLines: THTextLineRange(1, 2),
                  selectionLines: THTextLineRange(2, 4),
                  diagnosticLines: <int, THTextEditorDiagnosticSeverity>{
                    0: THTextEditorDiagnosticSeverity.error,
                  },
                ),
                geometry: () => const THTextEditorUniformLineGeometry(
                  lineCount: 10,
                  lineHeight: 10,
                ),
                scrollController: scrollController,
              ),
            ),
          ),
        ),
      );

      expect(
        find.descendant(of: ruler(), matching: find.byType(CustomPaint)),
        paints
          ..rect(
            rect: const Rect.fromLTWH(0, 0, lane, 10),
            color: thTextEditorModifiedLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(0, 10, lane, 10),
            color: thTextEditorAddedLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(0, 49, lane, 2),
            color: thTextEditorRemovedLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(lane, 0, lane, 10),
            color: thTextEditorFindMatchLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(lane, 10, lane, 10),
            color: thTextEditorActiveFindMatchLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(lane, 20, lane, 20),
            color: thTextEditorSelectionLineColor,
          )
          ..rect(
            rect: const Rect.fromLTWH(lane * 2, 0, lane, 10),
            color: thTextEditorErrorDiagnosticColor,
          ),
      );
    });
  });

  group('line marks beside the line numbers', () {
    Finder stripe() => find.byType(THTextEditorLineMarksWidget);

    THTextEditorLineMarksWidget stripeWidget(WidgetTester tester) =>
        tester.widget<THTextEditorLineMarksWidget>(stripe());

    /// The rectangle of the stripe at the rows from [top] to [bottom].
    Rect stripeRect(double top, double bottom) => Rect.fromLTRB(
      (mpTextEditorLineNumberGutterPadding - mpTextEditorLineMarkWidth) / 2,
      top,
      (mpTextEditorLineNumberGutterPadding + mpTextEditorLineMarkWidth) / 2,
      bottom,
    );

    testWidgets('are those of the overview ruler, next to the text', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'a\nb\nc\nd\n',
      );

      await pumpEditor(tester, controller);
      expect(
        tester.getTopRight(stripe()).dx,
        tester.getTopLeft(find.byKey(_textFieldKey)).dx,
      );

      controller.setContent('a\nB\nc\nd\nE\n');
      await tester.pump();
      await tester.pump();

      final THTextEditorLineWindow window = stripeWidget(tester).lineWindow;

      expect(stripeWidget(tester).marks.modifiedLines, <THTextLineRange>[
        const THTextLineRange(1, 2),
      ]);
      expect(
        stripe(),
        paints
          ..rect(
            rect: stripeRect(window.lineTop(1), window.lineTop(2)),
            color: thTextEditorModifiedLineColor,
          )
          ..rect(
            rect: stripeRect(window.lineTop(4), window.lineTop(5)),
            color: thTextEditorAddedLineColor,
          ),
      );

      await select(tester, const TextSelection(baseOffset: 0, extentOffset: 3));
      expect(
        stripeWidget(tester).marks.selectionLines,
        const THTextLineRange(0, 2),
      );
    });

    testWidgets('a wrapped line is marked at all its rows, and only the '
        "window's lines are", (WidgetTester tester) async {
      final THTextEditorLineWindow window = THTextEditorLineWindow.measure(
        const _WrappedLineGeometry(),
        firstLine: 1,
        endLine: 5,
        rowHeight: 10,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: mpTextEditorLineNumberGutterPadding,
              height: 200,
              child: THTextEditorLineMarksWidget(
                marks: const THTextEditorOverviewRulerMarks(
                  lineCount: 9,
                  modifiedLines: <THTextLineRange>[
                    THTextLineRange(0, 1),
                    THTextLineRange(2, 3),
                    THTextLineRange(4, 8),
                  ],
                  removalLines: <int>[4, 9],
                ),
                lineWindow: window,
              ),
            ),
          ),
        ),
      );

      /// Line 2 has 3 rows.
      expect(
        stripe(),
        paints
          ..rect(rect: stripeRect(20, 50), color: thTextEditorModifiedLineColor)
          ..rect(rect: stripeRect(60, 70), color: thTextEditorModifiedLineColor)
          ..rect(
            rect: const Rect.fromLTWH(
              0,
              59,
              mpTextEditorLineNumberGutterPadding,
              mpTextEditorLineMarkRemovalHeight,
            ),
            color: thTextEditorRemovedLineColor,
          ),
      );
      expect(
        find.descendant(of: stripe(), matching: find.byType(CustomPaint)),
        paintsExactlyCountTimes(#drawRect, 3),
      );
    });
  });

  group('wrapped lines', () {
    /// Every tenth line takes several rows.
    String wrappedText(int lineCount) => List<String>.generate(
      lineCount,
      (int line) =>
          (line % 10 == 3) ? List<String>.filled(60, 'word').join(' ') : 'l',
    ).join('\n');

    /// The numbers the gutter shows in its visible part, by their distance to
    /// the row of the field where their line starts.
    Map<int, double> shiftOfNumbers(WidgetTester tester, String content) {
      final RenderEditable field = tester
          .state<EditableTextState>(
            find.descendant(
              of: find.byKey(_textFieldKey),
              matching: find.byType(EditableText),
            ),
          )
          .renderEditable;
      final Rect gutter = tester.getRect(
        find.byType(THTextEditorLineNumberGutterWidget),
      );
      final Map<int, double> shifts = <int, double>{};
      int offset = 0;
      int line = 0;

      for (final String text in content.split('\n')) {
        final double y = field
            .localToGlobal(
              field.getLocalRectForCaret(TextPosition(offset: offset)).center,
            )
            .dy;

        line++;
        offset += text.length + 1;

        if ((y > gutter.top) && (y < gutter.bottom)) {
          shifts[line] =
              tester
                  .getCenter(
                    find.descendant(
                      of: find.byType(THTextEditorLineNumberGutterWidget),
                      matching: find.text('$line'),
                    ),
                  )
                  .dy -
              y;
        }
      }

      return shifts;
    }

    void expectNumbersAtTheirLines(WidgetTester tester, String content) {
      final Map<int, double> shifts = shiftOfNumbers(tester, content);

      expect(shifts, isNotEmpty);

      for (final MapEntry<int, double> shift in shifts.entries) {
        expect(shift.value, closeTo(0, 1), reason: 'line ${shift.key}');
      }
    }

    testWidgets('the numbers of the lines stay beside them', (
      WidgetTester tester,
    ) async {
      final String content = wrappedText(400);
      final THTextEditorController controller = await textController(
        tester,
        content,
      );

      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();
      expectNumbersAtTheirLines(tester, content);

      final ScrollController scroll = tester
          .widget<TextField>(find.byKey(_textFieldKey))
          .scrollController!;

      for (final double fraction in <double>[0.02, 0.5, 1, 0.3]) {
        scroll.jumpTo(scroll.position.maxScrollExtent * fraction);
        await tester.pumpAndSettle();
        expectNumbersAtTheirLines(tester, content);
      }

      /// Narrower, the lines have more rows.
      await tester.binding.setSurfaceSize(const Size(500, 400));
      await tester.pumpAndSettle();
      expectNumbersAtTheirLines(tester, content);
    });

    testWidgets('they follow the text and its size', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = await textController(
        tester,
        'a\nb\nc\n',
      );

      addTearDown(
        () => mpLocator.mpSettingsController.resetDouble(
          MPSettingID.TextEditor_FontSize,
        ),
      );
      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      final String longer = wrappedText(12);

      await tester.enterText(find.byKey(_textFieldKey), longer);
      await tester.pumpAndSettle();
      expectNumbersAtTheirLines(tester, longer);

      mpLocator.mpSettingsController.setDouble(
        MPSettingID.TextEditor_FontSize,
        20,
      );
      await tester.pumpAndSettle();
      expectNumbersAtTheirLines(tester, longer);
    });

    testWidgets('going to a line below wrapped ones shows it at the top', (
      WidgetTester tester,
    ) async {
      final String content = wrappedText(400);
      final THTextEditorController controller = await textController(
        tester,
        content,
      );

      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();
      controller.scrollToLine(200);
      await tester.pumpAndSettle();

      final Rect gutter = tester.getRect(
        find.byType(THTextEditorLineNumberGutterWidget),
      );

      expectNumbersAtTheirLines(tester, content);
      expect(tester.getTopLeft(find.text('200')).dy, closeTo(gutter.top, 5));
    });

    /// The gutter and the syntax overlay are where the field is.
    void expectFollowersAtTheField(WidgetTester tester) {
      final double offset = textScrollPosition(tester).pixels;
      final ScrollableState overlay = tester.state<ScrollableState>(
        find
            .ancestor(
              of: find.byKey(
                const ValueKey<String>(
                  'THTextEditorWidget|SyntaxOverlayContent',
                ),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final THTextEditorLineNumberGutterWidget gutter = tester
          .widget<THTextEditorLineNumberGutterWidget>(
            find.byType(THTextEditorLineNumberGutterWidget),
          );

      expect(offset, greaterThan(0));
      expect(overlay.position.pixels, closeTo(offset, 1));
      expect(gutter.scrollController.offset, closeTo(offset, 1));
    }

    testWidgets('opening a file at a line near its end aligns the numbers', (
      WidgetTester tester,
    ) async {
      final String content = wrappedText(400);
      final THTextEditorController controller = await textController(
        tester,
        content,
      );

      controller.scrollToLine(395);
      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      expectFollowersAtTheField(tester);
      expectNumbersAtTheirLines(tester, content);
    });

    testWidgets('reopening .th2 text at its end aligns the numbers', (
      WidgetTester tester,
    ) async {
      final String content = wrappedText(400);
      final TH2TextEditController controller = th2TextEditControllerWithSession(
        TH2TextEditFakeOwner(),
        content,
      );

      th2Controllers.add(controller);
      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      final ScrollPosition position = textScrollPosition(tester);

      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      expectFollowersAtTheField(tester);
      expectNumbersAtTheirLines(tester, content);
      await tester.pump(_idle);
    });

    testWidgets(
      'deleting the last lines keeps the other numbers in every frame',
      (WidgetTester tester) async {
        final String shorter = wrappedText(400);
        final String content = '$shorter\nx\nx\nx';
        final THTextEditorController controller = await textController(
          tester,
          content,
        );

        await pumpEditor(tester, controller);
        await tester.pumpAndSettle();

        final ScrollPosition position = textScrollPosition(tester);

        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(_textFieldKey), shorter);

        /// One frame, before the window is measured again: the lines left are
        /// still numbered, where they were.
        await tester.pump();

        final Rect gutter = tester.getRect(
          find.byType(THTextEditorLineNumberGutterWidget),
        );

        for (final String number in <String>['390', '400']) {
          final double y = tester.getCenter(find.text(number)).dy;

          expect(
            y,
            inInclusiveRange(gutter.top, gutter.bottom),
            reason: number,
          );
        }

        expect(find.text('401'), findsNothing);
        await tester.pumpAndSettle();
        expectNumbersAtTheirLines(tester, shorter);
      },
    );

    test('a truncated window keeps the places of its lines', () {
      final THTextEditorLineWindow window = THTextEditorLineWindow.measure(
        _FakeLineGeometry(lineCount: 1000, tallLine: 420),
        firstLine: 400,
        endLine: 600,
        rowHeight: 10,
      );
      final THTextEditorLineWindow truncated = window.truncated(500);

      expect(truncated.firstLine, 400);
      expect(truncated.endLine, 500);

      for (int line = 400; line <= 500; line++) {
        expect(truncated.lineTop(line), window.lineTop(line), reason: '$line');
      }
    });

    test('a window measures only the parts with wrapped lines', () {
      final _FakeLineGeometry geometry = _FakeLineGeometry(
        lineCount: 1000,
        tallLine: 420,
      );
      final THTextEditorLineWindow window = THTextEditorLineWindow.measure(
        geometry,
        firstLine: 400,
        endLine: 600,
        rowHeight: 10,
      );

      expect(geometry.measuredLines, lessThan(20));

      for (int line = 400; line <= 600; line++) {
        expect(window.lineTop(line), geometry.lineTop(line), reason: '$line');
      }

      expect(window.lineTop(399), geometry.lineTop(399));
      expect(window.lineTop(700), geometry.lineTop(700));
    });
  });

  group('typing in a large file', () {
    /// Lines of 1 to 3 rows in the editor of these tests.
    String largeText({
      required int lineCount,
      String lineEnding = '\n',
      bool isEnded = true,
    }) {
      final List<String> lines = <String>[
        for (int line = 0; line < lineCount; line++)
          switch (line % 7) {
            0 => '',
            2 => '  $line ${line + 1} 12.5 180 -3 # ${'word ' * 30}',
            3 => 'comment',
            4 => 'survey "not closed',
            5 => r'  data normal from to \',
            6 => 'endcomment ${'x' * 90}',
            _ => 'survey s$line -title "Survey $line"',
          },
      ];

      return lines.join(lineEnding) + (isEnded ? lineEnding : '');
    }

    /// The edits tried, by name: each gives the new text and the caret.
    final Map<String, (String, int) Function(String text)> edits =
        <String, (String, int) Function(String text)>{
          'a character': (String text) {
            final int offset = text.indexOf('\n', text.length ~/ 2);

            return (text.replaceRange(offset, offset, 'e'), offset + 1);
          },
          'a character at the start of a line': (String text) {
            final int offset = text.indexOf('\n', text.length ~/ 2) + 1;

            return (text.replaceRange(offset, offset, 'e'), offset + 1);
          },
          'a line that gets one more row': (String text) {
            final int offset = text.indexOf('\n', text.length ~/ 2);

            return (
              text.replaceRange(offset, offset, ' word' * 25),
              offset + 125,
            );
          },
          'a line ending': (String text) {
            final int offset = text.indexOf(' ', text.length ~/ 2);

            return (text.replaceRange(offset, offset, '\n'), offset + 1);
          },
          'a line ending removed': (String text) {
            final int offset = text.indexOf('\n', text.length ~/ 2);

            return (text.replaceRange(offset, offset + 1, ''), offset);
          },
          'pasted lines': (String text) {
            final int offset = text.indexOf('\n', text.length ~/ 2) + 1;
            final String pasted = largeText(lineCount: 80);

            return (
              text.replaceRange(offset, offset, pasted),
              offset + pasted.length,
            );
          },
          'removed lines': (String text) {
            final int start = text.indexOf('\n', text.length ~/ 2) + 3;
            final int end = text.indexOf('\n', start + 4000) + 2;

            return (text.replaceRange(start, end, ''), start);
          },
          'the first character': (String text) => ('e$text', 1),
          'the first line removed': (String text) =>
              (text.substring(text.indexOf('\n') + 1), 0),
          'the end of the text': (String text) => ('${text}e', text.length + 1),
          'the last lines removed': (String text) {
            final int end = text.lastIndexOf('\n', text.length - 300) + 1;

            return (text.substring(0, end), end);
          },
          'a replaced text': (String text) =>
              (text.replaceAll('word', 'words and words'), text.length ~/ 2),
        };

    List<int> lineStartsOf(String text) => <int>[
      0,
      for (int offset = 0; offset < text.length; offset++)
        if (text.codeUnitAt(offset) == mpLineFeedByte) offset + 1,
    ];

    EditableTextState field(WidgetTester tester) =>
        tester.state<EditableTextState>(
          find.descendant(
            of: find.byKey(_textFieldKey),
            matching: find.byType(EditableText),
          ),
        );

    /// Each line measured now in the field's layout, with nothing kept.
    THTextEditorFieldLineGeometry measuredNow(
      WidgetTester tester,
      String text,
    ) {
      final RenderEditable renderEditable = field(tester).renderEditable;

      expect(renderEditable.plainText, text);

      return THTextEditorFieldLineGeometry(
        renderEditable: renderEditable,
        lineStarts: lineStartsOf(text),
        lineHeight: renderEditable.preferredLineHeight,
        textLength: text.length,
      );
    }

    /// The numbers, the overlay and the ruler are where a complete measure
    /// puts them.
    void expectPlacesAsMeasuredNow(
      WidgetTester tester,
      String text, {
      required String reason,
    }) {
      final THTextEditorFieldLineGeometry exact = measuredNow(tester, text);
      final int lineCount = exact.lineStarts.length;
      final THTextEditorLineNumberGutterWidget gutter = tester
          .widget<THTextEditorLineNumberGutterWidget>(
            find.byType(THTextEditorLineNumberGutterWidget),
          );
      final THTextEditorLineWindow window = gutter.lineWindow!;

      expect(gutter.lineCount, lineCount, reason: reason);
      expect(
        window.isAt(
          THTextEditorLineWindow.measure(
            exact,
            firstLine: window.firstLine,
            endLine: window.endLine,
            rowHeight: exact.lineHeight,
          ),
        ),
        isTrue,
        reason: reason,
      );

      final THTextEditorSampledLineGeometry ruler =
          rulerWidget(tester).geometry() as THTextEditorSampledLineGeometry;
      final List<int> lines = ruler.measuredLines;
      final int longestGap =
          (lineCount / (mpTextEditorOverviewRulerMaxLineSamples - 1)).ceil();

      expect(lines.first, 0, reason: reason);
      expect(lines.last, lineCount, reason: reason);

      for (int index = 0; index < lines.length; index++) {
        final int line = lines[index];

        expect(
          ruler.lineTop(line),
          exact.lineTop(line),
          reason: '$reason, line $line of $lineCount',
        );

        if (index > 0) {
          expect(
            line - lines[index - 1],
            inInclusiveRange(1, longestGap),
            reason: reason,
          );
        }
      }
    }

    for (final (String name, int lineCount, String lineEnding, bool isEnded)
        in <(String, int, String, bool)>[
          ('a large file', 3000, '\n', true),
          ('a large file of Windows', 3000, '\r\n', true),
          ('a file without a last line ending', 1200, '\n', false),
          ('a file whose lines are all measured', 300, '\n', true),
        ]) {
      testWidgets('$name: each edit places and colors the lines as a complete '
          'measure and coloring do', (WidgetTester tester) async {
        final String saved = largeText(
          lineCount: lineCount,
          lineEnding: lineEnding,
          isEnded: isEnded,
        );
        final _TokensInSpyController controller = _TokensInSpyController(
          projectController: mpLocator.thProjectController,
        );

        await textController(tester, saved, textEditorController: controller);
        await pumpEditor(tester, controller);
        await tester.pumpAndSettle();

        final ScrollPosition position = textScrollPosition(tester);

        position.jumpTo(position.maxScrollExtent / 2);
        await tester.pumpAndSettle();
        expectPlacesAsMeasuredNow(tester, saved, reason: 'at first');

        for (final MapEntry<String, (String, int) Function(String)> edit
            in edits.entries) {
          final (String text, int caret) = edit.value(controller.content);

          field(tester).userUpdateTextEditingValue(
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: caret),
            ),
            SelectionChangedCause.keyboard,
          );
          await tester.pump();
          await tester.pump();

          /// Enter also indents the new line: the buffer has the last word.
          expectPlacesAsMeasuredNow(
            tester,
            controller.content,
            reason: edit.key,
          );
          controller.expectTokensAsWhole(reason: edit.key);
        }

        for (int step = 0; (step < 100) && controller.canUndo; step++) {
          controller.undo();
          await tester.pump();
          await tester.pump();
          expectPlacesAsMeasuredNow(
            tester,
            controller.content,
            reason: 'undo $step',
          );
          controller.expectTokensAsWhole(reason: 'undo $step');
        }
        expect(controller.content, saved);

        /// Another width wraps the lines elsewhere, and a larger text also.
        await tester.binding.setSurfaceSize(const Size(500, 400));
        await tester.pumpAndSettle();
        expectPlacesAsMeasuredNow(tester, saved, reason: 'narrower');

        addTearDown(
          () => mpLocator.mpSettingsController.resetDouble(
            MPSettingID.TextEditor_FontSize,
          ),
        );
        mpLocator.mpSettingsController.setDouble(
          MPSettingID.TextEditor_FontSize,
          26,
        );
        await tester.pumpAndSettle();
        expectPlacesAsMeasuredNow(tester, saved, reason: 'larger text');
      });
    }

    testWidgets('a key colors only the lines around the view', (
      WidgetTester tester,
    ) async {
      final String saved = largeText(lineCount: 20000);
      final _TokensInSpyController controller = _TokensInSpyController(
        projectController: mpLocator.thProjectController,
      );

      await textController(tester, saved, textEditorController: controller);
      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      final ScrollPosition position = textScrollPosition(tester);

      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pumpAndSettle();
      controller.coloredLines = 0;

      final int offset = saved.indexOf('\n', saved.length ~/ 2);
      final String text = saved.replaceRange(offset, offset, 'e');

      field(tester).userUpdateTextEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: offset + 1),
        ),
        SelectionChangedCause.keyboard,
      );
      await tester.pump();
      await tester.pump();

      expect(controller.coloredLines, inInclusiveRange(1, 500));
      controller.expectTokensAsWhole(reason: 'a character');
    });

    testWidgets('a key measures at most 8 lines', (WidgetTester tester) async {
      final String saved = largeText(lineCount: 20000);
      final THTextEditorController controller = await textController(
        tester,
        saved,
      );

      await pumpEditor(tester, controller);
      await tester.pumpAndSettle();

      final ScrollPosition position = textScrollPosition(tester);

      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pumpAndSettle();

      int offset = field(tester).renderEditable
          .getPositionForPoint(const Offset(300, 200))
          .offset;

      /// Typed, then a new line, then both removed, one key at a time.
      for (final String key in <String>['e', '7', '\n', 'e', '', '', '', '']) {
        final String text = controller.content;
        final bool isBackspace = key.isEmpty;
        final String newText = isBackspace
            ? text.replaceRange(offset - 1, offset, '')
            : text.replaceRange(offset, offset, key);

        offset += isBackspace ? -1 : 1;
        THTextEditorFieldLineGeometry.measureCount = 0;
        field(tester).userUpdateTextEditingValue(
          TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: offset),
          ),
          SelectionChangedCause.keyboard,
        );
        offset = field(tester).textEditingValue.selection.baseOffset;
        await tester.pump();
        await tester.pump();

        final int measuredLines = THTextEditorFieldLineGeometry.measureCount;

        expect(measuredLines, inInclusiveRange(1, 8), reason: '"$key"');
        expectPlacesAsMeasuredNow(tester, controller.content, reason: '"$key"');
      }
    });
  });

  group('THTextEditorLineEdit', () {
    THTextEditorLineEdit between(String oldText, String newText) {
      List<int> lineStartsOf(String text) => <int>[
        0,
        for (int offset = 0; offset < text.length; offset++)
          if (text[offset] == '\n') offset + 1,
      ];

      return THTextEditorLineEdit.between(
        oldText: oldText,
        oldLineStarts: lineStartsOf(oldText),
        newText: newText,
        newLineStarts: lineStartsOf(newText),
      );
    }

    test('leaves out only lines that are the same in both texts', () {
      final List<String> texts = <String>[
        '',
        '\n',
        '\n\n',
        'a',
        'a\n',
        'a\nb',
        'a\nb\n',
        'a\nb\nc',
        'a\nc',
        'ab\nc',
        'a\na\na\n',
        'a\na\na\na\n',
        'b\na\na',
        'a\r\nb\r\nc',
        'a\r\nc',
        'a\nb\r\nc',
      ];

      for (final String oldText in texts) {
        for (final String newText in texts) {
          final THTextEditorLineEdit edit = between(oldText, newText);
          final List<String> oldLines = oldText.split('\n');
          final List<String> newLines = newText.split('\n');
          final String reason = '"$oldText" to "$newText"'
              .replaceAll('\n', r'\n')
              .replaceAll('\r', r'\r');

          expect(edit.oldEndLine, greaterThan(edit.firstLine), reason: reason);
          expect(edit.newEndLine, greaterThan(edit.firstLine), reason: reason);
          expect(
            newLines.sublist(0, edit.firstLine),
            oldLines.sublist(0, edit.firstLine),
            reason: reason,
          );
          expect(
            newLines.sublist(edit.newEndLine),
            oldLines.sublist(edit.oldEndLine),
            reason: reason,
          );
        }
      }
    });

    test('a character typed in a line changes only that line', () {
      final THTextEditorLineEdit edit = between('a\nb\nc\n', 'a\nbx\nc\n');

      expect(edit.firstLine, 1);
      expect(edit.oldEndLine, 2);
      expect(edit.newEndLine, 2);
    });
  });

  group('THTextEditorLineMeasures', () {
    test('the ruler measures all its lines again once it has too many', () {
      const int maxSamples = 8;
      int lineCount = 100;
      THTextEditorLineMeasures measures = THTextEditorLineMeasures(
        exact: _FakeLineGeometry(lineCount: lineCount),
        lineCount: lineCount,
        rowHeight: 10,
        maxSamples: maxSamples,
      );

      expect(measures.samples().measuredLines, hasLength(maxSamples));

      /// Lines added one by one at the same place, then at others.
      for (int added = 0; added < 500; added++) {
        final int line = (added < 250) ? 50 : ((added * 37) % lineCount);

        lineCount++;

        final _FakeLineGeometry exact = _FakeLineGeometry(lineCount: lineCount);

        measures = measures.afterEdit(
          THTextEditorLineEdit(
            firstLine: line,
            oldEndLine: line + 1,
            newEndLine: line + 2,
          ),
          newExact: exact,
        );

        final List<int> lines = measures.samples().measuredLines;

        expect(lines.length, lessThanOrEqualTo((2 * maxSamples) + 2));
        expect(lines.first, 0);
        expect(lines.last, lineCount);

        for (final int sample in lines) {
          expect(measures.samples().lineTop(sample), sample * 10.0);
        }
      }
    });
  });

  group('savedContent', () {
    test('a project file follows its saves', () async {
      tempDir = THProjectControllerTestAux.copyFixtureToTemp(
        'multiple-sources',
      );

      final String thconfigPath = p.join(tempDir!.path, 'thconfig');
      final String caveOnePath = p.join(tempDir!.path, 'cave_one.th');

      await mpLocator.thProjectController.openProject(thconfigPath);
      addTearDown(mpLocator.thProjectController.closeProject);

      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      textControllers.add(controller);
      await controller.loadFile(caveOnePath);
      expect(controller.savedContent, 'survey one\nendsurvey\n');

      controller.setContent('survey renamed\nendsurvey\n');
      expect(controller.savedContent, 'survey one\nendsurvey\n');

      await controller.save();
      expect(controller.isDirty, isFalse);
      expect(controller.savedContent, 'survey renamed\nendsurvey\n');
    });

    test('a file outside the project is its text on disk', () async {
      tempDir = Directory.systemTemp.createTempSync('mapiah_overview_ruler_');

      final String path = p.join(tempDir!.path, 'loose.th');

      File(path).writeAsStringSync('a\nb\n');

      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      textControllers.add(controller);
      await controller.loadFile(path);
      controller.setContent('a\nB\n');
      expect(controller.savedContent, 'a\nb\n');
    });
  });

  group('THTextEditorSampledLineGeometry', () {
    /// Line `n` is `n * 10` from the top, except that line 5 wraps to 3 rows.
    final THTextEditorOverviewRulerGeometry wrapped = _FakeLineGeometry(
      lineCount: 12,
      tallLine: 5,
    );

    test('with few lines, measures every one exactly', () {
      final THTextEditorSampledLineGeometry geometry =
          THTextEditorSampledLineGeometry.measure(
            wrapped,
            lineCount: 12,
            maxSamples: 20,
          );

      for (int line = 0; line <= 12; line++) {
        expect(geometry.lineTop(line), wrapped.lineTop(line), reason: '$line');
      }
      expect(geometry.textHeight, wrapped.textHeight);
      expect(geometry.measuredLineCount, 13);
    });

    test('with many lines, measures a few and interpolates', () {
      final _FakeLineGeometry uniform = _FakeLineGeometry(lineCount: 10000);
      final THTextEditorSampledLineGeometry geometry =
          THTextEditorSampledLineGeometry.measure(
            uniform,
            lineCount: 10000,
            maxSamples: 64,
          );

      expect(geometry.measuredLineCount, lessThanOrEqualTo(66));
      expect(uniform.measuredLines, geometry.measuredLineCount);

      for (final int line in <int>[0, 1, 1234, 5000, 9998, 9999, 10000]) {
        expect(
          geometry.lineTop(line),
          moreOrLessEquals(uniform.lineTop(line)),
          reason: '$line',
        );
      }
    });

    test('interpolated tops never go backwards', () {
      final _FakeLineGeometry tall = _FakeLineGeometry(
        lineCount: 1000,
        tallLine: 500,
      );
      final THTextEditorSampledLineGeometry geometry =
          THTextEditorSampledLineGeometry.measure(
            tall,
            lineCount: 1000,
            maxSamples: 16,
          );
      double previous = -1;

      for (int line = 0; line <= 1000; line++) {
        final double top = geometry.lineTop(line);

        expect(top, greaterThanOrEqualTo(previous), reason: '$line');
        previous = top;
      }
      expect(geometry.lineTop(1000), tall.textHeight);
    });
  });
}

/// Counts the lines the editor asks the tokens of.
class _TokensInSpyController extends THTextEditorController {
  int coloredLines = 0;

  List<THTextEditorToken> _lastTokens = const <THTextEditorToken>[];

  (int, int) _lastRange = (0, 0);

  _TokensInSpyController({required super.projectController});

  @override
  List<THTextEditorToken> Function(int start, int end) get tokensIn {
    final String text = content;
    final List<THTextEditorToken> Function(int start, int end) tokensIn =
        super.tokensIn;

    return (int start, int end) {
      coloredLines += '\n'.allMatches(text.substring(start, end)).length + 1;
      _lastRange = (start, end);

      return _lastTokens = tokensIn(start, end);
    };
  }

  /// The tokens last given are those of the whole text in their range.
  void expectTokensAsWhole({required String reason}) {
    final (int start, int end) = _lastRange;

    expect(end, greaterThan(start), reason: reason);
    expect(
      _lastTokens,
      tokenizeTherionText(content).where(
        (THTextEditorToken token) =>
            (token.start >= start) && (token.end <= end),
      ),
      reason: reason,
    );
  }
}

/// Lines 10 high, except [tallLine], 30 high, as a line wrapped to 3 rows;
/// counts the lines it measures.
class _FakeLineGeometry implements THTextEditorOverviewRulerGeometry {
  final int lineCount;

  final int? tallLine;

  int measuredLines = 0;

  _FakeLineGeometry({required this.lineCount, this.tallLine});

  double _top(int line) {
    final int? tall = tallLine;

    return (line * 10.0) + (((tall != null) && (line > tall)) ? 20.0 : 0.0);
  }

  @override
  double lineTop(int line) {
    measuredLines++;

    return _top(line);
  }

  @override
  double get textHeight => _top(lineCount);
}

/// Lines of 10 pixels, except line 2, which takes 3 rows.
class _WrappedLineGeometry implements THTextEditorOverviewRulerGeometry {
  const _WrappedLineGeometry();

  @override
  double lineTop(int line) => (line * 10) + ((line > 2) ? 20 : 0);

  @override
  double get textHeight => lineTop(9);
}
