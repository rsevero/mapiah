// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_transform.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Faithful Dart ports of Therion's `p_*_NSS` MetaPost point symbols, all in
/// `thPoint.mp` (Phase 4E). Same conventions as the other sets: unit space,
/// canvas pre-translated and scaled by [MPSymbolTransform], MetaPost's Y-up
/// coordinates negated. Every macro strokes with `PenC`, a `pencircle`, so
/// every stroke has round caps and joins. The Hobby curves use the control
/// points MetaPost computes for them.
abstract final class MPTherionPointSymbolsNSS {
  static const Map<
    MPTherionPointSymbol,
    void Function(Canvas, Offset, double, MPTherionSymbolPaint)
  >
  drawMethods = {
    MPTherionPointSymbol.aragoniteNSS: _drawAragoniteNSS,
    MPTherionPointSymbol.breakdownChokeNSS: _drawBreakdownChokeNSS,
    MPTherionPointSymbol.flowstoneChokeNSS: _drawFlowstoneChokeNSS,
    MPTherionPointSymbol.gradientNSS: _drawGradientNSS,
    MPTherionPointSymbol.gypsumFlowerNSS: _drawGypsumFlowerNSS,
    MPTherionPointSymbol.gypsumNSS: _drawGypsumNSS,
    MPTherionPointSymbol.lowEndNSS: _drawLowEndNSS,
    MPTherionPointSymbol.raftConeNSS: _drawRaftConeNSS,
    MPTherionPointSymbol.raftNSS: _drawRaftNSS,
  };

  /// Strokes [path], in unit space, with [paint]'s border as a round `PenC`.
  static void _strokePath(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
    Path path,
  ) {
    final Paint pen = Paint.from(paint.border!)
      ..style = PaintingStyle.stroke
      ..strokeWidth = mpTherionPenC
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas.drawPath(path, pen);
      },
    );
  }

  /// [segments], each a `(start, end)` pair in unit space, as one path.
  static Path _segments(List<(Offset, Offset)> segments) {
    final Path path = Path();

    for (final (Offset start, Offset end) in segments) {
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(end.dx, end.dy);
    }

    return path;
  }

  /// `p_gypsum_NSS`: a cross `.5u` wide and tall.
  static void _drawGypsumNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _strokePath(
    canvas,
    position,
    u,
    paint,
    _segments(const <(Offset, Offset)>[
      (Offset(-0.25, 0), Offset(0.25, 0)),
      (Offset(0, 0.25), Offset(0, -0.25)),
    ]),
  );

  /// `p_aragonite_NSS`: a vertical stem from `y = -.4u` to `.3u` with two
  /// pairs of curved branches rising from it, at `y = -.1u` and `.2u`.
  static void _drawAragoniteNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path()
      ..moveTo(0, 0.4)
      ..lineTo(0, -0.3)
      // (0,-.1u){dir 40}..{dir 5}(.3u,.08u) and its mirror image.
      ..moveTo(0, 0.1)
      ..cubicTo(0.09177, 0.023, 0.1802, -0.06952, 0.3, -0.08)
      ..moveTo(0, 0.1)
      ..cubicTo(-0.09177, 0.023, -0.1802, -0.06952, -0.3, -0.08)
      // (0,.2u){dir 30}..{dir 5}(.25u,.3u) and its mirror image.
      ..moveTo(0, -0.2)
      ..cubicTo(0.07869, -0.24542, 0.15929, -0.29207, 0.25, -0.3)
      ..moveTo(0, -0.2)
      ..cubicTo(-0.07869, -0.24542, -0.15929, -0.29207, -0.25, -0.3);

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_gypsumflower_NSS`: a curl that winds out from `(.18u, 0)` and ends
  /// in a tail to the upper left,
  /// `(.18u,0){left}..(0,.15u)..(.2u,.3u)..(.4u,0)..(.15u,-.28u)..
  /// {dir 120}(-.4u,.15u)`.
  static void _drawGypsumFlowerNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path()
      ..moveTo(0.18, 0)
      ..cubicTo(0.08633, 0, 0.00165, -0.06116, 0, -0.15)
      ..cubicTo(-0.00183, -0.24837, 0.09648, -0.3167, 0.2, -0.3)
      ..cubicTo(0.33484, -0.27827, 0.41487, -0.14134, 0.4, 0)
      ..cubicTo(0.38539, 0.13875, 0.28627, 0.25525, 0.15, 0.28)
      ..cubicTo(-0.09802, 0.32504, -0.26703, 0.0803, -0.4, -0.15);

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_raft_NSS`: an S-shaped wave `1u` wide,
  /// `(-.5u,.2u){dir -80}..(-.3u,-.2u)..origin..(.3u,.2u)..
  /// {dir -80}(.5u,-.2u)`.
  static void _drawRaftNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path()
      ..moveTo(-0.5, -0.2)
      ..cubicTo(-0.47057, -0.03302, -0.45905, 0.1652, -0.3, 0.2)
      ..cubicTo(-0.1732, 0.22772, -0.07472, 0.11375, 0, 0)
      ..cubicTo(0.07472, -0.11375, 0.1732, -0.22772, 0.3, -0.2)
      ..cubicTo(0.45906, -0.1652, 0.47057, 0.03302, 0.5, 0.2);

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_raftcone_NSS`: an open triangle, apex up, `.6u` wide and `.8u` tall.
  static void _drawRaftConeNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path()
      ..moveTo(-0.3, 0.4)
      ..lineTo(0, -0.4)
      ..lineTo(0.3, 0.4);

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_lowend_NSS`: a single horizontal line `.8u` long.
  static void _drawLowEndNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _strokePath(
    canvas,
    position,
    u,
    paint,
    _segments(const <(Offset, Offset)>[(Offset(-0.4, 0), Offset(0.4, 0))]),
  );

  /// `p_flowstonechoke_NSS`: the curve
  /// `p := (-.4u,-.4u){right}..{dir120}(-.2u,-.2u){dir -20}..{up}(0,0)`,
  /// its copy shifted `.2u` up, and both reflected about the vertical axis.
  static void _drawFlowstoneChokeNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path();

    for (final double side in const <double>[1, -1]) {
      for (final double shift in const <double>[0, -0.2]) {
        path
          ..moveTo(-0.4 * side, 0.4 + shift)
          ..cubicTo(
            -0.25403 * side,
            0.4 + shift,
            -0.14653 * side,
            0.2926 + shift,
            -0.2 * side,
            0.2 + shift,
          )
          ..cubicTo(
            -0.09734 * side,
            0.23737 + shift,
            0,
            0.13127 + shift,
            0,
            shift,
          );
      }
    }

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_breakdownchoke_NSS`: three stroked polygons, two triangles and a
  /// quadrilateral, like loose blocks.
  static void _drawBreakdownChokeNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path path = Path()
      ..addPolygon(const <Offset>[
        Offset(-0.5, 0.1),
        Offset(-0.15, -0.05),
        Offset(-0.48, -0.2),
      ], true)
      ..addPolygon(const <Offset>[
        Offset(-0.2, 0.2),
        Offset(0.15, 0.18),
        Offset(-0.08, -0.14),
      ], true)
      ..addPolygon(const <Offset>[
        Offset(0.1, 0),
        Offset(0.4, 0.1),
        Offset(0.5, -0.2),
        Offset(0.1, -0.2),
      ], true);

    _strokePath(canvas, position, u, paint, path);
  }

  /// `p_gradient_NSS`, by Philip Schuchardt: a vertical stroke flanked on
  /// each side by two strokes fanning out from below, like a cone.
  static void _drawGradientNSS(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) => _strokePath(
    canvas,
    position,
    u,
    paint,
    _segments(const <(Offset, Offset)>[
      (Offset(-0.3, 0.5), Offset(-0.7, 0.2)),
      (Offset(-0.2, 0.4), Offset(-0.4, -0.3)),
      (Offset(0, 0.3), Offset(0, -0.6)),
      (Offset(0.3, 0.5), Offset(0.7, 0.2)),
      (Offset(0.2, 0.4), Offset(0.4, -0.3)),
    ]),
  );
}
