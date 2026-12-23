// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';
import 'dart:ui' show Path;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_grid.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/elements/xvi/xvi_sketchline.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';

THPositionPart _position(double x, double y) {
  return THPositionPart(coordinates: Offset(x, y), decimalPositions: 1);
}

XVISketchLine _sketchLine(String color, List<double> coordinates) {
  final List<THPositionPart> points = [];

  for (int i = 2; i < coordinates.length; i += 2) {
    points.add(_position(coordinates[i], coordinates[i + 1]));
  }

  return XVISketchLine(
    color: color,
    start: _position(coordinates[0], coordinates[1]),
    points: points,
  );
}

XVIFile _xviFile() {
  return XVIFile(
    stations: [
      XVIStation(position: _position(10, 20), name: 'A1'),
      XVIStation(position: _position(30, 40), name: 'A2'),
    ],
    shots: [
      XVIShot(start: _position(10, 20), end: _position(30, 40)),
      XVIShot(start: _position(30, 40), end: _position(50, 60)),
    ],
    sketchLines: [
      _sketchLine('black', [0, 0, 1, 1, 2, 0]),
      _sketchLine('black', [5, 5, 6, 6]),
      _sketchLine('#FF0000', [7, 7]),
      _sketchLine('#FF0000', [8, 8, 9, 9]),
      _sketchLine('black', [3, 3, 4, 4]),
    ],
    grid: XVIGrid.fromStringList([
      '100',
      '200',
      '10',
      '0',
      '0',
      '10',
      '1',
      '2',
    ]),
  );
}

void _expectFloats(Float32List actual, List<double> expected) {
  expect(actual.toList(), expected);
}

void main() {
  /// Grid origin: the grid is drawn from it, the rest from it less the grid's
  /// own origin, (100, 200).
  const Offset imageGridOffset = Offset(1000, 2000);

  Offset identity(Offset point) => point;

  group('XVICanvasGeometry.build', () {
    final XVICanvasGeometry geometry = XVICanvasGeometry.build(
      xviFile: _xviFile(),
      imageGridOffset: imageGridOffset,
      transformPoint: identity,
    );

    test('places stations relative to the grid origin', () {
      expect(geometry.stationPositions, const [
        Offset(910, 1820),
        Offset(930, 1840),
      ]);
    });

    test('puts each shot as one segment', () {
      _expectFloats(geometry.shotSegments, [
        910, 1820, 930, 1840, //
        930, 1840, 950, 1860,
      ]);
    });

    test('puts the grid lines as segments from the grid origin', () {
      // 1 x 2 cells of 10: 3 horizontal and 2 vertical lines.
      _expectFloats(geometry.gridSegments, [
        1000, 2000, 1010, 2000, //
        1000, 2010, 1010, 2010,
        1000, 2020, 1010, 2020,
        1000, 2000, 1000, 2020,
        1010, 2000, 1010, 2020,
      ]);
    });

    test('groups consecutive sketch lines of the same color, in order', () {
      expect(geometry.sketchLineRuns.map((run) => run.color).toList(), [
        'black',
        '#FF0000',
        'black',
      ]);
    });

    test('puts each sketch line segment as a pair of points', () {
      final List<XVISketchLineRun> runs = geometry.sketchLineRuns;

      _expectFloats(runs[0].segments, [
        900, 1800, 901, 1801, //
        901, 1801, 902, 1800,
        905, 1805, 906, 1806,
      ]);
      expect(runs[0].points, isEmpty);
      _expectFloats(runs[1].segments, [908, 1808, 909, 1809]);
      _expectFloats(runs[2].segments, [903, 1803, 904, 1804]);
    });

    test('keeps a sketch line with a single point as a point', () {
      expect(geometry.sketchLineRuns[1].points, const [Offset(907, 1807)]);
    });

    test('applies the image transform to every point', () {
      final XVICanvasGeometry transformed = XVICanvasGeometry.build(
        xviFile: _xviFile(),
        imageGridOffset: imageGridOffset,
        transformPoint: (Offset point) => Offset(point.dx * 2, -point.dy),
      );

      expect(transformed.stationPositions.first, const Offset(1820, -1820));
      _expectFloats(transformed.shotSegments.sublist(0, 4), [
        1820,
        -1820,
        1860,
        -1840,
      ]);
      _expectFloats(transformed.gridSegments.sublist(0, 4), [
        2000,
        -2000,
        2020,
        -2000,
      ]);
      _expectFloats(transformed.sketchLineRuns[1].segments, [
        1816,
        -1808,
        1818,
        -1809,
      ]);
      expect(transformed.sketchLineRuns[1].points, const [Offset(1814, -1807)]);
    });
  });

  group('passage outlines', () {
    /// Two outlines that overlap between x = 5 and x = 10, turning opposite
    /// ways.
    XVICanvasGeometry build(Offset Function(Offset) transformPoint) {
      return XVICanvasGeometry.build(
        xviFile: XVIFile(
          shots: [
            XVIShot(
              start: _position(0, 0),
              end: _position(10, 0),
              outline: [
                _position(0, 2),
                _position(10, 2),
                _position(10, -2),
                _position(0, -2),
              ],
            ),
            XVIShot(start: _position(0, 0), end: _position(0, 9)),
            XVIShot(
              start: _position(5, 0),
              end: _position(15, 0),
              outline: [
                _position(5, -2),
                _position(15, -2),
                _position(15, 2),
                _position(5, 2),
              ],
            ),
          ],
        ),
        imageGridOffset: Offset.zero,
        transformPoint: transformPoint,
      );
    }

    test('are absent when no shot has one', () {
      final XVICanvasGeometry geometry = XVICanvasGeometry.build(
        xviFile: _xviFile(),
        imageGridOffset: imageGridOffset,
        transformPoint: identity,
      );

      expect(geometry.outlineSegments, isEmpty);
      expect(geometry.outlinesPath, isNull);
    });

    test('have a segment for each side', () {
      final Float32List segments = build(identity).outlineSegments;

      expect(segments, hasLength(2 * 4 * 4));
      _expectFloats(segments.sublist(0, 16), [
        0, -2, 0, 2, //
        0, 2, 10, 2,
        10, 2, 10, -2,
        10, -2, 0, -2,
      ]);
    });

    test('are filled also where they overlap, mirrored or not', () {
      for (final double yScale in <double>[1, -1]) {
        final Path path = build(
          (Offset point) => Offset(point.dx, point.dy * yScale),
        ).outlinesPath!;

        expect(path.contains(const Offset(2, 1)), isTrue);
        expect(path.contains(const Offset(7, 1)), isTrue);
        expect(path.contains(const Offset(12, 1)), isTrue);
        expect(path.contains(const Offset(7, 3)), isFalse);
      }
    });
  });

  group('XVIFile.getCanvasGeometry', () {
    test('reuses the geometry while the offset and transform stay', () {
      final XVIFile xviFile = _xviFile();
      final XVICanvasGeometry first = xviFile.getCanvasGeometry(
        imageGridOffset: imageGridOffset,
        transformPoint: identity,
      );
      final XVICanvasGeometry second = xviFile.getCanvasGeometry(
        imageGridOffset: imageGridOffset,
        transformPoint: (Offset point) => point,
      );

      expect(identical(first, second), isTrue);
    });

    test('rebuilds the geometry when the offset changes', () {
      final XVIFile xviFile = _xviFile();
      final XVICanvasGeometry first = xviFile.getCanvasGeometry(
        imageGridOffset: imageGridOffset,
        transformPoint: identity,
      );
      final XVICanvasGeometry second = xviFile.getCanvasGeometry(
        imageGridOffset: imageGridOffset + const Offset(1, 0),
        transformPoint: identity,
      );

      expect(identical(first, second), isFalse);
      expect(second.stationPositions.first, const Offset(911, 1820));
    });

    for (final ({String name, Offset Function(Offset) transform}) change in [
      (name: 'translation', transform: (Offset p) => p + const Offset(5, 0)),
      (name: 'scale', transform: (Offset p) => p * 2),
      (name: 'rotation', transform: (Offset p) => Offset(-p.dy, p.dx)),
    ]) {
      test('rebuilds the geometry when the transform ${change.name} '
          'changes', () {
        final XVIFile xviFile = _xviFile();
        final XVICanvasGeometry first = xviFile.getCanvasGeometry(
          imageGridOffset: imageGridOffset,
          transformPoint: identity,
        );
        final XVICanvasGeometry second = xviFile.getCanvasGeometry(
          imageGridOffset: imageGridOffset,
          transformPoint: change.transform,
        );

        expect(identical(first, second), isFalse);
        expect(
          second.stationPositions.first,
          change.transform(const Offset(910, 1820)),
        );
      });
    }
  });
}
