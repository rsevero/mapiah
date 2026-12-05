// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_transform.dart';
import 'package:mapiah/src/painters/helpers/mp_thclean.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Faithful Dart ports of Therion's `p_*_ASF` MetaPost point symbols, all in
/// `thPoint.mp` (Phase 4E). Same conventions as the other sets: unit space,
/// canvas pre-translated and scaled by [MPSymbolTransform], MetaPost's Y-up
/// coordinates negated. Every stroke is a `pencircle`, so it has round caps
/// and joins.
abstract final class MPTherionPointSymbolsASF {
  static const Map<
    MPTherionPointSymbol,
    void Function(Canvas, Offset, double, MPTherionSymbolPaint)
  >
  drawMethods = {
    MPTherionPointSymbol.bedrockASF: _drawBedrockASF,
    MPTherionPointSymbol.rimstoneDamASF: _drawRimstoneDamASF,
    MPTherionPointSymbol.rimstonePoolASF: _drawRimstonePoolASF,
    MPTherionPointSymbol.rootASF: _drawRootASF,
    MPTherionPointSymbol.stationFixedASF: _drawStationFixedASF,
    MPTherionPointSymbol.stationNaturalASF: _drawStationNaturalASF,
    MPTherionPointSymbol.stationTemporaryASF: _drawStationTemporaryASF,
    MPTherionPointSymbol.vegetableDebrisASF: _drawVegetableDebrisASF,
  };

  /// [paint]'s border as a round `pencircle` of [penFactor] units of `u`.
  static Paint _pen(MPTherionSymbolPaint paint, double penFactor) =>
      Paint.from(paint.border!)
        ..style = PaintingStyle.stroke
        ..strokeWidth = penFactor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

  /// MetaPost's `thdraw origin`: a dot as wide as the current pen.
  static void _drawDot(
    Canvas canvas,
    MPTherionSymbolPaint paint,
    double penFactor,
  ) {
    canvas.drawCircle(
      Offset.zero,
      penFactor / 2,
      Paint.from(paint.border!)..style = PaintingStyle.fill,
    );
  }

  /// Strokes [segments], each a `(start, end)` pair in unit space, with a
  /// `PenC` pen.
  static void _drawSegments(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
    List<(Offset, Offset)> segments,
  ) {
    final Path path = Path();

    for (final (Offset start, Offset end) in segments) {
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(end.dx, end.dy);
    }

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas.drawPath(path, _pen(paint, mpTherionPenC));
      },
    );
  }

  /// `p_bedrock_ASF`: a `1u` horizontal line with a `.2u` tick up from it at
  /// `x = -.3u` and one down at `x = .3u`, `PenC`.
  static void _drawBedrockASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _drawSegments(canvas, position, u, paint, const <(Offset, Offset)>[
    (Offset(-0.5, 0), Offset(0.5, 0)),
    (Offset(-0.3, 0), Offset(-0.3, -0.2)),
    (Offset(0.3, 0), Offset(0.3, 0.2)),
  ]);

  /// `p_vegetabledebris_ASF`: two parallel slanted strokes crossed by two
  /// horizontal ones, a hash sign, `PenC`.
  static void _drawVegetableDebrisASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _drawSegments(canvas, position, u, paint, const <(Offset, Offset)>[
    (Offset(-0.3, 0.3), Offset(0, -0.3)),
    (Offset(0, 0.3), Offset(0.3, -0.3)),
    (Offset(-0.25, -0.13), Offset(0.38, -0.13)),
    (Offset(-0.38, 0.13), Offset(0.25, 0.13)),
  ]);

  /// `p_root_ASF`: a `1u` vertical stem at `x = -.1u` with three short
  /// strokes slanting down to its right, `PenC`.
  static void _drawRootASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _drawSegments(canvas, position, u, paint, const <(Offset, Offset)>[
    (Offset(-0.1, 0.5), Offset(-0.1, -0.5)),
    (Offset(-0.1, 0.3), Offset(0.1, 0.5)),
    (Offset(-0.1, 0.1), Offset(0.1, 0.3)),
    (Offset(-0.1, -0.1), Offset(0.1, 0.1)),
  ]);

  /// `p_rimstonedam_ASF`'s arc, `(-.4u,.2u){dir -70}..{dir 70}(.4u,.2u)`,
  /// with the control points MetaPost computes for it.
  static Path _rimstoneArc() => Path()
    ..moveTo(-0.4, -0.2)
    ..cubicTo(-0.26407, 0.17343, 0.26407, 0.17343, 0.4, -0.2);

  /// `p_rimstonedam_ASF`: a downward arc, `PenC`.
  static void _drawRimstoneDamASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas.drawPath(_rimstoneArc(), _pen(paint, mpTherionPenC));
      },
    );
  }

  /// `p_rimstonepool_ASF`: the rimstone dam's arc with the part of it below
  /// `y = .1u` filled, `buildcycle(p, (.5u,.1u)--(-.5u,.1u))`, with the
  /// control points MetaPost computes for it.
  static void _drawRimstonePoolASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path pool = Path()
      ..moveTo(-0.3488, -0.1)
      ..cubicTo(-0.18367, 0.1401, 0.18367, 0.14009, 0.3488, -0.1)
      ..close();

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas
          ..drawPath(
            pool,
            Paint.from(paint.border!)..style = PaintingStyle.fill,
          )
          ..drawPath(_rimstoneArc(), _pen(paint, mpTherionPenC));
      },
    );
  }

  /// `p_station_fixed_ASF`: a background-cleared equilateral triangle, one
  /// vertex up, circumradius `.2u`, `PenD`, with a center dot. AUT reaches
  /// it too, through `let p_station_fixed_AUT = p_station_painted_AUT =
  /// p_station_fixed_ASF`.
  static void _drawStationFixedASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    // MetaPost `z rotated 120 / 240` of `(0, .2)`.
    const double side = 0.17320508; // .2 * sin(120°)
    final Path triangle = Path()
      ..moveTo(0, -0.2)
      ..lineTo(-side, 0.1)
      ..lineTo(side, 0.1)
      ..close();

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        MPThClean.drawPath(
          canvas: canvas,
          path: triangle,
          backgroundColor: THPaint.thPaintWhiteBackground.color,
        );
        canvas.drawPath(triangle, _pen(paint, mpTherionPenD));
        _drawDot(canvas, paint, mpTherionPenD);
      },
    );
  }

  /// `p_station_natural_ASF`: a background-cleared circle `.3u` across,
  /// `PenD`, with a center dot.
  static void _drawStationNaturalASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path circle = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.15));

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        MPThClean.drawPath(
          canvas: canvas,
          path: circle,
          backgroundColor: THPaint.thPaintWhiteBackground.color,
        );
        canvas.drawPath(circle, _pen(paint, mpTherionPenD));
        _drawDot(canvas, paint, mpTherionPenD);
      },
    );
  }

  /// `p_station_temporary_ASF`: a `.4u` cross, `PenD`, its middle cleared by
  /// a `.16u` circle, then a `PenC` dot in that gap.
  static void _drawStationTemporaryASF(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path cross = Path()
      ..moveTo(-0.2, 0)
      ..lineTo(0.2, 0)
      ..moveTo(0, -0.2)
      ..lineTo(0, 0.2);

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas.drawPath(cross, _pen(paint, mpTherionPenD));
        MPThClean.drawPath(
          canvas: canvas,
          path: Path()
            ..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.08)),
          backgroundColor: THPaint.thPaintWhiteBackground.color,
        );
        _drawDot(canvas, paint, mpTherionPenC);
      },
    );
  }
}
