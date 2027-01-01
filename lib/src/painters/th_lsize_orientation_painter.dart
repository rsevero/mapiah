// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_lsize_orientation_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/types/mp_lsize_orientation_info.dart';
import 'package:material_ui/material_ui.dart';

/// Draws the `l-size` and the `orientation` of a slope line point as xTherion
/// does: an arrow whose tip is where the `l-size` ends on the drawing, with a
/// width that doesn't change with the zoom.
class THLSizeOrientationPainter extends CustomPainter {
  final MPLSizeOrientationInfo lSizeOrientationInfo;
  final TH2FileEditController th2FileEditController;
  final bool isHighlighted;

  THLSizeOrientationPainter({
    super.repaint,
    required this.lSizeOrientationInfo,
    required this.th2FileEditController,
    this.isHighlighted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double length = MPLSizeOrientationAux.arrowLengthOnCanvas(
      lSize: lSizeOrientationInfo.lSize,
      th2FileEditController: th2FileEditController,
    );
    final double bodyHalfWidth = th2FileEditController.scaleScreenToCanvas(
      mpLSizeOrientationArrowBodyHalfWidthOnScreen,
    );
    final double headHalfWidth = th2FileEditController.scaleScreenToCanvas(
      mpLSizeOrientationArrowHeadHalfWidthOnScreen,
    );
    final double neck =
        length -
        th2FileEditController.scaleScreenToCanvas(
          mpLSizeOrientationArrowHeadNeckLengthOnScreen,
        );
    final double headBase =
        length -
        th2FileEditController.scaleScreenToCanvas(
          mpLSizeOrientationArrowHeadLengthOnScreen,
        );
    final Path arrow = Path()
      ..moveTo(0, length)
      ..lineTo(headHalfWidth, headBase)
      ..lineTo(bodyHalfWidth, neck);

    /// An arrow shorter than its head has no body.
    if (neck > 0) {
      arrow
        ..lineTo(bodyHalfWidth, 0)
        ..lineTo(-bodyHalfWidth, 0);
    }

    arrow
      ..lineTo(-bodyHalfWidth, neck)
      ..lineTo(-headHalfWidth, headBase)
      ..close();

    canvas.save();
    canvas.translate(
      lSizeOrientationInfo.offset.dx,
      lSizeOrientationInfo.offset.dy,
    );

    /// The canvas has its Y axis upwards, so a positive rotation is
    /// counterclockwise, while azimuths are clockwise.
    canvas.rotate(-lSizeOrientationInfo.orientation * mp1DegreeInRads);
    canvas.drawPath(
      arrow,
      isHighlighted
          ? THPaint.thPaintLSizeOrientationArrowHighlighted
          : THPaint.thPaintLSizeOrientationArrow,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant THLSizeOrientationPainter oldDelegate) {
    return lSizeOrientationInfo != oldDelegate.lSizeOrientationInfo ||
        isHighlighted != oldDelegate.isHighlighted ||
        th2FileEditController != oldDelegate.th2FileEditController;
  }
}
