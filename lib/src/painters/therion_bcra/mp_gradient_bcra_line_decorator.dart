// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';

/// Ports `l_gradient_BCRA`: one filled arrow per segment, pointing from the
/// segment's start point to its end point, and no stroke of the path. Each
/// arrow runs along the straight chord between the two line points, as
/// `point t of P` and `point t+1 of P` do, even when the segment is a
/// curve: its base is `u/3` past the start and `.25u` wide to each side, and
/// its apex is `u/3` before the end.
class MPGradientBCRALineDecorator extends MPLineDecorator {
  const MPGradientBCRALineDecorator();

  /// The arrows `l_gradient_BCRA` fills for a line through [vertices], with
  /// a symbol unit of [u].
  static Path arrowsFor({required List<Offset> vertices, required double u}) {
    final Path arrows = Path();
    final double inset = mpTherionGradientBCRAInsetUnits * u;
    final double halfWidth = mpTherionGradientBCRAHalfWidthUnits * u;

    for (int i = 0; i < (vertices.length - 1); i++) {
      final Offset start = vertices[i];
      final Offset end = vertices[i + 1];
      final Offset chord = end - start;
      final double chordLength = chord.distance;

      if (chordLength == 0) {
        continue;
      }

      final Offset along = chord / chordLength;
      final Offset side = Offset(-along.dy, along.dx) * halfWidth;
      final Offset base = start + (along * inset);
      final Offset apex = end - (along * inset);

      arrows
        ..moveTo((base + side).dx, (base + side).dy)
        ..lineTo(apex.dx, apex.dy)
        ..lineTo((base - side).dx, (base - side).dy)
        ..close();
    }

    return arrows;
  }

  @override
  void decorate({
    required Canvas canvas,
    required Path path,
    required Paint color,
    required MPSymbolUnit symbolUnit,
    required bool isReversed,
    int mpID = 0,
    List<THLinePainterLineSegment>? lineSegments,
    bool showBorder = false,
    THOptionChoicesArrowPositionType arrowHead =
        THOptionChoicesArrowPositionType.end,
  }) {
    if ((lineSegments == null) || (lineSegments.length < 2)) {
      return;
    }

    final List<Offset> vertices = [
      for (final THLinePainterLineSegment segment in lineSegments)
        Offset(segment.x, segment.y),
    ];

    canvas.drawPath(
      arrowsFor(
        vertices: isReversed ? vertices.reversed.toList() : vertices,
        u: symbolUnit.canvasValue,
      ),
      Paint.from(color)..style = PaintingStyle.fill,
    );
  }
}
