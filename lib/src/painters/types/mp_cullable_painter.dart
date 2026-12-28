// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// A painter that can skip what it would draw outside an area of the canvas.
///
/// `THElementsPainter` records a reused drawing of only the area around the
/// screen: it calls [paintWithin] instead of `paint` on such painters.
abstract interface class MPCullablePainter {
  /// Paints as `paint` does, but may leave out what lies entirely outside
  /// [cullArea], in canvas coordinates. [cullArea] already includes the
  /// margin for symbols and decorations that reach beyond an element's
  /// points.
  void paintWithin(Canvas canvas, Size size, Rect cullArea);
}

/// A painter of an element that knows where it draws, so that a change of the
/// element only draws again what is there.
abstract interface class MPElementPainter implements MPCullablePainter {
  /// The canvas area that has all it draws, once widened by the margin of
  /// `mpCanvasCullingElementMarginOnScreen` on each side.
  Rect get cullBounds;
}

/// [bounds] widened by the part of [reach], in canvas units, that the margin
/// of `mpCanvasCullingElementMarginOnScreen` doesn't cover at [canvasScale].
Rect mpInflateByReachBeyondMargin({
  required Rect bounds,
  required double reach,
  required double canvasScale,
}) {
  final double beyondMargin =
      reach - (mpCanvasCullingElementMarginOnScreen / canvasScale);

  return (beyondMargin > 0) ? bounds.inflate(beyondMargin) : bounds;
}
