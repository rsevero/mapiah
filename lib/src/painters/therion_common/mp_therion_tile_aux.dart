// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_seeded_random.dart';

/// Builds Therion area pattern tiles at [mpTherionAreaPatternTileUnitPixels]
/// pixels per `u`.
///
/// Tiles use Therion's own coordinates, Y up: Mapiah paints areas on a
/// canvas flipped to Y up, so a tile's pixel Y is Therion's Y.
abstract final class MPTherionTileAux {
  /// Pixels per `u` in a tile.
  static const double u = mpTherionAreaPatternTileUnitPixels;

  /// The width of Therion's `PenC`, `0.05u`, in tile pixels.
  static const double penCWidth = 0.05 * u;

  /// A stroke paint in [color], [width] pixels wide, with `pencircle`'s
  /// round caps and joins.
  static ui.Paint stroke(ui.Color color, {double width = penCWidth}) {
    return ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = ui.StrokeCap.round
      ..strokeJoin = ui.StrokeJoin.round;
  }

  /// A `beginpattern` cell [widthUnits] by [heightUnits]: [draw] draws the
  /// pattern's picture, in pixels, and is called once per neighboring cell
  /// as well, so marks crossing an edge continue in the next tile.
  static ui.Image pattern({
    required double widthUnits,
    required double heightUnits,
    required void Function(ui.Canvas canvas) draw,
    ui.Color? background,
  }) {
    final double width = widthUnits * u;
    final double height = heightUnits * u;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);

    if (background != null) {
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, width, height),
        ui.Paint()..color = background,
      );
    }

    for (final double dx in <double>[-width, 0, width]) {
      for (final double dy in <double>[-height, 0, height]) {
        canvas
          ..save()
          ..translate(dx, dy);
        draw(canvas);
        canvas.restore();
      }
    }

    return recorder.endRecording().toImageSync(width.round(), height.round());
  }

  /// Therion's scatter loops, as in `a_sand_UIS`:
  ///
  /// ```
  /// for i = ... step s: for j = ... step s:
  ///   draw motif rotated uniformdeviate(360) shifted ((i,j) randomized r);
  /// ```
  ///
  /// on a [count] by [count] grid of [stepUnits] steps, the tile's size.
  /// `randomized r` shifts each coordinate by up to `r/2` either way,
  /// [jitterUnits] being `r`. [motif] draws one mark, in pixels, around the
  /// canvas origin; it is drawn [rotated] by a random angle when asked.
  /// Each mark is drawn in every neighboring tile too, so marks crossing
  /// an edge continue in the next tile.
  ///
  /// The random numbers can't be MetaPost's own, so the marks fall
  /// elsewhere, but with Therion's density and spread.
  static ui.Image scatter({
    required double stepUnits,
    required int count,
    required double jitterUnits,
    required int salt,
    required bool rotated,
    required void Function(ui.Canvas canvas, MPSeededRandom random) motif,
  }) {
    final double step = stepUnits * u;
    final double size = count * step;
    final double jitter = jitterUnits * u;
    final MPSeededRandom random = MPSeededRandom(mpID: 0, salt: salt);
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);

    for (int i = 0; i < count; i++) {
      for (int j = 0; j < count; j++) {
        final ui.PictureRecorder motifRecorder = ui.PictureRecorder();

        motif(ui.Canvas(motifRecorder), random);

        final ui.Picture picture = motifRecorder.endRecording();
        final double angle = rotated ? random.nextDouble() * 2 * math.pi : 0;
        final double x = (i * step) + ((random.nextDouble() - 0.5) * jitter);
        final double y = (j * step) + ((random.nextDouble() - 0.5) * jitter);

        for (final double dx in <double>[-size, 0, size]) {
          for (final double dy in <double>[-size, 0, size]) {
            canvas
              ..save()
              ..translate(x + dx, y + dy)
              ..rotate(angle)
              ..drawPicture(picture)
              ..restore();
          }
        }

        picture.dispose();
      }
    }

    return recorder.endRecording().toImageSync(size.round(), size.round());
  }

  /// Shifts [point] by up to [amount]/2 in each coordinate, as MetaPost's
  /// `randomized amount` does.
  static ui.Offset randomized(
    ui.Offset point,
    double amount,
    MPSeededRandom random,
  ) {
    return point.translate(
      (random.nextDouble() - 0.5) * amount,
      (random.nextDouble() - 0.5) * amount,
    );
  }

  /// `punked (corners randomized amount)`: a closed polygon through
  /// [corners], each shifted by [randomized].
  static ui.Path randomizedPolygon(
    List<ui.Offset> corners,
    double amount,
    MPSeededRandom random,
  ) {
    return ui.Path()..addPolygon(<ui.Offset>[
      for (final ui.Offset corner in corners)
        randomized(corner, amount, random),
    ], true);
  }

  /// Draws [path] as Therion's `thclean path; thdraw path;` does: blanks
  /// out what is under it, then strokes it with `PenC`.
  static void cleanAndDraw(ui.Canvas canvas, ui.Path path, ui.Color color) {
    canvas
      ..drawPath(path, THPaint.thPaintWhiteBackground)
      ..drawPath(path, stroke(color));
  }

  /// `superellipse((a,0),(0,b),(-a,0),(0,-b),.75)`, with the control points
  /// MetaPost computes for it, in pixels, `randomized` by
  /// [randomizedUnits] when [random] is given: each knot and control point
  /// shifted by up to half of it in each coordinate.
  static ui.Path superellipse(
    double aUnits,
    double bUnits, {
    MPSeededRandom? random,
    double randomizedUnits = 0,
  }) {
    // MetaPost's knots and control points for a = .2, b = .1, one quadrant
    // from (a,0) to (0,b): knot, postcontrol, precontrol, knot, ...
    const List<ui.Offset> quadrant = <ui.Offset>[
      ui.Offset(0.2, 0),
      ui.Offset(0.2, 0.03236),
      ui.Offset(0.17915, 0.06042),
      ui.Offset(0.15, 0.07501),
      ui.Offset(0.10396, 0.09804),
      ui.Offset(0.05138, 0.1),
    ];
    final double sx = aUnits / 0.2 * u;
    final double sy = bUnits / 0.1 * u;
    // The whole cycle: each quadrant mirrored from the first, knot first.
    final List<ui.Offset> points = <ui.Offset>[
      ...quadrant,
      for (final ui.Offset p in <ui.Offset>[
        const ui.Offset(0, 0.1),
        ...quadrant.reversed.take(5),
      ])
        ui.Offset(-p.dx, p.dy),
      for (final ui.Offset p in quadrant) ui.Offset(-p.dx, -p.dy),
      for (final ui.Offset p in <ui.Offset>[
        const ui.Offset(0, 0.1),
        ...quadrant.reversed.take(5),
      ])
        ui.Offset(p.dx, -p.dy),
    ];
    final List<ui.Offset> scaled = <ui.Offset>[
      for (final ui.Offset p in points)
        (random == null)
            ? ui.Offset(p.dx * sx, p.dy * sy)
            : randomized(
                ui.Offset(p.dx * sx, p.dy * sy),
                randomizedUnits * u,
                random,
              ),
    ];
    final ui.Path path = ui.Path()..moveTo(scaled[0].dx, scaled[0].dy);

    for (int i = 0; i < scaled.length; i += 3) {
      final ui.Offset end = scaled[(i + 3) % scaled.length];

      path.cubicTo(
        scaled[i + 1].dx,
        scaled[i + 1].dy,
        scaled[i + 2].dx,
        scaled[i + 2].dy,
        end.dx,
        end.dy,
      );
    }

    return path..close();
  }
}
