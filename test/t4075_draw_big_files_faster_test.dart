// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_segments_culling_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
  point 5 5 station -name p1
  line wall -id near
    0 0
    10 0
    10 10
  endline
  line wall -id far
    10000 10000
    10010 10000
  endline
endscrap
''';

/// Logs the canvas calls a painter makes.
class _CallLogCanvas implements Canvas {
  final List<Invocation> calls = <Invocation>[];

  Iterable<Invocation> callsTo(Symbol memberName) =>
      calls.where((Invocation call) => call.memberName == memberName);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);

    return null;
  }
}

/// Counts its paints.
class _CountingPainter extends CustomPainter implements MPCullablePainter {
  int paintCount = 0;
  Rect? lastCullArea;

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    paintCount++;
    lastCullArea = cullArea;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LinePainters with MPLinePaintingMixin {}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Size screenSize = Size(800, 600);
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4075.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.updateScreenSize(screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  });

  THLinePainter linePainter(String thID) {
    final THLine line = controller.th2File.elementByMPID(
      controller.th2File.mpIDByTHID(thID)!,
    ) as THLine;

    return _LinePainters()
        .getLinePainters(
          line: line,
          isLineSelected: false,
          showLineDirectionTicks: false,
          isFromActiveScrap: true,
          th2FileEditController: controller,
        )
        .single;
  }

  void paintRecorded(THElementsPainter painter) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();

    painter.paint(Canvas(recorder), screenSize);
    recorder.endRecording().dispose();
  }

  test('line points are drawn with one round-point call per line, not one '
      'circle each', () {
    final THLinePainter painter = linePainter('near');
    final _CallLogCanvas canvas = _CallLogCanvas();

    expect(painter.showLinePoints, isTrue);

    painter.paint(canvas, screenSize);

    expect(canvas.callsTo(#drawCircle), isEmpty);

    final List<Invocation> pointCalls = canvas
        .callsTo(#drawRawPoints)
        .where(
          (Invocation call) =>
              call.positionalArguments[0] == ui.PointMode.points,
        )
        .toList();

    expect(pointCalls, hasLength(1));
    expect(
      pointCalls.single.positionalArguments[1],
      orderedEquals(<double>[0, 0, 10, 0, 10, 10]),
    );

    final Paint pointsPaint = pointCalls.single.positionalArguments[2];

    expect(pointsPaint.strokeCap, StrokeCap.round);
    expect(
      pointsPaint.strokeWidth,
      closeTo(
        controller.lineThicknessOnCanvas *
            mpLinePointRadiusToLineThicknessFactor *
            2,
        1e-9,
      ),
    );
  });

  test('a line or point outside the cull area draws nothing; inside, it '
      'draws as paint does', () {
    final THLinePainter painter = linePainter('far');
    const Rect nearArea = Rect.fromLTRB(-100, -100, 100, 100);
    const Rect farArea = Rect.fromLTRB(9900, 9900, 10100, 10100);
    final _CallLogCanvas outside = _CallLogCanvas();
    final _CallLogCanvas inside = _CallLogCanvas();
    final _CallLogCanvas painted = _CallLogCanvas();

    painter.paintWithin(outside, screenSize, nearArea);
    painter.paintWithin(inside, screenSize, farArea);
    painter.paint(painted, screenSize);

    expect(outside.calls, isEmpty);
    expect(inside.calls, isNotEmpty);
    expect(
      inside.calls.map((Invocation call) => call.memberName),
      orderedEquals(painted.calls.map((Invocation call) => call.memberName)),
    );

    final THPoint point = controller.th2File
        .getScraps()
        .single
        .childrenMPIDs
        .map(controller.th2File.elementByMPID)
        .whereType<THPoint>()
        .single;
    final THPointPainter pointPainter = THPointPainter(
      position: point.position.coordinates,
      pointPaint: controller.visualController.getUnselectedPointPaint(
        point: point,
        isFromActiveScrap: true,
      ),
      th2FileEditController: controller,
    );
    final _CallLogCanvas pointOutside = _CallLogCanvas();
    final _CallLogCanvas pointInside = _CallLogCanvas();

    pointPainter.paintWithin(pointOutside, screenSize, farArea);
    pointPainter.paintWithin(pointInside, screenSize, nearArea);

    expect(pointOutside.calls, isEmpty);
    expect(pointInside.calls, isNotEmpty);
  });

  test('XVI segments are drawn only in the chunks that overlap the cull '
      'area', () {
    const int segmentsPerCluster = mpXVISegmentsPerCullingChunk;
    final Float32List segments = Float32List(segmentsPerCluster * 2 * 4);

    for (int i = 0; i < segmentsPerCluster; i++) {
      segments.setAll(i * 4, <double>[0, 0, 1, 1]);
      segments.setAll((segmentsPerCluster + i) * 4, <double>[
        10000,
        10000,
        10001,
        10001,
      ]);
    }

    List<int> drawnLengths(Rect? cullArea) {
      final _CallLogCanvas canvas = _CallLogCanvas();

      MPSegmentsCullingAux.drawSegments(
        canvas: canvas,
        segments: segments,
        paint: Paint(),
        cullArea: cullArea,
      );

      return canvas
          .callsTo(#drawRawPoints)
          .map(
            (Invocation call) =>
                (call.positionalArguments[1] as Float32List).length,
          )
          .toList();
    }

    expect(drawnLengths(null), <int>[segments.length]);
    expect(drawnLengths(const Rect.fromLTRB(-10, -10, 10, 10)), <int>[
      segments.length ~/ 2,
    ]);
    expect(drawnLengths(const Rect.fromLTRB(-10, -10, 20000, 20000)), <int>[
      segments.length,
    ]);
    expect(drawnLengths(const Rect.fromLTRB(500, 500, 600, 600)), isEmpty);
  });

  test('a pan keeps the redraw trigger of reused drawings; a zoom changes '
      'it; both notify the canvas transform', () {
    final int allBefore = controller.redrawTriggerAllElements;
    final int exceptPanBefore = controller.redrawTriggerAllElementsExceptPan;
    int notifications = 0;

    void listener() => notifications++;

    controller.canvasTransformNotifier.addListener(listener);
    addTearDown(
      () => controller.canvasTransformNotifier.removeListener(listener),
    );

    controller.moveCanvasByScreenDelta(const Offset(10, 0));

    expect(controller.redrawTriggerAllElements, isNot(allBefore));
    expect(controller.redrawTriggerAllElementsExceptPan, exceptPanBefore);
    expect(notifications, 1);

    controller.setCanvasScale(2.0);

    expect(
      controller.redrawTriggerAllElementsExceptPan,
      isNot(exceptPanBefore),
    );
    expect(notifications, 2);
  });

  test('a reused recording is drawn again on pans inside its area and made '
      'again on a pan out of it or a zoom', () {
    final _CountingPainter counting = _CountingPainter();
    final THElementsPainter painter = THElementsPainter(
      painters: <CustomPainter>[counting],
      th2FileEditController: controller,
      reuseRecording: true,
    );

    paintRecorded(painter);
    expect(counting.paintCount, 1);

    final Rect visibleArea = controller.visibleCanvasArea;

    expect(counting.lastCullArea!.contains(visibleArea.topLeft), isTrue);
    expect(counting.lastCullArea!.contains(visibleArea.bottomRight), isTrue);

    controller.moveCanvasByScreenDelta(
      Offset(screenSize.width * mpCanvasRecordingMarginFactor / 2, 0),
    );
    paintRecorded(painter);
    expect(counting.paintCount, 1);

    controller.moveCanvasByScreenDelta(Offset(screenSize.width * 2, 0));
    paintRecorded(painter);
    expect(counting.paintCount, 2);

    controller.setCanvasScale(2.0);
    paintRecorded(painter);
    expect(counting.paintCount, 3);
  });

  test('without reuseRecording, every paint runs the painters', () {
    final _CountingPainter counting = _CountingPainter();
    final THElementsPainter painter = THElementsPainter(
      painters: <CustomPainter>[counting],
      th2FileEditController: controller,
    );

    paintRecorded(painter);
    paintRecorded(painter);

    expect(counting.paintCount, 2);
    expect(counting.lastCullArea, isNull);
  });
}
