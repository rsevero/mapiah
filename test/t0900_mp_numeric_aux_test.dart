// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_bezier_curve.dart';
import 'package:mapiah/src/auxiliary/mp_next_after_web.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_segment.dart';
import 'package:mapiah/src/auxiliary/mp_straight_segment.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_int_limits_native.dart'
    as native_limits;
import 'package:mapiah/src/constants/mp_int_limits_web.dart' as web_limits;

const double maxDelta = 1e-12;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('nextUp() and nextDown() for a positive number', () {
    double original = 1734.12;

    test('nextUp() should return a bigger number than the original', () {
      final double result = MPNumericAux.nextUp(original);

      expect(result, greaterThan(original));
      expect(result, closeTo(original, maxDelta));
    });

    test('nextDown() should return a smaller number than the original', () {
      final double result = MPNumericAux.nextDown(original);

      expect(result, lessThan(original));
      expect(result, closeTo(original, maxDelta));
    });
  });
  group('nextUp() and nextDown() for a negative number', () {
    double original = -32.122;

    test('nextUp() should return a bigger number than the original', () {
      final double result = MPNumericAux.nextUp(original);

      expect(result, greaterThan(original));
      expect(result, closeTo(original, maxDelta));
    });

    test('nextDown() should return a smaller number than the original', () {
      final double result = MPNumericAux.nextDown(original);

      expect(result, lessThan(original));
      expect(result, closeTo(original, maxDelta));
    });
  });
  group('nextUp() and nextDown() for 0.0', () {
    double original = 0.0;

    test('nextUp() should return a bigger number than the original', () {
      final double result = MPNumericAux.nextUp(original);

      expect(result, double.minPositive);
      expect(result, greaterThan(original));
    });

    test('nextDown() should return a smaller number than the original', () {
      final double result = MPNumericAux.nextDown(original);

      expect(result, -double.minPositive);
      expect(result, lessThan(original));
    });
  });

  group('nextUp() and nextDown() for double.minPositive', () {
    double original = double.minPositive;

    test('nextUp() should return a bigger number than the original', () {
      final double result = MPNumericAux.nextUp(original);

      expect(result, greaterThan(original));
      expect(result, closeTo(original, maxDelta));
    });

    test('nextDown() should return a smaller number than the original', () {
      final double result = MPNumericAux.nextDown(original);

      expect(result, 0.0);
      expect(result, lessThan(original));
    });
  });

  group('nextUp() and nextDown() for -double.minPositive', () {
    double original = -double.minPositive;

    test('nextUp() should return a bigger number than the original', () {
      final double result = MPNumericAux.nextUp(original);

      expect(result, 0.0);
      expect(result, greaterThan(original));
    });

    test('nextDown() should return a smaller number than the original', () {
      final double result = MPNumericAux.nextDown(original);

      expect(result, lessThan(original));
      expect(result, closeTo(original, maxDelta));
    });
  });

  group('MPNumericAux.nextUp', () {
    test('NaN stays NaN', () {
      final double nan = math.sqrt(-1);

      expect(MPNumericAux.nextUp(nan).isNaN, isTrue);
    });

    test('positive infinity stays infinity', () {
      expect(MPNumericAux.nextUp(double.infinity), double.infinity);
    });

    test('negative infinity steps to -maxFinite', () {
      expect(MPNumericAux.nextUp(double.negativeInfinity), -double.maxFinite);
    });

    test('zero steps to smallest positive subnormal', () {
      expect(MPNumericAux.nextUp(0.0), double.minPositive);
      expect(MPNumericAux.nextUp(-0.0), double.minPositive);
    });

    test('just below zero steps to zero', () {
      expect(MPNumericAux.nextUp(-double.minPositive), 0.0);
    });

    test('normal positives advance by 1 ULP', () {
      expect(MPNumericAux.nextUp(1.0), isNot(equals(1.0)));
      expect(MPNumericAux.nextUp(1.0) > 1.0, isTrue);
      expect(MPNumericAux.nextUp(2.0), closeTo(2.0, maxDelta));
    });

    test('normal negatives advance toward zero by 1 ULP', () {
      expect(MPNumericAux.nextUp(-1.0), closeTo(-1.0, maxDelta));
      expect(MPNumericAux.nextUp(-2.0) > -2.0, isTrue); // less negative
    });

    test('maxFinite steps to infinity', () {
      expect(MPNumericAux.nextUp(double.maxFinite), double.infinity);
    });
  });

  group('MPNumericAux.nextDown', () {
    test('NaN stays NaN', () {
      final double nan = math.sqrt(-1);

      expect(MPNumericAux.nextDown(nan).isNaN, isTrue);
    });

    test('negative infinity stays negative infinity', () {
      expect(
        MPNumericAux.nextDown(double.negativeInfinity),
        double.negativeInfinity,
      );
    });

    test('positive infinity steps to maxFinite', () {
      expect(MPNumericAux.nextDown(double.infinity), double.maxFinite);
    });

    test('zero steps to -smallest positive subnormal', () {
      expect(MPNumericAux.nextDown(0.0), -double.minPositive);
      expect(MPNumericAux.nextDown(-0.0), -double.minPositive);
    });

    test('just above zero steps to zero', () {
      expect(MPNumericAux.nextDown(double.minPositive), 0.0);
    });

    test('normal positives decrease by 1 ULP', () {
      final double nd = MPNumericAux.nextDown(2.0);

      expect(nd, closeTo(2.0, maxDelta));
      expect(nd < 2.0, isTrue);
    });

    test('normal negatives decrease away from zero by 1 ULP', () {
      expect(MPNumericAux.nextDown(-1.0) < -1.0, isTrue);
      expect(MPNumericAux.nextDown(-2.0), closeTo(-2.0, maxDelta));
    });

    test('minPositive stays finite', () {
      expect(MPNumericAux.nextDown(double.minPositive), 0.0);
    });
  });

  group('MPNextAfterWeb: the same edge cases as MPNumericAux', () {
    test('NaN and infinities', () {
      expect(MPNextAfterWeb.nextUp(double.nan).isNaN, isTrue);
      expect(MPNextAfterWeb.nextDown(double.nan).isNaN, isTrue);
      expect(MPNextAfterWeb.nextUp(double.infinity), double.infinity);
      expect(
        MPNextAfterWeb.nextUp(double.negativeInfinity),
        -double.maxFinite,
      );
      expect(MPNextAfterWeb.nextDown(double.infinity), double.maxFinite);
      expect(
        MPNextAfterWeb.nextDown(double.negativeInfinity),
        double.negativeInfinity,
      );
    });

    test('zero and the smallest subnormals', () {
      expect(MPNextAfterWeb.nextUp(0.0), double.minPositive);
      expect(MPNextAfterWeb.nextUp(-0.0), double.minPositive);
      expect(MPNextAfterWeb.nextDown(0.0), -double.minPositive);
      expect(MPNextAfterWeb.nextDown(-0.0), -double.minPositive);
      expect(MPNextAfterWeb.nextUp(-double.minPositive), 0.0);
      expect(MPNextAfterWeb.nextDown(double.minPositive), 0.0);
    });

    test('maxFinite steps to infinity', () {
      expect(MPNextAfterWeb.nextUp(double.maxFinite), double.infinity);
      expect(
        MPNextAfterWeb.nextDown(-double.maxFinite),
        double.negativeInfinity,
      );
    });
  });

  group('MPNextAfterWeb is exact', () {
    // The spacing of doubles in [2^e, 2^(e + 1)) is 2^(e - 52), and in
    // [2^(e - 1), 2^e) it is half that: at a power of two, the step toward
    // zero is half the step away from it.
    final double epsilon = math.pow(2.0, -52).toDouble();

    test('powers of two step by a full ULP away from zero', () {
      expect(MPNextAfterWeb.nextUp(1.0), 1.0 + epsilon);
      expect(MPNextAfterWeb.nextUp(2.0), 2.0 + (2 * epsilon));
      expect(MPNextAfterWeb.nextDown(-1.0), -1.0 - epsilon);
    });

    test('powers of two step by half an ULP toward zero', () {
      expect(MPNextAfterWeb.nextDown(1.0), 1.0 - (epsilon / 2));
      expect(MPNextAfterWeb.nextDown(2.0), 2.0 - epsilon);
      expect(MPNextAfterWeb.nextUp(-1.0), -1.0 + (epsilon / 2));
    });

    test('the step crosses the low 32-bit word boundary', () {
      // 1 + 2^-20 has the low 32 bits of its significand all zero, and the
      // double before it has them all one.
      final double x = 1.0 + math.pow(2.0, -20).toDouble();
      final double before = x - epsilon;

      expect(MPNextAfterWeb.nextDown(x), before);
      expect(MPNextAfterWeb.nextUp(before), x);
    });

    test('subnormals step by double.minPositive', () {
      const double subnormal = 5 * double.minPositive;

      expect(MPNextAfterWeb.nextUp(subnormal), 6 * double.minPositive);
      expect(MPNextAfterWeb.nextDown(subnormal), 4 * double.minPositive);
      expect(MPNextAfterWeb.nextUp(-subnormal), -4 * double.minPositive);
    });

    test('the largest subnormal steps to the smallest normal', () {
      // 2.2250738585072014e-308 is 2^-1022, the smallest normal double.
      const double smallestNormal = 2.2250738585072014e-308;
      final double largestSubnormal = smallestNormal - double.minPositive;

      expect(MPNextAfterWeb.nextUp(largestSubnormal), smallestNormal);
      expect(MPNextAfterWeb.nextDown(smallestNormal), largestSubnormal);
    });

    test('nextDown() undoes nextUp() and the other way around', () {
      const List<double> values = <double>[
        1734.12,
        -32.122,
        0.1,
        -0.1,
        1e-300,
        -1e300,
        123456789.987654321,
        double.minPositive,
        -double.maxFinite,
      ];

      for (final double value in values) {
        expect(MPNextAfterWeb.nextDown(MPNextAfterWeb.nextUp(value)), value);
        expect(MPNextAfterWeb.nextUp(MPNextAfterWeb.nextDown(value)), value);
      }
    });
  });

  group('mpMinimumInt and mpMaximumInt', () {
    test('Linux, macOS and Windows use the 64-bit limits', () {
      expect(mpMinimumInt, native_limits.mpMinimumInt);
      expect(mpMaximumInt, native_limits.mpMaximumInt);
      expect(native_limits.mpMaximumInt, 9223372036854775807);
      expect(native_limits.mpMinimumInt, -native_limits.mpMaximumInt - 1);
    });

    test('the web uses limits that are exact as JavaScript numbers', () {
      final int safeLimit = math.pow(2, 53).toInt() - 1;

      expect(web_limits.mpMaximumInt, safeLimit);
      expect(web_limits.mpMinimumInt, -safeLimit);
      expect(
        web_limits.mpMaximumInt.toDouble().toInt(),
        web_limits.mpMaximumInt,
      );
      expect(
        web_limits.mpMinimumInt.toDouble().toInt(),
        web_limits.mpMinimumInt,
      );
    });
  });

  group('MPNumericAux.directionOffsetToDegrees', () {
    test('cardinal directions use azimuth convention', () {
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(0, -1)),
        closeTo(180.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(1, 0)),
        closeTo(90.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(0, 1)),
        closeTo(0.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(-1, 0)),
        closeTo(270.0, maxDelta),
      );
    });

    test('diagonal directions map as expected', () {
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(1, 1)),
        closeTo(45.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(-1, 1)),
        closeTo(315.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(-1, -1)),
        closeTo(225.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(1, -1)),
        closeTo(135.0, maxDelta),
      );
    });

    test('zero direction returns 0.0', () {
      expect(
        MPNumericAux.directionOffsetToAzimuth(Offset.zero),
        closeTo(0.0, maxDelta),
      );
    });

    test('magnitude does not matter', () {
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(0, -10)),
        closeTo(180.0, maxDelta),
      );
      expect(
        MPNumericAux.directionOffsetToAzimuth(const Offset(10, 0)),
        closeTo(90.0, maxDelta),
      );
    });
  });

  group('MPNumericAux.rectContainsPointInclusive', () {
    final Rect rect = Rect.fromLTRB(-520.0, 62.0, -240.0, 192.0);

    test('includes left and top edges', () {
      expect(
        MPNumericAux.rectContainsPointInclusive(
          rect: rect,
          point: const Offset(-520.0, 62.0),
        ),
        isTrue,
      );
    });

    test('includes right and bottom edges', () {
      expect(
        MPNumericAux.rectContainsPointInclusive(
          rect: rect,
          point: const Offset(-240.0, 192.0),
        ),
        isTrue,
      );
    });

    test('includes point on left-bottom corner', () {
      expect(
        MPNumericAux.rectContainsPointInclusive(
          rect: rect,
          point: const Offset(-520.0, 192.0),
        ),
        isTrue,
      );
    });

    test('excludes point outside rect', () {
      expect(
        MPNumericAux.rectContainsPointInclusive(
          rect: rect,
          point: const Offset(-239.999, 192.0),
        ),
        isFalse,
      );
    });
  });

  group('MPNumericAux.bezierCurveTangent', () {
    test('returns a unit tangent at start', () {
      const MPBezierCurve curve = MPCubicBezierCurve(
        start: Offset(0, 0),
        c1: Offset(2, 0),
        c2: Offset(2, 2),
        end: Offset(0, 2),
      );

      final Offset t = MPNumericAux.bezierCurveTangent(
        curve,
        MPExtremityType.start,
      );

      expect(t.dx, closeTo(1.0, maxDelta));
      expect(t.dy, closeTo(0.0, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('returns a unit tangent at end', () {
      const MPBezierCurve curve = MPCubicBezierCurve(
        start: Offset(0, 0),
        c1: Offset(2, 0),
        c2: Offset(2, 2),
        end: Offset(0, 2),
      );

      final Offset t = MPNumericAux.bezierCurveTangent(
        curve,
        MPExtremityType.end,
      );

      expect(t.dx, closeTo(-1.0, maxDelta));
      expect(t.dy, closeTo(0.0, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('degenerate start tangent returns zero', () {
      const MPBezierCurve curve = MPCubicBezierCurve(
        start: Offset(1, 1),
        c1: Offset(1, 1),
        c2: Offset(2, 2),
        end: Offset(3, 3),
      );

      expect(
        MPNumericAux.bezierCurveTangent(curve, MPExtremityType.start),
        Offset.zero,
      );
    });

    test('degenerate end tangent returns zero', () {
      const MPBezierCurve curve = MPCubicBezierCurve(
        start: Offset(1, 1),
        c1: Offset(2, 2),
        c2: Offset(3, 3),
        end: Offset(3, 3),
      );

      expect(
        MPNumericAux.bezierCurveTangent(curve, MPExtremityType.end),
        Offset.zero,
      );
    });
  });

  group('MPBezierCurve.length', () {
    test(
      'returns near straight-line distance for collinear control points',
      () {
        const MPBezierCurve curve = MPCubicBezierCurve(
          start: Offset(0, 0),
          c1: Offset(1, 0),
          c2: Offset(2, 0),
          end: Offset(3, 0),
        );

        expect(curve.length(), closeTo(3.0, maxDelta));
      },
    );

    test('returns zero for degenerate cubic', () {
      const MPCubicBezierCurve curve = MPCubicBezierCurve(
        start: Offset(2, 2),
        c1: Offset(2, 2),
        c2: Offset(2, 2),
        end: Offset(2, 2),
      );

      expect(curve.length(), 0.0);
    });
  });

  group('MPSegment.length / MPStraightSegment.length', () {
    test('returns Euclidean distance for straight segment', () {
      const MPStraightSegment segment = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(3, 4),
      );

      expect(segment.length(), closeTo(5.0, maxDelta));
    });

    test('returns zero for degenerate straight segment', () {
      const MPStraightSegment segment = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(1, 1),
      );

      expect(segment.length(), 0.0);
    });

    test('works through MPSegment polymorphic reference', () {
      const MPSegment segment = MPStraightSegment(
        start: Offset(-1, -1),
        end: Offset(2, 3),
      );

      expect(segment.length(), closeTo(5.0, maxDelta));
    });
  });

  group('MPNumericAux.straightTangent', () {
    test('returns a unit tangent from start to end', () {
      const MPStraightSegment s = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(3, 4),
      );

      final Offset t = MPNumericAux.straightTangent(s);

      expect(t.dx, closeTo(0.6, maxDelta));
      expect(t.dy, closeTo(0.8, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('degenerate segment returns zero', () {
      const MPStraightSegment s = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(1, 1),
      );

      expect(MPNumericAux.straightTangent(s), Offset.zero);
    });
  });

  group('MPNumericAux.averageTangent', () {
    test('averages end of first and start of second (straight segments)', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(1, 0),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 0),
        end: Offset(1, 1),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);

      final double expected = math.sqrt(2) / 2;
      expect(t.dx, closeTo(expected, maxDelta));
      expect(t.dy, closeTo(expected, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('averages end of first and start of second (straight segments) 2', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(1, 1),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(2, 0),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);

      expect(t.dx, closeTo(1.0, maxDelta));
      expect(t.dy, closeTo(0.0, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('uses bezier end tangent when first is a cubic curve', () {
      const MPCubicBezierCurve s1 = MPCubicBezierCurve(
        start: Offset(0, 0),
        c1: Offset(0.33, 0),
        c2: Offset(0.66, 0),
        end: Offset(1, 0),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 0),
        end: Offset(1, 1),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);

      final double expected = math.sqrt(2) / 2;
      expect(t.dx, closeTo(expected, maxDelta));
      expect(t.dy, closeTo(expected, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('uses bezier end tangent when first is a cubic curve 2', () {
      const MPCubicBezierCurve s1 = MPCubicBezierCurve(
        start: Offset(0, 0),
        c1: Offset(1, 0),
        c2: Offset(2, 0),
        end: Offset(3, 0),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(3, 0),
        end: Offset(3, 1),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);

      final double expectedY = math.sqrt(0.1);
      final double expectedX = 3 * expectedY;

      expect(t.dx, closeTo(expectedX, maxDelta));
      expect(t.dy, closeTo(expectedY, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('uses bezier when both are cubic curves', () {
      const MPCubicBezierCurve s1 = MPCubicBezierCurve(
        start: Offset(-1.00005507808, 0),
        c1: Offset(-0.99873327689, 0.55342925736),
        c2: Offset(-0.55342925736, 0.99873327689),
        end: Offset(0, 1.00005507808),
      );
      const MPCubicBezierCurve s2 = MPCubicBezierCurve(
        start: Offset(0, 1.00005507808),
        c1: Offset(0.55342925736, 0.99873327689),
        c2: Offset(0.99873327689, 0.55342925736),
        end: Offset(1.00005507808, 0),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);

      expect(t.dx, closeTo(1.0, maxDelta));
      expect(t.dy, closeTo(0.0, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('degenerate first returns second start tangent', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(1, 1),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(1, 2),
      );

      final Offset t = MPNumericAux.averageTangent(s1, s2);
      expect(t.dx, closeTo(0.0, maxDelta));
      expect(t.dy, closeTo(1.0, maxDelta));
      expect(t.distance, closeTo(1.0, maxDelta));
    });

    test('both degenerate returns zero', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(1, 1),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(2, 2),
        end: Offset(2, 2),
      );

      expect(MPNumericAux.averageTangent(s1, s2), Offset.zero);
    });
  });

  group('MPNumericAux.normalFromTangent', () {
    test('returns a unit normal from a unit tangent', () {
      final Offset n = MPNumericAux.normalFromTangent(const Offset(1, 0));

      expect(n.dx, closeTo(0.0, maxDelta));
      expect(n.dy, closeTo(1.0, maxDelta));
      expect(n.distance, closeTo(1.0, maxDelta));
    });

    test('returns a unit normal from a unit tangent 2', () {
      final Offset n = MPNumericAux.normalFromTangent(const Offset(-1, 0));

      expect(n.dx, closeTo(0, maxDelta));
      expect(n.dy, closeTo(-1.0, maxDelta));
      expect(n.distance, closeTo(1.0, maxDelta));
    });

    test('returns a unit normal from a non unit tangent', () {
      final Offset n = MPNumericAux.normalFromTangent(const Offset(1, 1));

      final double expected = math.sqrt(2) / 2;

      expect(n.dx, closeTo(-expected, maxDelta));
      expect(n.dy, closeTo(expected, maxDelta));
      expect(n.distance, closeTo(1.0, maxDelta));
    });

    test('returns a unit normal from a non unit tangent 2', () {
      final Offset n = MPNumericAux.normalFromTangent(const Offset(-1, 1));

      final double expected = math.sqrt(2) / 2;

      expect(n.dx, closeTo(-expected, maxDelta));
      expect(n.dy, closeTo(-expected, maxDelta));
      expect(n.distance, closeTo(1.0, maxDelta));
    });

    test('normalizes non-unit tangents', () {
      final Offset n = MPNumericAux.normalFromTangent(const Offset(3, 4));

      expect(n.dx, closeTo(-0.8, maxDelta));
      expect(n.dy, closeTo(0.6, maxDelta));
      expect(n.distance, closeTo(1.0, maxDelta));
    });

    test('zero tangent returns zero', () {
      expect(MPNumericAux.normalFromTangent(Offset.zero), Offset.zero);
    });
  });

  group('MPNumericAux.segmentNormal', () {
    test('2 straight segments', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(1, 1),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(2, 0),
      );

      final double normal = MPNumericAux.segmentNormalFromSegments(
        firstSegment: s1,
        secondSegment: s2,
        isReversed: false,
      );
      expect(normal, closeTo(0.0, maxDelta));
    });

    test('2 straight segments (reversed)', () {
      const MPStraightSegment s1 = MPStraightSegment(
        start: Offset(0, 0),
        end: Offset(1, 1),
      );
      const MPStraightSegment s2 = MPStraightSegment(
        start: Offset(1, 1),
        end: Offset(2, 0),
      );

      final double normal = MPNumericAux.segmentNormalFromSegments(
        firstSegment: s1,
        secondSegment: s2,
        isReversed: true,
      );
      expect(normal, closeTo(180.0, maxDelta));
    });

    test('2 Bézier curve segments', () {
      const MPCubicBezierCurve s1 = MPCubicBezierCurve(
        start: Offset(-1.00005507808, 0),
        c1: Offset(-0.99873327689, 0.55342925736),
        c2: Offset(-0.55342925736, 0.99873327689),
        end: Offset(0, 1.00005507808),
      );
      const MPCubicBezierCurve s2 = MPCubicBezierCurve(
        start: Offset(0, 1.00005507808),
        c1: Offset(0.55342925736, 0.99873327689),
        c2: Offset(0.99873327689, 0.55342925736),
        end: Offset(1.00005507808, 0),
      );

      final double normal = MPNumericAux.segmentNormalFromSegments(
        firstSegment: s1,
        secondSegment: s2,
        isReversed: false,
      );
      expect(normal, closeTo(0.0, maxDelta));
    });

    test('2 Bézier curve segments (reversed)', () {
      const MPCubicBezierCurve s1 = MPCubicBezierCurve(
        start: Offset(-1.00005507808, 0),
        c1: Offset(-0.99873327689, 0.55342925736),
        c2: Offset(-0.55342925736, 0.99873327689),
        end: Offset(0, 1.00005507808),
      );
      const MPCubicBezierCurve s2 = MPCubicBezierCurve(
        start: Offset(0, 1.00005507808),
        c1: Offset(0.55342925736, 0.99873327689),
        c2: Offset(0.99873327689, 0.55342925736),
        end: Offset(1.00005507808, 0),
      );

      final double normal = MPNumericAux.segmentNormalFromSegments(
        firstSegment: s1,
        secondSegment: s2,
        isReversed: true,
      );
      expect(normal, closeTo(180.0, maxDelta));
    });
  });

  group('MPNumericAux.parseScalePercentage', () {
    test('parses plain, percent-suffixed and comma-decimal values', () {
      expect(MPNumericAux.parseScalePercentage('150'), closeTo(1.5, maxDelta));
      expect(MPNumericAux.parseScalePercentage('150%'), closeTo(1.5, maxDelta));
      expect(
        MPNumericAux.parseScalePercentage(' 12.5 % '),
        closeTo(0.125, maxDelta),
      );
      expect(
        MPNumericAux.parseScalePercentage('12,5'),
        closeTo(0.125, maxDelta),
      );
      expect(MPNumericAux.parseScalePercentage('100'), closeTo(1.0, maxDelta));
    });

    test('rejects empty, non-numeric, zero, negative and infinite values', () {
      expect(MPNumericAux.parseScalePercentage(''), isNull);
      expect(MPNumericAux.parseScalePercentage('%'), isNull);
      expect(MPNumericAux.parseScalePercentage('abc'), isNull);
      expect(MPNumericAux.parseScalePercentage('0'), isNull);
      expect(MPNumericAux.parseScalePercentage('-50'), isNull);
      expect(MPNumericAux.parseScalePercentage('Infinity'), isNull);
      expect(MPNumericAux.parseScalePercentage('NaN'), isNull);
    });
  });

  group('MPNumericAux.roundScaleAsTextPercentage', () {
    test('keeps 3 significant digits without rounding to fives', () {
      expect(MPNumericAux.roundScaleAsTextPercentage(1.23), '123%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.1234), '12.3%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.01234), '1.23%');
      expect(MPNumericAux.roundScaleAsTextPercentage(12.34), '1234%');
    });

    test('drops trailing zeros', () {
      expect(MPNumericAux.roundScaleAsTextPercentage(1.0), '100%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.125), '12.5%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.1), '10%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.005), '0.5%');
      expect(MPNumericAux.roundScaleAsTextPercentage(0.9996), '100%');
    });
  });
}
