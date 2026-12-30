// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mixins/mp_canvas_tiles_state_mixin.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

/// The selected elements. On the drawing area, a big selection is drawn into
/// images once it stays the same for a while, as in `MPBaseLayersWidget`: a pan
/// or the drag of a selection window then doesn't draw all of it again in each
/// frame. While the selection is dragged, what was drawn of it is only moved.
class MPSelectedElementsWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  /// See `THElementsPainter.magnifiedArea`: null except in the zoom loupe.
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  const MPSelectedElementsWidget({
    required super.key,
    required this.th2FileEditController,
    this.magnifiedArea,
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

  /// Where the selection is, for its painter: see
  /// `THElementsPainter.drawingPosition`.
  final ValueNotifier<Offset?> _position = ValueNotifier<Offset?>(null);

  /// What [_painter] was made for, other than where the selection is.
  Object? _painterKey;

  /// [TH2FileEditController.selectionMovesCount] when the selection was last
  /// built.
  int _lastMovesCount = 0;

  @override
  bool get isDrawingChanging =>
      th2FileEditController.stateController.state.type ==
      MPTH2FileEditStateType.movingElements;

  @override
  void dispose() {
    _releasePainter();
    _position.dispose();
    super.dispose();
  }

  void _releasePainter() {
    _painter?.releaseRecording();
    _painter = null;
  }

  /// The position of a point of the first selected element, which tells how far
  /// the selection moved, or null without any.
  Offset? _selectionPosition() {
    final MPSelectedElement? selected = th2FileEditController
        .selectionController
        .mpSelectedElementsLogical
        .values
        .firstOrNull;

    if (selected == null) {
      return null;
    }

    final THElement element = th2File.elementByMPID(selected.mpID);

    if (element is THPoint) {
      return element.position.coordinates;
    }

    final int? lineMPID = switch (element) {
      final THLine line => line.mpID,
      final THArea area => area.getLineMPIDs(th2File).firstOrNull,
      _ => null,
    };

    if (lineMPID == null) {
      return null;
    }

    for (final int childMPID in th2File.lineByMPID(lineMPID).childrenMPIDs) {
      final THElement child = th2File.elementByMPID(childMPID);

      if (child is THLineSegment) {
        return child.endPoint.coordinates;
      }
    }

    return null;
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
        final int movesCount = th2FileEditController.selectionMovesCount;
        final Object drawingKey = (
          th2FileEditController.redrawTriggerSelectedElements - movesCount,
          th2FileEditController.redrawTriggerSelectedElementsListChanged,
        );
        final Object painterKey = (
          drawingKey,
          th2FileEditController.redrawTriggerAllElementsExceptPan,
          Object.hashAll(
            th2FileEditController
                .selectionController
                .mpSelectedElementsLogical
                .keys,
          ),
        );
        final bool hasMoved = (movesCount != _lastMovesCount);
        final Offset? position = _selectionPosition();

        _lastMovesCount = movesCount;
        _position.value = position;

        if (showsZoom(
          painters: <THElementsPainter>[?oldPainter],
          drawingKey: drawingKey,
        )) {
          return _layer(oldPainter!);
        }

        /// The painter in use draws it where it is now.
        if (hasMoved &&
            (oldPainter != null) &&
            (position != null) &&
            (painterKey == _painterKey)) {
          return _layer(oldPainter);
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

        final THElementsPainter painter = newTilesPainter(
          MPCanvasRecording(painters: painters),
          magnifiedArea: widget.magnifiedArea,
          drawingPosition: _position,
          replaced: oldPainter,
        );

        _painter = painter;
        _painterKey = painterKey;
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
