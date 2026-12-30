// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mixins/mp_canvas_tiles_state_mixin.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

/// The selected elements. On the drawing area, a big selection is drawn into
/// images once it stays the same for a while, as in `MPBaseLayersWidget`: a pan
/// or the drag of a selection window then doesn't draw all of it again in each
/// frame.
class MPSelectedElementsWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  /// Whether it is in the zoom loupe, which shows little of the drawing: images
  /// would save little there, so it only reuses the recording on pans.
  final bool isInLoupe;

  const MPSelectedElementsWidget({
    required super.key,
    required this.th2FileEditController,
    this.isInLoupe = false,
  });

  @override
  State<MPSelectedElementsWidget> createState() =>
      _MPSelectedElementsWidgetState();
}

class _MPSelectedElementsWidgetState extends State<MPSelectedElementsWidget>
    with
        MPLinePaintingMixin,
        MPCanvasTilesStateMixin<MPSelectedElementsWidget> {
  @override
  late final TH2FileEditController th2FileEditController =
      widget.th2FileEditController;
  late final TH2File th2File = th2FileEditController.th2File;
  late final MPVisualController visualController =
      th2FileEditController.visualController;

  /// The painter in use, which holds the recording and its images.
  THElementsPainter? _painter;

  @override
  bool get isDrawingChanging =>
      th2FileEditController.stateController.state.type ==
      MPTH2FileEditStateType.movingElements;

  @override
  void dispose() {
    _releasePainter();
    super.dispose();
  }

  void _releasePainter() {
    _painter?.releaseRecording();
    _painter = null;
  }

  @override
  Widget build(BuildContext context) {
    /// The tabs that aren't active stay built: without the painter, their
    /// images are released.
    if (!Visibility.of(context)) {
      cancelTiles();
      _releasePainter();

      return const SizedBox.shrink();
    }

    return Observer(
      builder: (_) {
        th2FileEditController.redrawTriggerAllElementsExceptPan;
        th2FileEditController.redrawTriggerSelectedElements;
        th2FileEditController.redrawTriggerSelectedElementsListChanged;

        final THElementsPainter? oldPainter = _painter;

        if (showsZoom(
          painters: <THElementsPainter>[?oldPainter],
          drawingKey: (
            th2FileEditController.redrawTriggerSelectedElements,
            th2FileEditController.redrawTriggerSelectedElementsListChanged,
          ),
        )) {
          return _layer(oldPainter!);
        }

        final List<CustomPainter> painters = [];
        final Iterable<MPSelectedElement> mpSelectedElements =
            th2FileEditController
                .selectionController
                .mpSelectedElementsLogical
                .values;

        for (final mpSelectedElement in mpSelectedElements) {
          final THElement element = th2File.elementByMPID(
            mpSelectedElement.mpID,
          );

          switch (element) {
            case THPoint _:
              final THPointPaint pointPaint = visualController
                  .getSelectedPointPaint(element);

              painters.add(
                THPointPainter(
                  position: element.position.coordinates,
                  pointPaint: pointPaint,
                  th2FileEditController: th2FileEditController,
                ),
              );
            case THLine _:
              painters.addAll(
                getLinePainters(
                  line: element,
                  isLineSelected: true,
                  showLineDirectionTicks: true,
                  th2FileEditController: th2FileEditController,
                  isFromActiveScrap: true,
                ),
              );
            case THArea _:
              final List<int> areaLineMPIDs = element.getLineMPIDs(th2File);

              for (final int areaLineMPID in areaLineMPIDs) {
                final THLine line = th2File.lineByMPID(areaLineMPID);

                painters.addAll(
                  getLinePainters(
                    line: line,
                    isLineSelected: true,
                    showLineDirectionTicks: false,
                    th2FileEditController: th2FileEditController,
                    isFromActiveScrap: true,
                  ),
                );
              }
          }
        }

        final THElementsPainter painter = widget.isInLoupe
            ? THElementsPainter(
                painters: painters,
                th2FileEditController: th2FileEditController,
                reuseRecording: true,
              )
            : newTilesPainter(
                MPCanvasRecording(painters: painters),
                replaced: oldPainter,
              );

        _painter = painter;
        endPaintersBuild();

        return _layer(painter);
      },
    );
  }

  Widget _layer(THElementsPainter painter) => RepaintBoundary(
    child: CustomPaint(
      painter: painter,
      size: th2FileEditController.screenSize,
    ),
  );
}
