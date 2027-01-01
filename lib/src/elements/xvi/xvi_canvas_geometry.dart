// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/elements/xvi/xvi_sketchline.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';
import 'package:material_ui/material_ui.dart';

/// What identifies the canvas position of an [XVICanvasGeometry]: the grid
/// origin and where the image transform takes 3 reference points, which
/// determine an affine transform completely.
typedef XVICanvasGeometryKey = ({
  Offset imageGridOffset,
  Offset transformedOrigin,
  Offset transformedUnitX,
  Offset transformedUnitY,
});

/// Consecutive sketch lines of the same color, in file order, ready to be
/// drawn with one call: [segments] holds each of their segments as a pair of
/// points (x1, y1, x2, y2), as `Canvas.drawRawPoints` takes them with
/// `PointMode.lines`. [points] holds the lines with a single point.
class XVISketchLineRun {
  final String color;
  final Float32List segments;
  final List<Offset> points;

  XVISketchLineRun({
    required this.color,
    required this.segments,
    required this.points,
  });
}

/// The canvas coordinates of everything an XVI image draws, computed once for
/// its position and transform instead of on each frame.
///
/// Segments are pairs of points (x1, y1, x2, y2) for `Canvas.drawRawPoints`
/// with `PointMode.lines`, which draws each pair as its own line, with the
/// paint's stroke cap, as `Canvas.drawLine` would.
class XVICanvasGeometry {
  static const Offset _referenceOrigin = Offset.zero;
  static const Offset _referenceUnitX = Offset(1.0, 0.0);
  static const Offset _referenceUnitY = Offset(0.0, 1.0);
  static const int _floatsPerSegment = 4;

  final XVICanvasGeometryKey key;
  final Float32List gridSegments;
  final Float32List shotSegments;

  /// The sides of the passage outlines of the shots that have one.
  final Float32List outlineSegments;

  /// The passage outlines as closed shapes, or null without any. They all
  /// turn the same way, so where they overlap they are filled only once.
  final Path? outlinesPath;
  final List<Offset> stationPositions;
  final List<XVISketchLineRun> sketchLineRuns;

  XVICanvasGeometry._({
    required this.key,
    required this.gridSegments,
    required this.shotSegments,
    required this.outlineSegments,
    required this.outlinesPath,
    required this.stationPositions,
    required this.sketchLineRuns,
  });

  /// [transformPoint] must be affine, as the image transforms are: the key
  /// that tells whether a geometry can be reused only looks at where it takes
  /// 3 reference points.
  static XVICanvasGeometryKey keyFor({
    required Offset imageGridOffset,
    required Offset Function(Offset) transformPoint,
  }) {
    return (
      imageGridOffset: imageGridOffset,
      transformedOrigin: transformPoint(_referenceOrigin),
      transformedUnitX: transformPoint(_referenceUnitX),
      transformedUnitY: transformPoint(_referenceUnitY),
    );
  }

  /// The grid is drawn from [imageGridOffset]; stations, shots and sketch
  /// lines from [imageGridOffset] less the grid's own origin. Every point then
  /// goes through [transformPoint].
  factory XVICanvasGeometry.build({
    required XVIFile xviFile,
    required Offset imageGridOffset,
    required Offset Function(Offset) transformPoint,
  }) {
    final Offset imageOffset =
        imageGridOffset - Offset(xviFile.grid.gx.value, xviFile.grid.gy.value);

    Offset toCanvas(THPositionPart position) {
      return transformPoint(position.coordinates + imageOffset);
    }

    final List<({Offset start, Offset end})> gridLines = xviFile.grid
        .calculateGridLines(origin: imageGridOffset);
    final Float32List gridSegments = Float32List(
      gridLines.length * _floatsPerSegment,
    );
    int index = 0;

    for (final ({Offset start, Offset end}) line in gridLines) {
      index = _addSegment(
        gridSegments,
        index,
        transformPoint(line.start),
        transformPoint(line.end),
      );
    }

    final Float32List shotSegments = Float32List(
      xviFile.shots.length * _floatsPerSegment,
    );

    index = 0;

    for (final XVIShot shot in xviFile.shots) {
      index = _addSegment(
        shotSegments,
        index,
        toCanvas(shot.start),
        toCanvas(shot.end),
      );
    }

    final List<List<Offset>> outlines = [
      for (final XVIShot shot in xviFile.shots)
        if (shot.outline.isNotEmpty) shot.outline.map(toCanvas).toList(),
    ];
    final List<Offset> stationPositions = [
      for (final XVIStation station in xviFile.stations)
        toCanvas(station.position),
    ];

    return XVICanvasGeometry._(
      key: keyFor(
        imageGridOffset: imageGridOffset,
        transformPoint: transformPoint,
      ),
      gridSegments: gridSegments,
      shotSegments: shotSegments,
      outlineSegments: _buildOutlineSegments(outlines),
      outlinesPath: _buildOutlinesPath(outlines),
      stationPositions: stationPositions,
      sketchLineRuns: _buildSketchLineRuns(xviFile.sketchLines, toCanvas),
    );
  }

  static Float32List _buildOutlineSegments(List<List<Offset>> outlines) {
    final int cornersCount = outlines.fold(
      0,
      (int count, List<Offset> outline) => count + outline.length,
    );
    final Float32List segments = Float32List(cornersCount * _floatsPerSegment);
    int index = 0;

    for (final List<Offset> outline in outlines) {
      Offset previous = outline.last;

      for (final Offset corner in outline) {
        index = _addSegment(segments, index, previous, corner);
        previous = corner;
      }
    }

    return segments;
  }

  static Path? _buildOutlinesPath(List<List<Offset>> outlines) {
    if (outlines.isEmpty) {
      return null;
    }

    final Path path = Path()..fillType = PathFillType.nonZero;

    for (final List<Offset> outline in outlines) {
      path.addPolygon(
        _isClockwise(outline) ? outline : outline.reversed.toList(),
        true,
      );
    }

    return path;
  }

  /// Whether the signed area of [polygon] isn't negative.
  static bool _isClockwise(List<Offset> polygon) {
    double doubleArea = 0.0;
    Offset previous = polygon.last;

    for (final Offset corner in polygon) {
      doubleArea += (previous.dx * corner.dy) - (corner.dx * previous.dy);
      previous = corner;
    }

    return doubleArea >= 0.0;
  }

  static List<XVISketchLineRun> _buildSketchLineRuns(
    List<XVISketchLine> sketchLines,
    Offset Function(THPositionPart) toCanvas,
  ) {
    final List<XVISketchLineRun> runs = [];
    final int sketchLinesCount = sketchLines.length;
    int runStart = 0;

    while (runStart < sketchLinesCount) {
      final String color = sketchLines[runStart].color;
      int runEnd = runStart;
      int segmentsCount = 0;

      while ((runEnd < sketchLinesCount) &&
          (sketchLines[runEnd].color == color)) {
        segmentsCount += sketchLines[runEnd].points.length;
        runEnd++;
      }

      final Float32List segments = Float32List(
        segmentsCount * _floatsPerSegment,
      );
      final List<Offset> points = [];
      int index = 0;

      for (int i = runStart; i < runEnd; i++) {
        final XVISketchLine sketchLine = sketchLines[i];
        Offset previous = toCanvas(sketchLine.start);

        if (sketchLine.points.isEmpty) {
          points.add(previous);
          continue;
        }

        for (final THPositionPart point in sketchLine.points) {
          final Offset current = toCanvas(point);

          index = _addSegment(segments, index, previous, current);
          previous = current;
        }
      }

      runs.add(
        XVISketchLineRun(color: color, segments: segments, points: points),
      );
      runStart = runEnd;
    }

    return runs;
  }

  static int _addSegment(
    Float32List segments,
    int index,
    Offset start,
    Offset end,
  ) {
    segments[index] = start.dx;
    segments[index + 1] = start.dy;
    segments[index + 2] = end.dx;
    segments[index + 3] = end.dy;

    return index + _floatsPerSegment;
  }
}
