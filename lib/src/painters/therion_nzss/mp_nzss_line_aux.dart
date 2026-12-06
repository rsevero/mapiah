// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';

/// The point `(along, across)` of the frame the `l_*_NZSS` macros place
/// their marks in, `q rotated angle(thdir(P,t)) shifted (point t of P)`:
/// [along] in [sample]'s direction and [across] to its left, so a negative
/// [across] is to the line's right.
Offset mpNZSSLinePoint(MPSBELineSample sample, double along, double across) {
  return sample.position + (sample.direction * along) + (sample.left * across);
}

/// A MetaPost `pencircle` stroke in [color], [penUnits] of [u] wide: round
/// caps and joins.
Paint mpNZSSLinePen(Paint color, double penUnits, double u) {
  return Paint.from(color)
    ..style = PaintingStyle.stroke
    ..strokeWidth = penUnits * u
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}
