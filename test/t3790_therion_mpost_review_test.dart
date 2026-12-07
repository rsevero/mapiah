// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_adjust_step_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_dash_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_aut/mp_pit_aut_line_decorator.dart';
import 'package:mapiah/src/painters/therion_aut/mp_therion_area_pattern_tiles_aut.dart';
import 'package:mapiah/src/painters/therion_aut/mp_wall_ice_aut_line_decorator.dart';
import 'package:mapiah/src/painters/therion_aut/mp_wall_pit_aut_line_decorator.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_chimney_skbb_line_decorator.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_survey_surface_skbb_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_area_pattern_tiles.dart';

/// Records what a decorator draws.
class _RecordingCanvas implements Canvas {
  final List<(Path, Paint)> paths = <(Path, Paint)>[];
  final List<Offset> circles = <Offset>[];

  @override
  void drawPath(Path path, Paint paint) {
    paths.add((path, Paint.from(paint)));
  }

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    circles.add(c);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  /// The paths filled with [color].
  List<Path> filled(Color color) => <Path>[
    for (final (Path path, Paint paint) in paths)
      if ((paint.style == PaintingStyle.fill) && (paint.color == color)) path,
  ];
}

/// Checks the ports reviewed against MetaPost's own rendering of Therion's
/// macros.
void main() {
  const double u = 12;
  const MPSymbolUnit symbolUnit = MPSymbolUnit.preview(
    canvasValue: u,
    oneMeterInLocalUnits: 1,
  );
  final Paint black = Paint()..color = const Color(0xFF000000);
  final Color background = THPaint.thPaintWhiteBackground.color;

  Path straightLine(double length) => Path()
    ..moveTo(0, 0)
    ..lineTo(length, 0);

  _RecordingCanvas decorate(MPLineDecorator decorator, Path path) {
    final _RecordingCanvas canvas = _RecordingCanvas();

    decorator.decorate(
      canvas: canvas,
      path: path,
      color: black,
      symbolUnit: symbolUnit,
      isReversed: false,
    );

    return canvas;
  }

  group('adjust_step', () {
    test('divides a line into floor(len / s) steps, or 2', () {
      // 9.256 / 0.8 = 11.57: Therion takes 11 steps, not 12.
      expect(MPAdjustStepAux.count(9.256, 0.8), 11);
      expect(MPAdjustStepAux.count(10, 1), 10);
      // A step longer than half the line: two steps.
      expect(MPAdjustStepAux.count(1, 0.8), 2);
      expect(MPAdjustStepAux.count(1, 5), 2);
      expect(MPAdjustStepAux.count(0, 1), 0);
      expect(MPAdjustStepAux.count(100, 1, maximum: 7), 7);
    });
  });

  group('AUT pit', () {
    // 10u long: adjust_step(10u, 0.5u) is 20 steps of 0.5u.
    final Path line = straightLine(10 * u);

    test('blanks out and outlines its triangles by default', () {
      // Without a `-height`, Therion sets ATTR__height to -1.
      for (final MPLineDecorator decorator in <MPLineDecorator>[
        const MPPitAUTLineDecorator().forLineHeight(null),
        const MPPitAUTLineDecorator().forLineHeight(9.9),
      ]) {
        final _RecordingCanvas canvas = decorate(decorator, line);

        expect(canvas.filled(black.color), isEmpty);
        expect(canvas.filled(background), hasLength(20));
      }
    });

    test('fills its triangles from height 10', () {
      final _RecordingCanvas canvas = decorate(
        const MPPitAUTLineDecorator().forLineHeight(10),
        line,
      );
      final List<Path> triangles = canvas.filled(black.color);

      expect(triangles, hasLength(20));

      // `triangle_width := symsize/2`, centred in its step, and as tall as
      // `symsize/2`.
      final Rect first = triangles.first.getBounds();

      expect(first.left, closeTo(0.125 * u, 1e-6));
      expect(first.width, closeTo(0.25 * u, 1e-6));
      expect(first.height, closeTo(0.25 * u, 1e-6));
    });

    test('AUT wall:pit follows the height too', () {
      final Path wall = straightLine(10 * u);

      expect(
        decorate(
          const MPWallPitAUTLineDecorator().forLineHeight(null),
          wall,
        ).filled(black.color),
        isEmpty,
      );
      expect(
        decorate(
          const MPWallPitAUTLineDecorator().forLineHeight(12),
          wall,
        ).filled(black.color),
        isNotEmpty,
      );
    });
  });

  group('AUT wall:ice', () {
    int marks(Path path) {
      final _RecordingCanvas canvas = _RecordingCanvas();

      const MPWallIceAUTLineDecorator().decorate(
        canvas: canvas,
        path: path,
        color: black,
        symbolUnit: symbolUnit,
        isReversed: false,
      );

      // One path per mark; the last path is the wall itself.
      return canvas.paths.length - 1;
    }

    test('draws a mark every adjust_step(len, 0.6u)', () {
      expect(marks(straightLine(6 * u)), 10);
    });

    test('skips marks that overlap the last one or cross the wall', () {
      // A hairpin turning right: the marks, on the wall's right, fold into
      // each other and into the wall's other arm.
      final Path hairpin = Path()
        ..moveTo(0, 0)
        ..lineTo(6 * u, 0)
        ..lineTo(0, -0.5 * u);

      expect(marks(hairpin), lessThan(20));
    });
  });

  group('absolute dash patterns at Therion default scale', () {
    test('an evenly dash is 3bp, a quarter of u', () {
      expect(mpTherionBpUnits, closeTo(1 / 12, 1e-12));
      expect(mpTherionEvenlyDashUnits, closeTo(0.25, 1e-12));

      final _RecordingCanvas canvas = decorate(
        const MPChimneySKBBLineDecorator(),
        straightLine(10 * u),
      );
      final List<PathMetric> dashes = canvas.paths.first.$1
          .computeMetrics()
          .toList();

      expect(dashes.first.length, closeTo(0.25 * u, 1e-6));
    });

    test('withdots starts half a pitch in', () {
      final _RecordingCanvas canvas = decorate(
        const MPSurveySurfaceSKBBLineDecorator(),
        straightLine(10 * u),
      );
      // `withdots scaled 0.2`: one dot every 1bp, the first 0.5bp in.
      final double pitch = 0.2 * mpTherionWithDotsPitchUnits * u;

      expect(canvas.circles.first.dx, closeTo(pitch / 2, 1e-6));
      expect(canvas.circles[1].dx - canvas.circles[0].dx, closeTo(pitch, 1e-6));
    });
  });

  group('area pattern tiles', () {
    const Color ink = Color(0xFF000000);

    // `beginpattern` tiles are one pattern step, as therion.mp writes it to
    // patterns.dat: the step it names, or its picture's bounding box.
    void expectTile(Image tile, double widthUnits, double heightUnits) {
      expect(
        tile.width,
        (widthUnits * mpTherionAreaPatternTileUnitPixels).round(),
      );
      expect(
        tile.height,
        (heightUnits * mpTherionAreaPatternTileUnitPixels).round(),
      );
    }

    test('UIS tiles are one pattern step', () {
      // pattern_water_UIS: lines .18u apart, rotated 45 degrees.
      final double water = 0.18 * math.sqrt2;
      // pattern_sump_UIS: a .25u grid, .27u with its pen, rotated 45.
      final double sump = 0.27 * math.sqrt2;

      expectTile(
        MPTherionAreaPatternTilesUIS.buildWaterTile(ink),
        water,
        water,
      );
      expectTile(MPTherionAreaPatternTilesUIS.buildSumpTile(ink), sump, sump);
      expectTile(MPTherionAreaPatternTilesUIS.buildFlowstoneTile(ink), 1, 0.8);
      // pattern_debris_SKBB: its picture's bounding box.
      expectTile(
        MPTherionAreaPatternTilesUIS.buildDebrisTile(ink),
        19.27025 / 12,
        17.84834 / 12,
      );
    });

    test('AUT tiles are one pattern step', () {
      expectTile(MPTherionAreaPatternTilesAUT.buildWaterTile(ink), 0.18, 0.18);
      expectTile(MPTherionAreaPatternTilesAUT.buildSumpTile(ink), 0.27, 0.27);
      expectTile(MPTherionAreaPatternTilesAUT.buildIceTile(ink), 0.9, 0.5);
      expectTile(
        MPTherionAreaPatternTilesAUT.buildFlowstoneTile(ink),
        0.66,
        0.66,
      );
      expectTile(MPTherionAreaPatternTilesAUT.buildSandTile(ink), 2.4, 2.4);
      expectTile(MPTherionAreaPatternTilesAUT.buildPebblesTile(ink), 5.1, 5.1);
    });
  });

  group('dashes along small paths', () {
    test('follow the true arc length of a path drawn at u = 1', () {
      // p_waterflow_UIS's curve, 1.579u long. Skia measures curves to
      // within half a path unit, which at u = 1 makes it 1.460u.
      final Path curve = Path()
        ..moveTo(0, 0.5)
        ..cubicTo(0, 0.41719, -0.13979, 0.3887, -0.12, 0.3)
        ..cubicTo(-0.09431, 0.18492, 0.14665, 0.29211, 0.15, 0.15)
        ..cubicTo(0.15363, -0.00424, -0.09842, 0.11127, -0.13, 0)
        ..cubicTo(-0.16545, -0.12485, 0.03241, -0.11507, 0.08, -0.2)
        ..cubicTo(0.13795, -0.30342, 0, -0.39355, 0, -0.5);
      // `dashed evenly scaled .5`: .125u on, .125u off, so 7 dashes, the
      // last cut short: 6 full periods take 1.5u.
      final List<PathMetric> dashes = MPDashAux.dash(
        curve,
        dash: 0.125,
        gap: 0.125,
      ).computeMetrics().toList();

      expect(dashes, hasLength(7));
    });
  });
}
