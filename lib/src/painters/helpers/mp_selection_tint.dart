// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';

/// Draws selected elements in the selection color, whatever colors their
/// Therion symbols, labels and line decorations use.
///
/// The tint maps each color by its luminance onto the range from the
/// selection color to white: black and dark colors become the selection
/// color, white stays white, and colors in between become lighter shades
/// of it. White parts (label backgrounds, masks inside symbols) so keep
/// the symbol readable instead of turning it into a solid shape. Alpha is
/// kept.
class MPSelectionTint {
  static const double _redLuminance = 0.2126;
  static const double _greenLuminance = 0.7152;
  static const double _blueLuminance = 0.0722;

  /// The color filter that applies the tint for [color].
  static ColorFilter colorFilter(Color color) {
    List<double> row(double channel) {
      final double toWhite = 1.0 - channel;

      return <double>[
        toWhite * _redLuminance,
        toWhite * _greenLuminance,
        toWhite * _blueLuminance,
        0,
        channel * 255.0,
      ];
    }

    return ColorFilter.matrix(<double>[
      ...row(color.r),
      ...row(color.g),
      ...row(color.b),
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  /// Runs [draw] on [canvas], tinted with [color] when it isn't null.
  static void paint(Canvas canvas, Color? color, void Function() draw) {
    if (color == null) {
      draw();

      return;
    }

    canvas.saveLayer(null, Paint()..colorFilter = colorFilter(color));
    draw();
    canvas.restore();
  }
}
