// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';

void main() {
  const List<Offset> controlPoints = <Offset>[
    Offset(0.0, 0.0),
    Offset(10.0, 30.0),
    Offset(40.0, 30.0),
    Offset(50.0, 0.0),
  ];

  group('MPNumericAux.closestBezierT()', () {
    for (final double expectedT in <double>[0.0, 0.1, 0.3, 0.5, 0.77, 1.0]) {
      test('finds t = $expectedT for a point on the curve', () {
        final Offset point = MPNumericAux.deCasteljau(controlPoints, expectedT);
        final double t = MPNumericAux.closestBezierT(
          controlPoints: controlPoints,
          point: point,
        );

        expect(t, closeTo(expectedT, 1e-4));
      });
    }

    test('finds the closest t for a point off the curve', () {
      final Offset onCurve = MPNumericAux.deCasteljau(controlPoints, 0.5);
      final double t = MPNumericAux.closestBezierT(
        controlPoints: controlPoints,
        point: onCurve + const Offset(0.0, 5.0),
      );

      expect(t, closeTo(0.5, 1e-4));
    });
  });

  group('MPNumericAux.bezierControlPointsForCurveDrag()', () {
    const Offset delta = Offset(7.0, -12.0);

    for (final double t in <double>[0.1, 0.2, 0.4, 0.5, 0.6, 0.8, 0.9]) {
      test('moves the curve point at t = $t by the drag delta', () {
        final (
          Offset newControlPoint1,
          Offset newControlPoint2,
        ) = MPNumericAux.bezierControlPointsForCurveDrag(
          controlPoints: controlPoints,
          t: t,
          delta: delta,
        );
        final List<Offset> newControlPoints = <Offset>[
          controlPoints[0],
          newControlPoint1,
          newControlPoint2,
          controlPoints[3],
        ];
        final Offset expected =
            MPNumericAux.deCasteljau(controlPoints, t) + delta;
        final Offset actual = MPNumericAux.deCasteljau(newControlPoints, t);

        expect(actual.dx, closeTo(expected.dx, 1e-9));
        expect(actual.dy, closeTo(expected.dy, 1e-9));
      });
    }

    test('near the start, only the first control point moves', () {
      final (
        Offset newControlPoint1,
        Offset newControlPoint2,
      ) = MPNumericAux.bezierControlPointsForCurveDrag(
        controlPoints: controlPoints,
        t: 0.1,
        delta: delta,
      );

      expect(newControlPoint1, isNot(controlPoints[1]));
      expect(newControlPoint2, controlPoints[2]);
    });

    test('near the end, only the second control point moves', () {
      final (
        Offset newControlPoint1,
        Offset newControlPoint2,
      ) = MPNumericAux.bezierControlPointsForCurveDrag(
        controlPoints: controlPoints,
        t: 0.9,
        delta: delta,
      );

      expect(newControlPoint1, controlPoints[1]);
      expect(newControlPoint2, isNot(controlPoints[2]));
    });

    test('t at an end point is limited so control points stay finite', () {
      final (
        Offset newControlPoint1,
        Offset newControlPoint2,
      ) = MPNumericAux.bezierControlPointsForCurveDrag(
        controlPoints: controlPoints,
        t: 0.0,
        delta: delta,
      );

      expect(newControlPoint1.isFinite, isTrue);
      expect(newControlPoint2.isFinite, isTrue);
    });
  });
}
