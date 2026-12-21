// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart' as svg;
import 'package:mapiah/src/elements/th_element.dart';
import 'package:material_ui/material_ui.dart';

/// Draws an SVG image in canvas coordinates, on a canvas already
/// transformed, as one of the painters of a `THElementsPainter`.
class MPSVGImagePainter extends CustomPainter {
  final svg.PictureInfo pictureInfo;
  final MPSVGImageInsertConfig image;

  MPSVGImagePainter({required this.pictureInfo, required this.image});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect sourceViewBox = image.intrinsicSizeInfo.sourceViewBox;
    final Offset topLeft = image.transformLocalPoint(
      Offset(0.0, -image.intrinsicSizeInfo.height),
    );
    final Offset topRight = image.transformLocalPoint(
      Offset(image.intrinsicSizeInfo.width, -image.intrinsicSizeInfo.height),
    );
    final Offset bottomLeft = image.transformLocalPoint(Offset(0.0, 0.0));
    final Offset xAxis = (topRight - topLeft) / sourceViewBox.width;
    final Offset yAxis = (bottomLeft - topLeft) / sourceViewBox.height;
    final Float64List matrix = Float64List.fromList(<double>[
      xAxis.dx,
      xAxis.dy,
      0.0,
      0.0,
      yAxis.dx,
      yAxis.dy,
      0.0,
      0.0,
      0.0,
      0.0,
      1.0,
      0.0,
      topLeft.dx,
      topLeft.dy,
      0.0,
      1.0,
    ]);

    canvas.save();
    canvas.transform(matrix);
    canvas.translate(-sourceViewBox.left, -sourceViewBox.top);
    canvas.translate(0.0, sourceViewBox.height);
    canvas.scale(1.0, -1.0);
    canvas.drawPicture(pictureInfo.picture);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MPSVGImagePainter oldDelegate) {
    return oldDelegate.pictureInfo != pictureInfo || oldDelegate.image != image;
  }
}
