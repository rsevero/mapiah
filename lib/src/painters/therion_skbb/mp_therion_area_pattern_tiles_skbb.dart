// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/helpers/mp_clay_s_motif_aux.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_tile_aux.dart';

/// Builds the Therion SKBB area pattern tiles.
///
/// `a_clay_SKBB`, `a_ice_SKBB`, `a_snow_SKBB`, `a_blocks_SKBB`,
/// `a_pebbles_SKBB` and `a_debris_SKBB` in `thArea.mp` are scatter loops,
/// not `beginpattern` blocks: each is drawn here with
/// [MPTherionTileAux.scatter], with the macro's own step, spread and mark.
/// Therion leaves out marks that cross the area's outline, which a
/// repeating tile can't do.
abstract final class MPTherionAreaPatternTilesSKBB {
  static const double _u = MPTherionTileAux.u;

  /// `a_water_SKBB` (and `a_sump_SKBB`, its alias) fills the area.
  static ui.Image buildWaterTile(ui.Color color) => _solidTile(color);

  static ui.Image buildSumpTile(ui.Color color) => _solidTile(color);

  static ui.Image _solidTile(ui.Color color) {
    return MPTherionTileAux.pattern(
      widthUnits: 1,
      heightUnits: 1,
      background: color,
      draw: (canvas) {},
    );
  }

  /// `((-.25u,0){up}..origin{down}..{up}(0.25u,0))` every `1.5u`,
  /// `randomized 1.3u`.
  static ui.Image buildClayTile(ui.Color color) {
    final ui.Path curve = MPClaySMotifAux.buildPath(halfWidth: 0.25 * _u);

    return MPTherionTileAux.scatter(
      stepUnits: 1.5,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 1.3,
      salt: 1,
      rotated: false,
      motif: (canvas, random) =>
          canvas.drawPath(curve, MPTherionTileAux.stroke(color)),
    );
  }

  /// A `.4u` cross every `1.5u`, `randomized 1.3u`.
  static ui.Image buildIceTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1.5,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 1.3,
      salt: 2,
      rotated: false,
      motif: (canvas, random) {
        final ui.Paint paint = MPTherionTileAux.stroke(color);

        canvas
          ..drawLine(ui.Offset(-0.2 * _u, 0), ui.Offset(0.2 * _u, 0), paint)
          ..drawLine(ui.Offset(0, -0.2 * _u), ui.Offset(0, 0.2 * _u), paint);
      },
    );
  }

  /// A snowflake every `1.5u`, `randomized 1.3u`.
  static ui.Image buildSnowTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1.5,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 1.3,
      salt: 3,
      rotated: false,
      motif: (canvas, random) =>
          drawSnowflake(canvas, MPTherionTileAux.stroke(color)),
    );
  }

  /// `a_snow_SKBB`'s and `a_snow_AUT`'s flake: six `.2u` rays, each ending
  /// in `((0,.3u)--(0,.2u)--(.1u,.2u)) rotatedaround ((0,.2u),45)`.
  static void drawSnowflake(ui.Canvas canvas, ui.Paint paint) {
    final ui.Path ray = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(0, 0.2 * _u)
      ..moveTo(-0.07071 * _u, 0.27071 * _u)
      ..lineTo(0, 0.2 * _u)
      ..lineTo(0.07071 * _u, 0.27071 * _u);

    for (int k = 0; k < 6; k++) {
      canvas
        ..save()
        ..rotate(k * math.pi / 3)
        ..drawPath(ray, paint)
        ..restore();
    }
  }

  /// A `u` square, its corners `randomized (u/2)`, rotated at random,
  /// blanking what it covers, every `2u`, `randomized 1.6u`.
  static ui.Image buildBlocksTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 2,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 1.6,
      salt: 4,
      rotated: true,
      motif: (canvas, random) => MPTherionTileAux.cleanAndDraw(
        canvas,
        MPTherionTileAux.randomizedPolygon(
          const <ui.Offset>[
            ui.Offset(-0.5 * _u, -0.5 * _u),
            ui.Offset(0.5 * _u, -0.5 * _u),
            ui.Offset(0.5 * _u, 0.5 * _u),
            ui.Offset(-0.5 * _u, 0.5 * _u),
          ],
          0.5 * _u,
          random,
        ),
        color,
      ),
    );
  }

  /// `superellipse((.2u,0),(0,.1u),(-.2u,0),(0,-.1u),.75)`, rotated at
  /// random, every `1.5u`, `randomized 0.8u`.
  static ui.Image buildPebblesTile(ui.Color color) {
    final ui.Path pebble = MPTherionTileAux.superellipse(0.2, 0.1);

    return MPTherionTileAux.scatter(
      stepUnits: 1.5,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 0.8,
      salt: 5,
      rotated: true,
      motif: (canvas, random) =>
          canvas.drawPath(pebble, MPTherionTileAux.stroke(color)),
    );
  }

  /// A `.4u` stroke, rotated at random, every `u`, `randomized 0.6u`.
  static ui.Image buildDebrisTile(ui.Color color) {
    return MPTherionTileAux.scatter(
      stepUnits: 1,
      count: mpTherionSKBBScatterCount,
      jitterUnits: 0.6,
      salt: 6,
      rotated: true,
      motif: (canvas, random) => canvas.drawLine(
        ui.Offset(-0.2 * _u, 0),
        ui.Offset(0.2 * _u, 0),
        MPTherionTileAux.stroke(color),
      ),
    );
  }
}
