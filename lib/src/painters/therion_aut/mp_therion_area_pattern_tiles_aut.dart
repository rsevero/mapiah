// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_seeded_random.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_tile_aux.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_therion_area_pattern_tiles_skbb.dart';

/// Builds the Therion AUT area pattern tiles, from `uAUT.mp`.
///
/// `pattern_water_AUT`, `pattern_sump_AUT`, `pattern_sand_AUT`,
/// `pattern_pebbles_AUT`, `pattern_ice_AUT` and `pattern_flowstone_AUT` are
/// `beginpattern` blocks, drawn here at their own pattern steps; the random
/// marks inside the sand and pebbles patterns are drawn with
/// [MPTherionTileAux.scatter]. `a_blocks_AUT`, `a_debris_AUT` and
/// `a_snow_AUT` are scatter loops, drawn with the macro's own step, spread
/// and mark. Therion leaves out scattered marks that cross the area's
/// outline and draws the outline of ice, snow, water and sump areas, which
/// a repeating tile can't do.
abstract final class MPTherionAreaPatternTilesAUT {
  static const double _u = MPTherionTileAux.u;

  /// `pattern_water_AUT`: `origin--10up`, `.18u` apart, rotated 90 degrees:
  /// horizontal lines `.18u` apart, `pensquare scaled (0.02u)`, over
  /// `col_water_bg`, which `a_water_AUT` fills first.
  static ui.Image buildWaterTile(ui.Color color) {
    final ui.Paint paint = _squarePen(color);

    return MPTherionTileAux.pattern(
      widthUnits: 0.18,
      heightUnits: 0.18,
      background: THPaint.thColorTherionAUTWaterBackground,
      draw: (canvas) =>
          canvas.drawLine(ui.Offset.zero, ui.Offset(0.18 * _u, 0), paint),
    );
  }

  /// `pattern_sump_AUT`: `origin--(0,.25u)` and `origin--(.25u,0)`,
  /// `pensquare scaled (0.02u)`, repeated every `.27u`, the picture's
  /// bounding box, over `col_water_bg`.
  static ui.Image buildSumpTile(ui.Color color) {
    final ui.Paint paint = _squarePen(color);

    return MPTherionTileAux.pattern(
      widthUnits: 0.27,
      heightUnits: 0.27,
      background: THPaint.thColorTherionAUTWaterBackground,
      draw: (canvas) => canvas
        ..drawLine(ui.Offset.zero, ui.Offset(0, 0.25 * _u), paint)
        ..drawLine(ui.Offset.zero, ui.Offset(0.25 * _u, 0), paint),
    );
  }

  /// `pattern_sand_AUT` (`a_clay_AUT` uses it too): `origin--(.01u,.01u)`
  /// with `PenC`, rotated at random, every `.2u`, `randomized 0.09u`, in a
  /// `2.4u` pattern.
  static ui.Image buildSandTile(ui.Color color) {
    final ui.Paint paint = MPTherionTileAux.stroke(color);

    return MPTherionTileAux.scatter(
      stepUnits: 0.2,
      count: 12,
      jitterUnits: 0.09,
      salt: 1,
      rotated: true,
      motif: (canvas, random) => canvas.drawLine(
        ui.Offset.zero,
        const ui.Offset(0.01 * _u, 0.01 * _u),
        paint,
      ),
    );
  }

  /// `pattern_pebbles_AUT`: `superellipse((.1u,0),(0,.05u),(-.1u,0),
  /// (0,-.05u),.75) randomized (u/45) scaled (uniformdeviate(0.4)+.55)`,
  /// rotated at random, every `.3u`, `randomized 0.15u`, in a `5.1u`
  /// pattern.
  static ui.Image buildPebblesTile(ui.Color color) {
    final ui.Paint paint = MPTherionTileAux.stroke(color);

    return MPTherionTileAux.scatter(
      stepUnits: 0.3,
      count: 17,
      jitterUnits: 0.15,
      salt: 2,
      rotated: true,
      motif: (canvas, random) {
        final ui.Path pebble = MPTherionTileAux.superellipse(
          0.1,
          0.05,
          random: random,
          randomizedUnits: 1 / 45,
        );

        canvas.drawPath(
          _scaled(pebble, 0.55 + (random.nextDouble() * 0.4)),
          paint,
        );
      },
    );
  }

  /// `a_debris_AUT`: [_pentagon] `scaled (uniformdeviate(0.4)+0.3)`,
  /// rotated at random, blanking what it covers, every `u`,
  /// `randomized 0.5u`.
  static ui.Image buildDebrisTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1,
      count: 4,
      jitterUnits: 0.5,
      salt: 3,
      rotated: true,
      motif: (canvas, random) => MPTherionTileAux.cleanAndDraw(
        canvas,
        _scaled(_pentagon(random), 0.3 + (random.nextDouble() * 0.4)),
        color,
      ),
    );
  }

  /// `a_blocks_AUT`: [_pentagon] `scaled (uniformdeviate(0.7)+0.8)`,
  /// rotated at random, blanking what it covers, every `1.6u`,
  /// `randomized 0.75u`.
  static ui.Image buildBlocksTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1.6,
      count: 4,
      jitterUnits: 0.75,
      salt: 4,
      rotated: true,
      motif: (canvas, random) => MPTherionTileAux.cleanAndDraw(
        canvas,
        _scaled(_pentagon(random), 0.8 + (random.nextDouble() * 0.7)),
        color,
      ),
    );
  }

  /// `pattern_ice_AUT`: four `.3u` strokes in a `.9u` by `.5u` cell.
  static ui.Image buildIceTile(ui.Color color) {
    final ui.Paint paint = MPTherionTileAux.stroke(color);

    return MPTherionTileAux.pattern(
      widthUnits: 0.9,
      heightUnits: 0.5,
      draw: (canvas) {
        for (final (double x1, double y1, double x2, double y2) stroke
            in const <(double, double, double, double)>[
              // p
              (-0.15, 0, 0.15, 0),
              // p shifted (0.25u,0) rotated 90
              (0, 0.1, 0, 0.4),
              // p shifted (0.45u,0.25u)
              (0.3, 0.25, 0.6, 0.25),
              // p shifted (0,0.45u) rotated 90
              (-0.45, -0.15, -0.45, 0.15),
            ]) {
          canvas.drawLine(
            ui.Offset(stroke.$1 * _u, stroke.$2 * _u),
            ui.Offset(stroke.$3 * _u, stroke.$4 * _u),
            paint,
          );
        }
      },
    );
  }

  /// A snowflake every `u`, `randomized 0.5u`.
  static ui.Image buildSnowTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1,
      count: 4,
      jitterUnits: 0.5,
      salt: 6,
      rotated: false,
      motif: (canvas, random) => MPTherionAreaPatternTilesSKBB.drawSnowflake(
        canvas,
        MPTherionTileAux.stroke(color),
      ),
    );
  }

  /// `pattern_flowstone_AUT`: `(0,.01u)--(.33u,.01u)` and
  /// `(.33u,.33u)--(.66u,.33u)` in a `.66u` cell.
  static ui.Image buildFlowstoneTile(ui.Color color) {
    final ui.Paint paint = MPTherionTileAux.stroke(color);

    return MPTherionTileAux.pattern(
      widthUnits: 0.66,
      heightUnits: 0.66,
      draw: (canvas) => canvas
        ..drawLine(
          const ui.Offset(0, 0.01 * _u),
          const ui.Offset(0.33 * _u, 0.01 * _u),
          paint,
        )
        ..drawLine(
          const ui.Offset(0.33 * _u, 0.33 * _u),
          const ui.Offset(0.66 * _u, 0.33 * _u),
          paint,
        ),
    );
  }

  /// `a_blocks_AUT`'s and `a_debris_AUT`'s block:
  /// `punked ((-.5u,-.5u)--(.5u,-.5u)--(1.05u,0.01u)--(.5u,.5u)--(-.5u,.5u)
  /// --cycle) randomized (u/2)`.
  static ui.Path _pentagon(MPSeededRandom random) {
    return MPTherionTileAux.randomizedPolygon(
      const <ui.Offset>[
        ui.Offset(-0.5 * _u, -0.5 * _u),
        ui.Offset(0.5 * _u, -0.5 * _u),
        ui.Offset(1.05 * _u, 0.01 * _u),
        ui.Offset(0.5 * _u, 0.5 * _u),
        ui.Offset(-0.5 * _u, 0.5 * _u),
      ],
      0.5 * _u,
      random,
    );
  }

  /// [path] `scaled factor`, without changing the pen it is drawn with.
  static ui.Path _scaled(ui.Path path, double factor) {
    return path.transform(
      Float64List.fromList(<double>[
        factor, 0, 0, 0, //
        0, factor, 0, 0, //
        0, 0, 1, 0, //
        0, 0, 0, 1, //
      ]),
    );
  }

  /// `pensquare scaled (0.02u)`.
  static ui.Paint _squarePen(ui.Color color) {
    return ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 0.02 * _u
      ..strokeCap = ui.StrokeCap.square;
  }
}
