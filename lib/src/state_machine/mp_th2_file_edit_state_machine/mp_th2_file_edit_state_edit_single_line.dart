// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

class MPTH2FileEditStateEditSingleLine extends MPTH2FileEditState
    with
        MPTH2FileEditPageAltClickMixin,
        MPTH2FileEditPageSimplifyLineMixin,
        MPTH2FileEditPageSingleElementSelectedMixin,
        MPTH2FileEditStateClearSelectionOnExitMixin,
        MPTH2FileEditStateGetSelectedElementsMixin,
        MPTH2FileEditStateLineSegmentOptionsEditMixin,
        MPTH2FileEditStateMoveModifiersMixin,
        MPTH2FileEditStateMoveCanvasMixin,
        MPTH2FileEditStateKeyDownMixin,
        MPTH2FileEditStateOptionsEditMixin {
  bool _dragShouldMovePoints = false;
  bool _dragShouldMoveBezierCurve = false;
  bool _isLSizeOrientationEdit = false;
  MPLSizeOrientationDragStartState? _lSizeOrientationDragStartState;
  MPLSizeOrientationDragUpdateResult? _lastLSizeOrientationDragUpdateResult;

  static const Set<MPTH2FileEditStateType> singleLineEditModes = {
    MPTH2FileEditStateType.editSingleLine,
    MPTH2FileEditStateType.movingBezierCurve,
    MPTH2FileEditStateType.movingEndControlPoints,
    MPTH2FileEditStateType.movingSingleControlPoint,
  };

  bool get _isDraggingArrow => _lSizeOrientationDragStartState != null;

  MPTH2FileEditStateEditSingleLine({required super.th2FileEditController});

  @override
  void onSelectAll() {
    selectionController.selectAllEndPoints();
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    if (previousState.type != MPTH2FileEditStateType.selectionWindowZoom) {
      setClickedElementAtSingleLineEditPointerDown(null);
      selectionController.updateAllSelectedElementsClones();
      selectionController.resetSelectedLineLineSegmentsMPIDs();
      selectionController.updateSelectableEndAndControlPoints();
      elementEditController.resetOriginalFileForLineSimplification();
      th2FileEditController.triggerEditLineRedraw();
    }
    updateStatusBarMessage();
  }

  @override
  void updateStatusBarMessage() {
    th2FileEditController.setStatusBarMessage(
      (_isLSizeOrientationEdit || _isDraggingArrow)
          ? _getLSizeOrientationStatusBarMessage()
          : _getSingleLineEditStatusBarMessage(),
    );
  }

  String _getLSizeOrientationStatusBarMessage() {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    String getOptionValueString({
      required double? value,
      required int decimalPlaces,
    }) {
      if (value == null) {
        return appLocalizations.mpChoiceUnset;
      }

      return value.toStringAsFixed(decimalPlaces);
    }

    final String orientationString = getOptionValueString(
      value: elementEditController.linePointOrientation,
      decimalPlaces: mpOrientationOptionDecimalPlaces,
    );
    final String lSizeString = getOptionValueString(
      value: elementEditController.linePointLSize,
      decimalPlaces: mpLSizeOptionDecimalPlaces,
    );

    // Determine whether orientation/lSize should be "forced".
    // If the current option being edited is the corresponding option,
    // force it. Otherwise, if the user has already set values, use the
    // modifier keys to decide.
    final bool forceOrientation;

    if (elementEditController.currentOptionTypeBeingEdited ==
        THCommandOptionType.orientation) {
      forceOrientation = true;
    } else if (_lastLSizeOrientationDragUpdateResult != null) {
      forceOrientation = MPInteractionAux.isMainModifierPressed();
    } else {
      forceOrientation = false;
    }

    final bool forceLSize;

    if (elementEditController.currentOptionTypeBeingEdited ==
        THCommandOptionType.lSize) {
      forceLSize = true;
    } else if (_lastLSizeOrientationDragUpdateResult != null) {
      forceLSize = MPInteractionAux.isAltPressed();
    } else {
      forceLSize = false;
    }

    final String forcedOrientationString = forceOrientation
        ? appLocalizations.mpStatusBarMessageEditLinePointOrientationLSizeForced
        : '';
    final String forcedLSizeString = forceLSize
        ? appLocalizations.mpStatusBarMessageEditLinePointOrientationLSizeForced
        : '';
    final String message = appLocalizations
        .mpStatusBarMessageEditLinePointOrientationLSize(
          orientationString,
          forcedOrientationString,
          lSizeString,
          forcedLSizeString,
        );

    return message;
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    final MPTH2FileEditStateType nextStateType = nextState.type;

    _saveLSizeOrientation();
    _clearLSizeOrientationDrag();
    elementEditController.setLinePointLSizeAndOrientation(
      orientation: null,
      lSize: null,
    );
    elementEditController.setHighlightedLinePointArrowMPID(null);

    elementEditController.resetOriginalFileForLineSimplification();
    th2FileEditController.setStatusBarMessage('');

    if (MPTH2FileEditStateClearSelectionOnExitMixin.selectionStatesTypes
        .contains(nextStateType)) {
      if (!singleLineEditModes.contains(nextStateType)) {
        selectionController.clearSelectedLineSegments();
        selectionController.updateSelectableEndAndControlPoints();
        elementEditController.resetOriginalFileForLineSimplification();
      }
    } else {
      clearAllSelections();
    }
  }

  @override
  void onDeselectAll() {
    selectionController.deselectAllEndPoints();
  }

  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    if (_handleArrowMoveKey(event.logicalKey)) {
      return true;
    }

    if (_isLSizeOrientationEdit || _isDraggingArrow) {
      updateStatusBarMessage();
    }

    resetLineSimplificationOnKey(event);

    return performCommandOfKeys(event);
  }

  @override
  VoidCallback? commandAction(MPShortcut command) {
    switch (command) {
      case MPShortcut.remove:
        return () {
          elementEditController.applyRemoveSelectedLineSegments();
        };
      case MPShortcut.close:
        return () {
          if (selectionController.selectedEndControlPoints.isNotEmpty) {
            onDeselectAll();
          } else {
            th2FileEditController.stateController.setState(
              MPTH2FileEditStateType.selectNonEmptySelection,
            );
          }
        };
      case MPShortcut.toggleBorder:
        return () {
          elementEditController.toggleSelectedLinesBorderOption();
        };
      case MPShortcut.panToOtherLineEnd:
        return () {
          th2FileEditController.stateController.onButtonPressed(
            MPButtonType.panToOtherLineEnd,
          );
        };
      case MPShortcut.convertToBezier:
        return () {
          if (th2FileEditController.hasSelectedNonStartEndPoints) {
            th2FileEditController.stateController.onButtonPressed(
              MPButtonType.convertLineSegmentsToBezier,
            );
          }
        };
      case MPShortcut.convertToStraight:
        return () {
          if (th2FileEditController.hasSelectedNonStartEndPoints) {
            th2FileEditController.stateController.onButtonPressed(
              MPButtonType.convertLineSegmentsToStraight,
            );
          }
        };
      case MPShortcut.openOptions:
        return () {
          openOptionEditOverlayWindowOnSelected();
        };
      case MPShortcut.splitLineAtPoints:
        return () {
          th2FileEditController.splitMergeController
              .prepareSplitLineAtSelectedEndPoints();
        };
      case MPShortcut.toggleClose:
        return () {
          elementEditController.toggleSelectedLinesCloseOption();
        };
      case MPShortcut.toggleReverse:
        return () {
          elementEditController.toggleSelectedLinesReverseOption();
        };
      case MPShortcut.toggleSmooth:
        return () {
          elementEditController.toggleSelectedLinePointsSmoothOption();
        };
      case MPShortcut.toggleVisibility:
        return () {
          elementEditController.toggleSelectedElementsVisibilityOption();
        };
      case MPShortcut.addLinePoints:
        return () {
          th2FileEditController.stateController.onButtonPressed(
            MPButtonType.addLineSegments,
          );
        };
      default:
        return simplifyLinesCommandAction(command) ??
            super.commandAction(command);
    }
  }

  @override
  bool isCommandUseful(MPShortcut command) {
    switch (command) {
      case MPShortcut.remove:
      case MPShortcut.openOptions:
      case MPShortcut.splitLineAtPoints:
      case MPShortcut.toggleSmooth:
        return th2FileEditController.hasSelectedEndPoints;
      case MPShortcut.addLinePoints:
        return th2FileEditController.hasMultipleSelectedEndPoints;
      case MPShortcut.convertToBezier:
      case MPShortcut.convertToStraight:
        return th2FileEditController.hasSelectedNonStartEndPoints;
      default:
        return super.isCommandUseful(command);
    }
  }

  @override
  bool onKeyRepeatEvent(KeyRepeatEvent event) {
    return _handleArrowMoveKey(event.logicalKey);
  }

  @override
  void onKeyUpEvent(KeyUpEvent event) {
    if (_isLSizeOrientationEdit || _isDraggingArrow) {
      updateStatusBarMessage();
    }

    super.onKeyUpEvent(event);
  }

  bool _handleArrowMoveKey(LogicalKeyboardKey logicalKey) {
    if (selectionController.selectedEndControlPoints.isEmpty ||
        _isLSizeOrientationEdit ||
        _isDraggingArrow) {
      return false;
    }

    return handleArrowMoveKey(
      logicalKey: logicalKey,
      onMove: (Offset deltaOnCanvas) {
        th2FileEditController.moveScaleRotateElementController
            .nudgeSelectedLinePointByDeltaOnCanvas(deltaOnCanvas);
        selectionController.updateAllSelectedElementsClones();
        th2FileEditController.triggerEditLineRedraw();
      },
    );
  }

  @override
  Future<void> onPrimaryButtonClick(PointerUpEvent event) async {
    /// A click on an arrow without dragging it only selects its line point,
    /// which the press already did.
    if (_isDraggingArrow && !_isLSizeOrientationEdit) {
      _finishLSizeOrientationDrag();

      return;
    }

    if (onAltPrimaryButtonClick(event)) {
      return;
    } else if (_isLSizeOrientationEdit) {
      _lSizeOrientationDragUpdate(event.localPosition);
      _saveLSizeOrientation();
      _finishLSizeOrientationDrag();

      return;
    }

    final bool isToggle = MPInteractionAux.isSelectionToggleModifierPressed();
    final List<MPSelectableEndControlPoint> clickedEndControlPoints =
        await selectionController.selectableEndControlPointsClicked(
          screenCoordinates: event.localPosition,
          includeControlPoints: true,
          canBeMultiple: false,
          presentMultipleEndControlPointsClickedWidget: true,
        );

    _dragShouldMovePoints = false;
    _dragShouldMoveBezierCurve = false;
    setClickedElementAtSingleLineEditPointerDown(null);

    if (clickedEndControlPoints.isNotEmpty) {
      final MPSelectableEndControlPoint clickedEndControlPoint =
          clickedEndControlPoints.first;
      final bool clickedEndControlPointAlreadySelected = selectionController
          .isEndControlPointSelected(clickedEndControlPoint);

      if (isToggle) {
        if (clickedEndControlPointAlreadySelected) {
          selectionController.removeSelectedEndControlPointsByMPID([
            clickedEndControlPoint.lineSegment.mpID,
          ]);
        } else {
          selectionController.addSelectedEndControlPoint(
            clickedEndControlPoint,
          );
        }
      } else {
        if (!clickedEndControlPointAlreadySelected) {
          selectionController.setSelectedEndControlPoint(
            clickedEndControlPoint,
          );
        }
      }

      selectionController.updateSelectableEndAndControlPoints();
      th2FileEditController.triggerEditLineRedraw();

      return;
    }

    final THLine currentLine = selectionController.getSelectedLine();

    Map<int, THElement> clickedElements = await selectionController
        .getSelectableLineSegmentsOfLineClickedWithDialog(
          screenCoordinates: event.localPosition,
          referenceLineMPID: currentLine.mpID,
          canBeMultiple: false,
          presentMultipleElementsClickedWidget: true,
        );

    if (clickedElements.isNotEmpty) {
      final THLineSegment clickedLineSegment =
          clickedElements.values.first as THLineSegment;
      final THLineSegment? previousLineSegment = currentLine
          .getPreviousLineSegment(clickedLineSegment, th2File);

      if (previousLineSegment == null) {
        throw Exception(
          'Error: previousLineSegment is null at TH2FileEditElementEditController.getRemoveLineSegmentCommand().',
        );
      }

      final bool isPreviousLineSegmentSelected = selectionController
          .isElementSelected(previousLineSegment);
      final bool isLineSegmentSelected = selectionController.isElementSelected(
        clickedLineSegment,
      );

      if (!isLineSegmentSelected || !isPreviousLineSegmentSelected) {
        if (isToggle) {
          if (!isLineSegmentSelected) {
            selectionController.addSelectedEndPoint(clickedLineSegment);
          }

          if (!isPreviousLineSegmentSelected) {
            selectionController.addSelectedEndPoint(previousLineSegment);
          }
        } else {
          selectionController.setSelectedEndPoints([
            previousLineSegment,
            clickedLineSegment,
          ]);
        }

        selectionController.updateSelectableEndAndControlPoints();
        th2FileEditController.triggerEditLineRedraw();
      } else {
        if (isToggle) {
          selectionController.removeSelectedEndControlPointsByMPID([
            previousLineSegment.mpID,
            clickedLineSegment.mpID,
          ]);
        } else {
          selectionController.setSelectedEndPoints([
            previousLineSegment,
            clickedLineSegment,
          ]);
        }

        selectionController.updateSelectableEndAndControlPoints();
        th2FileEditController.triggerEditLineRedraw();
      }

      return;
    }

    /// If the user haven't clicked on the selected line (either some
    /// end/control point of some its line segments), we are not in 'single line
    /// edit' mode anymore, so we change to 'select non empty selection' mode
    /// and pass the event to its onPrimaryButtonClick() method to deal with the
    /// click in the appropriate way.
    th2FileEditController.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    th2FileEditController.stateController.onPrimaryButtonClick(event);
  }

  void setClickedElementAtSingleLineEditPointerDown(THElement? clickedElement) {
    selectionController.clickedElementAtSingleLineEditPointerDown =
        clickedElement;
  }

  void _setSingleLineDragContext({
    required THElement? clickedElement,
    Offset? dragStartCanvasCoordinates,
  }) {
    setClickedElementAtSingleLineEditPointerDown(clickedElement);

    if (dragStartCanvasCoordinates != null) {
      selectionController.setDragStartCoordinatesFromCanvasCoordinates(
        dragStartCanvasCoordinates,
      );
    }
  }

  @override
  void setCursor() {
    /// While the l-size and orientation are edited, a click doesn't select
    /// points.
    final bool isOverPoint =
        !_isLSizeOrientationEdit &&
        isPointerShowingWhatIsUnder &&
        selectionController.isOverSelectableEndControlPoint(
          th2FileEditController.mousePosition,
        );

    final int? arrowMPID = _isDraggingArrow
        ? selectionController.selectedEndControlPoints.keys.firstOrNull
        : (!isOverPoint && isPointerShowingWhatIsUnder)
        ? _arrowAt(th2FileEditController.mousePosition)?.lineSegmentMPID
        : null;
    final MouseCursor cursor;

    if (_isDraggingArrow) {
      cursor = SystemMouseCursors.grabbing;
    } else if (arrowMPID != null) {
      cursor = MPMouseCursorAux.overSelected;
    } else if (isOverPoint) {
      cursor = SystemMouseCursors.click;
    } else {
      cursor = SystemMouseCursors.precise;
    }

    elementEditController.setHighlightedLinePointArrowMPID(arrowMPID);
    th2FileEditController.setCanvasCursor(cursor);
  }

  @override
  Future<void> onPrimaryButtonPointerDown(PointerDownEvent event) async {
    selectionController.setDragStartCoordinatesFromScreenCoordinates(
      event.localPosition,
    );

    /// The points over the arrow come first, as in xTherion.
    if (_isLSizeOrientationEdit ||
        !selectionController.isOverSelectableEndControlPoint(
          event.localPosition,
        )) {
      _lSizeOrientationDragStart(event.localPosition);
    }

    if (_isLSizeOrientationEdit || _isDraggingArrow) {
      _dragShouldMovePoints = false;
      _dragShouldMoveBezierCurve = false;

      return;
    }

    elementEditController.resetOriginalFileForLineSimplification();

    final bool altPressed = MPInteractionAux.isAltPressed();
    final bool isToggle = MPInteractionAux.isSelectionToggleModifierPressed();
    final List<MPSelectableEndControlPoint> clickedEndControlPoints =
        await selectionController.selectableEndControlPointsClicked(
          screenCoordinates: event.localPosition,
          includeControlPoints: true,
          canBeMultiple: true,
          presentMultipleEndControlPointsClickedWidget: false,
        );

    _dragShouldMovePoints = false;
    _dragShouldMoveBezierCurve = false;

    if (clickedEndControlPoints.length == 1) {
      final MPSelectableEndControlPoint clickedEndControlPoint =
          clickedEndControlPoints.first;

      _setSingleLineDragContext(
        clickedElement: clickedEndControlPoint.element,
        dragStartCanvasCoordinates: clickedEndControlPoint.position,
      );

      /// With the main modifier, dragging a selected point moves it only
      /// horizontally or vertically, and dragging any other one draws a
      /// selection window that adds.
      if (selectionController.isEndControlPointSelected(
        clickedEndControlPoint,
      )) {
        _dragShouldMovePoints = true;
      } else if (!isToggle) {
        _dragShouldMovePoints = true;
        selectionController.setSelectedEndControlPoint(clickedEndControlPoint);
      }
    } else if (clickedEndControlPoints.length > 1) {
      _dragShouldMovePoints = clickedEndControlPoints.any(
        selectionController.isEndControlPointSelected,
      );
      _setSingleLineDragContext(
        clickedElement: clickedEndControlPoints.first.element,
        dragStartCanvasCoordinates: clickedEndControlPoints.first.position,
      );
    } else if (altPressed &&
        selectionController.selectedEndControlPoints.isNotEmpty) {
      final MPSelectedEndControlPoint selectedEndControlPoint =
          selectionController.selectedEndControlPoints.values.first;

      _dragShouldMovePoints = true;
      setClickedElementAtSingleLineEditPointerDown(
        selectedEndControlPoint.originalLineSegmentClone,
      );
    } else if (!altPressed) {
      /// Also with Shift, which bends the curve without snap.
      _dragShouldMoveBezierCurve = await _prepareBezierCurveDrag(
        event.localPosition,
      );
    }

    th2FileEditController.triggerEditLineRedraw();
  }

  /// Checks whether [screenCoordinates] is on one of the Bézier curve line
  /// segments of the line being edited and, if so, prepares dragging the
  /// closest one by that point of the curve.
  Future<bool> _prepareBezierCurveDrag(Offset screenCoordinates) async {
    final THLine currentLine = selectionController.getSelectedLine();
    final Map<int, THElement> clickedLineSegments = await selectionController
        .getSelectableLineSegmentsOfLineClickedWithDialog(
          screenCoordinates: screenCoordinates,
          referenceLineMPID: currentLine.mpID,
          canBeMultiple: true,
          presentMultipleElementsClickedWidget: false,
        );
    final Offset canvasCoordinates = th2FileEditController.offsetScreenToCanvas(
      screenCoordinates,
    );
    THBezierCurveLineSegment? closestLineSegment;
    Offset closestStartPoint = Offset.zero;
    double closestT = mpHalfBezierArcPart;
    double closestDistanceSquared = double.infinity;

    for (final THElement clickedElement in clickedLineSegments.values) {
      if (clickedElement is! THBezierCurveLineSegment) {
        continue;
      }

      final THLineSegment? previousLineSegment = currentLine
          .getPreviousLineSegment(clickedElement, th2File);

      if (previousLineSegment == null) {
        continue;
      }

      final Offset startPoint = previousLineSegment.endPoint.coordinates;
      final List<Offset> controlPoints = <Offset>[
        startPoint,
        clickedElement.controlPoint1.coordinates,
        clickedElement.controlPoint2.coordinates,
        clickedElement.endPoint.coordinates,
      ];
      final double t = MPNumericAux.closestBezierT(
        controlPoints: controlPoints,
        point: canvasCoordinates,
      );
      final double distanceSquared =
          (MPNumericAux.deCasteljau(controlPoints, t) - canvasCoordinates)
              .distanceSquared;

      if (distanceSquared < closestDistanceSquared) {
        closestLineSegment = clickedElement;
        closestStartPoint = startPoint;
        closestT = t;
        closestDistanceSquared = distanceSquared;
      }
    }

    if (closestLineSegment == null) {
      return false;
    }

    th2FileEditController.moveScaleRotateElementController.startBezierCurveDrag(
      lineSegmentMPID: closestLineSegment.mpID,
      t: closestT,
      startPoint: closestStartPoint,
    );
    setClickedElementAtSingleLineEditPointerDown(closestLineSegment);

    return true;
  }

  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    if (_isLSizeOrientationEdit || _isDraggingArrow) {
      _lSizeOrientationDragUpdate(event.localPosition);

      return;
    }

    if (_dragShouldMoveBezierCurve) {
      _dragShouldMoveBezierCurve = false;
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.movingBezierCurve,
      );
    } else if (_dragShouldMovePoints) {
      _dragShouldMovePoints = false;

      switch (selectionController
          .getCurrentSelectedEndControlPointPointType()) {
        case MPSelectedEndControlPointPointType.controlPoint:
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.movingSingleControlPoint,
          );
        case MPSelectedEndControlPointPointType.endPoint:
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.movingEndControlPoints,
          );
        default:
          throw StateError(
            'Error: Unknown MPSelectedEndControlPointPointType at MPTH2FileEditStateEditSingleLine.onPrimaryButtonDragUpdate().',
          );
      }
    } else {
      selectionController.setSelectionWindowScreenEndCoordinates(
        event.localPosition,
      );
      setCursor();
    }
  }

  @override
  void onPrimaryButtonPointerCancel(PointerCancelEvent event) {
    if (_isDraggingArrow) {
      _finishLSizeOrientationDrag();
    }
  }

  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    if (_isLSizeOrientationEdit || _isDraggingArrow) {
      _lSizeOrientationDragUpdate(event.localPosition);
      _saveLSizeOrientation();
      _finishLSizeOrientationDrag();

      return;
    }

    final List<THLineSegment> endpointsInsideSelectionWindow =
        getEndPointsInsideSelectionWindow(event.localPosition);
    final bool isToggle = MPInteractionAux.isSelectionToggleModifierPressed();

    selectionController.clearSelectionWindow();

    if (isToggle) {
      if (endpointsInsideSelectionWindow.isNotEmpty) {
        selectionController.addSelectedEndPoints(
          endpointsInsideSelectionWindow,
        );
      }
    } else {
      if (endpointsInsideSelectionWindow.isEmpty) {
        selectionController.clearSelectedLineSegments();
      } else {
        selectionController.setSelectedEndPoints(
          endpointsInsideSelectionWindow,
        );
      }
    }

    setClickedElementAtSingleLineEditPointerDown(null);
    selectionController.updateSelectableEndAndControlPoints();
    th2FileEditController.triggerEditLineRedraw();
  }

  List<THLineSegment> getEndPointsInsideSelectionWindow(
    Offset screenCoordinatesEndSelectionWindow,
  ) {
    final Offset startSelectionWindow =
        selectionController.dragStartCanvasCoordinates;
    final Offset endSelectionWindow = th2FileEditController
        .offsetScreenToCanvas(screenCoordinatesEndSelectionWindow);
    final Rect selectionWindow = MPNumericAux.orderedRectFromLTRB(
      left: startSelectionWindow.dx,
      top: startSelectionWindow.dy,
      right: endSelectionWindow.dx,
      bottom: endSelectionWindow.dy,
    );
    final List<THLineSegment> lineSegmentsInsideSelectionWindow =
        selectionController.selectableEndPointsInsideWindow(selectionWindow);

    return lineSegmentsInsideSelectionWindow;
  }

  @override
  void onChangeCommandOptionTypeEdited({
    required THCommandOptionType? previousOptionType,
    required THCommandOptionType? newOptionType,
  }) {
    _saveLSizeOrientation();
    _clearLSizeOrientationDrag();

    _isLSizeOrientationEdit = _isLSizeOrientation(newOptionType);

    _lSizeOrientationInitialization();
    setCursor();
    updateStatusBarMessage();
  }

  void _lSizeOrientationInitialization() {
    /// So that values of another line point are never shown.
    elementEditController.setLinePointLSizeAndOrientation(
      orientation: null,
      lSize: null,
    );

    if (!_isLSizeOrientationEdit) {
      return;
    }

    final Iterable<MPSelectedEndControlPoint> selectedEndPoints =
        selectionController.selectedEndControlPoints.values;

    if (selectedEndPoints.length != 1) {
      _isLSizeOrientationEdit = false;
      return;
    }

    final THLineSegment lineSegment =
        selectedEndPoints.first.originalLineSegmentClone;
    final double? pointLSize =
        MPCommandOptionAux.getLSize(lineSegment) ??
        ((elementEditController.currentOptionTypeBeingEdited ==
                THCommandOptionType.lSize)
            ? mpSlopeLinePointDefaultLSize
            : null);
    final double pointOrientation =
        MPCommandOptionAux.getOrientation(lineSegment) ??
        MPNumericAux.segmentNormalFromTH2File(lineSegment.mpID, th2File);

    elementEditController.setLinePointLSizeAndOrientation(
      lSize: pointLSize,
      orientation: pointOrientation,
    );
  }

  bool _isLSizeOrientation(THCommandOptionType? optionType) {
    return (optionType == THCommandOptionType.orientation) ||
        (optionType == THCommandOptionType.lSize);
  }

  void _clearLSizeOrientationDrag() {
    _lSizeOrientationDragStartState = null;
    _lastLSizeOrientationDragUpdateResult = null;
  }

  /// Ends a drag of the arrow, which then shows the values of the line point.
  void _finishLSizeOrientationDrag() {
    _clearLSizeOrientationDrag();
    _lSizeOrientationInitialization();
    setCursor();
    updateStatusBarMessage();
  }

  void _saveLSizeOrientation() {
    if ((_lSizeOrientationDragStartState == null) ||
        (_lastLSizeOrientationDragUpdateResult == null)) {
      return;
    }

    final Map<int, MPSelectedEndControlPoint> selectedEndPoints =
        selectionController.selectedEndControlPoints;

    if (selectedEndPoints.length != 1) {
      throw StateError(
        'Error: selectedEndPoints length is different from 1 at MPTH2FileEditStateEditSingleLine._setOrientationLSizeFromLocalPosition().',
      );
    }

    final MPSelectedEndControlPoint mpSelectedEndControlPoint =
        selectedEndPoints.values.first;

    if ((mpSelectedEndControlPoint.type !=
            MPEndControlPointType.endPointBezierCurve) &&
        (mpSelectedEndControlPoint.type !=
            MPEndControlPointType.endPointStraight)) {
      throw StateError(
        'Error: selectedEndControlPoint type is different from endPointBezierCurve and endPointStraight at MPTH2FileEditStateEditSingleLine._setOrientationLSizeFromLocalPosition().',
      );
    }

    final MPLSizeOrientationDragUpdateResult result =
        _lastLSizeOrientationDragUpdateResult!;

    /// Cleared first, as setting the options may change the state.
    _clearLSizeOrientationDrag();
    elementEditController.applySetLinePointOrientationLSize(
      lSize: result.lSize,
      orientation: result.orientation,
    );
  }

  void _lSizeOrientationDragStart(Offset mouseScreen) {
    final MPLSizeOrientationInfo? arrow = _arrowAt(mouseScreen);

    if (arrow == null) {
      _lSizeOrientationDragStartState = null;

      return;
    }

    _selectOnlyLinePointOfArrow(arrow);

    final Iterable<MPSelectedEndControlPoint> selectedEndPoints =
        selectionController.selectedEndControlPoints.values;

    if (selectedEndPoints.length != 1) {
      return;
    }

    final THLineSegment lineSegment =
        selectedEndPoints.first.originalLineSegmentClone;
    final double? pointLSize = MPCommandOptionAux.getLSize(lineSegment);
    final double? pointOrientation = MPCommandOptionAux.getOrientation(
      lineSegment,
    );

    _lSizeOrientationDragStartState =
        MPLSizeOrientationAux.startLinePointLSizeOrientationDrag(
          pointCanvas: lineSegment.endPoint.coordinates,
          mouseScreen: mouseScreen,
          initialLSize: pointLSize,
          initialOrientation: pointOrientation,
          th2FileEditController: th2FileEditController,
          lineSegmentMPID: lineSegment.mpID,
        );
    setCursor();
  }

  void _lSizeOrientationDragUpdate(Offset clickScreenCoordinates) {
    if ((_lSizeOrientationDragStartState == null)) {
      return;
    }

    final Map<int, MPSelectedEndControlPoint> selectedEndPoints =
        selectionController.selectedEndControlPoints;

    if (selectedEndPoints.length != 1) {
      throw StateError(
        'Error: selectedEndPoints length is different from 1 at MPTH2FileEditStateEditSingleLine._setOrientationLSizeFromLocalPosition().',
      );
    }

    final MPSelectedEndControlPoint mpSelectedEndControlPoint =
        selectedEndPoints.values.first;

    if ((mpSelectedEndControlPoint.type !=
            MPEndControlPointType.endPointBezierCurve) &&
        (mpSelectedEndControlPoint.type !=
            MPEndControlPointType.endPointStraight)) {
      throw StateError(
        'Error: selectedEndControlPoint type is different from endPointBezierCurve and endPointStraight at MPTH2FileEditStateEditSingleLine._setOrientationLSizeFromLocalPosition().',
      );
    }

    _lastLSizeOrientationDragUpdateResult =
        MPLSizeOrientationAux.updateLinePointLSizeOrientationDrag(
          drag: _lSizeOrientationDragStartState!,
          pointCanvas: mpSelectedEndControlPoint
              .originalLineSegmentClone
              .endPoint
              .coordinates,
          mouseScreen: clickScreenCoordinates,
          th2FileEditController: th2FileEditController,
        );

    final double orientation =
        _lastLSizeOrientationDragUpdateResult!.orientation ??
        _lSizeOrientationDragStartState!.originalOrientation;

    elementEditController.setLinePointLSizeAndOrientation(
      orientation: orientation,
      lSize: _lastLSizeOrientationDragUpdateResult!.lSize,
    );

    updateStatusBarMessage();
  }

  /// The arrow that a press at [screenCoordinates] would drag. While the
  /// `l-size` or the `orientation` is edited in its option window, only the one
  /// of the selected line point.
  MPLSizeOrientationInfo? _arrowAt(Offset screenCoordinates) {
    return MPLSizeOrientationAux.linePointArrowAt(
      screenCoordinates: screenCoordinates,
      onlySelected: _isLSizeOrientationEdit,
      th2FileEditController: th2FileEditController,
    );
  }

  /// Pressing the arrow of a line point selects it, as pressing the point does.
  void _selectOnlyLinePointOfArrow(MPLSizeOrientationInfo arrow) {
    final int? selectedArrowMPID = MPLSizeOrientationAux.selectedLinePointArrow(
      th2FileEditController,
    )?.lineSegmentMPID;

    if (selectedArrowMPID == arrow.lineSegmentMPID) {
      return;
    }

    selectionController.setSelectedEndPoints(<THLineSegment>[
      th2File.lineSegmentByMPID(arrow.lineSegmentMPID),
    ]);
    selectionController.updateSelectableEndAndControlPoints();
    th2FileEditController.triggerEditLineRedraw();
  }

  @override
  MPTH2FileEditStateType get type => MPTH2FileEditStateType.editSingleLine;
}
