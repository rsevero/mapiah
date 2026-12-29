// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/widgets/mp_station_hover_tooltip_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(400, 300);

const String _fixture = '''encoding utf-8
scrap s1
  point 10 10 station -name p1
  point 40 10 label -text "abc"
  point -40 20 stalactite
  line wall -id w1
    -80 -60
    80 -60
  endline
  line slope
    -80 60
    0 40 20 70 80 60
  endline
  line border -id b1 -close on
    -30 -30
    30 -30
    30 -5
    -30 -30
  endline
  area water
    b1
  endarea
endscrap
''';
const String _otherScrap = '''scrap s2
  point 20 20 station -name p2
endscrap
''';

/// Moving the selected elements doesn't prepare the rest of the drawing again.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openDrawing({
    bool hasOtherScrap = false,
  }) async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4263.th2'),
          fileBytes: Uint8List.fromList(
            utf8.encode(hasOtherScrap ? '$_fixture$_otherScrap' : _fixture),
          ),
        );

    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(2.0);
    controller.centerCanvasOn(Offset.zero);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);

    return controller;
  }

  /// The current recording, observed as the canvas does.
  MPCanvasRecording Function() observe(TH2FileEditController controller) {
    late MPCanvasRecording recording;

    addTearDown(
      mobx.autorun((_) {
        recording = controller.baseLayersRecordingAux.recording;
      }).call,
    );

    return () => recording;
  }

  Future<Uint8List> pixels(
    TH2FileEditController controller,
    List<CustomPainter> painters,
  ) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();

    THElementsPainter(
      painters: painters,
      th2FileEditController: controller,
    ).paint(Canvas(recorder), _screenSize);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      _screenSize.width.toInt(),
      _screenSize.height.toInt(),
    );
    final ByteData bytes = (await image.toByteData())!;

    image.dispose();
    picture.dispose();

    return bytes.buffer.asUint8List();
  }

  /// [recording] draws the same as painters built from nothing.
  Future<void> expectUpToDate(
    TH2FileEditController controller,
    MPCanvasRecording recording,
  ) async {
    final List<CustomPainter> fresh = MPBaseLayersPaintersAux(
      th2FileEditController: controller,
    ).painters(ideBridgeController: null, onImageLoading: (_, _) {});

    final List<CustomPainter> all = <CustomPainter>[
      ...controller
          .baseLayersRecordingAux
          .imagesAndInactiveScrapsRecording
          .painters,
      ...recording.painters,
    ];

    expect(all, hasLength(fresh.length));

    final Uint8List drawn = await pixels(controller, all);

    expect(drawn.any((int value) => value != 0), isTrue);
    expect(drawn, await pixels(controller, fresh));
  }

  int keptCount(MPCanvasRecording before, MPCanvasRecording after) {
    final Set<CustomPainter> old = Set<CustomPainter>.identity()
      ..addAll(before.painters);

    return after.painters.where(old.contains).length;
  }

  const Offset delta = Offset(15, 12);

  void select(TH2FileEditController controller, THElement element) => controller
      .selectionController
      .setSelectedElements(<THElement>[element], setState: true);

  /// Drags the selection from [start], in canvas coordinates, as the mouse
  /// does.
  void drag(TH2FileEditController controller, Offset start) {
    controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(start),
        buttons: kPrimaryButton,
      ),
    );
    for (final double part in const <double>[0.05, 0.5, 1.0]) {
      controller.stateController.onPrimaryButtonDragUpdate(
        PointerMoveEvent(
          position: controller.offsetCanvasToScreen(start + (delta * part)),
          buttons: kPrimaryButton,
        ),
      );
    }
    controller.stateController.onPrimaryButtonDragEnd(
      PointerUpEvent(position: controller.offsetCanvasToScreen(start + delta)),
    );
  }

  Offset positionOf(TH2FileEditController controller, THElement element) =>
      switch (controller.th2File.elementByMPID(element.mpID)) {
        final THPoint point => point.position.coordinates,
        final THLine line =>
          line.getLineSegments(controller.th2File).first.endPoint.coordinates,
        _ => throw ArgumentError.value(element),
      };

  test('dragging a selected point or line, also a border line of an area, '
      'leaves the base layers as they are', () async {
    final TH2FileEditController controller = await openDrawing();
    final MPCanvasRecording Function() current = observe(controller);
    final int all = current().painters.length;

    for (final THElement element in <THElement>[
      controller.th2File.getPoints().first,
      ...controller.th2File.getLines(),
    ]) {
      select(controller, element);

      final MPCanvasRecording selected = current();
      final Offset start = positionOf(controller, element);

      drag(controller, start);
      expect(
        positionOf(controller, element),
        within<Offset>(distance: 0.01, from: start + delta),
      );
      expect(current(), same(selected));
      await expectUpToDate(controller, current());

      /// Only the moved element comes back.
      controller.selectionController.deselectAllElements();
      expect(current().painters, hasLength(all));
      expect(keptCount(selected, current()), selected.painters.length);
      expect(current().change, isNotNull);
      await expectUpToDate(controller, current());
    }
  });

  test(
    'dragging a selected area prepares again only its border lines',
    () async {
      final TH2FileEditController controller = await openDrawing();
      final MPCanvasRecording Function() current = observe(controller);

      select(controller, controller.th2File.getAreas().single);

      final MPCanvasRecording selected = current();

      drag(controller, const Offset(-30, -30));
      expect(current(), isNot(same(selected)));
      expect(current().change, isNotNull);
      expect(
        keptCount(selected, current()),
        greaterThanOrEqualTo(selected.painters.length - 2),
      );
      expect(
        keptCount(selected, current()),
        lessThan(selected.painters.length),
      );
      await expectUpToDate(controller, current());

      controller.selectionController.deselectAllElements();
      await expectUpToDate(controller, current());
    },
  );

  test(
    'moving an element that is not selected draws it in its new place',
    () async {
      final TH2FileEditController controller = await openDrawing();
      final MPCanvasRecording Function() current = observe(controller);
      final MPCanvasRecording before = current();
      final THPoint point = controller.th2File.getPoints().first;

      controller.execute(
        MPMovePointCommand.fromDeltaOnCanvas(
          pointMPID: point.mpID,
          fromPosition: point.position,
          deltaOnCanvas: delta,
          fromOriginalLineInTH2File: point.originalLineInTH2File,
        ),
      );
      expect(keptCount(before, current()), before.painters.length - 1);
      await expectUpToDate(controller, current());
    },
  );

  test('undoing a move, moving an element of another scrap, or a move after a '
      'command not seen yet prepares all again', () async {
    final TH2FileEditController controller = await openDrawing(
      hasOtherScrap: true,
    );
    final MPCanvasRecording Function() current = observe(controller);
    final THPoint point = controller.th2File.getPoints().first;

    select(controller, point);
    drag(controller, positionOf(controller, point));

    MPCanvasRecording before = current();

    controller.undo();
    expect(keptCount(before, current()), 0);
    await expectUpToDate(controller, current());

    final THPoint otherScrapPoint = controller.th2File.getPoints().last;

    before = current();
    controller.execute(
      MPMovePointCommand.fromDeltaOnCanvas(
        pointMPID: otherScrapPoint.mpID,
        fromPosition: otherScrapPoint.position,
        deltaOnCanvas: delta,
        fromOriginalLineInTH2File: otherScrapPoint.originalLineInTH2File,
      ),
    );
    expect(keptCount(before, current()), 0);
    await expectUpToDate(controller, current());

    select(controller, controller.th2File.getPoints().first);
    before = current();
    controller.bumpModelRevision();
    drag(controller, positionOf(controller, point));
    controller.selectionController.deselectAllElements();
    expect(keptCount(before, current()), 0);
  });

  test('a move that changes the size of the drawing, and so the background of '
      'the other scraps, prepares all again', () async {
    final TH2FileEditController controller = await openDrawing(
      hasOtherScrap: true,
    );
    final MPCanvasRecording Function() current = observe(controller);

    for (final (THElement element, bool changesSize) in <(THElement, bool)>[
      (controller.th2File.getPoints().first, false),
      (controller.th2File.getLines().first, true),
    ]) {
      select(controller, element);

      final MPCanvasRecording selected = current();

      drag(controller, positionOf(controller, element));
      expect(
        keptCount(selected, current()),
        changesSize ? 0 : selected.painters.length,
      );
      await expectUpToDate(controller, current());
      controller.selectionController.deselectAllElements();
      await expectUpToDate(controller, current());
    }
  });

  testWidgets('the name of a station moved away from under the mouse pointer '
      'is hidden', (WidgetTester tester) async {
    final TH2FileEditController controller = (await tester.runAsync(
      openDrawing,
    ))!;
    final THPoint station = controller.th2File.getPoints().first;
    final Offset start = positionOf(controller, station);

    controller.performSetMousePosition(controller.offsetCanvasToScreen(start));
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: <Widget>[
            MPStationHoverTooltipWidget(th2FileEditController: controller),
          ],
        ),
      ),
    );
    expect(find.byType(Text), findsWidgets);

    /// As the arrow keys do, with the mouse still.
    select(controller, station);
    controller.execute(
      MPMovePointCommand.fromDeltaOnCanvas(
        pointMPID: station.mpID,
        fromPosition: station.position,
        deltaOnCanvas: delta,
        fromOriginalLineInTH2File: station.originalLineInTH2File,
      ),
    );
    await tester.pump();
    expect(find.byType(Text), findsNothing);
  });
}
