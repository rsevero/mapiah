// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

/// The part of the drawing area that a magnified view, the zoom loupe,
/// shows, and how much it magnifies it.
class MPMagnifiedArea {
  /// In the drawing area's screen coordinates, not magnified.
  final Rect screenRect;
  final double magnification;

  const MPMagnifiedArea({
    required this.screenRect,
    required this.magnification,
  });

  @override
  bool operator ==(Object other) =>
      (other is MPMagnifiedArea) &&
      (other.screenRect == screenRect) &&
      (other.magnification == magnification);

  @override
  int get hashCode => Object.hash(screenRect, magnification);
}
