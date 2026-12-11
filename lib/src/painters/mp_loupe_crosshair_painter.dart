// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Draws the zoom loupe's crosshair, which marks the cursor's position at the
/// loupe's center: four arms with a gap in the middle, so the point under
/// the cursor stays visible. A wider [haloColor] stroke under the
/// [lineColor] one keeps it visible on light and dark content.
class MPLoupeCrosshairPainter extends CustomPainter {
  final Color lineColor;
  final Color haloColor;

  MPLoupeCrosshairPainter({required this.lineColor, required this.haloColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final Paint haloPaint = Paint()
      ..color = haloColor
      ..strokeWidth = mpLoupeCrosshairHaloStrokeWidth
      ..strokeCap = StrokeCap.round;
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = mpLoupeCrosshairStrokeWidth;
    const double start = mpLoupeCrosshairGap;
    const double end = mpLoupeCrosshairGap + mpLoupeCrosshairArmLength;
    const List<Offset> directions = <Offset>[
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ];

    for (final Paint paint in <Paint>[haloPaint, linePaint]) {
      for (final Offset direction in directions) {
        canvas.drawLine(
          center + (direction * start),
          center + (direction * end),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant MPLoupeCrosshairPainter oldDelegate) {
    return (lineColor != oldDelegate.lineColor) ||
        (haloColor != oldDelegate.haloColor);
  }
}
