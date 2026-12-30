// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';

/// Draws a Therion line representation along an already built geometry path.
abstract class MPLineDecorator {
  const MPLineDecorator();

  /// This decorator for a line whose `-height` option is [height] (`null`
  /// when the line has none): Therion passes it to its macros as
  /// `ATTR__height`, and the AUT `pit` and `wall:pit` macros fill their
  /// triangles only from a height of 10. Every other decorator ignores it.
  MPLineDecorator forLineHeight(double? height) => this;

  /// How far it draws from the line, in symbol units, besides the `l-size`.
  double get reachInSymbolUnits => mpLineSymbolReachInSymbolUnits;

  /// Whether it draws as far as the `l-size` of the line's points, in canvas
  /// units, as slopes do.
  bool get drawsUpToLSize => false;

  /// Returns the geometry path that should be passed to [decorate].
  Path buildBasePath({
    required Path path,
    required List<Offset> vertices,
    required MPSymbolUnit symbolUnit,
  }) {
    return path;
  }

  /// [color] is the decorator's own paint (`mpTherionLineColors`),
  /// independent of the `THLinePaint` used by Mapiah's placeholder line
  /// renderer. [mpID] seeds procedural randomness (e.g.
  /// `l_waterflow_permanent_UIS`'s meander noise) so a given element's
  /// decoration is stable across repaints; defaults to 0 for decorators
  /// that don't need it. [lineSegments] carries the ordered vertices behind
  /// [path], each with its raw (undefaulted) `l-size`/`orientation` line
  /// point options — the SKBB `slope` (`l_slope_SKBB`, `l-size` and
  /// `orientation`), `steps` (`l_steps_SKBB`, point count and rails) and
  /// `fixed-ladder` (`l_fixedladder_SKBB`, rail knots) line decorators read
  /// it; every other decorator ignores it. [showBorder] mirrors
  /// `line slope -border on` (`l_slope_SKBB`'s baseline stroke); every
  /// other decorator ignores it too. [arrowHead] mirrors `line arrow
  /// -head begin/end/both/none` (`l_arrow_SKBB`'s chevron placement);
  /// only the `arrow`/`mapConnection` decorators read it, defaulting to
  /// `end` when the line has no `-head` option set, same as Therion.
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
  });
}
