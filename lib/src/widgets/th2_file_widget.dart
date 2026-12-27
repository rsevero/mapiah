// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_custom_mouse_cursor_aux.dart';
import 'package:mapiah/src/auxiliary/mp_painter_aux.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_overlay_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_overlay_widget.dart';
import 'package:mapiah/src/widgets/mp_listener_widget.dart';
import 'package:mapiah/src/widgets/mp_station_hover_tooltip_widget.dart';
import 'package:mapiah/src/widgets/th2_file_canvas_layers_widget.dart';
import 'package:material_ui/material_ui.dart';

class TH2FileWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;

  late final TH2File th2File = th2FileEditController.th2File;
  late final int thFileMPID = th2FileEditController.th2FileMPID;
  late final TH2FileEditOverlayWindowController overlayWindowController =
      th2FileEditController.overlayWindowController;

  TH2FileWidget({required super.key, required this.th2FileEditController});

  @override
  Widget build(BuildContext context) {
    mpLocator.mpLog.finer("TH2FileWidget.build()");
    th2FileEditController.devicePixelRatio = MediaQuery.of(context)
        .devicePixelRatio;
    MPCustomMouseCursorAux.updateDevicePixelRatio(
      th2FileEditController.devicePixelRatio,
    );

    /// Only with `--ide_bridge`: see `docs/plans/2026-12-10-ide-bridge.md`.
    final MPIDEBridgeController? ideBridgeController =
        mpLocator.mpIDEBridgeControllerIfCreated;

    return LayoutBuilder(
      builder: (context, constraints) {
        th2FileEditController.updateScreenSize(
          Size(constraints.maxWidth, constraints.maxHeight),
        );

        final MPZoomToFitType? pendingZoomType = th2FileEditController
            .takePendingZoomToFitType();
        final bool canApplyPendingZoom =
            (pendingZoomType != null) &&
            ((pendingZoomType != MPZoomToFitType.selection) ||
                th2FileEditController
                    .selectionController
                    .mpSelectedElementsLogical
                    .isNotEmpty);

        if (canApplyPendingZoom) {
          th2FileEditController.zoomToFit(zoomFitToType: pendingZoomType);
        } else if (th2FileEditController.canvasScaleTranslationUndefined) {
          th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
        }

        th2FileEditController.applyPendingReveal();

        return Observer(
          builder: (_) => MouseRegion(
            cursor: MPCustomMouseCursorAux.resolve(
              th2FileEditController.canvasCursor,
            ),
            // The pointer can come back over the drawing without moving,
            // when the loupe's grip moves away from under it: the loupe
            // shows again at once.
            onEnter: (PointerEnterEvent event) {
              th2FileEditController.performSetLoupeFocus(event.localPosition);
            },
            onHover: (PointerHoverEvent event) {
              th2FileEditController.performSetMousePosition(
                event.localPosition,
              );
              th2FileEditController.performSetLoupeFocus(event.localPosition);
            },
            onExit: (PointerExitEvent event) {
              th2FileEditController.performSetMousePosition(
                mpMousePositionOutsideCanvas,
              );
              th2FileEditController.performSetLoupeFocus(
                mpMousePositionOutsideCanvas,
              );
            },
            child: MPListenerWidget(
              key: ValueKey("MPListenerWidget|$thFileMPID"),
              actuator: th2FileEditController.stateController,
              th2FileEditController: th2FileEditController,
              child: Container(
                color: MPPainterAux.canvasInteriorColor(
                  Theme.of(context).brightness,
                  mpLocator.mpSettingsController.tH2EditVisualizationMethod,
                ),
                child: Stack(
                  key: ValueKey("TH2FileWidgetStack|$thFileMPID"),
                  children: [
                    TH2FileCanvasLayersWidget(
                      key: ValueKey("TH2FileCanvasLayersWidget|$thFileMPID"),
                      th2FileEditController: th2FileEditController,
                    ),
                    MPStationHoverTooltipWidget(
                      key: ValueKey("MPStationHoverTooltipWidget|$thFileMPID"),
                      th2FileEditController: th2FileEditController,
                    ),
                    if (ideBridgeController != null)
                      MPIDEBridgeOverlayTooltipWidget(
                        key: ValueKey(
                          "MPIDEBridgeOverlayTooltipWidget|$thFileMPID",
                        ),
                        th2FileEditController: th2FileEditController,
                        bridgeController: ideBridgeController,
                      ),
                    if (mpDebugMousePosition)
                      Positioned(
                        bottom: 32,
                        left: 16,
                        child: Observer(
                          builder: (_) {
                            final Offset screenPosition =
                                th2FileEditController.mousePosition;
                            final Offset canvasPosition = th2FileEditController
                                .offsetScreenToCanvas(screenPosition);

                            th2FileEditController.redrawTriggerAllElements;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mouse Screen Position: (x: ${screenPosition.dx.toStringAsFixed(1)}, y: ${screenPosition.dy.toStringAsFixed(1)})',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Mouse Canvas Position: (x: ${canvasPosition.dx.toStringAsFixed(2)}, y: ${canvasPosition.dy.toStringAsFixed(2)})',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
