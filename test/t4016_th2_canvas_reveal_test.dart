// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  line wall -id wide\n'
    '    -500 0\n'
    '    500 0\n'
    '  endline\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 5 5 station -id p3\n'
    '  point 1000 1000 station -id far\n'
    'endscrap\n';

const Size _screen = Size(100, 100);

Rect _visible(TH2FileEditController controller) => Rect.fromPoints(
  controller.offsetScreenToCanvas(Offset.zero),
  controller.offsetScreenToCanvas(Offset(_screen.width, _screen.height)),
);

bool _contains(Rect outer, Rect inner) =>
    (inner.left >= outer.left - 1e-6) &&
    (inner.right <= outer.right + 1e-6) &&
    (inner.top >= outer.top - 1e-6) &&
    (inner.bottom <= outer.bottom + 1e-6);

void _select(TH2FileEditController controller, String thID) {
  final THElement element = controller.th2File.elementByTHID(thID);

  controller.setActiveScrap(element.parentMPID);
  controller.selectionController.setSelectedElements(<THElement>[
    element,
  ], setState: true);
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  setUp(TH2TextModeTestAux.setUp);

  Future<TH2FileEditController> openLaidOut() async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    controller.updateScreenSize(_screen);
    controller.setCanvasScale(1.0);

    return controller;
  }

  test('revealSelection pans just enough to show an off-screen selection, '
      'keeping the scale', () async {
    final TH2FileEditController controller = await openLaidOut();

    _select(controller, 'far');
    controller.revealSelection();

    final Rect target = controller.selectionController
        .getSelectedElementsBoundingBoxOnCanvas();
    final Rect visible = _visible(controller);

    expect(controller.canvasScale, 1.0);
    expect(_contains(visible, target), isTrue);
    // Minimal pan: the target sits near the view's edge, not at its center.
    expect(
      (visible.center - target.center).distance,
      greaterThan(_screen.width / 4),
    );
  });

  test('revealSelection leaves a visible selection alone', () async {
    final TH2FileEditController controller = await openLaidOut();

    _select(controller, 'p1');

    final double centerX = controller.canvasCenterX;
    final double centerY = controller.canvasCenterY;

    controller.revealSelection();

    expect(controller.canvasCenterX, centerX);
    expect(controller.canvasCenterY, centerY);
    expect(controller.canvasScale, 1.0);
  });

  test('revealSelection zooms out when the selection does not fit', () async {
    final TH2FileEditController controller = await openLaidOut();

    _select(controller, 'wide');
    controller.revealSelection();

    expect(controller.canvasScale, lessThan(1.0));
    expect(
      _contains(
        _visible(controller),
        controller.selectionController.getSelectedElementsBoundingBoxOnCanvas(),
      ),
      isTrue,
    );
  });

  test('revealScraps shows the whole scrap, zooming out if needed', () async {
    final TH2FileEditController controller = await openLaidOut();
    final int s2 = controller.th2File.elementByTHID('p3').parentMPID;

    controller.revealScraps(<int>[s2]);

    final Rect scrapBox = controller.th2File
        .scrapByMPID(s2)
        .getBoundingBox(controller)!;

    expect(controller.canvasScale, lessThan(1.0));
    expect(_contains(_visible(controller), scrapBox), isTrue);
  });

  test('a reveal before the first layout waits for it, and a newer reveal '
      'replaces it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
      openTab: false,
    );

    _select(controller, 'far');
    controller.revealSelection();

    final int s1 = controller.th2File.elementByTHID('p1').parentMPID;

    controller.revealScraps(<int>[s1]);

    controller.updateScreenSize(_screen);
    controller.setCanvasScale(1.0);
    controller.applyPendingReveal();

    final Rect visible = _visible(controller);
    final Rect s1Box = controller.th2File
        .scrapByMPID(s1)
        .getBoundingBox(controller)!;
    final Rect farBox = controller.selectionController
        .getSelectedElementsBoundingBoxOnCanvas();

    expect(_contains(visible, s1Box), isTrue);
    expect(_contains(visible, farBox), isFalse);

    // Taken once.
    final double centerX = controller.canvasCenterX;

    controller.applyPendingReveal();
    expect(controller.canvasCenterX, centerX);
  });
}
