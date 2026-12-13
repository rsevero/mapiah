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
  /// margin for symbols and decorations that reach beyond an element's
  /// points.
  void paintWithin(Canvas canvas, Size size, Rect cullArea);
}
