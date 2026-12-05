// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';

/// One fill or stroke of an [MPSBEPicture], in units of `u`, with Y pointing
/// down.
class MPSBEShape {
  /// A filled closed path.
  MPSBEShape.fill({required this.path, this.color})
    : isFill = true,
      width = 0,
      cap = StrokeCap.butt,
      join = StrokeJoin.miter,
      miterLimit = 10;

  /// A stroked path. MetaPost's defaults for a `draw` without `interim`
  /// settings are butt caps, mitered joins and a miter limit of 10.
  MPSBEShape.stroke({
    required this.path,
    required this.width,
    this.color,
    this.cap = StrokeCap.butt,
    this.join = StrokeJoin.miter,
    this.miterLimit = 10,
  }) : isFill = false;

  final Path path;
  final bool isFill;

  /// The shape's own color, or null for MetaPost's black, which Mapiah draws
  /// in the symbol's color.
  final Color? color;
  final double width;
  final StrokeCap cap;
  final StrokeJoin join;
  final double miterLimit;
}

/// A Therion SBE point symbol: a fixed MetaPost picture, centered on the
/// point and scaled so that its larger side is `u`, as `uSBE.mp`'s
/// `SBE_*_raw` pictures are. The shapes are drawn in order, as MetaPost adds
/// them to the picture.
class MPSBEPicture {
  MPSBEPicture(this.shapes);

  final List<MPSBEShape> shapes;

  void draw(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Color symbolColor = (paint.border ?? paint.fill)!.color;

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.scale(u, u);

    for (final MPSBEShape shape in shapes) {
      final Paint shapePaint = Paint()..color = shape.color ?? symbolColor;

      if (shape.isFill) {
        shapePaint.style = PaintingStyle.fill;
      } else {
        shapePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = shape.width
          ..strokeCap = shape.cap
          ..strokeJoin = shape.join
          ..strokeMiterLimit = shape.miterLimit;
      }

      canvas.drawPath(shape.path, shapePaint);
    }

    canvas.restore();
  }
}
