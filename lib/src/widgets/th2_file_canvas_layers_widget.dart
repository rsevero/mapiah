// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/widgets/mp_add_freehand_line_widget.dart';
import 'package:mapiah/src/widgets/mp_add_line_widget.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:mapiah/src/widgets/mp_image_operation_overlay_widget.dart';
import 'package:mapiah/src/widgets/mp_line_edit_widget.dart';
import 'package:mapiah/src/widgets/mp_multiple_elements_clicked_highlight_widget.dart';
import 'package:mapiah/src/widgets/mp_multiple_end_control_points_clicked_highlight_widget.dart';
import 'package:mapiah/src/widgets/mp_scrap_scale_widget.dart';
import 'package:mapiah/src/widgets/mp_selected_elements_widget.dart';
import 'package:mapiah/src/widgets/mp_selection_handles_widget.dart';
import 'package:mapiah/src/widgets/mp_selection_window_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The layers that draw a `.th2` file on the canvas: the images, scraps and
/// non-selected elements, with, only with `--ide_bridge`, the linked IDE's
/// highlight layers under the elements, all drawn by `MPBaseLayersWidget`;
/// then the editing feedback (an image operation's handles, the selection,
/// the line being drawn or edited, handles, the selection window and
/// highlights). The drawing area and the zoom loupe both draw them, with
/// different [keyPrefix]es.
class TH2FileCanvasLayersWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;

  /// Prepended to the key of every layer, so the loupe's copy of the layers
  /// doesn't share keys with the drawing area's.
  final String keyPrefix;

  /// What the zoom loupe shows of the layers, or null on the drawing area
  /// (see `THElementsPainter.magnifiedArea`).
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  late final int thFileMPID = th2FileEditController.th2FileMPID;

  TH2FileCanvasLayersWidget({
    super.key,
    required this.th2FileEditController,
    this.keyPrefix = '',
    this.magnifiedArea,
  });

  @override
  Widget build(BuildContext context) {
    /// Only with `--ide_bridge`: see `docs/plans/2026-12-10-ide-bridge.md`.
    final MPIDEBridgeController? ideBridgeController =
        MPLocator().mpIDEBridgeControllerIfCreated;

    return Stack(
      children: [
        MPBaseLayersWidget(
          key: ValueKey("${keyPrefix}MPBaseLayersWidget|$thFileMPID"),
          th2FileEditController: th2FileEditController,
          ideBridgeController: ideBridgeController,
          magnifiedArea: magnifiedArea,
        ),
        Observer(
          builder: (_) {
            final int? activeImageMPID =
                th2FileEditController.stateController.imageOperationImageMPID;

            if (!th2FileEditController.showImages ||
                (activeImageMPID == null)) {
              return const SizedBox.shrink();
            }

            final MPRuntimeImageInsertConfigMixin activeImage =
                th2FileEditController.stateController
                    .getImageOperationRenderedImageForImage(activeImageMPID) ??
                th2FileEditController.th2File.imageByMPID(activeImageMPID);

            return MPImageOperationOverlayWidget(
              key: ValueKey(
                "${keyPrefix}MPImageOperationOverlayWidget|$thFileMPID",
              ),
              th2FileEditController: th2FileEditController,
              image: activeImage,
            );
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showScrapScale) {
              return MPScrapScaleWidget(
                key: ValueKey("${keyPrefix}MPScrapScaleWidget|$thFileMPID"),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showSelectedElements) {
              return MPSelectedElementsWidget(
                key: ValueKey(
                  "${keyPrefix}MPSelectedElementsWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showAddLine) {
              return MPAddLineWidget(
                key: ValueKey("${keyPrefix}MPAddLineWidget|$thFileMPID"),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showAddFreehandLine) {
              return MPAddFreehandLineWidget(
                key: ValueKey(
                  "${keyPrefix}MPAddFreehandLineWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showEditLineSegment) {
              return MPLineEditWidget(
                key: ValueKey("${keyPrefix}MPEditLineWidget|$thFileMPID"),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showSelectionHandles) {
              return MPSelectionHandlesWidget(
                key: ValueKey(
                  "${keyPrefix}MPSelectionHandlesWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showSelectionWindow) {
              return MPSelectionWindowWidget(
                key: ValueKey(
                  "${keyPrefix}MPSelectionWindowWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.showMultipleElementsClickedHighlight) {
              return MPMultipleElementsClickedHighlightWidget(
                key: ValueKey(
                  "${keyPrefix}MPMultipleElementsClickedHighlightWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController
                .showMultipleEndControlPointsClickedHighlight) {
              return MPMultipleEndControlPointsClickedHighlightWidget(
                key: ValueKey(
                  "${keyPrefix}MPMultipleEndControlPointsClickedHighlightWidget|$thFileMPID",
                ),
                th2FileEditController: th2FileEditController,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
      ],
    );
  }
}
