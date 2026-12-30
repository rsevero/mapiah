// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/xvi_sketch_lines_painter.dart';
import 'package:material_ui/material_ui.dart';

const int _side = 400;
const Size _size = Size(400, 400);

/// How much a color channel may change by drawing in pieces: each one is drawn
/// over an image of the ones before it.
const int _maxDifference = 2;

const Map<String, Color> _colors = <String, Color>{
  'red': Color(0xFFFF0000),
  'blue': Color(0xFF0000FF),
  'green': Color(0xFF00FF00),
};

/// The sharp drawing after a zoom is made in pieces that, drawn in order, draw
/// the same as the whole.
void main() {
  XVISketchLineRun run(String color, int count, {List<Offset>? points}) {
    final Float32List segments = Float32List(count * 4);

    for (int i = 0; i < count; i++) {
      segments[i * 4] = ((i * 37) % _side).toDouble();
      segments[(i * 4) + 1] = ((i * 53) % _side).toDouble();
      segments[(i * 4) + 2] = ((i * 37) % _side) + 15.0;
      segments[(i * 4) + 3] = ((i * 53) % _side) + 9.0;
    }

    return XVISketchLineRun(
      color: color,
      segments: segments,
      points: points ?? const <Offset>[],
    );
  }

  XVISketchLinesPainter painterOf(List<XVISketchLineRun> runs) =>
      XVISketchLinesPainter(
        runs: runs,
        linePaintForColor: (String color) => THLinePaint(
          primaryPaint: Paint()
            ..color = _colors[color]!
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        ),
        pointPaintForColor: (String color) => THPointPaint(
          radius: 6,
          border: Paint()
            ..color = _colors[color]!
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        ),
      );

  /// A long run, short ones, one of only points, and an exact multiple.
  final List<XVISketchLineRun> runs = <XVISketchLineRun>[
    run('red', (mpCanvasPieceMaxWeight * 2) + 100),
    run('blue', 40, points: const <Offset>[Offset(50, 50), Offset(200, 90)]),
    run('green', 0, points: const <Offset>[Offset(300, 300)]),
    run('blue', mpCanvasPieceMaxWeight),
    run('green', 25),
  ];

  Future<Uint8List> pixels(Iterable<ui.Picture> pictures) async {
    ui.Image? under;

    for (final ui.Picture source in pictures) {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      if (under != null) {
        canvas.drawImage(under, Offset.zero, Paint());
      }
      canvas.drawPicture(source);

      final ui.Picture picture = recorder.endRecording();
      final ui.Image image = await picture.toImage(_side, _side);

      picture.dispose();
      source.dispose();
      under?.dispose();
      under = image;
    }

    final ByteData bytes = (await under!.toByteData())!;

    under.dispose();

    return bytes.buffer.asUint8List();
  }

  test('no part of a sketch draws more than the most a piece may, and none of '
      'it is lost or moved', () {
    final List<(CustomPainter, int)> parts = painterOf(runs)
        .split(mpCanvasPieceMaxWeight)
        .toList();
    final Map<String, List<double>> expected = <String, List<double>>{};
    final Map<String, List<double>> found = <String, List<double>>{};
    final List<Offset> points = <Offset>[];

    for (final XVISketchLineRun run in runs) {
      expected.putIfAbsent(run.color, () => <double>[]).addAll(run.segments);
    }
    expect(parts.length, greaterThan(3));
    for (final (CustomPainter part, int weight) in parts) {
      int segmentsCount = 0;

      for (final XVISketchLineRun run in (part as XVISketchLinesPainter).runs) {
        segmentsCount += run.segments.length ~/ 4;
        found.putIfAbsent(run.color, () => <double>[]).addAll(run.segments);
        points.addAll(run.points);
      }
      expect(segmentsCount, lessThanOrEqualTo(mpCanvasPieceMaxWeight));
      expect(weight, greaterThanOrEqualTo(segmentsCount));
    }
    expect(found, expected);
    expect(points, <Offset>[
      for (final XVISketchLineRun run in runs) ...run.points,
    ]);
    expect(painterOf(const <XVISketchLineRun>[]).split(10), isEmpty);
  });

  testWidgets('the pieces draw the same as the whole drawing', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      final MPCanvasRecording recording = MPCanvasRecording(
        painters: <CustomPainter>[
          painterOf(runs),
          painterOf(<XVISketchLineRun>[run('red', 10)]),
        ],
      );
      final Rect area = Offset.zero & _size;
      final List<ui.Picture> pieces = recording
          .piecesOf(area: area, canvasScale: 1, size: _size)
          .toList();

      expect(pieces.length, greaterThan(3));

      final Uint8List inPieces = await pixels(pieces);
      final Uint8List whole = await pixels(<ui.Picture>[
        recording.pictureOf(area: area, canvasScale: 1, size: _size),
      ]);
      int most = 0;
      int drawn = 0;

      for (int i = 0; i < whole.length; i++) {
        final int difference = (whole[i] - inPieces[i]).abs();

        if (difference > most) {
          most = difference;
        }
        if (whole[i] != 0) {
          drawn++;
        }
      }
      expect(drawn, greaterThan(0));
      expect(most, lessThanOrEqualTo(_maxDifference));
    });
  });
}
