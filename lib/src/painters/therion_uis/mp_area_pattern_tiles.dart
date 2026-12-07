// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/helpers/mp_directional_curve_aux.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_tile_aux.dart';

/// Builds the Phase 1 Therion UIS area fill pattern tiles.
///
/// Every tile is rasterized once, at a fixed resolution
/// ([mpTherionAreaPatternTileUnitPixels] pixels per symbol unit `u`), and
/// reused via [MPPatternCache]. At paint time the tile is scaled to the
/// current on-screen `u` through the `ImageShader`'s transform matrix, so a
/// single raster works at every zoom level. Coordinates are transcribed
/// directly from the `beginpattern` blocks in therion-mpost/thArea.mp, in
/// Therion's own Y-up coordinates (see [MPTherionTileAux]).
abstract final class MPTherionAreaPatternTilesUIS {
  /// `pattern_water_UIS`: lines `.18u` apart, `0.02u` wide, rotated 45
  /// degrees. One line crosses the tile corner to corner.
  static ui.Image buildWaterTile(ui.Color lineColor) {
    return _diagonalTile(
      spacingUnits: mpTherionUISWaterSpacingUnits,
      color: lineColor,
      crossed: false,
    );
  }

  /// `pattern_sump_UIS`: a `.25u` grid rotated 45 degrees, whose step is
  /// its picture's bounding box, `.27u` with its `0.02u` pen.
  static ui.Image buildSumpTile(ui.Color lineColor) {
    return _diagonalTile(
      spacingUnits: mpTherionUISSumpSpacingUnits,
      color: lineColor,
      crossed: true,
    );
  }

  /// `pattern_debris_SKBB`, which `a_debris_UIS` uses: three `.3u` strokes
  /// in a cell its picture's bounding box sizes.
  static ui.Image buildDebrisTile(ui.Color lineColor) {
    const double u = MPTherionTileAux.u;
    final ui.Paint paint = MPTherionTileAux.stroke(lineColor);

    return MPTherionTileAux.pattern(
      widthUnits: mpTherionUISDebrisCellXUnits,
      heightUnits: mpTherionUISDebrisCellYUnits,
      draw: (canvas) {
        for (final (double angle, double x, double y)
            in mpTherionUISDebrisTicks) {
          final ui.Offset half = ui.Offset.fromDirection(
            angle * math.pi / 180,
            0.15 * u,
          );
          final ui.Offset centre = ui.Offset(x * u, y * u);

          canvas.drawLine(centre - half, centre + half, paint);
        }
      },
    );
  }

  /// `pattern_flowstone_ASF`: `(-.35u,0){dir -60}..{dir 60}(.35u,0)`, and
  /// again shifted by `(.35u,.4u)`, in a `u` by `.8u` cell.
  static ui.Image buildFlowstoneTile(ui.Color lineColor) {
    const double u = MPTherionTileAux.u;
    final ui.Paint paint = MPTherionTileAux.stroke(lineColor);

    ui.Path curve(double dx, double dy) {
      return MPDirectionalCurveAux.buildCurvePath(
        start: ui.Offset((dx - 0.35) * u, dy * u),
        end: ui.Offset((dx + 0.35) * u, dy * u),
        startDirectionDegrees: -60,
        endDirectionDegrees: 60,
      );
    }

    return MPTherionTileAux.pattern(
      widthUnits: 1,
      heightUnits: 0.8,
      draw: (canvas) {
        canvas
          ..drawPath(curve(0, 0), paint)
          ..drawPath(curve(0.35, 0.4), paint);
      },
    );
  }

  /// `a_sand_UIS`: a `PenC` dot every `u`, `randomized 0.7u`.
  static ui.Image buildSandTile(ui.Color lineColor) {
    final ui.Paint paint = ui.Paint()
      ..color = lineColor
      ..style = ui.PaintingStyle.fill;

    return MPTherionTileAux.scatter(
      stepUnits: 1,
      count: mpTherionUISSandGridSize,
      jitterUnits: 0.7,
      salt: 0,
      rotated: false,
      motif: (canvas, random) => canvas.drawCircle(
        ui.Offset.zero,
        MPTherionTileAux.penCWidth / 2,
        paint,
      ),
    );
  }

  static ui.Image buildMoonmilkTile(ui.Color lineColor) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);
    final ui.Paint paint = ui.Paint()
      ..color = lineColor
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 0.05 * mpTherionAreaPatternTileUnitPixels;

    canvas.drawPath(
      _buildMoonmilkScallops(dx: 0, dy: mpTherionUISMoonmilkStaggerYUnits),
      paint,
    );
    canvas.drawPath(
      _buildMoonmilkScallops(
        dx: mpTherionUISMoonmilkCellXUnits,
        dy: mpTherionUISMoonmilkStaggerYUnits,
      ),
      paint,
    );
    canvas.drawPath(
      _buildMoonmilkScallops(
        dx: mpTherionUISMoonmilkStaggerXUnits,
        dy: mpTherionUISMoonmilkCellYUnits,
      ),
      paint,
    );

    return recorder.endRecording().toImageSync(
      (mpTherionUISMoonmilkCellXUnits * mpTherionAreaPatternTileUnitPixels)
          .round(),
      (mpTherionUISMoonmilkCellYUnits * mpTherionAreaPatternTileUnitPixels)
          .round(),
    );
  }

  static ui.Path _buildMoonmilkScallops({
    required double dx,
    required double dy,
  }) {
    final ui.Path path = ui.Path()
      ..moveTo(
        (mpTherionUISMoonmilkScallopXUnits.first + dx) *
            mpTherionAreaPatternTileUnitPixels,
        dy * mpTherionAreaPatternTileUnitPixels,
      );

    _addMoonmilkScallop(
      path: path,
      startXUnits: mpTherionUISMoonmilkScallopXUnits[0],
      endXUnits: mpTherionUISMoonmilkScallopXUnits[1],
      dx: dx,
      dy: dy,
    );
    _addMoonmilkScallop(
      path: path,
      startXUnits: mpTherionUISMoonmilkScallopXUnits[1],
      endXUnits: mpTherionUISMoonmilkScallopXUnits[2],
      dx: dx,
      dy: dy,
    );
    _addMoonmilkScallop(
      path: path,
      startXUnits: mpTherionUISMoonmilkScallopXUnits[2],
      endXUnits: mpTherionUISMoonmilkScallopXUnits[3],
      dx: dx,
      dy: dy,
    );

    return path;
  }

  static void _addMoonmilkScallop({
    required ui.Path path,
    required double startXUnits,
    required double endXUnits,
    required double dx,
    required double dy,
  }) {
    final double controlLengthUnits =
        (endXUnits - startXUnits) * mpTherionUISMoonmilkControlLengthFactor;
    final double controlY =
        (dy - controlLengthUnits) * mpTherionAreaPatternTileUnitPixels;

    path.cubicTo(
      (startXUnits + dx) * mpTherionAreaPatternTileUnitPixels,
      controlY,
      (endXUnits + dx) * mpTherionAreaPatternTileUnitPixels,
      controlY,
      (endXUnits + dx) * mpTherionAreaPatternTileUnitPixels,
      dy * mpTherionAreaPatternTileUnitPixels,
    );
  }

  /// One line, or two crossed when [crossed], from corner to corner of a
  /// tile sized so parallel lines repeat [spacingUnits] apart: a pattern
  /// rotated 45 degrees, drawn with `pensquare scaled (0.02u)`.
  static ui.Image _diagonalTile({
    required double spacingUnits,
    required ui.Color color,
    required bool crossed,
  }) {
    final double sideUnits = spacingUnits * math.sqrt2;
    final double side = sideUnits * MPTherionTileAux.u;
    final ui.Paint paint = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = mpTherionUISWaterPenUnits * MPTherionTileAux.u
      ..strokeCap = ui.StrokeCap.square;

    return MPTherionTileAux.pattern(
      widthUnits: sideUnits,
      heightUnits: sideUnits,
      draw: (canvas) {
        // Rotated 45 degrees, Therion's vertical lines run to the upper
        // left: from the lower right corner to the upper left one, Y up.
        canvas.drawLine(ui.Offset(side, 0), ui.Offset(0, side), paint);

        if (crossed) {
          canvas.drawLine(ui.Offset.zero, ui.Offset(side, side), paint);
        }
      },
    );
  }
}
