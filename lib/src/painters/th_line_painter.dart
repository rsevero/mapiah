// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/auxiliary/mp_line_segment_mark_info.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_line_path_painter.dart';
import 'package:mapiah/src/painters/helpers/mp_selection_tint.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:mapiah/src/widgets/auxiliary/th_line_painter_line_info.dart';
import 'package:material_ui/material_ui.dart';

class THLinePainter extends CustomPainter implements MPElementPainter {
  final THLinePainterLineInfo lineInfo;
  final LinkedHashMap<int, THLinePainterLineSegment> lineSegmentsMap;
  final THLinePaint linePaint;
  final bool showLinePoints;
  final MPLineDecorator? lineDecorator;
  final Paint? lineDecoratorColor;

  /// Non-null for a selected line: its decoration is drawn tinted with this
  /// color (see [MPSelectionTint]), whatever colors it uses.
  final Color? selectionColor;
  final TH2FileEditController th2FileEditController;

  THLinePainter({
    super.repaint,
    required this.lineInfo,
    required this.lineSegmentsMap,
    required this.linePaint,
    this.showLinePoints = false,
    this.lineDecorator,
    this.lineDecoratorColor,
    this.selectionColor,
    required this.th2FileEditController,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Iterable<THLinePainterLineSegment> lineSegments =
        lineSegmentsMap.values;
    final int lineSegmentsCount = lineSegments.length;

    if (lineSegmentsCount < 2) {
      return;
    }

    final bool addIntermediateLineDirectionTicks =
        lineInfo.addLineDirectionTicks &&
        (lineSegmentsCount > mpLineSegmentsPerDirectionTick * 2);
    final List<Offset> points = [];
    final List<double> distances = [];
    final Path lineDirectionTicksPath = Path();
    final Path path = Path();
    final List<Offset> vertices = <Offset>[];

    bool isFirst = true;
    int i = 0;

    for (THLinePainterLineSegment lineSegment in lineSegments) {
      i++;
      vertices.add(Offset(lineSegment.x, lineSegment.y));

      if (isFirst) {
        path.moveTo(lineSegment.x, lineSegment.y);
        isFirst = false;
        if (lineInfo.addLineDirectionTicks) {
          points.add(Offset(lineSegment.x, lineSegment.y));
          distances.add(0.0);
        }
        continue;
      }

      switch (lineSegment) {
        case THLinePainterBezierCurveLineSegment _:
          path.cubicTo(
            lineSegment.controlPoint1X,
            lineSegment.controlPoint1Y,
            lineSegment.controlPoint2X,
            lineSegment.controlPoint2Y,
            lineSegment.x,
            lineSegment.y,
          );
        case THLinePainterStraightLineSegment _:
          path.lineTo(lineSegment.x, lineSegment.y);
      }

      if ((addIntermediateLineDirectionTicks &&
              (i % mpLineSegmentsPerDirectionTick == 0)) ||
          (i == lineSegmentsCount)) {
        points.add(Offset(lineSegment.x, lineSegment.y));

        /// A path whose points so far are all at the same place has no metric.
        distances.add(path.computeMetrics().firstOrNull?.length ?? 0.0);
      }
    }

    if (lineInfo.showMarksOnLineSegments &&
        lineInfo.lineSegmentsWithMark.isNotEmpty) {
      final THPointPaint markPointPaint = th2FileEditController.visualController
          .getLineSegmentMarkPointPaint();

      for (final MapEntry<int, MPLineSegmentMarkInfo> lineSegmentWithMarkEntry
          in lineInfo.lineSegmentsWithMark.entries) {
        final MPLineSegmentMarkInfo lineSegmentWithMark =
            lineSegmentWithMarkEntry.value;

        MPInteractionAux.drawPoint(
          canvas: canvas,
          position: lineSegmentWithMark.canvasPosition,
          pointPaint: markPointPaint,
        );
      }
    }

    if (lineInfo.addLineDirectionTicks) {
      final List<PathMetric> metrics = path.computeMetrics().toList();

      if (metrics.isNotEmpty) {
        final PathMetric metric = metrics.first;
        final double metricLength = metric.length;
        final double tickLength =
            th2FileEditController.selectionController.isSelected.contains(
              lineInfo.mpID,
            )
            ? th2FileEditController.lineDirectionTickLengthOnCanvas *
                  mpLongLineDirectionTickFactor
            : th2FileEditController.lineDirectionTickLengthOnCanvas;

        for (int i = 0; i < points.length; i++) {
          final Offset point = points[i];
          final double distance = distances[i];
          final double distanceBefore = distance - mpAverageTangentDelta;
          final double distanceAfter = distance + mpAverageTangentDelta;
          Offset tangentAtPoint;

          if ((distanceBefore < 0) || (distanceAfter > metricLength)) {
            final Offset? tangentAt = _getTangentAtDistance(metric, distance);

            if (tangentAt == null) {
              continue;
            }

            tangentAtPoint = tangentAt;
          } else {
            final Tangent? tangentBefore = metric.getTangentForOffset(
              distance - mpAverageTangentDelta,
            );
            final Tangent? tangentAfter = metric.getTangentForOffset(
              distance + mpAverageTangentDelta,
            );

            if ((tangentBefore != null) && (tangentAfter != null)) {
              // Calculate the average tangent direction
              final Offset v1 = tangentBefore.vector;
              final Offset v2 = tangentAfter.vector;
              final double v1Len = v1.distance;
              final double v2Len = v2.distance;

              if ((v1Len > 0) && (v2Len > 0)) {
                final Offset n1 = v1 / v1Len;
                final Offset n2 = v2 / v2Len;
                final Offset avg = (n1 + n2) / 2.0;
                final double avgLen = avg.distance;

                if (avgLen > 0) {
                  tangentAtPoint = avg / avgLen;
                  // avgNorm is the average tangent direction between tangentBefore and tangentAfter
                } else {
                  continue;
                }
              } else {
                continue;
              }
            } else {
              final Offset? tangentAtDistance = _getTangentAtDistance(
                metric,
                distance,
              );

              if (tangentAtDistance == null) {
                continue;
              }

              tangentAtPoint = tangentAtDistance;
            }
          }

          // Draw the tick
          final Offset normal = Offset(-tangentAtPoint.dy, tangentAtPoint.dx);
          final double currentTickLength = (i == 0)
              ? tickLength * mpLongLineDirectionTickFactor
              : tickLength;
          final Offset tickEnd = lineInfo.isReversed
              ? point - (normal * currentTickLength)
              : point + (normal * currentTickLength);

          lineDirectionTicksPath.moveTo(point.dx, point.dy);
          lineDirectionTicksPath.lineTo(tickEnd.dx, tickEnd.dy);
        }
      }
    }

    final MPSymbolUnit symbolUnit = _symbolUnit;
    final MPLinePathPainter pathPainter = MPLinePathPainter(
      path: path,
      vertices: vertices,
      lineSegments: lineSegmentsMap.values.toList(),
      linePaint: linePaint,
      lineDecorator: lineDecorator,
      lineDecoratorColor: lineDecoratorColor,
      symbolUnit: symbolUnit,
      dashScale: th2FileEditController.scaleScreenToCanvas(
        1.0 / th2FileEditController.devicePixelRatio,
      ),
      isReversed: lineInfo.isReversed,
      mpID: lineInfo.mpID,
      showBorder: lineInfo.slopeBorderOn,
      arrowHead: lineInfo.arrowHead,
    );
    final Path basePath = pathPainter.buildBasePath();

    pathPainter.paintBase(canvas, basePath);

    if (lineInfo.addLineDirectionTicks) {
      canvas.drawPath(
        lineDirectionTicksPath,
        lineInfo.lineDirectionTicksPaint.primaryPaint!,
      );
    }

    MPSelectionTint.paint(
      canvas,
      selectionColor,
      () => pathPainter.paintDecoration(canvas, basePath),
    );

    if (showLinePoints) {
      final double linePointRadius =
          th2FileEditController.lineThicknessOnCanvas *
          mpLinePointRadiusToLineThicknessFactor;

      final Float32List linePoints = Float32List(lineSegmentsCount * 2);
      int coordinateIndex = 0;

      for (final THLinePainterLineSegment lineSegment in lineSegments) {
        linePoints[coordinateIndex++] = lineSegment.x;
        linePoints[coordinateIndex++] = lineSegment.y;
      }

      /// One call for all the line's points: round points as wide as the
      /// circles they replace draw the same dots, much faster than one
      /// circle per point on big files.
      canvas.drawRawPoints(
        PointMode.points,
        linePoints,
        Paint()
          ..color = _linePointColor()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = linePointRadius * 2,
      );
    }
  }

  MPSymbolUnit get _symbolUnit => MPSymbolUnit(
    canvasScale: th2FileEditController.canvasScale,
    devicePixelRatio: th2FileEditController.devicePixelRatio,
    scrapLengthUnitsPerPoint: th2FileEditController.scrapLengthUnitsPerPoint,
    scrapLengthUnitType: th2FileEditController.scrapLengthUnitType,
  );

  /// Black line points don't show on a dark line: they get a lighter color
  /// there.
  Color _linePointColor() {
    final Color? lineColor = linePaint.primaryPaint?.color;
    final bool isDarkLine =
        (lineColor != null) &&
        (lineColor.computeLuminance() < mpDarkLineLuminanceThreshold);

    return isDarkLine
        ? mpLinePointOnDarkLinePaint.color
        : mpLinePointPaint.color;
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    if (!cullBounds.overlaps(cullArea)) {
      return;
    }

    paint(canvas, size);
  }

  /// The area of the line's points and control points, widened by what its
  /// strokes and marks reach and, only when it has symbols, by the largest
  /// `l-size` a slope may draw at and by what the symbols reach.
  @override
  late final Rect cullBounds = _getCullBounds();

  Rect _getCullBounds() {
    double left = double.infinity;
    double top = double.infinity;
    double right = double.negativeInfinity;
    double bottom = double.negativeInfinity;
    double largestLSize = mpSlopeLinePointDefaultLSize;

    void addPoint(double x, double y) {
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }

    for (final THLinePainterLineSegment lineSegment in lineSegmentsMap.values) {
      addPoint(lineSegment.x, lineSegment.y);
      if (lineSegment is THLinePainterBezierCurveLineSegment) {
        addPoint(lineSegment.controlPoint1X, lineSegment.controlPoint1Y);
        addPoint(lineSegment.controlPoint2X, lineSegment.controlPoint2Y);
      }

      final double? lSize = lineSegment.lSize;

      if ((lSize != null) && (lSize.abs() > largestLSize)) {
        largestLSize = lSize.abs();
      }
    }

    if (left > right) {
      return Rect.zero;
    }

    final Rect pointsBounds = Rect.fromLTRB(left, top, right, bottom);
    final double plainReach = _plainReach;

    if (!_hasSymbols) {
      return pointsBounds.inflate(plainReach);
    }

    final MPSymbolUnit symbolUnit = _symbolUnit;
    final double symbolReach =
        math.max(symbolUnit.canvasValue, symbolUnit.areaCanvasValue) *
        (lineDecorator?.reachInSymbolUnits ?? mpLineSymbolReachInSymbolUnits);
    final double lSizeReach = (lineDecorator?.drawsUpToLSize ?? false)
        ? largestLSize
        : 0;

    return pointsBounds.inflate(lSizeReach + math.max(symbolReach, plainReach));
  }

  /// How far its strokes reach from the line and, only when it draws them, its
  /// points, marks and direction ticks. Most lines of a big drawing are plain:
  /// a wide margin would make them seem to reach places far from them.
  double get _plainReach {
    double reach = MPInteractionAux.strokesReach(
      strokes: <Paint?>[
        linePaint.primaryPaint,
        linePaint.secondaryPaint,
        linePaint.fillPaint,
      ],
      highlightBorders: linePaint.highlightBorders,
    );

    if (showLinePoints) {
      reach = math.max(
        reach,
        th2FileEditController.lineThicknessOnCanvas *
            mpLinePointRadiusToLineThicknessFactor,
      );
    }
    if (lineInfo.showMarksOnLineSegments &&
        lineInfo.lineSegmentsWithMark.isNotEmpty) {
      reach = math.max(
        reach,
        MPInteractionAux.pointShapeReach(
          th2FileEditController.visualController.getLineSegmentMarkPointPaint(),
        ),
      );
    }
    if (lineInfo.addLineDirectionTicks) {
      /// The first tick of a selected line is the longest one.
      reach = math.max(
        reach,
        (th2FileEditController.lineDirectionTickLengthOnCanvas *
                mpLongLineDirectionTickFactor *
                mpLongLineDirectionTickFactor) +
            (lineInfo.lineDirectionTicksPaint.primaryPaint!.strokeWidth *
                mpSqrt2 /
                2),
      );
    }

    return reach;
  }

  /// Whether it draws a decoration or an area's symbols, which reach as far as
  /// the symbol unit or the `l-size` say. Fills stay inside the line.
  bool get _hasSymbols =>
      (lineDecorator != null) || (linePaint.areaPainter != null);

  @override
  bool shouldRepaint(covariant THLinePainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    return linePaint != oldDelegate.linePaint ||
        showLinePoints != oldDelegate.showLinePoints ||
        lineDecorator != oldDelegate.lineDecorator ||
        !const MapEquality<int, THLinePainterLineSegment>().equals(
          lineSegmentsMap,
          oldDelegate.lineSegmentsMap,
        );
  }

  Offset? _getTangentAtDistance(PathMetric metric, double distance) {
    final Tangent? tangentAtDistance = metric.getTangentForOffset(distance);

    if (tangentAtDistance == null) {
      return null;
    }

    final Offset direction = tangentAtDistance.vector;

    return direction / direction.distance;
  }
}
