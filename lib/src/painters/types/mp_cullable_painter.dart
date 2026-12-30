// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';

/// A painter that can skip what it would draw outside an area of the canvas.
///
/// `THElementsPainter` records a reused drawing of only the area around the
/// screen: it calls [paintWithin] instead of `paint` on such painters.
abstract interface class MPCullablePainter {
  /// Paints as `paint` does, but may leave out what lies entirely outside
  /// [cullArea], in canvas coordinates. [cullArea] already includes the
  /// margin for what reaches beyond the points of the painter.
  void paintWithin(Canvas canvas, Size size, Rect cullArea);
}

/// A painter of an element that knows where it draws, so that a change of the
/// element only draws again what is there.
abstract interface class MPElementPainter implements MPCullablePainter {
  /// The canvas area that has all it draws, except for the smoothing of its
  /// edges (`mpElementEdgeMarginOnScreen`). The closer it is, the less a change
  /// of the selection draws again.
  Rect get cullBounds;
}

/// A painter that may take long, and can be split into others that, painted in
/// order, draw the same.
abstract interface class MPSplittablePainter implements MPCullablePainter {
  /// Its parts, each with how much it draws, at most [maxWeight]: see
  /// `mpCanvasPieceMaxWeight`.
  Iterable<(CustomPainter, int)> split(int maxWeight);
}
