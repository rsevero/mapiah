// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// The canvas center and scale that reveal a target.
class MPCanvasRevealResult {
  final Offset center;
  final double scale;

  const MPCanvasRevealResult({required this.center, required this.scale});
}

/// Moves the view to show a target: pans as little as possible, and zooms
/// out only when the target doesn't fit at the current scale. Never zooms
/// in.
class MPCanvasRevealAux {
  /// The new center and scale that show [target], or `null` when [target] is
  /// already fully inside [visible].
  ///
  /// [visible] and [target] are in canvas coordinates. A pan brings
  /// [target] inside [visible] minus [mpCanvasVisibleMargin], split between
  /// both sides, the same margin `zoomToFit` leaves.
  static MPCanvasRevealResult? reveal({
    required Rect visible,
    required Rect target,
    required double scale,
    required Size screenSize,
  }) {
    if ((target.left >= visible.left) &&
        (target.right <= visible.right) &&
        (target.top >= visible.top) &&
        (target.bottom <= visible.bottom)) {
      return null;
    }

    final double marginX = visible.width * mpCanvasVisibleMargin / 2.0;
    final double marginY = visible.height * mpCanvasVisibleMargin / 2.0;
    final Rect inner = Rect.fromLTRB(
      visible.left + marginX,
      visible.top + marginY,
      visible.right - marginX,
      visible.bottom - marginY,
    );

    if ((target.width <= inner.width) && (target.height <= inner.height)) {
      final double dx = _overflow(
        start: target.left,
        end: target.right,
        innerStart: inner.left,
        innerEnd: inner.right,
      );
      final double dy = _overflow(
        start: target.top,
        end: target.bottom,
        innerStart: inner.top,
        innerEnd: inner.bottom,
      );

      return MPCanvasRevealResult(
        center: visible.center.translate(dx, dy),
        scale: scale,
      );
    }

    final double targetWidth = (target.width < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : target.width;
    final double targetHeight = (target.height < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : target.height;
    final double scaleWidth =
        (screenSize.width * (1.0 - mpCanvasVisibleMargin)) / targetWidth;
    final double scaleHeight =
        (screenSize.height * (1.0 - mpCanvasVisibleMargin)) / targetHeight;
    final double fitScale = MPNumericAux.roundScale(
      (scaleWidth < scaleHeight) ? scaleWidth : scaleHeight,
    );

    return MPCanvasRevealResult(
      center: target.center,
      scale: (fitScale < scale) ? fitScale : scale,
    );
  }

  /// How far to move along one axis so that `start..end` lies inside
  /// `innerStart..innerEnd`, given that it fits.
  static double _overflow({
    required double start,
    required double end,
    required double innerStart,
    required double innerEnd,
  }) {
    if (start < innerStart) {
      return start - innerStart;
    }

    if (end > innerEnd) {
      return end - innerEnd;
    }

    return 0;
  }
}
