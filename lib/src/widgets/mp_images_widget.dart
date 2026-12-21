// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/widgets/mp_image_operation_overlay_widget.dart';
import 'package:mapiah/src/widgets/mp_raster_image_widget.dart';
import 'package:mapiah/src/widgets/mp_svg_image_widget.dart';
import 'package:mapiah/src/widgets/mp_xvi_image_widget.dart';
import 'package:material_ui/material_ui.dart';

class MPImagesWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;

  /// See `TH2FileCanvasLayersWidget.rasterizeRecordings`.
  final bool rasterizeRecordings;

  const MPImagesWidget({
    super.key,
    required this.th2FileEditController,
    this.rasterizeRecordings = false,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        th2FileEditController.redrawTriggerAllElementsExceptPan;
        th2FileEditController.redrawTriggerImages;

        if (!th2FileEditController.showImages) {
          return const SizedBox.shrink();
        }

        final List<Widget> widgets = [];
        final Iterable<MPRuntimeImageInsertConfigMixin> images =
            th2FileEditController.th2File.getImages();

        if (images.isEmpty) {
          return const SizedBox.shrink();
        }

        for (final MPRuntimeImageInsertConfigMixin image in images) {
          final MPRuntimeImageInsertConfigMixin renderedImage =
              th2FileEditController.stateController
                  .getImageOperationRenderedImageForImage(image.mpID) ??
              image;

          if (!renderedImage.isVisible) {
            continue;
          }

          final MPRuntimeXVIImageInsertConfigMixin? xviImage =
              renderedImage.asXVIImage;
          final MPRuntimeRasterImageInsertConfigMixin? rasterImage =
              renderedImage.asRasterImage;
          final MPRuntimeSVGImageInsertConfigMixin? svgImage =
              renderedImage.asSVGImage;

          if (xviImage != null) {
            widgets.add(
              MPXVIImageWidget(
                key: ValueKey('xvi_image_${image.mpID}'),
                th2FileEditController: th2FileEditController,
                image: xviImage,
                rasterizeRecording: rasterizeRecordings,
              ),
            );
          } else if (rasterImage != null) {
            widgets.add(
              MPRasterImageWidget(
                key: ValueKey('raster_image_${image.mpID}'),
                th2FileEditController: th2FileEditController,
                image: rasterImage,
              ),
            );
          } else if (svgImage != null) {
            widgets.add(
              MPSVGImageWidget(
                key: ValueKey('svg_image_${image.mpID}'),
                th2FileEditController: th2FileEditController,
                image: svgImage as MPSVGImageInsertConfig,
              ),
            );
          }
        }

        final int? activeImageMPID =
            th2FileEditController.stateController.imageOperationImageMPID;

        if (activeImageMPID != null) {
          final MPRuntimeImageInsertConfigMixin activeImage =
              th2FileEditController.stateController
                  .getImageOperationRenderedImageForImage(activeImageMPID) ??
              th2FileEditController.th2File.imageByMPID(activeImageMPID);

          widgets.add(
            MPImageOperationOverlayWidget(
              key: ValueKey('image_operation_overlay_$activeImageMPID'),
              th2FileEditController: th2FileEditController,
              image: activeImage,
            ),
          );
        }

        return RepaintBoundary(child: Stack(children: widgets));
      },
    );
  }
}
