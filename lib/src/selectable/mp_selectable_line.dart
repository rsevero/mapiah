// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_selectable.dart';

class MPSelectableLine extends MPSelectableElement {
  final List<MPSelectableLineSegment> _seleactableLineSegments = [];

  MPSelectableLine({required THLine line, required super.th2fileEditController})
    : super(element: line) {
    final List<THLineSegment> lineSegments = th2fileEditController
        .elementEditController
        .getLineSegmentsList(line: line, clone: false);
    Offset? startPoint;

    for (final THLineSegment lineSegment in lineSegments) {
      if (startPoint == null) {
        startPoint = lineSegment.endPoint.coordinates;
        continue;
      }

      switch (lineSegment) {
        case THBezierCurveLineSegment _:
          _seleactableLineSegments.add(
            MPSelectableBezierCurveLineSegment(
              bezierCurveLineSegment: lineSegment,
              startPoint: startPoint,
              th2fileEditController: th2fileEditController,
            ),
          );
          break;
        case THStraightLineSegment _:
          _seleactableLineSegments.add(
            MPSelectableStraightLineSegment(
              straightLineSegment: lineSegment,
              startPoint: startPoint,
              th2fileEditController: th2fileEditController,
            ),
          );
          break;
        default:
          throw Exception(
            'Unknown line segment type: ${lineSegment.elementType}',
          );
      }
      startPoint = lineSegment.endPoint.coordinates;
    }
  }

  @override
  Rect _calculateBoundingBox() {
    final Rect lineBoundingBox = (element as THLine).getBoundingBox(
      th2fileEditController,
    )!;

    return MPNumericAux.orderedRectExpandedByDelta(
      rect: lineBoundingBox,
      delta: th2fileEditController.selectionToleranceOnCanvas,
    );
  }

  @override
  bool contains(Offset point) {
    if (!MPNumericAux.rectContainsPointInclusive(
      rect: boundingBox,
      point: point,
    )) {
      return false;
    }

    return _seleactableLineSegments.any(
      (MPSelectableLineSegment selectableLineSegment) =>
          selectableLineSegment.contains(point),
    );
  }

  /// The line segments keep what they calculated for the zoom too.
  @override
  void canvasTransformChanged() {
    super.canvasTransformChanged();

    for (final MPSelectableLineSegment selectableLineSegment
        in _seleactableLineSegments) {
      selectableLineSegment.canvasTransformChanged();
    }
  }
}
