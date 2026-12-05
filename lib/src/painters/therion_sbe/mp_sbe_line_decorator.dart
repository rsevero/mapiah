// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:typed_data';
import 'dart:ui';

import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';

/// A Therion SBE line (`uSBE.mp`'s `l_*_SBE` macros), drawn contour by
/// contour. Like the macros, each decorator draws the whole line: no base
/// line is drawn under it.
abstract class MPSBELineDecorator extends MPLineDecorator {
  const MPSBELineDecorator();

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
    final double u = symbolUnit.canvasValue;

    for (final MPSBELineWalker walker in MPSBELineWalker.walkersFor(
      path,
      isReversed: isReversed,
    )) {
      decorateContour(canvas: canvas, walker: walker, color: color, u: u);
    }
  }

  /// Draws the line along one contour, read through [walker], in [color] at
  /// symbol unit [u].
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  });

  /// Adds `SBE_Tick rotated angle(thdir(P,t)) shifted (point t of P)`: a
  /// tick across the line at [sample], [halfLength] to each side.
  static void addCrossTick(
    Path target,
    MPSBELineSample? sample,
    double halfLength,
  ) {
    if (sample == null) {
      return;
    }

    final Offset start = sample.position + (sample.left * halfLength);
    final Offset end = sample.position - (sample.left * halfLength);

    target
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }

  /// Adds `SBE_T rotated (180+angle(thdir(P,t))) shifted (point t of P)`:
  /// a tick [length] long from the line to its left at [sample].
  static void addSideTick(Path target, MPSBELineSample? sample, double length) {
    if (sample == null) {
      return;
    }

    final Offset end = sample.position + (sample.left * length);

    target
      ..moveTo(sample.position.dx, sample.position.dy)
      ..lineTo(end.dx, end.dy);
  }

  /// Adds the straight segment from [start] to [end].
  static void addSegment(Path target, Offset start, Offset end) {
    target
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }

  /// [curve], in units of `u` along +x, rotated to [sample]'s direction,
  /// scaled by [u] and moved to [sample]'s position: the macros' `T :=
  /// identity rotated angle(thdir(P,t)) shifted (point t of P)`.
  static Path placeCurve(Path curve, MPSBELineSample sample, double u) {
    final Offset direction = sample.direction * u;
    final Float64List matrix = Float64List.fromList(<double>[
      direction.dx, direction.dy, 0, 0, //
      -direction.dy, direction.dx, 0, 0, //
      0, 0, 1, 0, //
      sample.position.dx, sample.position.dy, 0, 1,
    ]);

    return curve.transform(matrix);
  }
}
