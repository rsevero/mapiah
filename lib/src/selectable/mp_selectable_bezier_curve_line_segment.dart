// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_selectable.dart';

class MPSelectableBezierCurveLineSegment extends MPSelectableLineSegment {
  List<Offset>? _controlPointsOnCanvas;
  int? _numOfSegmentsToCalculate;

  /// Kept until the zoom changes, as the mouse pointer checks the curve at
  /// each move. A changed curve gets a new selectable.
  List<Offset>? _pointsOnCurve;

  MPSelectableBezierCurveLineSegment({
    required THBezierCurveLineSegment bezierCurveLineSegment,
    required super.startPoint,
    required super.th2fileEditController,
  }) : super(lineSegment: bezierCurveLineSegment);

  int get numOfSegmentsToCreate {
    _numOfSegmentsToCalculate ??= _calculateNumOfSegmentsToCreate();

    return _numOfSegmentsToCalculate!;
  }

  int _calculateNumOfSegmentsToCreate() {
    final List<Offset> controlPointsOnScreen = controlPointsOnCanvas.map((
      point,
    ) {
      return th2fileEditController.offsetCanvasToScreen(point);
    }).toList();

    final double estimatedLength = MPNumericAux.estimateBezierLength(
      controlPointsOnScreen,
    );

    return MPNumericAux.calculateSegments(
      estimatedLength,
      mpDesiredSegmentLengthOnScreen,
    );
  }

  List<Offset> get controlPointsOnCanvas {
    _controlPointsOnCanvas ??= [
      startPoint,
      (element as THBezierCurveLineSegment).controlPoint1.coordinates,
      (element as THBezierCurveLineSegment).controlPoint2.coordinates,
      (element as THBezierCurveLineSegment).endPoint.coordinates,
    ];

    return _controlPointsOnCanvas!;
  }

  @override
  bool _isPointOnLine(Offset point) {
    final List<Offset> pointsOnCurve = _pointsOnCurve ??=
        MPNumericAux.bezierCurvePoints(
          controlPoints: controlPointsOnCanvas,
          numOfSegmentsToCreate: numOfSegmentsToCreate,
        );

    return MPNumericAux.isPointNearPolyline(
      point: point,
      pointsOnCurve: pointsOnCurve,
      toleranceSquared: th2fileEditController.selectionToleranceSquaredOnCanvas,
    );
  }

  @override
  void canvasTransformChanged() {
    super.canvasTransformChanged();
    _numOfSegmentsToCalculate = null;
    _pointsOnCurve = null;
  }
}
