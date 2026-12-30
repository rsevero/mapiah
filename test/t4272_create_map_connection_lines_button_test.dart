// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th2_file_edit_state_context_fabs/non_empty_selection_panel.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id p1 -name 1\n'
    '  point 400 400 section -id x1 -scrap s1-xs-1\n'
    'endscrap\n';

final Finder _button = find.byWidgetPredicate(
  (Widget widget) =>
      (widget is FloatingActionButton) &&
      (widget.heroTag == 'test_ctx_create_map_connection_lines'),
);

/// The _Create map connection lines_ button acts as its key does.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: 't4272.th2',
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
  });

  void select(String thID) {
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.elementByMPID(controller.th2File.mpIDByTHID(thID)!),
    ], setState: true);
  }

  Iterable<THLine> connections() => controller.th2File.elements.values
      .whereType<THLine>()
      .where((THLine line) => line.lineType == THLineType.mapConnection);

  bool isEnabled(WidgetTester tester) =>
      tester.widget<FloatingActionButton>(_button).onPressed != null;

  Future<void> pumpPanel(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TH2FileEditNonEmptySelectionContextFABsPanel(
            heroPrefix: 'test',
            th2FileEditController: controller,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'it draws the line of the selected section, and undo removes it',
    (WidgetTester tester) async {
      select('x1');
      await pumpPanel(tester);
      expect(isEnabled(tester), isTrue);
      expect(connections(), isEmpty);

      await tester.tap(_button);
      await tester.pump();
      expect(connections(), hasLength(1));

      controller.undo();
      expect(connections(), isEmpty);
    },
  );

  testWidgets('it is enabled only while a section point is selected', (
    WidgetTester tester,
  ) async {
    select('p1');
    await pumpPanel(tester);
    expect(isEnabled(tester), isFalse);

    select('x1');
    await tester.pump();
    expect(isEnabled(tester), isTrue);

    select('p1');
    await tester.pump();
    expect(isEnabled(tester), isFalse);
  });
}
