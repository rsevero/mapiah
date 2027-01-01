// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_element.dart';

// [[LINE DATA] specify the coordinates of a Bézier curve arc:
// <c1x> <c1y> <c2x> <c2y> <x> <y>, where c indicates the control point.
class THBezierCurveLineSegment extends THLineSegment {
  late final THPositionPart controlPoint1;
  late final THPositionPart controlPoint2;

  // Used by dart_mappable.
  THBezierCurveLineSegment.forCWJM({
    required super.mpID,
    required super.parentMPID,
    super.sameLineComment,
    required this.controlPoint1,
    required this.controlPoint2,
    required super.endPoint,
    required super.optionsMap,
    required super.attrOptionsMap,
    required super.originalLineInTH2File,
  }) : super.forCWJM();

  THBezierCurveLineSegment({
    required super.parentMPID,
    super.sameLineComment,
    required this.controlPoint1,
    required this.controlPoint2,
    required super.endPoint,
    super.optionsMap,
    super.attrOptionsMap,
    super.originalLineInTH2File = '',
  }) : super.withEndPoint();

  THBezierCurveLineSegment.fromString({
    required super.parentMPID,
    super.sameLineComment,
    required List<dynamic> controlPoint1,
    required List<dynamic> controlPoint2,
    required List<dynamic> endPoint,
    super.optionsMap,
    super.attrOptionsMap,
    super.originalLineInTH2File = '',
  }) : super.withoutEndPoint() {
    this.controlPoint1 = THPositionPart.fromStringList(list: controlPoint1);
    this.controlPoint2 = THPositionPart.fromStringList(list: controlPoint2);
    this.endPoint = THPositionPart.fromStringList(list: endPoint);
  }

  @override
  THElementType get elementType => THElementType.bezierCurveLineSegment;

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({
      'controlPoint1': controlPoint1.toMap(),
      'controlPoint2': controlPoint2.toMap(),
    });

    return map;
  }

  factory THBezierCurveLineSegment.fromMap(Map<String, dynamic> map) {
    return THBezierCurveLineSegment.forCWJM(
      mpID: map['mpID'],
      parentMPID: map['parentMPID'],
      sameLineComment: map['sameLineComment'],
      originalLineInTH2File: map['originalLineInTH2File'],
      controlPoint1: THPositionPart.fromMap(map['controlPoint1']),
      controlPoint2: THPositionPart.fromMap(map['controlPoint2']),
      endPoint: THPositionPart.fromMap(map['endPoint']),
      optionsMap: THHasOptionsMixin.optionsMapFromMap(map['optionsMap']),
      attrOptionsMap: THHasOptionsMixin.attrOptionsMapFromMap(
        map['attrOptionsMap'],
      ),
    );
  }

  factory THBezierCurveLineSegment.fromJson(String jsonString) {
    return THBezierCurveLineSegment.fromMap(jsonDecode(jsonString));
  }

  @override
  THBezierCurveLineSegment copyWith({
    int? mpID,
    int? parentMPID,
    String? sameLineComment,
    bool makeSameLineCommentNull = false,
    String? originalLineInTH2File,
    THPositionPart? controlPoint1,
    THPositionPart? controlPoint2,
    THPositionPart? endPoint,
    LinkedHashMap<THCommandOptionType, THCommandOption>? optionsMap,
    LinkedHashMap<String, THAttrCommandOption>? attrOptionsMap,
  }) {
    return THBezierCurveLineSegment.forCWJM(
      mpID: mpID ?? this.mpID,
      parentMPID: parentMPID ?? this.parentMPID,
      sameLineComment: makeSameLineCommentNull
          ? null
          : (sameLineComment ?? this.sameLineComment),
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
      controlPoint1: controlPoint1 ?? this.controlPoint1.copyWith(),
      controlPoint2: controlPoint2 ?? this.controlPoint2.copyWith(),
      endPoint: endPoint ?? this.endPoint.copyWith(),
      optionsMap:
          optionsMap ??
          LinkedHashMap<THCommandOptionType, THCommandOption>.from(
            this.optionsMap,
          ),
      attrOptionsMap:
          attrOptionsMap ??
          LinkedHashMap<String, THAttrCommandOption>.from(this.attrOptionsMap),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! THBezierCurveLineSegment) return false;
    if (!super.equalsBase(other)) return false;

    return other.controlPoint1 == controlPoint1 &&
        other.controlPoint2 == controlPoint2;
  }

  @override
  int get hashCode =>
      super.hashCode ^ Object.hash(controlPoint1, controlPoint2);

  @override
  bool isSameClass(Object object) {
    return object is THBezierCurveLineSegment;
  }

  double get controlPoint1X {
    return controlPoint1.coordinates.dx;
  }

  double get controlPoint1Y {
    return controlPoint1.coordinates.dy;
  }

  int get controlPoint1DecimalPositions {
    return controlPoint1.decimalPositions;
  }

  set controlPoint1DecimalPositions(int decimalPositions) {
    controlPoint1.decimalPositions = decimalPositions;
  }

  double get controlPoint2X {
    return controlPoint2.coordinates.dx;
  }

  double get controlPoint2Y {
    return controlPoint2.coordinates.dy;
  }

  int get controlPoint2DecimalPositions {
    return controlPoint2.decimalPositions;
  }

  set controlPoint2DecimalPositions(int decimalPositions) {
    controlPoint2.decimalPositions = decimalPositions;
  }

  @override
  Rect _calculateBoundingBox(Offset startPoint) {
    final List<Offset> points = [
      startPoint,
      controlPoint1.coordinates,
      controlPoint2.coordinates,
      endPoint.coordinates,
    ];

    return bezierBoundingBoxExtrema(points);
  }

  /// Source: https://pomax.github.io/bezierinfo/#extremities
  Rect bezierBoundingBoxExtrema(List<Offset> points) {
    if (points.isEmpty) {
      return Rect.zero;
    }

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    // Function to calculate a point on the Bezier curve at t
    Offset bezierPoint(double t) {
      // Cubic Bezier
      double u = 1 - t;
      double tt = t * t;
      double ttt = tt * t;
      double uu = u * u;
      double uuu = uu * u;
      return Offset(
        uuu * points[0].dx +
            3 * uu * t * points[1].dx +
            3 * u * tt * points[2].dx +
            ttt * points[3].dx,
        uuu * points[0].dy +
            3 * uu * t * points[1].dy +
            3 * u * tt * points[2].dy +
            ttt * points[3].dy,
      );
    }

    // Function to solve quadratic equation for t values (robust for degenerates)
    List<double> solveQuadratic(double a, double b, double c) {
      if (a.abs() < mpDoubleComparisonEpsilon) {
        if (b.abs() < mpDoubleComparisonEpsilon) {
          return [];
        }

        return [-c / b];
      }

      final double discriminant = (b * b) - (4 * a * c);

      if (discriminant < 0) {
        return [];
      }
      if (discriminant.abs() < mpDoubleComparisonEpsilon) {
        return [-b / (2 * a)];
      }

      final double sqrtDiscriminant = sqrt(discriminant);

      return [
        (-b + sqrtDiscriminant) / (2 * a),
        (-b - sqrtDiscriminant) / (2 * a),
      ];
    }

    final List<Offset> endPoints = [points.first, points.last];

    // Add start and end control points to the bounding box
    for (final Offset p in endPoints) {
      if (p.dx < minX) {
        minX = p.dx;
      }
      if (p.dx > maxX) {
        maxX = p.dx;
      }
      if (p.dy < minY) {
        minY = p.dy;
      }
      if (p.dy > maxY) {
        maxY = p.dy;
      }
    }

    // Cubic Bezier: Calculate extrema
    double a =
        -3 * points[0].dx +
        9 * points[1].dx -
        9 * points[2].dx +
        3 * points[3].dx;
    double b = 6 * points[0].dx - 12 * points[1].dx + 6 * points[2].dx;
    double c = -3 * points[0].dx + 3 * points[1].dx;

    List<double> xt = solveQuadratic(a, b, c);

    a =
        -3 * points[0].dy +
        9 * points[1].dy -
        9 * points[2].dy +
        3 * points[3].dy;
    b = 6 * points[0].dy - 12 * points[1].dy + 6 * points[2].dy;
    c = -3 * points[0].dy + 3 * points[1].dy;

    List<double> yt = solveQuadratic(a, b, c);

    void considerPoint(Offset p) {
      if (p.dx < minX) {
        minX = p.dx;
      }
      if (p.dx > maxX) {
        maxX = p.dx;
      }
      if (p.dy < minY) {
        minY = p.dy;
      }
      if (p.dy > maxY) {
        maxY = p.dy;
      }
    }

    for (double t in xt) {
      if (t > 0 && t < 1) {
        considerPoint(bezierPoint(t));
      }
    }
    for (double t in yt) {
      if (t > 0 && t < 1) {
        considerPoint(bezierPoint(t));
      }
    }

    return MPNumericAux.orderedRectFromLTRB(
      left: minX,
      top: minY,
      right: maxX,
      bottom: maxY,
    );
  }
}
