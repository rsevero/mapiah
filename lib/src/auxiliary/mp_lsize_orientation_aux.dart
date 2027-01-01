// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/painters/types/mp_lsize_orientation_info.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';

class MPLSizeOrientationDragStartState {
  final bool lSizeEnabled;
  final bool orientationEnabled;
  final double originalLSize;
  final double originalOrientation;
  final double initialMouseRadius;
  final double initialMouseAngleInRad;

  const MPLSizeOrientationDragStartState({
    required this.lSizeEnabled,
    required this.orientationEnabled,
    required this.originalLSize,
    required this.originalOrientation,
    required this.initialMouseRadius,
    required this.initialMouseAngleInRad,
  });
}

class MPLSizeOrientationDragUpdateResult {
  final double? orientation;
  final double? lSize;

  const MPLSizeOrientationDragUpdateResult({
    required this.orientation,
    required this.lSize,
  });
}

class MPLSizeOrientationAux {
  /// The arrow of the single selected line point, or null when there isn't one:
  /// it exists when the point has `l-size` or `orientation`. The values being
  /// set, in an option window or by a drag, come first.
  static MPLSizeOrientationInfo? selectedLinePointArrow(
    TH2FileEditController th2FileEditController,
  ) {
    final Iterable<MPSelectedEndControlPoint> selectedPoints =
        th2FileEditController
            .selectionController
            .selectedEndControlPoints
            .values;

    if (selectedPoints.length != 1) {
      return null;
    }

    final MPSelectedEndControlPoint selectedPoint = selectedPoints.first;

    if ((selectedPoint.type != MPEndControlPointType.endPointBezierCurve) &&
        (selectedPoint.type != MPEndControlPointType.endPointStraight)) {
      return null;
    }

    final TH2File th2File = th2FileEditController.th2File;
    final int lineSegmentMPID = selectedPoint.originalLineSegmentClone.mpID;
    final THElement? lineSegment = th2File.tryElementByMPID(lineSegmentMPID);

    if (lineSegment is! THLineSegment) {
      return null;
    }

    final TH2FileEditElementEditController elementEditController =
        th2FileEditController.elementEditController;
    final double? lSize =
        elementEditController.linePointLSize ??
        MPCommandOptionAux.getLSize(lineSegment);
    final double? orientation =
        elementEditController.linePointOrientation ??
        MPCommandOptionAux.getOrientation(lineSegment);

    if ((lSize == null) && (orientation == null)) {
      return null;
    }

    return MPLSizeOrientationInfo(
      lineSegmentMPID: lineSegmentMPID,
      offset: lineSegment.endPoint.coordinates,
      lSize: lSize,
      orientation:
          orientation ??
          MPNumericAux.segmentNormalFromTH2File(lineSegmentMPID, th2File),
    );
  }

  /// The arrow at [screenCoordinates] of a point of the line being edited, or
  /// null when there isn't one. The one of the selected line point, which is
  /// drawn over the others, comes first. The others are left out with
  /// [onlySelected].
  static MPLSizeOrientationInfo? linePointArrowAt({
    required Offset screenCoordinates,
    required bool onlySelected,
    required TH2FileEditController th2FileEditController,
  }) {
    final MPLSizeOrientationInfo? selectedArrow = selectedLinePointArrow(
      th2FileEditController,
    );

    if ((selectedArrow != null) &&
        isOverArrow(
          arrow: selectedArrow,
          screenCoordinates: screenCoordinates,
          th2FileEditController: th2FileEditController,
        )) {
      return selectedArrow;
    }

    if (onlySelected ||
        !th2FileEditController.selectionController.isSingleLineSelected()) {
      return null;
    }

    final TH2File th2File = th2FileEditController.th2File;
    final THElement? line = th2File.tryElementByMPID(
      th2FileEditController.selectionController.getSelectedLine().mpID,
    );

    if (line is! THLine) {
      return null;
    }

    final Offset pointer = th2FileEditController.offsetScreenToCanvas(
      screenCoordinates,
    );
    final double tolerance = th2FileEditController.scaleScreenToCanvas(
      mpLSizeOrientationArrowHeadHalfWidthOnScreen,
    );

    /// The arrows of the last line points are drawn over the previous ones.
    for (final THLineSegment lineSegment
        in line.getLineSegments(th2File).reversed) {
      final int lineSegmentMPID = lineSegment.mpID;

      if (lineSegmentMPID == selectedArrow?.lineSegmentMPID) {
        continue;
      }

      final double? lSize = MPCommandOptionAux.getLSize(lineSegment);
      final double? orientation = MPCommandOptionAux.getOrientation(
        lineSegment,
      );

      if ((lSize == null) && (orientation == null)) {
        continue;
      }

      final Offset offset = lineSegment.endPoint.coordinates;
      final double reach =
          tolerance +
          arrowLengthOnCanvas(
            lSize: lSize,
            th2FileEditController: th2FileEditController,
          );

      /// Avoids calculating the perpendicular of points far from the pointer.
      if ((pointer - offset).distance > reach) {
        continue;
      }

      final MPLSizeOrientationInfo arrow = MPLSizeOrientationInfo(
        lineSegmentMPID: lineSegmentMPID,
        offset: offset,
        lSize: lSize,
        orientation:
            orientation ??
            MPNumericAux.segmentNormalFromTH2File(lineSegmentMPID, th2File),
      );

      if (isOverArrow(
        arrow: arrow,
        screenCoordinates: screenCoordinates,
        th2FileEditController: th2FileEditController,
      )) {
        return arrow;
      }
    }

    return null;
  }

  /// The length of an arrow on the canvas: the `l-size`, as Therion draws it,
  /// or a fixed length on the screen when the line point has none.
  static double arrowLengthOnCanvas({
    required double? lSize,
    required TH2FileEditController th2FileEditController,
  }) =>
      lSize ??
      th2FileEditController.scaleScreenToCanvas(
        mpLSizeOrientationArrowDefaultLengthOnScreen,
      );

  static bool isOverArrow({
    required MPLSizeOrientationInfo arrow,
    required Offset screenCoordinates,
    required TH2FileEditController th2FileEditController,
  }) {
    final Offset pointer =
        th2FileEditController.offsetScreenToCanvas(screenCoordinates) -
        arrow.offset;
    final double azimuthInRad = arrow.orientation * mp1DegreeInRads;
    final Offset direction = Offset(
      math.sin(azimuthInRad),
      math.cos(azimuthInRad),
    );
    final double length = arrowLengthOnCanvas(
      lSize: arrow.lSize,
      th2FileEditController: th2FileEditController,
    );
    final double alongArrow =
        ((pointer.dx * direction.dx) + (pointer.dy * direction.dy)).clamp(
          0.0,
          length,
        );

    return (pointer - (direction * alongArrow)).distance <=
        th2FileEditController.scaleScreenToCanvas(
          mpLSizeOrientationArrowHeadHalfWidthOnScreen,
        );
  }

  static MPLSizeOrientationDragStartState startLinePointLSizeOrientationDrag({
    required Offset pointCanvas,
    required Offset mouseScreen,
    required double? initialOrientation,
    required double? initialLSize,
    required TH2FileEditController th2FileEditController,
    required int lineSegmentMPID,
  }) {
    final Offset mouseCanvas = th2FileEditController.offsetScreenToCanvas(
      mouseScreen,
    );
    final double dx = mouseCanvas.dx - pointCanvas.dx;
    final double dy = mouseCanvas.dy - pointCanvas.dy;
    final THCommandOptionType? currentOptionTypeBeingEdited =
        th2FileEditController
            .elementEditController
            .currentOptionTypeBeingEdited;
    final bool lSizeEnabled =
        (currentOptionTypeBeingEdited == THCommandOptionType.lSize) ||
        (initialLSize != null);
    final bool orientationEnabled =
        (currentOptionTypeBeingEdited == THCommandOptionType.orientation) ||
        (initialOrientation != null);

    return MPLSizeOrientationDragStartState(
      orientationEnabled: orientationEnabled,
      lSizeEnabled: lSizeEnabled,
      originalOrientation:
          initialOrientation ??
          MPNumericAux.segmentNormalFromTH2File(
            lineSegmentMPID,
            th2FileEditController.th2File,
          ),
      originalLSize: initialLSize ?? mpSlopeLinePointDefaultLSize,
      initialMouseRadius: math.sqrt((dx * dx) + (dy * dy)),
      initialMouseAngleInRad: math.atan2(dy, dx),
    );
  }

  static MPLSizeOrientationDragUpdateResult
  updateLinePointLSizeOrientationDrag({
    required MPLSizeOrientationDragStartState drag,
    required Offset pointCanvas,
    required Offset mouseScreen,
    required TH2FileEditController th2FileEditController,
  }) {
    final Offset mouseCanvas = th2FileEditController.offsetScreenToCanvas(
      mouseScreen,
    );
    final double dx = mouseCanvas.dx - pointCanvas.dx;
    final double dy = mouseCanvas.dy - pointCanvas.dy;

    double? newLSize;

    if (drag.lSizeEnabled || MPInteractionAux.isAltPressed()) {
      final double currentRadius = math.sqrt(dx * dx + dy * dy);

      double ns = drag.originalLSize + currentRadius - drag.initialMouseRadius;

      if (ns <= 0.0) {
        ns = 0.1;
      }

      newLSize = ns;
    }

    double? newOrientation;

    if (drag.orientationEnabled || MPInteractionAux.isMainModifierPressed()) {
      /// The arrow turns as much as the pointer does around the line point, so
      /// it doesn't jump to the pointer when the drag starts.
      final double turnInRad = math.atan2(dy, dx) - drag.initialMouseAngleInRad;
      final double azimuth =
          drag.originalOrientation - (turnInRad * mp1RadInDegrees);

      /// Rounded first, as 359.97 would be written as 360.0.
      newOrientation = MPNumericAux.normalizeAngle(
        double.parse(azimuth.toStringAsFixed(mpOrientationOptionDecimalPlaces)),
      );
    }

    return MPLSizeOrientationDragUpdateResult(
      orientation: newOrientation,
      lSize: newLSize,
    );
  }
}
