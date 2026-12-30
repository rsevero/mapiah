// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_painter_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MPCompassPainter extends CustomPainter {
  final double azimuth;

  MPCompassPainter({required this.azimuth});

  @override
  void paint(Canvas canvas, Size size) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final Offset center = Offset(size.width, size.height) / 2;
    final double radius = size.width / 2;

    // Draw compass circle
    final Paint circlePaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, circlePaint);

    // Draw border
    final Paint borderPaint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, borderPaint);

    // Draw background lines
    _drawBackgroundLines(canvas, center, radius);

    // Draw cardinal directions
    final TextPainter textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    final List<String> directions = [
      appLocalizations.mpAzimuthNorthAbbreviation,
      appLocalizations.mpAzimuthEastAbbreviation,
      appLocalizations.mpAzimuthSouthAbbreviation,
      appLocalizations.mpAzimuthWestAbbreviation,
    ];

    const List<double> rightAngles = [0.0, 90.0, 180.0, 270.0];

    for (int i = 0; i < directions.length; i++) {
      final double angleRad = rightAngles[i] * mp1DegreeInRads;
      final Offset textOffset = Offset(
        center.dx +
            math.sin(angleRad) *
                radius *
                mpCompassCardinalDirectionsTextOffsetFactor,
        center.dy -
            math.cos(angleRad) *
                radius *
                mpCompassCardinalDirectionsTextOffsetFactor,
      );

      textPainter.text = TextSpan(
        text: directions[i],
        style: TextStyle(
          color: Colors.black,
          fontSize: size.width * mpCompassCardinalDirectionsFontSizeFactor,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        textOffset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    final Paint arrowPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    final Path compassPath = MPPainterAux.buildCompassPath(
      center: center,
      azimuth: azimuth,
      arrowLength: radius * mpCompass90DegreeLineFactor,
    );

    /// The arrow path is created with the positive Y axis pointing upwards, so
    /// it has to be flipped here.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, -1);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawPath(compassPath, arrowPaint);
    canvas.restore();
  }

  void _drawBackgroundLines(Canvas canvas, Offset center, double radius) {
    // Paint for the lines
    final Paint rightAnglePaint = Paint()
      ..color = Colors.grey.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final Paint fortyFiveDegreePaint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    /// radius90 is smaller than radius45 to make right angle lines longer so
    /// there is space to write the cardinal direction letters.
    final double radius90 = radius * mpCompass90DegreeLineFactor;
    final double radius45 = radius * mpCompass45DegreeLineFactor;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Draw 8 spokes, rotating progressively by 45°:
    // 0°, 45°, 90°, 135°, 180°, 225°, 270°, 315°.
    for (int i = 0; i < 8; i++) {
      final bool isRightAngle = i.isEven;

      if (isRightAngle) {
        canvas.drawLine(Offset.zero, Offset(radius90, 0), rightAnglePaint);
      } else {
        canvas.drawLine(Offset.zero, Offset(radius45, 0), fortyFiveDegreePaint);
      }

      canvas.rotate(mp45DegreesInRad);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
