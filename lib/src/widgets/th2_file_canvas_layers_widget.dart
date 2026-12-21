// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/widgets/mp_add_freehand_line_widget.dart';
import 'package:mapiah/src/widgets/mp_add_line_widget.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_overlay_widget.dart';
import 'package:mapiah/src/widgets/mp_images_widget.dart';
import 'package:mapiah/src/widgets/mp_line_edit_widget.dart';
import 'package:mapiah/src/widgets/mp_multiple_elements_clicked_highlight_widget.dart';
import 'package:mapiah/src/widgets/mp_multiple_end_control_points_clicked_highlight_widget.dart';
import 'package:mapiah/src/widgets/mp_non_selected_elements_widget.dart';
import 'package:mapiah/src/widgets/mp_non_selected_scraps_widget.dart';
import 'package:mapiah/src/widgets/mp_scrap_scale_widget.dart';
import 'package:mapiah/src/widgets/mp_selected_elements_widget.dart';
import 'package:mapiah/src/widgets/mp_selection_handles_widget.dart';
import 'package:mapiah/src/widgets/mp_selection_window_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The layers that draw a `.th2` file on the canvas: images, scraps,
/// elements and the editing feedback (selection, the line being drawn or
/// edited, handles, the selection window and highlights), and, only with
/// `--ide_bridge`, the linked IDE's highlight layers under the elements. The
/// drawing area and the zoom loupe both draw them, with different
/// [keyPrefix]es.
class TH2FileCanvasLayersWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;

  /// Prepended to the key of every layer, so the loupe's copy of the layers
  /// doesn't share keys with the drawing area's.
  final String keyPrefix;

  /// Whether the layers that reuse a recording on pans draw it into an
  /// image (see `THElementsPainter.rasterizeRecording`). Off in the zoom
  /// loupe, which shows the layers magnified.
  final bool rasterizeRecordings;

  late final int thFileMPID = th2FileEditController.th2FileMPID;

  TH2FileCanvasLayersWidget({
    super.key,
    required this.th2FileEditController,
    this.keyPrefix = '',
    this.rasterizeRecordings = true,
  });

  @override
  Widget build(BuildContext context) {
    /// Only with `--ide_bridge`: see `docs/plans/2026-12-10-ide-bridge.md`.
    final MPIDEBridgeController? ideBridgeController =
        MPLocator().mpIDEBridgeControllerIfCreated;

    return Stack(
      children: [
        MPImagesWidget(
          key: ValueKey("${keyPrefix}MPImagesWidget|$thFileMPID"),
          th2FileEditController: th2FileEditController,
          rasterizeRecordings: rasterizeRecordings,
        ),
        MPNonSelectedScrapsWidget(
          key: ValueKey("${keyPrefix}MPNonSelectedScrapsWidget|$thFileMPID"),
          th2FileEditController: th2FileEditController,
          rasterizeRecording: rasterizeRecordings,
        ),
        if (ideBridgeController != null)
          MPIDEBridgeOverlayWidget(
            key: ValueKey("${keyPrefix}MPIDEBridgeOverlayWidget|$thFileMPID"),
            th2FileEditController: th2FileEditController,
            bridgeController: ideBridgeController,
          ),
        MPNonSelectedElementsWidget(
          key: ValueKey("${keyPrefix}MPNonSelectedElementsWidget|$thFileMPID"),
          th2FileEditController: th2FileEditController,
          rasterizeRecording: rasterizeRecordings,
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
