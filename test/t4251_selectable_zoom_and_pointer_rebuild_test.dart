// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_painter_aux.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/th2_file_canvas_layers_widget.dart';
import 'package:mapiah/src/widgets/th2_file_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point -150 0 station -id p1 -name 1\n'
    '  line wall -id l1\n'
    '    -100 0\n'
    '    100 0\n'
    '  endline\n'
    '  line wall -id l2\n'
    '    -100 200\n'
    '    -50 200 50 200 100 200\n'
    '  endline\n'
    'endscrap\n';

/// Out of the box of the lines with the tolerance at 100%, 7, and inside it
/// at 25%, 28.
const Offset _awayFromStraightLine = Offset(0, 20);
const Offset _awayFromBezierCurve = Offset(0, 220);

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  Future<void> loadDrawing() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4251.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
  }

  MPSelectable selectable(String thID) => controller.selectionController
      .getMPSelectableElements()[controller.th2File.mpIDByTHID(thID)!]!;

  group('the selectable elements', () {
    setUp(() async {
      await loadDrawing();
      controller.updateScreenSize(const Size(800, 600));
      controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
      controller.setCanvasScale(1.0);
      controller.centerCanvasOn(Offset.zero);
    });

    test('follow the selection tolerance of the zoom', () {
      expect(selectable('l1').contains(_awayFromStraightLine), isFalse);
      expect(selectable('l2').contains(_awayFromBezierCurve), isFalse);

      /// These calculate what each line segment keeps.
      expect(selectable('l1').contains(Offset.zero), isTrue);
      expect(selectable('l2').contains(const Offset(0, 200)), isTrue);

      controller.setCanvasScale(0.25);
      expect(selectable('l1').contains(_awayFromStraightLine), isTrue);
      expect(selectable('l2').contains(_awayFromBezierCurve), isTrue);

      controller.setCanvasScale(1.0);
      expect(selectable('l1').contains(_awayFromStraightLine), isFalse);
      expect(selectable('l2').contains(_awayFromBezierCurve), isFalse);
    });

    test('keep their boxes in a pan, but not in a zoom', () {
      final Rect box = selectable('p1').boundingBox;

      controller.centerCanvasOn(const Offset(10, 10));
      expect(selectable('p1').boundingBox, same(box));

      controller.setCanvasScale(2.0);
      expect(selectable('p1').boundingBox.width, box.width / 2);
    });

    test('also follow the zoom for the points of the edited line', () {
      controller.selectionController.setSelectedElements(<THElement>[
        controller.th2File.elementByTHID('l1'),
      ]);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
      controller.selectionController.updateSelectableEndAndControlPoints();

      final MPSelectableEndControlPoint point =
          controller.selectionController.selectableEndControlPoints.first;
      final double width = point.boundingBox.width;

      controller.setCanvasScale(2.0);
      expect(point.boundingBox.width, width / 2);
    });
  });

  testWidgets('changing the mouse pointer does not rebuild the canvas', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(loadDrawing);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pump();

    final Finder layers = find.byKey(
      ValueKey<String>('TH2FileCanvasLayersWidget|${controller.th2FileMPID}'),
    );
    final Widget before = tester.widget<TH2FileCanvasLayersWidget>(layers);

    controller.setCanvasCursor(SystemMouseCursors.click);
    await tester.pump();

    expect(
      tester
          .widgetList<MouseRegion>(
            find.ancestor(of: layers, matching: find.byType(MouseRegion)),
          )
          .map((MouseRegion region) => region.cursor),
      contains(SystemMouseCursors.click),
    );
    expect(tester.widget(layers), same(before));
  });

  testWidgets(
    'in the dark theme, the background follows the visualization method at '
    'once',
    (WidgetTester tester) async {
      await tester.runAsync(loadDrawing);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: TH2FileWidget(
              key: const ValueKey<String>('TH2FileWidget'),
              th2FileEditController: controller,
            ),
          ),
        ),
      );
      await tester.pump();

      final MPSettingsController settings = mpLocator.mpSettingsController;
      final MPTH2EditVisualizationMethod original =
          settings.tH2EditVisualizationMethod;

      addTearDown(
        () =>
            settings.setEnum(MPSettingID.TH2Edit_VisualizationMethod, original),
      );

      for (final MPTH2EditVisualizationMethod method
          in MPTH2EditVisualizationMethod.values) {
        settings.setEnum(MPSettingID.TH2Edit_VisualizationMethod, method);
        await tester.pump();

        final Container background = tester.widget<Container>(
          find
              .ancestor(
                of: find.byKey(
                  ValueKey<String>(
                    'TH2FileWidgetStack|${controller.th2FileMPID}',
                  ),
                ),
                matching: find.byType(Container),
              )
              .first,
        );

        expect(
          background.color,
          MPPainterAux.canvasInteriorColor(Brightness.dark, method),
        );
      }
    },
  );
}
