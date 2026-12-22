// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:material_ui/material_ui.dart';

/// Draws a raster image in canvas coordinates, on a canvas already
/// transformed, as one of the painters of a `THElementsPainter`.
class MPRasterImagePainter extends CustomPainter {
  final ui.Image uiImage;
  final MPRuntimeRasterImageInsertConfigMixin image;
  final TH2FileEditController th2FileEditController;

  MPRasterImagePainter({
    required this.uiImage,
    required this.image,
    required this.th2FileEditController,
  });

  @override
  void paint(Canvas canvas, Size size) {
    /// Where the image's pixel axes go on the canvas: the image's rows
    /// below are flipped, so its first row is at its top (the Y axis
    /// points up on the canvas).
    final Offset topLeft = _imagePointToCanvas(Offset.zero);
    final Offset topRight = _imagePointToCanvas(
      Offset(uiImage.width.toDouble(), 0.0),
    );
    final Offset bottomLeft = _imagePointToCanvas(
      Offset(0.0, uiImage.height.toDouble()),
    );
    final Offset xAxis = (topRight - topLeft) / uiImage.width.toDouble();
    final Offset yAxis = (bottomLeft - topLeft) / uiImage.height.toDouble();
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
    canvas.translate(0.0, uiImage.height.toDouble());
    canvas.scale(1.0, -1.0);
    canvas.drawImage(uiImage, Offset.zero, Paint());
    canvas.restore();
  }

  Offset _imagePointToCanvas(Offset imagePoint) {
    final Offset baseWorldPoint = Offset(
      image.xx.value + imagePoint.dx,
      image.yy.value - uiImage.height.toDouble() + imagePoint.dy,
    );

    return image.transformWorldPointFromBaseWorldPoint(baseWorldPoint);
  }

  @override
  bool shouldRepaint(covariant MPRasterImagePainter oldDelegate) {
    return oldDelegate.uiImage != uiImage || oldDelegate.image != image;
  }
}
