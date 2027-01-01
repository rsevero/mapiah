// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:mapiah/src/painters/helpers/mp_base_layers_recording_aux.dart';
import 'package:mapiah/src/auxiliary/mp_command_changed_elements_aux.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/auxiliary/mp_canvas_mouse_cursor.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_canvas_reveal_aux.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/src/auxiliary/th2_canvas_text_step.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_apply_session.dart';
import 'package:mapiah/src/auxiliary/th2_text_element_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_identity_matcher.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_endings_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/mp_undo_step.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_default_options_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_undo_redo_controller.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_area_line_creation_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_copy_paste_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_freehand_line_creation_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_move_scale_rotate_element_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_overlay_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_search_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_split_merge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_state_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_user_interaction_controller.dart';
import 'package:mapiah/src/controllers/th2_file_hide_element_controller.dart';
import 'package:mapiah/src/controllers/th2_file_operation_gate.dart';
import 'package:mapiah/src/controllers/th2_file_properties_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th2_text_edit_owner.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/types/mp_global_key_widget_type.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/controllers/types/th2_canvas_reveal_request.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/parts/types/th_length_unit_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/exceptions/th2_unsupported_line_ending_exception.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_problem.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mapiah/src/widgets/mp_detached_line_simplification_widget.dart';
import 'package:mapiah/src/widgets/mp_interactive_line_simplification_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_element_edit_aux.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'th2_file_edit_controller.g.dart';

/// What an undo or a redo changes, and the line being edited before it, if
/// any, with copies of its line segments and the types of its selected end and
/// control points by the MPID of their line segments.
typedef _TH2HistoryChange = ({
  Set<int> changedMPIDs,
  int? editedLineMPID,
  List<THLineSegment> lineSegments,
  Map<int, MPEndControlPointType> endControlPointTypes,
});

/// The states in which something is being dragged: an undo or a redo selects
/// nothing then, as the drag would go on with the new selection.
const Set<MPTH2FileEditStateType> _draggingStates = <MPTH2FileEditStateType>{
  MPTH2FileEditStateType.movingBezierCurve,
  MPTH2FileEditStateType.movingElements,
  MPTH2FileEditStateType.movingEndControlPoints,
  MPTH2FileEditStateType.movingSingleControlPoint,
};

class TH2FileEditController = TH2FileEditControllerBase
    with _$TH2FileEditController;

abstract class TH2FileEditControllerBase
    with Store
    implements TH2TextEditOwner {
  bool _disposed = false;

  /// Whether this controller was created by [createForDetachedParse].
  bool _isDetachedParse = false;

  /// Admits one gated operation at a time (mode switches, Discard, Save,
  /// Save As, canvas history in text mode and image insertion).
  late final TH2FileOperationGate _operationGate = TH2FileOperationGate(
    isOwnerDisposed: () => _disposed,
  );

  /// Whether a gated operation is running. Observable.
  bool get isOperationBusy => _operationGate.isBusy;

  @override
  bool get isDisposed => _disposed;

  /// The operation-owned text buffer lock.
  final Observable<bool> _isBufferLocked = Observable<bool>(
    false,
    name: 'TH2FileEditController.isBufferLocked',
  );

  /// Depth of [runAuthorizedMutation] calls in progress.
  int _authorizedMutationDepth = 0;

  @readonly
  TH2EditMode _editMode = TH2EditMode.canvas;

  /// The text editor of text mode: created on the first entry, reused by
  /// later entries and disposed in [dispose].
  @readonly
  TH2TextEditController? _textEditController;

  /// The last rejected text and its diagnostics, for the "can't apply"
  /// banner. Cleared by _Keep editing_ and by any session end or
  /// replacement.
  @readonly
  TH2TextApplyRejection? _textApplyRejection;

  /// A reveal requested before the canvas was laid out. A newer request
  /// replaces it.
  TH2CanvasRevealRequest? _pendingReveal;

  late final MPDefaultOptionsController defaultOptionsController;
  late final TH2FilePropertiesController propertiesController;
  late final TH2FileEditAreaLineCreationController areaLineCreationController;
  late final TH2FileEditFreehandLineCreationController
  freehandLineCreationController;
  late final TH2FileHideElementController hideElementController;
  late final MPUndoRedoController undoRedoController;
  late final MPVisualController visualController;
  late final TH2FileEditCopyPasteController copyPasteController;
  late final TH2FileEditElementEditController elementEditController;
  late final TH2FileEditMoveScaleRotateElementController
  moveScaleRotateElementController;
  late final TH2FileEditSplitMergeController splitMergeController;
  late final TH2FileEditOptionEditController optionEditController;
  late final TH2FileEditOverlayWindowController overlayWindowController;
  late final TH2FileEditSearchController searchController;
  late final TH2FileEditSelectionController selectionController;
  late final TH2FileEditSnapController snapController;
  late final TH2FileEditStateController stateController;
  late final TH2FileEditUserInteractionController userInteractionController;

  final List<ReactionDisposer> _disposers = [];

  /// 'screen' is related to actual pixels on the screen.
  /// 'canvas' is the virtual canvas used to draw.
  /// 'data' is the actual data to be drawn.
  /// 'canvas' and 'data' are on the same scale. They are both scaled and
  /// translated to be shown on the screen.

  @readonly
  Size _screenSize = Size.zero;

  @readonly
  Size _canvasSize = Size.zero;

  @readonly
  double _canvasScale = 1.0;

  double devicePixelRatio = 1.0;

  @computed
  String get canvasScaleAsPercentageText =>
      MPNumericAux.roundScaleAsTextPercentage(_canvasScale);

  @readonly
  Offset _canvasTranslation = Offset.zero;

  /// The finger distance ratio of the previous update of the current
  /// trackpad two-finger gesture. Plain state: nothing is drawn from it.
  double _trackpadPreviousScale = 1.0;

  /// Whether the current trackpad two-finger gesture has started zooming.
  bool _isTrackpadZooming = false;

  /// The finger distance ratio of the previous update of the current
  /// trackpad two-finger gesture, zoom started or not. Plain state: nothing
  /// is drawn from it.
  double _trackpadPreviousRawScale = 1.0;

  /// Whether [_mousePosition] is where the mouse pointer hovers over the
  /// canvas: false before the first hover and after the pointer leaves it.
  /// Plain state: nothing is drawn from it.
  bool _isMousePositionOnCanvas = false;

  bool get isMousePositionOnCanvas => _isMousePositionOnCanvas;

  /// Whether the mouse pointer left the canvas after hovering over it: false
  /// before the first hover, when where the pointer is isn't known yet.
  /// Plain state: nothing is drawn from it.
  bool _isMousePositionOutsideCanvas = false;

  bool get isMousePositionOutsideCanvas => _isMousePositionOutsideCanvas;

  /// Whether the mouse pointer will be worked out again after this frame.
  /// Plain state: nothing is drawn from it.
  bool _isCursorRefreshScheduled = false;

  @readonly
  Rect _canvasBoundingBox = Rect.zero;

  @readonly
  Rect _screenBoundingBox = Rect.zero;

  @readonly
  bool _isLoading = false;

  @readonly
  int _structureRevision = 0;

  /// Advances on every executed command, undo and redo included, so on every
  /// change of the model, unlike [structureRevision], which follows only the
  /// changes the element tree shows. Cheaper to watch than the redraw
  /// triggers, which change on every frame of a drag.
  @readonly
  int _modelRevision = 0;

  @readonly
  bool _isFileLoaded = false;

  @readonly
  bool _isBroken = false;

  /// Whether [enterTextModeIfOpenedWithWarnings] already ran for this load.
  bool _isOpenedWithWarningsChecked = false;

  /// Always replaced by a new unmodifiable list, never mutated in place.
  @readonly
  List<TH2FileProblem> _problems = const <TH2FileProblem>[];

  /// Whether a raw session's fix was installed as a new baseline (a broken
  /// file's first valid apply) and not saved yet.
  @readonly
  bool _hasUnsavedBaseline = false;

  /// Advances with every executed, undone or redone command and every save,
  /// for [autosaveChangeKey]. A plain int: advancing it triggers nothing.
  int _autosaveModelRevision = 0;

  /// Whether this controller keeps [diskLineMap], the map of the file's text
  /// as it is on disk: only while the IDE bridge controller exists, which
  /// `main` creates before any file loads when Mapiah is started with
  /// `--ide_bridge`. Without it, loads and saves do no extra work. See
  /// `docs/plans/2026-12-10-ide-bridge.md`.
  bool get keepsDiskLineMaps =>
      mpLocator.mpIDEBridgeControllerIfCreated != null;

  /// The map of the file's text as it is on disk, when
  /// [keepsDiskLineMaps]: the parser's map after a load, replaced by the
  /// writer's map after each save. `null` before the first load, for a
  /// broken file and for a file whose text can't have a line map. While the
  /// file has unsaved changes, it still describes the text on disk: its
  /// MPIDs of elements removed since then name nothing.
  TH2TextLineMap? _diskLineMap;

  TH2TextLineMap? get diskLineMap => _diskLineMap;

  /// Advances every time Mapiah writes the file, after the bookkeeping of
  /// the save.
  @readonly
  int _diskTextRevision = 0;

  /// For a new file, the path Save As suggests instead of `untitled.th2`:
  /// its name, in its folder when that folder exists. Set by auto save
  /// recovery for a `.th2` file whose original was deleted, which comes back
  /// as a new file. Ignored once the file has a name.
  String? saveAsSuggestedPath;

  /// The bytes a broken load parsed, for a Save As collision to restore the
  /// file with; `null` for a valid file.
  Uint8List? _brokenSourceBytes;

  /// The unexpected exception thrown by the last [load], if any. A failed
  /// load is only retried by replacing this controller (Reload).
  @readonly
  Object? _loadError;

  Future<TH2FileEditControllerCreateResult>? _loadFuture;

  @readonly
  late TH2File _th2File;

  late final int _th2FileMPID;

  @override
  int get th2FileMPID => _th2FileMPID;

  /// Whether the drawing's own history has a step to undo.
  @readonly
  bool _hasUndoStep = false;

  @readonly
  bool _hasRedoStep = false;

  /// Whether there is something to undo: a step of the drawing, or the rename
  /// of its file.
  bool get hasUndo => _hasUndoStep || _isFileRenameNext(redo: false);

  bool get hasRedo => _hasRedoStep || _isFileRenameNext(redo: true);

  bool _isFileRenameNext({required bool redo}) =>
      mpLocator.thProjectController.nextFileRenameOf(filename, redo: redo) !=
      null;

  /// Where the undo history is: the drawing's, and the one of the text in
  /// text mode.
  MPFileUndoPosition get undoPosition {
    final TH2TextEditController? session = _openTextSession;

    return MPFileUndoPosition(
      drawingState: undoRedoController.currentState,
      undoStep: session?.lastUndoStep,
      redoStep: session?.nextRedoStep ?? undoRedoController.nextRedo?.toState,
    );
  }

  /// Whether the drawing, or its text in text mode, has a step of its own to
  /// undo, or to [redo], besides the rename of the file.
  bool hasOwnStep({required bool redo}) {
    final TH2TextEditController? session = _openTextSession;

    return (redo ? _hasRedoStep : _hasUndoStep) ||
        ((session != null) && (redo ? session.canRedo : session.canUndo));
  }

  /// Whether the drawing isn't at the saved point of its undo history.
  @readonly
  bool _hasUnsavedSteps = false;

  @readonly
  String _undoStepDescription = '';

  @readonly
  String _redoStepDescription = '';

  /// What undo does now, for its button.
  String get undoDescription => _isFileRenameNext(redo: false)
      ? MPShortcut.undo.tooltip(
          mpLocator.appLocalizations.th2FileEditPageUndo(
            mpLocator.appLocalizations.mpCommandDescriptionRenameFile,
          ),
        )
      : _undoStepDescription;

  String get redoDescription => _isFileRenameNext(redo: true)
      ? MPShortcut.redo.tooltip(
          mpLocator.appLocalizations.th2FileEditPageRedo(
            mpLocator.appLocalizations.mpCommandDescriptionRenameFile,
          ),
        )
      : _redoStepDescription;

  @readonly
  String _currentScrapName = '';

  @readonly
  Offset? _movingMousePosition;

  @readonly
  bool _isAddElementMode = false;

  @readonly
  bool _isEditLineMode = false;

  @readonly
  bool _enableNodeEditButton = false;

  @readonly
  bool _isSelectMode = false;

  @readonly
  bool _enableSelectButton = false;

  @readonly
  bool _isZoomButtonsHovered = false;

  @readonly
  bool _isAddElementButtonsHovered = false;

  @readonly
  MouseCursor _canvasCursor = SystemMouseCursors.basic;

  /// The recording of the base layers that the canvas and the zoom loupe
  /// share.
  late final MPBaseLayersRecordingAux baseLayersRecordingAux =
      MPBaseLayersRecordingAux(
        th2FileEditController: this as TH2FileEditController,
      );

  /// Shows [_canvasCursor] over the drawing area.
  final MPCanvasMouseCursor canvasMouseCursor = MPCanvasMouseCursor();

  @computed
  MPButtonType get activeAddElementButton {
    switch (stateController.state) {
      case MPTH2FileEditStateAddPoint _:
        return MPButtonType.addPoint;
      case MPTH2FileEditStateAddLine _:
        return MPButtonType.addLine;
      case MPTH2FileEditStateAddArea _:
        return MPButtonType.addArea;
      case MPTH2FileEditStateAddFreehandLine _:
        return MPButtonType.addFreehandLine;
      default:
        return MPButtonType.addElement;
    }
  }

  @readonly
  int _currentDecimalPositions = mpDefaultDecimalPositions;

  @readonly
  double _currentSnapOnCanvasDistanceSquaredLimit =
      mpDefaultSnapOnScreenDistance * mpDefaultSnapOnScreenDistance;

  @readonly
  double _currentSnapGridCellSize =
      mpDefaultSnapOnScreenDistance * mpSnapGridCellSizeFactor;

  @readonly
  int _activeScrapID = 0;

  @readonly
  bool _hasMultipleScraps = false;

  @readonly
  double _lineThicknessOnCanvas = mpLocator.mpSettingsController
      .getDoubleWithDefault(MPSettingID.TH2Edit_LineThickness);

  @readonly
  double _controlLineThicknessOnCanvas =
      mpLocator.mpSettingsController.getDoubleWithDefault(
        MPSettingID.TH2Edit_LineThickness,
      ) *
      mpControlLineThicknessFactor;

  @readonly
  double _xviLineThicknessOnCanvas = mpXVILineThickness;

  @readonly
  double _lineDirectionTickLengthOnCanvas = mpLineDirectionTickLength;

  @readonly
  double _pointRadiusOnCanvas = mpLocator.mpSettingsController
      .getDoubleWithDefault(MPSettingID.TH2Edit_PointRadius);

  @readonly
  double _selectionToleranceOnCanvas = mpLocator.mpSettingsController
      .getDoubleWithDefault(MPSettingID.TH2Edit_SelectionTolerance);

  @readonly
  double _selectionToleranceSquaredOnCanvas =
      (mpLocator.mpSettingsController.getDoubleWithDefault(
        MPSettingID.TH2Edit_SelectionTolerance,
      ) *
      mpLocator.mpSettingsController.getDoubleWithDefault(
        MPSettingID.TH2Edit_SelectionTolerance,
      ));

  @readonly
  bool _canvasScaleTranslationUndefined = true;

  /// A zoom requested before the canvas was laid out. Only layout reads it,
  /// so it is not observable.
  MPZoomToFitType? _pendingZoomToFitType;

  @readonly
  Paint _selectionWindowFillPaint = mpSelectionWindowFillPaint;

  @readonly
  Paint _selectionWindowBorderPaint = mpSelectionWindowBorderPaint;

  @computed
  Paint get selectionWindowBorderPaintComplete =>
      Paint.from(_selectionWindowBorderPaint)
        ..strokeWidth = mpSelectionWindowBorderPaintStrokeWidth / _canvasScale;

  @readonly
  double _selectionWindowBorderPaintDashInterval =
      mpSelectionWindowBorderPaintDashInterval;

  @computed
  double get selectionWindowBorderPaintDashIntervalOnCanvas =>
      _selectionWindowBorderPaintDashInterval / _canvasScale;

  @readonly
  double _selectionHandleSizeOnCanvas = mpSelectionHandleSize;

  @readonly
  double _selectionHandleDistanceOnCanvas = mpSelectionHandleDistance;

  @readonly
  double _selectionHandleLineThicknessOnCanvas = mpSelectionHandleLineThickness;

  @readonly
  bool _showImages = true;

  @computed
  Paint get selectionHandlePaint =>
      Paint.from(mpSelectionHandleFillPaint)
        ..strokeWidth = _selectionHandleLineThicknessOnCanvas;

  @computed
  bool get showAddLine =>
      (areaLineCreationController.newLine != null) ||
      (areaLineCreationController.lineStartScreenPosition != null);

  @computed
  bool get showAddFreehandLine => freehandLineCreationController.isCapturing;

  @computed
  bool get showEditLineSegment => _isEditLineMode;

  @computed
  bool get showMultipleElementsClickedHighlight =>
      selectionController.multipleElementsClickedHighlightedMPID != null;

  @computed
  bool get showMultipleEndControlPointsClickedHighlight =>
      selectionController
          .multipleEndControlPointsClickedHighlightedChoice
          .type !=
      MPMultipleEndControlPointsClickedType.none;

  @computed
  bool get showRemoveButton {
    final MPTH2FileEditState state = stateController.state;
    final bool isManagementOverlayOpen =
        overlayWindowController.showChangeImageOverlayWindow;

    return !isManagementOverlayOpen &&
        ((state is MPTH2FileEditStateSelectEmptySelection) ||
            (state is MPTH2FileEditStateSelectNonEmptySelection));
  }

  @computed
  bool get showScrapScale {
    return !_isLoading && scrapHasScaleOption;
  }

  @computed
  bool get showSelectedElements =>
      selectionController.mpSelectedElementsLogical.isNotEmpty &&
      !_isEditLineMode;

  @computed
  bool get showSelectionHandles => showSelectedElements && _isSelectMode;

  @computed
  bool get showSelectionWindow =>
      selectionController.selectionWindowCanvasRect.value != Rect.zero;

  @computed
  bool get showUndoRedoButtons {
    final MPTH2FileEditStateType stateType = stateController.state.type;

    return _isAddElementMode ||
        _isSelectMode ||
        _isEditLineMode ||
        MPTH2FileEditState.isImageOperationType(stateType);
  }

  @computed
  bool get showSnapButton =>
      !overlayWindowController.showChangeImageOverlayWindow;

  @computed
  bool get enableRemoveButton =>
      selectionController.mpSelectedElementsLogical.isNotEmpty;

  @computed
  bool get isInEditSingleLineState =>
      stateController.state is MPTH2FileEditStateEditSingleLine;

  @computed
  bool get isInSelectNonEmptySelectionState =>
      stateController.state is MPTH2FileEditStateSelectNonEmptySelection;

  @computed
  bool get isInElementRotateState =>
      stateController.state is MPTH2FileEditStateElementRotate;

  @computed
  bool get isInSelectEmptySelectionState =>
      stateController.state is MPTH2FileEditStateSelectEmptySelection;

  @computed
  bool get isInAddElementState =>
      (stateController.state is MPTH2FileEditStateAddArea) ||
      (stateController.state is MPTH2FileEditStateAddLine) ||
      (stateController.state is MPTH2FileEditStateAddPoint);

  @computed
  bool get hasSelectedEndPoints =>
      selectionController.selectedEndControlPoints.isNotEmpty;

  bool get hasMultipleSelectedEndPoints =>
      selectionController.selectedEndControlPoints.length > 1;

  bool get hasSelectedNonStartEndPoints {
    if (selectionController.selectedEndControlPoints.isEmpty) {
      return false;
    }

    final Iterable<MPSelectedEndControlPoint> selectedEndControlPoints =
        selectionController.selectedEndControlPoints.values;
    final THLine line = _th2File.lineByMPID(
      selectedEndControlPoints.first.originalLineSegmentClone.parentMPID,
    );
    final Map<int, int> positionsByMPID = line
        .getLineSegmentPositionsByLineSegmentMPID(_th2File);

    for (final MPSelectedEndControlPoint selectedEndControlPoint
        in selectedEndControlPoints) {
      if ((selectedEndControlPoint.type ==
              MPEndControlPointType.controlPoint1) ||
          (selectedEndControlPoint.type ==
              MPEndControlPointType.controlPoint2)) {
        continue;
      }

      final THLineSegment lineSegment =
          selectedEndControlPoint.originalLineSegmentClone;
      final int? lineSegmentPosition = positionsByMPID[lineSegment.mpID];

      if ((lineSegmentPosition != null) && (lineSegmentPosition > 0)) {
        return true;
      }
    }

    return false;
  }

  @computed
  bool get areAllEndPointsSelected {
    final int selectableCount =
        selectionController.selectableEndControlPoints.length;

    if (selectableCount == 0) {
      return false;
    }

    return selectionController.selectedEndControlPoints.length ==
        selectableCount;
  }

  @computed
  bool get isSingleLineSelected => selectionController.isSingleLineSelected();

  @computed
  bool get hasSelectedLines => selectionController
      .mpSelectedElementsLogical
      .values
      .any((MPSelectedElement e) => e is MPSelectedLine);

  @computed
  bool get hasAtLeastTwoSelectedLines {
    int lineCount = 0;

    for (final MPSelectedElement element
        in selectionController.mpSelectedElementsLogical.values) {
      if (element is MPSelectedLine) {
        lineCount++;
        if (lineCount >= 2) {
          return true;
        }
      }
    }

    return false;
  }

  @computed
  bool get canMergeAreas {
    final Set<int> areaMPIDs = {};

    for (final MPSelectedElement element
        in selectionController.mpSelectedElementsLogical.values) {
      if (element is MPSelectedArea) {
        areaMPIDs.add(element.mpID);
      } else if (element is MPSelectedLine) {
        final int? areaMPID = _th2File.getAreaMPIDByLineMPID(element.mpID);

        if (areaMPID != null) {
          areaMPIDs.add(areaMPID);
        }
      }
    }

    if (areaMPIDs.length > 1) {
      return true;
    }

    int totalBorderCount = 0;

    for (final int areaMPID in areaMPIDs) {
      final THArea area = _th2File.areaByMPID(areaMPID);

      totalBorderCount += area.getLineMPIDs(_th2File).length;
      if (totalBorderCount >= 2) {
        return true;
      }
    }

    return false;
  }

  @computed
  bool get areAllElementsSelected {
    if (_activeScrapID <= 0) {
      return false;
    }

    final THScrap scrap = _th2File.scrapByMPID(_activeScrapID);
    int selectableCount = 0;

    for (final int elementMPID in scrap.childrenMPIDs) {
      final THElement element = _th2File.elementByMPID(elementMPID);

      if ((element is THPoint) || (element is THLine)) {
        selectableCount++;
      }
    }

    if (selectableCount == 0) {
      return false;
    }

    return selectionController.mpSelectedElementsLogical.length ==
        selectableCount;
  }

  @computed
  bool get hasClipboardContent =>
      mpLocator.mpGeneralController.hasClipboardContent;

  @computed
  bool get enableSaveButton =>
      !_isBroken &&
      (_hasUnsavedSteps || _hasUnsavedBaseline) &&
      !_th2File.isNewFile;

  /// Whether the model or the text buffer has changes that closing the file
  /// would lose, in named and new files alike. A broken file counts only
  /// through its text session: its undo stack can only hold a Properties
  /// encoding change, which can't be saved and which the text fix drops.
  @computed
  bool get hasUnsavedChanges =>
      (!_isBroken && (_hasUnsavedSteps || _hasUnsavedBaseline)) ||
      (_textEditController?.isDirty ?? false);

  /// Whether Save can run: unsaved changes in a file that has a name. Not
  /// built on [hasUnsavedChanges], which also counts new files.
  @override
  @computed
  bool get canSave =>
      enableSaveButton ||
      ((_textEditController?.isDirty ?? false) && !_th2File.isNewFile);

  @readonly
  String _statusBarMessage = '';

  @computed
  bool get scrapHasScaleOption {
    if (_activeScrapID <= 0) {
      return false;
    }

    final THScrap scrap = _th2File.scrapByMPID(_activeScrapID);

    return scrap.hasOption(THCommandOptionType.scrapScale);
  }

  @computed
  THLengthUnitType get scrapLengthUnitType {
    if (scrapHasScaleOption) {
      final THScrap scrap = _th2File.scrapByMPID(_activeScrapID);

      return (scrap.getOption(
        THCommandOptionType.scrapScale,
      ) as THScrapScaleCommandOption).unitPart.unit;
    } else {
      return THLengthUnitType.meter;
    }
  }

  @computed
  double get scrapLengthUnitsPerPoint {
    if (scrapHasScaleOption) {
      final THScrap scrap = _th2File.scrapByMPID(_activeScrapID);

      return (scrap.getOption(
        THCommandOptionType.scrapScale,
      ) as THScrapScaleCommandOption).lengthUnitsPerPoint;
    } else {
      return 1.0;
    }
  }

  @computed
  double get scrapLengthUnitsOnGraphicalScale {
    double scrapLengthUnitsOnScreen =
        scrapLengthUnitsPerPointOnScreen *
        mpDesiredGraphicalScaleScreenPointLength;

    scrapLengthUnitsOnScreen = MPNumericAux.roundNumber(
      scrapLengthUnitsOnScreen,
    );

    return scrapLengthUnitsOnScreen;
  }

  @computed
  double get scrapLengthUnitsPerPointOnScreen {
    return scrapLengthUnitsPerPoint / _canvasScale;
  }

  @readonly
  int _redrawTriggerSelectedElementsListChanged = mpMinimumInt;

  @readonly
  int _redrawTriggerSelectedElements = mpMinimumInt;

  @readonly
  int _redrawTriggerNonSelectedElements = mpMinimumInt;

  @readonly
  int _redrawTriggerAllElements = mpMinimumInt;

  /// Like [redrawTriggerAllElements], but not bumped by a pan: a canvas
  /// move that keeps the zoom changes where the elements are drawn, not how
  /// they look. Widgets whose drawing `THElementsPainter` reuses on pans
  /// (its `reuseRecording`) observe it instead, so a pan doesn't rebuild
  /// their painters.
  @readonly
  int _redrawTriggerAllElementsExceptPan = mpMinimumInt;

  /// The canvas scale of the last [_changedCanvasTransform], to tell a pan
  /// from a zoom.
  double _lastTransformCanvasScale = 0.0;

  /// Changes on every canvas move or zoom. A `THElementsPainter` with
  /// `reuseRecording` repaints with it, since a pan doesn't rebuild it.
  final ValueNotifier<int> canvasTransformNotifier = ValueNotifier<int>(0);

  @readonly
  int _redrawTriggerImages = mpMinimumInt;

  @readonly
  int _redrawTriggerNewLine = mpMinimumInt;

  @readonly
  int _redrawTriggerFreehandLine = mpMinimumInt;

  @readonly
  int _redrawTriggerEditLine = mpMinimumInt;

  @readonly
  int _redrawTriggerOptionsList = mpMinimumInt;

  @readonly
  int _redrawSnapTargetsWindow = mpMinimumInt;

  @readonly
  Offset _mousePosition = Offset.zero;

  /// The pointer's last position over the drawing area, in screen
  /// coordinates, also while a button is pressed, or null before the
  /// pointer first comes over it. Unlike [_mousePosition], it follows drags
  /// and keeps its value when the pointer leaves the drawing area.
  @readonly
  Offset? _loupeFocus;

  /// The zoom loupe's place while its grip is dragged, or null when it
  /// isn't: the setting is saved only when the drag ends.
  @readonly
  Rect? _loupeDragRect;

  /// Where the zoom loupe centers its view, in screen coordinates: the
  /// pointer's last position over the drawing area, or the middle of the
  /// drawing area before the pointer first comes over it.
  @computed
  Offset get loupeViewFocus => _loupeFocus ?? _screenSize.center(Offset.zero);

  /// Whether the zoom loupe shows: its setting is on, the drawing is in
  /// canvas mode and the drawing area is big enough. Where the pointer is
  /// doesn't matter: the loupe shows as soon as the drawing does.
  @computed
  bool get showLoupe {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.getTrigger(MPSettingID.TH2Edit_ShowLoupe);

    return settingsController.showLoupe &&
        (_editMode == TH2EditMode.canvas) &&
        !_isBroken &&
        MPLoupeAux.isScreenBigEnough(_screenSize);
  }

  /// Turns the zoom loupe setting on or off.
  void toggleShowLoupeSetting() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.setBool(
      MPSettingID.TH2Edit_ShowLoupe,
      !settingsController.showLoupe,
    );
  }

  /// Turns all snapping on or off, in every file. The snap targets chosen in
  /// each file stay as they are.
  void toggleEnableSnapSetting() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.setBool(
      MPSettingID.TH2Edit_EnableSnap,
      !settingsController.isSnapEnabled,
    );
  }

  /// Turns on or off the setting that shows direction ticks on non-selected
  /// lines, and redraws every open drawing, as the setting is app-wide.
  void toggleShowDirectionTicksOnNonSelectedLinesSetting() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;
    final bool current = settingsController.getBoolWithDefault(
      MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
    );

    settingsController.setBool(
      MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
      !current,
    );
    mpLocator.mpGeneralController.triggerAllOpenTH2FilesRedraw();
  }

  /// The zoom loupe's place, in screen coordinates: where it's being dragged
  /// to, or where the user left it, or its default place.
  @computed
  Rect get loupeRect {
    final Rect? dragRect = _loupeDragRect;

    if (dragRect != null) {
      return dragRect;
    }

    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.getTrigger(MPSettingID.Internal_LoupePosition);

    return MPLoupeAux.clampRect(
      MPLoupeAux.rect(
        _screenSize,
        fraction: settingsController.loupePositionFraction,
      ),
      _screenSize,
    );
  }

  @readonly
  double _canvasCenterX = 0.0;
  @readonly
  double _canvasCenterY = 0.0;

  double _dataWidth = 0.0;
  double _dataHeight = 0.0;

  final FocusNode th2FileFocusNode = FocusNode();
  final ValueNotifier<bool> isInteractiveLineSimplificationDialogOpen =
      ValueNotifier<bool>(false);

  final List<String> errorMessages = <String>[];

  /// This is a factory constructor that creates a new instance of
  /// TH2FileEditController with an empty TH2File.
  ///
  /// The files are read from and written to [fileSystem], which defaults to
  /// `mpLocator.mpFileSystem`.
  static TH2FileEditController create(
    String filename, {
    Uint8List? fileBytes,
    MPFileSystem? fileSystem,
  }) {
    final TH2FileEditController th2FileEditController =
        TH2FileEditController._create(fileSystem: fileSystem);
    final TH2File th2File = TH2File();

    th2File.filename = filename;
    th2File.fileBytes = fileBytes;
    th2FileEditController._basicInitialization(th2File);

    return th2FileEditController;
  }

  /// This is a factory constructor that creates a new instance of
  /// TH2FileEditController with an newly created TH2File. See [create] for
  /// [fileSystem].
  static TH2FileEditController createFromNewTH2File(
    TH2File th2File, {
    MPFileSystem? fileSystem,
  }) {
    final TH2FileEditController th2FileEditController =
        TH2FileEditController._create(fileSystem: fileSystem);

    th2FileEditController._basicInitialization(th2File);

    /// Its model refresh bumps the structure revision once.
    th2FileEditController._finalFilePreparations(th2File);

    return th2FileEditController;
  }

  /// Creates an unregistered controller for a detached parse of the text of
  /// the file [filename], whose `TH2File` has [th2FileMPID] and
  /// [lineEnding].
  ///
  /// It is never registered, never gets a tab, and never runs
  /// [_finalFilePreparations] or [_initializeReactions]: it shares the real
  /// file's filename, so the dirty-mirroring reaction would add or remove the
  /// real file's path in `THProjectController.dirtyFilePaths`.
  static TH2FileEditController createForDetachedParse({
    required String filename,
    required int th2FileMPID,
    required String lineEnding,
  }) {
    final TH2FileEditController th2FileEditController =
        TH2FileEditController._create();
    final TH2File th2File = TH2File.withMPID(th2FileMPID)
      ..filename = filename
      ..lineEnding = lineEnding;

    th2FileEditController._basicInitialization(th2File);
    th2FileEditController._isDetachedParse = true;

    return th2FileEditController;
  }

  TH2FileEditControllerBase._create({MPFileSystem? fileSystem})
    : _fileSystemOverride = fileSystem;

  /// The file system passed to the constructor, or null.
  final MPFileSystem? _fileSystemOverride;

  /// The files this controller reads and writes: those passed to the
  /// constructor, or `mpLocator.mpFileSystem`.
  MPFileSystem get fileSystem => _fileSystemOverride ?? mpLocator.mpFileSystem;

  void _basicInitialization(TH2File file) {
    _th2File = file;
    defaultOptionsController = MPDefaultOptionsController()..loadFromSettings();
    propertiesController = TH2FilePropertiesController(
      this as TH2FileEditController,
    );
    areaLineCreationController = TH2FileEditAreaLineCreationController(
      this as TH2FileEditController,
    );
    freehandLineCreationController = TH2FileEditFreehandLineCreationController(
      this as TH2FileEditController,
    );
    hideElementController = TH2FileHideElementController(
      this as TH2FileEditController,
    );
    copyPasteController = TH2FileEditCopyPasteController(
      this as TH2FileEditController,
    );
    elementEditController = TH2FileEditElementEditController(
      this as TH2FileEditController,
    );
    moveScaleRotateElementController =
        TH2FileEditMoveScaleRotateElementController(
          this as TH2FileEditController,
        );
    splitMergeController = TH2FileEditSplitMergeController(
      this as TH2FileEditController,
    );
    optionEditController = TH2FileEditOptionEditController(
      this as TH2FileEditController,
    );
    overlayWindowController = TH2FileEditOverlayWindowController(
      this as TH2FileEditController,
    );
    searchController = TH2FileEditSearchController(
      this as TH2FileEditController,
    );
    selectionController = TH2FileEditSelectionController(
      this as TH2FileEditController,
    );
    snapController = TH2FileEditSnapController(this as TH2FileEditController);
    undoRedoController = MPUndoRedoController(this as TH2FileEditController);
    visualController = MPVisualController(this as TH2FileEditController);
    userInteractionController = TH2FileEditUserInteractionController(
      this as TH2FileEditController,
    );
    stateController = TH2FileEditStateController(this as TH2FileEditController);
    _th2FileMPID = _th2File.mpID;
  }

  @action
  void _preParseInitialize() {
    _isLoading = true;
    errorMessages.clear();
  }

  /// Returns the controller's single shared file-load operation.
  ///
  /// A failed load stays cached, so calling this again never parses again.
  Future<TH2FileEditControllerCreateResult> load() {
    final Future<TH2FileEditControllerCreateResult>? existingLoad = _loadFuture;

    if (existingLoad != null) {
      return existingLoad;
    }

    final Future<TH2FileEditControllerCreateResult> newLoad =
        _loadOnceRecordingErrors();

    _loadFuture = newLoad;

    return newLoad;
  }

  /// Runs [_loadOnce], recording an unexpected exception in [loadError]
  /// before rethrowing it.
  Future<TH2FileEditControllerCreateResult> _loadOnceRecordingErrors() async {
    try {
      return await _loadOnce();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Failed to load TH2 file ${_th2File.filename}',
        error: error,
        stackTrace: stackTrace,
      );
      _commitLoadError(error);
      rethrow;
    }
  }

  /// Parses and initializes this controller once.
  Future<TH2FileEditControllerCreateResult> _loadOnce() async {
    _preParseInitialize();

    Uint8List? fileBytes = _th2File.fileBytes;

    /// A read failure is met again by the parser, which records it as a
    /// broken load.
    if (fileBytes == null) {
      try {
        fileBytes = await fileSystem.readAsBytes(_th2File.filename);
      } catch (_) {
        fileBytes = null;
      }
    }

    /// The read awaited, so the registry may hold another controller for
    /// the filename by now (an overlapping Reload) or none (a closed
    /// project): the parse goes into this one.
    final TH2FileParser parser = TH2FileParser();
    final (_, isSuccessful, errors) = await parser.parse(
      _th2File.filename,
      fileBytes: fileBytes,
      targetController: this as TH2FileEditController,
      fileSystem: fileSystem,
    );

    /// The XVI files load in background isolates. Waiting for them here
    /// keeps the UI responsive and lets the first view, such as the initial
    /// zoom to fit, include them.
    await loadXVIFiles();

    return _commitLoadResult(
      parsedFile: _th2File,
      isSuccessful: isSuccessful,
      errors: errors,
      parsedProblems: parser.problems,
      sourceBytes: fileBytes,
      diskLineMap: _parserDiskLineMap(
        parser: parser,
        isValid: isSuccessful && parser.problems.isEmpty,
      ),
    );
  }

  /// The parser's map of the text it read, when [keepsDiskLineMaps] and the
  /// file is valid; otherwise `null`.
  TH2TextLineMap? _parserDiskLineMap({
    required TH2FileParser parser,
    required bool isValid,
  }) {
    if (!keepsDiskLineMaps || !isValid) {
      return null;
    }

    return TH2TextLineMap.fromParserStartLines(
      lineStarts: parser.lineStarts,
      lineCount: parser.parsedLineCount,
      th2File: _th2File,
    );
  }

  /// Commits a finished parse as one observable transition, bumping the
  /// structure revision last. A disposed controller commits nothing.
  @action
  TH2FileEditControllerCreateResult _commitLoadResult({
    required TH2File parsedFile,
    required bool isSuccessful,
    required List<String> errors,
    required List<TH2FileProblem> parsedProblems,
    Uint8List? sourceBytes,
    TH2TextLineMap? diskLineMap,
  }) {
    final List<TH2FileProblem> loadedProblems =
        List<TH2FileProblem>.unmodifiable(parsedProblems);
    final bool loadedIsBroken = loadedProblems.isNotEmpty || !isSuccessful;
    final TH2FileEditControllerCreateResult result =
        TH2FileEditControllerCreateResult(
          isSuccessful && !loadedIsBroken,
          errors,
          loadedProblems,
        );

    if (_disposed) {
      return result;
    }

    _problems = loadedProblems;
    _isBroken = loadedIsBroken;
    _brokenSourceBytes = loadedIsBroken ? sourceBytes : null;
    _diskLineMap = loadedIsBroken ? null : diskLineMap;
    _finalFilePreparations(parsedFile);
    _isFileLoaded = true;

    if (!isSuccessful) {
      errorMessages.addAll(errors);
    }

    bumpStructureRevision();

    return result;
  }

  /// Records an unexpected load exception. A disposed controller records
  /// nothing.
  @action
  void _commitLoadError(Object error) {
    if (_disposed) {
      return;
    }

    _loadError = error;
    _isLoading = false;
  }

  void _finalFilePreparations(TH2File parsedFile) {
    _initializeReactions();

    if (!_isBroken) {
      syncControllersWithModel(initialSetup: true);
    }

    setFilename(_th2File.filename);
    _isLoading = false;
  }

  /// Brings the sub-controllers in line with the whole model: the only place
  /// that does so, after a load ([initialSetup]) and after every file
  /// contents replacement (apply, undo and redo of a text edit).
  @action
  void syncControllersWithModel({required bool initialSetup}) {
    /// 1. Selection.
    selectionController.pruneToModel();
    selectionController.refreshSelectionFromModel();

    /// 2. Hidden.
    hideElementController.pruneToModel();

    /// 3. Active scrap.
    if (_th2File.tryElementByMPID(_activeScrapID) is! THScrap) {
      final List<int> scrapMPIDs = _th2File.scrapMPIDs;

      _activeScrapID = scrapMPIDs.isEmpty ? 0 : scrapMPIDs.first;
    }

    if (_activeScrapID != 0) {
      hideElementController.ensureScrapVisible(_activeScrapID);
    }

    selectionController.resetSelectableElements();
    selectionController.updateSelectableEndAndControlPoints();
    updateHasMultipleScraps();
    updateCurrentScrapName();

    /// 4. Snap targets. A load computes them once.
    if (initialSetup && _th2File.scrapMPIDs.isNotEmpty) {
      snapController.setSnapTargets(
        pointTarget: MPSnapPointTarget.point,
        linePointTarget: MPSnapLinePointTarget.linePoint,
        xviTargets: [MPSnapXVIFileTarget.shot],
      );
    } else {
      snapController.updateSnapTargets();
    }

    /// 5. Station caches: images may have been added, removed or replaced.
    if (!initialSetup) {
      userInteractionController
        ..markTherionStationPointNameCoordinateCacheDirty()
        ..markXVIStationPointNameCoordinateCacheDirty();
    }

    /// 6. Used types.
    if (initialSetup) {
      elementEditController.initializeUsedTypes();
    }

    /// 7.
    updateEnableSelectButton();
    triggerAllElementsRedraw();
    bumpStructureRevision();
  }

  @visibleForTesting
  void initializeReactionsForTesting() {
    _initializeReactions();
  }

  void _initializeReactions() {
    assert(
      !_isDetachedParse,
      'A detached parse controller must never install reactions.',
    );

    _disposers.add(
      autorun((_) {
        final double snapOnCanvasDistance =
            mpDefaultSnapOnScreenDistance / _canvasScale;

        _currentSnapOnCanvasDistanceSquaredLimit =
            snapOnCanvasDistance * snapOnCanvasDistance;
        _currentSnapGridCellSize =
            snapOnCanvasDistance * mpSnapGridCellSizeFactor;
        snapController.markSnapTargetsGridDirty();
      }),
    );

    _disposers.add(
      autorun((_) {
        final double magnitude = MPNumericAux.log10(_canvasScale);
        final int newDecimalPositions = magnitude.ceil() + 1;

        _currentDecimalPositions = newDecimalPositions < 0
            ? 0
            : newDecimalPositions;
      }),
    );

    _disposers.add(
      autorun((_) {
        _screenBoundingBox = MPNumericAux.orderedRectFromLTWH(
          top: 0,
          left: 0,
          width: _screenSize.width,
          height: _screenSize.height,
        );
      }),
    );

    _disposers.add(
      autorun((_) {
        final Offset topLeft = _canvasTranslation;
        final Offset bottomRight =
            topLeft + Offset(_canvasSize.width, _canvasSize.height);

        _canvasBoundingBox = MPNumericAux.orderedRectFromPoints(
          point1: topLeft,
          point2: bottomRight,
        );
      }),
    );

    _disposers.add(
      autorun((_) {
        final MPTH2FileEditState state = stateController.state;

        _isAddElementMode =
            ((state is MPTH2FileEditStateAddArea) ||
            (state is MPTH2FileEditStateAddFreehandLine) ||
            (state is MPTH2FileEditStateAddLine) ||
            (state is MPTH2FileEditStateAddPoint));
      }),
    );

    _disposers.add(
      autorun((_) {
        final MPTH2FileEditState state = stateController.state;

        _isEditLineMode =
            ((state is MPTH2FileEditStateEditSingleLine) ||
            (state is MPTH2FileEditStateMovingBezierCurve) ||
            (state is MPTH2FileEditStateMovingEndControlPoints) ||
            (state is MPTH2FileEditStateMovingSingleControlPoint));
      }),
    );

    _disposers.add(
      autorun((_) {
        _enableNodeEditButton =
            (selectionController.mpSelectedElementsLogical.length == 1) &&
            (selectionController.mpSelectedElementsLogical[selectionController
                    .mpSelectedElementsLogical
                    .keys
                    .first]
                is MPSelectedLine);
      }),
    );

    _disposers.add(
      autorun((_) {
        final MPTH2FileEditState state = stateController.state;

        _isSelectMode =
            ((state is MPTH2FileEditStateSelectEmptySelection) ||
            (state is MPTH2FileEditStateSelectNonEmptySelection) ||
            (state is MPTH2FileEditStateElementRotate) ||
            (state is MPTH2FileEditStateMovingElements));
      }),
    );

    _disposers.add(
      autorun((_) {
        _lineThicknessOnCanvas =
            mpLocator.mpSettingsController.getDoubleWithDefault(
              MPSettingID.TH2Edit_LineThickness,
            ) /
            (_canvasScale * devicePixelRatio);
        _lineDirectionTickLengthOnCanvas =
            mpLineDirectionTickLength / (_canvasScale * devicePixelRatio);
        _xviLineThicknessOnCanvas =
            mpXVILineThickness / (_canvasScale * devicePixelRatio);
      }),
    );

    _disposers.add(
      autorun((_) {
        _controlLineThicknessOnCanvas =
            _lineThicknessOnCanvas * mpControlLineThicknessFactor;
      }),
    );

    _disposers.add(
      autorun((_) {
        _pointRadiusOnCanvas =
            mpLocator.mpSettingsController.getDoubleWithDefault(
              MPSettingID.TH2Edit_PointRadius,
            ) /
            (_canvasScale * devicePixelRatio);
      }),
    );

    _disposers.add(
      autorun((_) {
        _selectionToleranceOnCanvas =
            mpLocator.mpSettingsController.getDoubleWithDefault(
              MPSettingID.TH2Edit_SelectionTolerance,
            ) /
            (_canvasScale * devicePixelRatio);
      }),
    );

    _disposers.add(
      autorun((_) {
        _selectionToleranceSquaredOnCanvas =
            (_selectionToleranceOnCanvas * _selectionToleranceOnCanvas);

        /// Also when only the setting changes, without a zoom.
        untracked(selectionController.warmSelectableElementsCanvasScaleChanged);
      }),
    );

    _disposers.add(
      autorun((_) {
        _selectionHandleSizeOnCanvas =
            mpSelectionHandleSize / (_canvasScale * devicePixelRatio);
      }),
    );

    _disposers.add(
      autorun((_) {
        _selectionHandleDistanceOnCanvas =
            mpSelectionHandleDistance / (_canvasScale * devicePixelRatio);
      }),
    );

    _disposers.add(
      autorun((_) {
        _selectionHandleLineThicknessOnCanvas =
            mpSelectionHandleLineThickness / (_canvasScale * devicePixelRatio);
      }),
    );

    /// What is under the mouse pointer may change without moving it.
    _disposers.add(
      reaction(
        (_) => (
          _redrawTriggerAllElements,
          _redrawTriggerSelectedElements,
          _redrawTriggerNonSelectedElements,
          _redrawTriggerSelectedElementsListChanged,
          _redrawTriggerEditLine,
        ),
        (_) => _scheduleCursorRefresh(),
      ),
    );

    /// The insertion anchor follows the selection: see
    /// TH2FileEditElementEditController.updateInsertionAnchorFromSelection.
    _disposers.add(
      reaction(
        (_) => selectionController.mpSelectedElementsLogical.keys.toList(),
        (List<int> selectedMPIDs) => elementEditController
            .updateInsertionAnchorFromSelection(selectedMPIDs),
      ),
    );

    _disposers.add(
      reaction((_) => canSave, (bool isDirty) {
        final THProjectController projectController =
            mpLocator.thProjectController;
        final String canonicalPath = THProjectPathResolver.canonicalize(
          p.absolute(_th2File.filename),
        );

        if (isDirty) {
          projectController.dirtyFilePaths.add(canonicalPath);
        } else {
          projectController.dirtyFilePaths.remove(canonicalPath);
        }
      }),
    );
  }

  void _disposeReactions() {
    for (final disposer in _disposers) {
      disposer();
    }
    _disposers.clear();
  }

  /// Runs [body] as a gated operation: returns `null` without running it
  /// while another gated operation runs or after disposal.
  Future<T?> runGatedOperation<T>(Future<T> Function() body) =>
      _operationGate.run<T>(body);

  /// Whether the text buffer is locked by a running operation. Observable.
  @override
  bool get isBufferLocked => _isBufferLocked.value;

  /// Takes the buffer lock. Taking it while held changes nothing.
  @override
  void acquireBufferLock() {
    if (_isBufferLocked.value) {
      return;
    }

    runInAction(() => _isBufferLocked.value = true);
  }

  /// Releases the buffer lock. Releasing it when not held changes nothing.
  @override
  void releaseBufferLock() {
    if (!_isBufferLocked.value) {
      return;
    }

    runInAction(() => _isBufferLocked.value = false);
  }

  /// Whether a command may change the model or the undo/redo stacks: always
  /// on the canvas, and in text mode only inside [runAuthorizedMutation].
  bool get isModelMutationAllowed =>
      (_editMode == TH2EditMode.canvas) || (_authorizedMutationDepth > 0);

  /// Runs the synchronous [body] with model mutations authorized. Never
  /// retain the authorization across an await.
  T runAuthorizedMutation<T>(T Function() body) {
    _authorizedMutationDepth++;

    try {
      return body();
    } finally {
      _authorizedMutationDepth--;
    }
  }

  @action
  void setShowImages(bool shouldShow) {
    _showImages = shouldShow;
  }

  @action
  void performSetZoomButtonsHovered(bool isHovered) {
    _isZoomButtonsHovered = isHovered;
  }

  @action
  void performSetAddElementButtonsHovered(bool isHovered) {
    _isAddElementButtonsHovered = isHovered;
  }

  @action
  void setCanvasCursor(MouseCursor cursor) {
    _canvasCursor = cursor;
    canvasMouseCursor.cursor = cursor;
  }

  @action
  void setStatusBarMessage(String message) {
    _statusBarMessage = message;
  }

  THScrap getActiveScrap() {
    return _th2File.scrapByMPID(_activeScrapID);
  }

  int getNextAvailableScrapID() {
    final List<int> scrapIDs = _th2File.scrapMPIDs.toList();
    final int currentIndex = scrapIDs.indexOf(_activeScrapID);

    if (currentIndex == -1 || scrapIDs.isEmpty) {
      throw Exception('Current active scrap ID not found in scrapIDs');
    }

    final int nextIndex = (currentIndex + 1) % scrapIDs.length;

    return scrapIDs[nextIndex];
  }

  bool isFromActiveScrap(THElement element) {
    return element.parentMPID == _activeScrapID;
  }

  bool isFromActiveScrapByParentMPID(int parentMPID) {
    return parentMPID == _activeScrapID;
  }

  /// Makes [scrapMPID] the active scrap and shows it: the active scrap is
  /// always visible.
  @action
  void setActiveScrap(int scrapMPID) {
    if (scrapMPID != 0) {
      hideElementController.ensureScrapVisible(scrapMPID);
    }

    if (scrapMPID == _activeScrapID) {
      return;
    }

    _activeScrapID = scrapMPID;
    elementEditController.setInsertionAnchor(null);
    updateCurrentScrapName();
    selectionController.resetSelectableElements();
    final bool stateChanged = stateController.setState(
      MPTH2FileEditStateType.selectEmptySelection,
    );

    if (!stateChanged) {
      selectionController.clearSelectedElements();
      selectionController.clearSelectedEndControlPoints();
      selectionController.clearSelectedLineSegments();
    }

    snapController.updateSnapTargets();
    updateEnableSelectButton();
  }

  void setActiveScrapByChildElement(THElement element) {
    THIsParentMixin parent = (element is THIsParentMixin)
        ? element as THIsParentMixin
        : element.parent(th2File: _th2File);

    while (parent is THElement) {
      if (parent is THScrap) {
        setActiveScrap(parent.mpID);
        return;
      }

      parent = (parent as THElement).parent(th2File: _th2File);
    }
  }

  void setActiveScrapForScrapRemoval(int removedScrapMPID) {
    if (_activeScrapID != removedScrapMPID) {
      return;
    }

    final List<THScrap> availableScraps = _th2File.getScraps().toList();

    if (availableScraps.length == 1) {
      setActiveScrap(0);
    } else {
      final int currentIndex = availableScraps.indexWhere(
        (s) => s.mpID == removedScrapMPID,
      );
      final int newIndex = (currentIndex < availableScraps.length - 1)
          ? currentIndex + 1
          : currentIndex - 1;

      setActiveScrap(availableScraps[newIndex].mpID);
    }
  }

  Map<int, String> availableScraps() {
    final Map<int, String> scraps = {};

    for (final int scrapMPID in _th2File.scrapMPIDs) {
      final THScrap scrap = _th2File.scrapByMPID(scrapMPID);

      scraps[scrapMPID] = scrap.thID;
    }

    return scraps;
  }

  @action
  void toggleToNextAvailableScrap() {
    final int nextAvailableScrapID = getNextAvailableScrapID();

    setActiveScrap(nextAvailableScrapID);
  }

  bool offsetsInSelectionTolerance(Offset offset1, Offset offset2) {
    final double dx = offset1.dx - offset2.dx;
    final double dy = offset1.dy - offset2.dy;

    return ((dx * dx) + (dy * dy)) < _selectionToleranceSquaredOnCanvas;
  }

  void updateScreenSize(Size newSize) {
    if (_screenSize == newSize) {
      return;
    }
    _updateScreenSize(newSize);
  }

  @action
  void _updateScreenSize(Size newSize) {
    _screenSize = newSize;
    _screenBoundingBox = MPNumericAux.orderedRectFromLTWH(
      top: 0,
      left: 0,
      width: _screenSize.width,
      height: _screenSize.height,
    );
    _canvasSize = newSize / _canvasScale;
    _calculateCanvasOffset();
    userInteractionController.markStationPointNameCoordinateCacheDirty();
  }

  Offset offsetScaleScreenToCanvas(Offset screenCoordinate) {
    return Offset(
      screenCoordinate.dx / _canvasScale,
      screenCoordinate.dy / (-_canvasScale),
    );
  }

  Offset offsetScaleCanvasToScreen(Offset canvasCoordinate) {
    return Offset(
      canvasCoordinate.dx * _canvasScale,
      canvasCoordinate.dy * (-_canvasScale),
    );
  }

  Offset offsetScreenToCanvas(Offset screenCoordinate) {
    // Apply the inverse of the translation
    final double canvasX =
        (screenCoordinate.dx / _canvasScale) - _canvasTranslation.dx;
    final double canvasY =
        _canvasTranslation.dy - (screenCoordinate.dy / _canvasScale);

    return Offset(canvasX, canvasY);
  }

  Offset offsetCanvasToScreen(Offset canvasCoordinate) {
    // Apply the translation and scaling
    final double screenX =
        (_canvasTranslation.dx + canvasCoordinate.dx) * _canvasScale;
    final double screenY =
        (_canvasTranslation.dy - canvasCoordinate.dy) * _canvasScale;

    return Offset(screenX, screenY);
  }

  double scaleScreenToCanvas(double screenValue) {
    return screenValue / _canvasScale;
  }

  double scaleCanvasToScreen(double canvasValue) {
    return canvasValue * _canvasScale;
  }

  @action
  void onAltClickSelectScrap(PointerUpEvent event) {
    final List<int> scrapMPIDs = _th2File.scrapMPIDs;

    if (scrapMPIDs.length < 2) {
      return;
    }

    for (final int scrapMPID in scrapMPIDs) {
      if (scrapMPID == _activeScrapID) {
        continue;
      }

      final THScrap scrap = _th2File.scrapByMPID(scrapMPID);
      final Rect scrapBoundingBox = MPInteractionAux.getScrapBackgroundRect(
        scrap: scrap,
        th2FileEditController: this as TH2FileEditController,
      );

      if (scrapBoundingBox.contains(
        offsetScreenToCanvas(event.localPosition),
      )) {
        setActiveScrap(scrapMPID);
        stateController.setState(MPTH2FileEditStateType.selectEmptySelection);

        return;
      }
    }
  }

  @action
  void onPointerMoveUpdateMoveCanvasMode(PointerMoveEvent event) {
    moveCanvasByScreenDelta(event.delta);
  }

  /// Moves the drawing by [delta] screen pixels, as dragging it would.
  @action
  void moveCanvasByScreenDelta(Offset delta) {
    if (delta == Offset.zero) {
      return;
    }

    _translateCanvasByScreenDelta(delta);
    _changedCanvasTransform();
  }

  void _translateCanvasByScreenDelta(Offset delta) {
    _canvasTranslation += (delta / _canvasScale);
    _setCanvasCenterFromCurrent();
  }

  /// Starts a trackpad two-finger gesture.
  void startTrackpadPanZoom() {
    _trackpadPreviousScale = 1.0;
    _trackpadPreviousRawScale = 1.0;
    _isTrackpadZooming = false;
  }

  /// Applies one update of a trackpad two-finger gesture: [panDelta] moves
  /// the drawing with the fingers, scaled by the `TH2Edit_TwoFingerDragSpeed`
  /// setting and, on Linux, by [mpLinuxTrackpadPanDeltaCorrection]; [scale], the ratio between the current
  /// and the initial finger distance, zooms once it has changed by more than
  /// [mpTrackpadPinchZoomStartThreshold]. The zoom is continuous.
  ///
  /// The zoom ignores the mouse pointer and the event's position, which on
  /// Linux is the last click's position. Without a selection, it zooms
  /// around the middle of the canvas. With a selection, it zooms around the
  /// middle of the selection wherever it is on the canvas, so the selection
  /// stays where it is.
  ///
  /// On Windows, the embedder's DirectManipulation pan includes the
  /// translation of its own zoom around the fingers, which applied here on
  /// top of this zoom moved its center far below and right of the canvas.
  /// So on Windows an update whose [scale] changed doesn't pan: only
  /// updates with a steady finger distance do.
  @action
  void updateTrackpadPanZoom({
    required Offset panDelta,
    required double scale,
  }) {
    bool changed = false;
    final bool isPanDeltaWithZoomTranslation =
        (defaultTargetPlatform == TargetPlatform.windows) &&
        (scale != _trackpadPreviousRawScale);

    _trackpadPreviousRawScale = scale;

    if ((panDelta != Offset.zero) && !isPanDeltaWithZoomTranslation) {
      _translateCanvasByScreenDelta(panDelta * _trackpadPanFactor);
      changed = true;
    }

    if (scale.isFinite && (scale > 0)) {
      if (!_isTrackpadZooming) {
        if (log(scale).abs() > mpTrackpadPinchZoomStartThreshold) {
          _isTrackpadZooming = true;
          _trackpadPreviousScale = scale;
        }
      } else {
        final double newScale = _canvasScale * scale / _trackpadPreviousScale;

        _trackpadPreviousScale = scale;

        if (newScale.isFinite && (newScale > 0) && (newScale != _canvasScale)) {
          if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
            final Offset selectionCenter = _getZoomToFitBoundingBox(
              zoomFitToType: MPZoomToFitType.selection,
            ).center;
            final Offset newCenter = _calculateCanvasCenterForZoom(
              zoomCenterScreen: offsetCanvasToScreen(selectionCenter),
              newScale: newScale,
            );

            _setCanvasCenter(newCenter);
          }

          /// Without a selection, the canvas center stays: the zoom is
          /// around the middle of the canvas.
          _canvasScale = newScale;
          changed = true;
        }
      }
    }

    if (changed) {
      _changedCanvasTransform();
    }
  }

  /// The multiplier of a trackpad two-finger drag: the
  /// `TH2Edit_TwoFingerDragSpeed` setting and, on Linux,
  /// [mpLinuxTrackpadPanDeltaCorrection].
  double get _trackpadPanFactor {
    final double speed = mpLocator.mpSettingsController.twoFingerDragSpeed;

    return (defaultTargetPlatform == TargetPlatform.linux)
        ? speed * mpLinuxTrackpadPanDeltaCorrection
        : speed;
  }

  /// Moves the drawing by a trackpad scroll event's [delta], the momentum
  /// after a two-finger flick, scaled as a two-finger drag is.
  void moveCanvasByTrackpadScrollDelta(Offset delta) {
    moveCanvasByScreenDelta(delta * _trackpadPanFactor);
  }

  /// Ends a trackpad two-finger gesture.
  void endTrackpadPanZoom() {
    _trackpadPreviousScale = 1.0;
    _trackpadPreviousRawScale = 1.0;
    _isTrackpadZooming = false;
  }

  /// How many of the changes of [redrawTriggerAllElementsExceptPan] are zooms,
  /// which keep the drawing itself as it is.
  int _zoomsCount = 0;

  int get zoomsCount => _zoomsCount;

  /// Redraws all elements. [isPan] is true for a canvas move that keeps the
  /// zoom: it leaves [redrawTriggerAllElementsExceptPan] as it is.
  @action
  void triggerAllElementsRedraw({bool isPan = false}) {
    selectionController
        .clearSelectedElementsBoundingBoxAndSelectionHandleCenters();
    _redrawTriggerAllElements++;
    if (!isPan) {
      _redrawTriggerAllElementsExceptPan++;
    }
  }

  @action
  void triggerSelectedElementsRedraw({bool setState = false}) {
    selectionController
        .clearSelectedElementsBoundingBoxAndSelectionHandleCenters();
    _redrawTriggerSelectedElements++;

    if (setState) {
      selectionController.setSelectionState();
    }
  }

  /// How many of the changes of [redrawTriggerSelectedElements] only moved all
  /// the selected elements by the same distance, or not at all.
  int _selectionMovesCount = 0;

  int get selectionMovesCount => _selectionMovesCount;

  /// Redraws the selected elements after all of them moved by the same
  /// distance: what was drawn of them is only moved.
  void triggerSelectedElementsMoveRedraw() {
    _selectionMovesCount++;
    triggerSelectedElementsRedraw();
  }

  @action
  void triggerNonSelectedElementsRedraw() {
    _redrawTriggerNonSelectedElements++;
  }

  @action
  void triggerSelectedListChanged() {
    selectionController
        .clearSelectedElementsBoundingBoxAndSelectionHandleCenters();
    _redrawTriggerSelectedElementsListChanged++;
  }

  @action
  void triggerNewLineRedraw() {
    _redrawTriggerNewLine++;
  }

  @action
  void triggerFreehandLineRedraw() {
    _redrawTriggerFreehandLine++;
  }

  @action
  void triggerEditLineRedraw() {
    _redrawTriggerEditLine++;
  }

  @action
  void triggerOptionsListRedraw() {
    _redrawTriggerOptionsList++;
  }

  @action
  void triggerImagesRedraw() {
    _redrawTriggerImages++;
  }

  /// Called when an XVI image's file finishes loading in the background:
  /// redraws the images and updates what was computed without the file, the
  /// snap targets and the XVI station names.
  void onXVIFileLoaded() {
    snapController.updateSnapTargets();
    userInteractionController.markXVIStationPointNameCoordinateCacheDirty();
    triggerImagesRedraw();
    triggerSnapTargetsWindowRedraw();
  }

  /// Loads the files of every XVI image of this file, in background isolates,
  /// and completes when all of them are loaded or failed to load.
  Future<void> loadXVIFiles() async {
    final TH2FileEditController th2FileEditController =
        this as TH2FileEditController;
    final List<Future<XVIFile?>> loads = [
      for (final MPRuntimeImageInsertConfigMixin image in _th2File.getImages())
        if (image.asXVIImage != null)
          image.asXVIImage!.loadXVIFile(th2FileEditController),
    ];

    await Future.wait(loads);
  }

  @action
  void triggerSnapTargetsWindowRedraw() {
    _redrawSnapTargetsWindow++;
  }

  void _setCanvasCenterFromCurrent() {
    mpLocator.mpLog.finer("Current center: $_canvasCenterX, $_canvasCenterY");
    _canvasCenterX =
        -(_canvasTranslation.dx - (_screenSize.width / 2.0 / _canvasScale));
    _canvasCenterY =
        _canvasTranslation.dy - (_screenSize.height / 2.0 / _canvasScale);
    mpLocator.mpLog.finer("New center: $_canvasCenterX, $_canvasCenterY");
  }

  @action
  void setCanvasScale(double newScale) {
    _canvasScale = newScale;

    _changedCanvasTransform();
  }

  @action
  void zoomIn({bool fineZoom = false, Offset? zoomCenter}) {
    final double newScale = MPNumericAux.calculateNextZoomLevel(
      scale: _canvasScale,
      factor: fineZoom ? mpFineZoomFactor : mpRegularZoomFactor,
      isIncrease: true,
    );

    if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
      _setCanvasCenterOnZoom(zoomToFitType: MPZoomToFitType.selection);
    } else if (zoomCenter != null) {
      final Offset newCenter = _calculateCanvasCenterForZoom(
        zoomCenterScreen: zoomCenter,
        newScale: newScale,
      );

      _setCanvasCenter(newCenter);
    }
    setCanvasScale(newScale);
  }

  @action
  void zoomOut({bool fineZoom = false, Offset? zoomCenter}) {
    final double newScale = MPNumericAux.calculateNextZoomLevel(
      scale: _canvasScale,
      factor: fineZoom ? mpFineZoomFactor : mpRegularZoomFactor,
      isIncrease: false,
    );

    if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
      _setCanvasCenterOnZoom(zoomToFitType: MPZoomToFitType.selection);
    } else if (zoomCenter != null) {
      final Offset newCenter = _calculateCanvasCenterForZoom(
        zoomCenterScreen: zoomCenter,
        newScale: newScale,
      );

      _setCanvasCenter(newCenter);
    }
    setCanvasScale(newScale);
  }

  @action
  void zoomOneToOne() {
    zoomToScale(1);
  }

  /// Sets the zoom to [scale] (1.0 is 100%), around the selection when there
  /// is one, else around the middle of the drawing area.
  @action
  void zoomToScale(double scale) {
    if (!scale.isFinite || (scale <= 0)) {
      return;
    }
    if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
      _setCanvasCenterOnZoom(zoomToFitType: MPZoomToFitType.selection);
    }
    setCanvasScale(scale);
  }

  @action
  void zoomToFit({required MPZoomToFitType zoomFitToType}) {
    if ((zoomFitToType == MPZoomToFitType.selection) &&
        selectionController.mpSelectedElementsLogical.isEmpty) {
      return;
    }

    final double screenWidth = _screenSize.width;
    final double screenHeight = _screenSize.height;

    _getFileDrawingSize(zoomToFitType: zoomFitToType);

    final double scaleWidth =
        (screenWidth * (1.0 - mpCanvasVisibleMargin)) / _dataWidth;
    final double scaleHeight =
        (screenHeight * (1.0 - mpCanvasVisibleMargin)) / _dataHeight;

    _setCanvasCenterOnZoom(zoomToFitType: zoomFitToType);
    setCanvasScale(
      MPNumericAux.roundScale(
        (scaleWidth < scaleHeight) ? scaleWidth : scaleHeight,
      ),
    );
  }

  @action
  void zoomToSelectionWindow(Rect selectionWindow) {
    final double screenWidth = _screenSize.width;
    final double screenHeight = _screenSize.height;

    if ((screenWidth <= 0) || (screenHeight <= 0)) {
      return;
    }

    final double selectionWidth =
        (selectionWindow.width < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : selectionWindow.width;
    final double selectionHeight =
        (selectionWindow.height < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : selectionWindow.height;
    final double scaleWidth =
        (screenWidth * (1.0 - mpCanvasVisibleMargin)) / selectionWidth;
    final double scaleHeight =
        (screenHeight * (1.0 - mpCanvasVisibleMargin)) / selectionHeight;
    final double targetScale = (scaleWidth < scaleHeight)
        ? scaleWidth
        : scaleHeight;

    if (!targetScale.isFinite || (targetScale <= 0)) {
      return;
    }

    _setCanvasCenter(selectionWindow.center);
    setCanvasScale(MPNumericAux.roundScale(targetScale));
  }

  void _changedCanvasTransform() {
    _canvasSize = _screenSize / _canvasScale;
    _calculateCanvasOffset();
    _canvasScaleTranslationUndefined = false;
    userInteractionController.markStationPointNameCoordinateCacheDirty();

    final bool isPan = (_canvasScale == _lastTransformCanvasScale);

    if (!isPan) {
      _zoomsCount++;
      selectionController.warmSelectableElementsCanvasScaleChanged();
    }

    selectionController
        .clearSelectedElementsBoundingBoxAndSelectionHandleCenters();

    _lastTransformCanvasScale = _canvasScale;
    triggerAllElementsRedraw(isPan: isPan);
    canvasTransformNotifier.value++;
  }

  /// The part of the canvas shown on the screen, in canvas coordinates.
  Rect get visibleCanvasArea => Rect.fromPoints(
    offsetScreenToCanvas(Offset.zero),
    offsetScreenToCanvas(Offset(_screenSize.width, _screenSize.height)),
  );

  /// Closes this file's tab. The reactions stay alive: the controller may be
  /// kept tab-less for the sidebar tree, and [dispose] disposes them when the
  /// controller is removed.
  void close() {
    overlayWindowController.clearOverlayWindows();
    visualController.patternCache.clear();
    mpLocator.mpGeneralController.removeFileTab(filename: _th2File.filename);
  }

  /// Zooms to [type] now if the canvas is laid out, otherwise on the canvas'
  /// first layout, instead of the default zoom to the whole file.
  void requestZoomToFit(MPZoomToFitType type) {
    final bool isLaidOut =
        !_screenSize.isEmpty && !_canvasScaleTranslationUndefined;

    if (isLaidOut) {
      zoomToFit(zoomFitToType: type);

      return;
    }

    _pendingZoomToFitType = type;
  }

  /// Returns and clears the zoom requested before the first layout.
  MPZoomToFitType? takePendingZoomToFitType() {
    final MPZoomToFitType? pendingType = _pendingZoomToFitType;

    _pendingZoomToFitType = null;

    return pendingType;
  }

  @action
  void bumpModelRevision() {
    _modelRevision++;
  }

  @action
  void bumpStructureRevision() {
    selectionController.pruneSelectedScraps();
    if (!_isLoading) _structureRevision++;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _disposeReactions();
    _textEditController?.dispose();
    isInteractiveLineSimplificationDialogOpen.dispose();
    if (th2FileFocusNode.context == null) {
      th2FileFocusNode.dispose();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        th2FileFocusNode.dispose();
      });
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  @action
  void _calculateCanvasOffset() {
    final double xOffset = (_canvasSize.width / 2.0) - _canvasCenterX;
    final double yOffset = (_canvasSize.height / 2.0) + _canvasCenterY;

    _canvasTranslation = Offset(xOffset, yOffset);
  }

  @action
  void moveCanvasVertically({required bool up}) {
    double delta = _canvasSize.height * mpCanvasMovementFactor;
    if (up) {
      delta = -delta;
    }
    _canvasCenterY += delta;
    _calculateCanvasOffset();
    _changedCanvasTransform();
  }

  @action
  void moveCanvasHorizontally({required bool left}) {
    double delta = _canvasSize.width * mpCanvasMovementFactor;
    if (!left) {
      delta = -delta;
    }
    _canvasCenterX += delta;
    _calculateCanvasOffset();
    _changedCanvasTransform();
  }

  /// Pans the view, keeping the zoom, so [canvasPoint] is at the middle of
  /// the drawing area.
  @action
  void centerCanvasOn(Offset canvasPoint) {
    _setCanvasCenter(canvasPoint);
    _changedCanvasTransform();
  }

  /// With a single line selected, pans the view to show its other end: when
  /// only one of its ends is visible, centers the other one; when neither is
  /// visible, centers its start; when both are visible, does nothing. Ends
  /// within [mpPanToOtherLineEndScreenMargin] of the screen edges don't count
  /// as visible. Does nothing when the selection isn't a single line.
  @action
  void performPanToOtherLineEnd() {
    if (!selectionController.isSingleLineSelected()) {
      return;
    }

    final THLine line = _th2File.lineByMPID(
      selectionController.mpSelectedElementsLogical.keys.first,
    );
    final List<THLineSegment> lineSegments = line.getLineSegments(_th2File);

    if (lineSegments.isEmpty) {
      return;
    }

    final Offset start = lineSegments.first.endPoint.coordinates;
    final Offset end = lineSegments.last.endPoint.coordinates;
    final Rect visibleArea = _panToOtherLineEndVisibleArea();
    final bool isStartVisible = visibleArea.contains(
      offsetCanvasToScreen(start),
    );
    final bool isEndVisible = visibleArea.contains(offsetCanvasToScreen(end));

    if (isStartVisible && isEndVisible) {
      return;
    }

    centerCanvasOn(isStartVisible ? end : start);
  }

  Rect _panToOtherLineEndVisibleArea() {
    final Rect screenArea = Offset.zero & _screenSize;
    final Rect visibleArea = screenArea.deflate(
      mpPanToOtherLineEndScreenMargin,
    );

    return visibleArea.isEmpty ? screenArea : visibleArea;
  }

  void _getFileDrawingSize({required MPZoomToFitType zoomToFitType}) {
    final Rect dataBoundingBox = _getZoomToFitBoundingBox(
      zoomFitToType: zoomToFitType,
    );

    _dataWidth = (dataBoundingBox.width < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : dataBoundingBox.width;

    _dataHeight = (dataBoundingBox.height < mpMinimumSizeForDrawing)
        ? mpMinimumSizeForDrawing
        : dataBoundingBox.height;
  }

  Rect _getZoomToFitBoundingBox({required MPZoomToFitType zoomFitToType}) {
    switch (zoomFitToType) {
      case MPZoomToFitType.file:
        return _th2File.getBoundingBox(this as TH2FileEditController)!;
      case MPZoomToFitType.scrap:
        return (_activeScrapID > 0)
            ? (_th2File.scrapByMPID(_activeScrapID))
                  .getBoundingBox(this as TH2FileEditController)!
            : _th2File.getBoundingBox(this as TH2FileEditController)!;
      case MPZoomToFitType.selection:
        return selectionController.getSelectedElementsBoundingBoxOnCanvas();
    }
  }

  void _setCanvasCenterOnZoom({required MPZoomToFitType zoomToFitType}) {
    final Rect dataBoundingBox = _getZoomToFitBoundingBox(
      zoomFitToType: zoomToFitType,
    );
    final Offset dataBoundingBoxCenter = dataBoundingBox.center;

    // mpLocator.mpLog.finer("Current center: $_canvasCenterX, $_canvasCenterY");
    _setCanvasCenter(dataBoundingBoxCenter);
    // mpLocator.mpLog.finer(
    //   "New center to center drawing in canvas: $_canvasCenterX, $_canvasCenterY",
    // );
  }

  void _setCanvasCenter(Offset center) {
    _canvasCenterX = center.dx;
    _canvasCenterY = center.dy;
  }

  /// Shows the canvas centered on [center], in canvas coordinates, at
  /// [scale], as another controller of the same file showed it before a
  /// reload. Before the first layout, the first layout keeps it instead of
  /// zooming to the whole file.
  @action
  void setCanvasView({required Offset center, required double scale}) {
    assert(scale > 0, 'A canvas scale must be positive.');

    _setCanvasCenter(center);
    setCanvasScale(scale);
  }

  Offset _calculateCanvasCenterForZoom({
    required Offset zoomCenterScreen,
    required double newScale,
  }) {
    final Offset zoomCenterCanvas = offsetScreenToCanvas(zoomCenterScreen);
    final double halfScreenWidthOnCanvas = _screenSize.width / (2.0 * newScale);
    final double halfScreenHeightOnCanvas =
        _screenSize.height / (2.0 * newScale);
    final double centerX =
        zoomCenterCanvas.dx +
        halfScreenWidthOnCanvas -
        (zoomCenterScreen.dx / newScale);
    final double centerY =
        zoomCenterCanvas.dy +
        (zoomCenterScreen.dy / newScale) -
        halfScreenHeightOnCanvas;

    return Offset(centerX, centerY);
  }

  void transformCanvas(Canvas canvas, {bool invert = true}) {
    /// Transformations are applied on the order they are defined.
    canvas.scale(_canvasScale);
    canvas.translate(_canvasTranslation.dx, _canvasTranslation.dy);
    if (invert) {
      canvas.scale(1, -1);
    }
  }

  /// The text session, when text mode has an open one.
  TH2TextEditController? get _openTextSession {
    final TH2TextEditController? session = _textEditController;

    if ((_editMode != TH2EditMode.text) ||
        (session == null) ||
        !session.isOpen) {
      return null;
    }

    return session;
  }

  /// The text shown in text mode, when it has one open.
  THTextEditorBuffer? get openTextBuffer => _openTextSession;

  /// The focus node a tab activation focuses: the text field while text
  /// mode has an open session, the canvas otherwise.
  FocusNode get activeFocusNode =>
      (_openTextSession?.textFieldFocusNode) ?? th2FileFocusNode;

  /// Whether the "can't apply" banner shows: while the buffer still equals
  /// the rejected text.
  @computed
  bool get showTextApplyRejection {
    final TH2TextApplyRejection? rejection = _textApplyRejection;
    final TH2TextEditController? session = _textEditController;

    return (rejection != null) &&
        (session != null) &&
        session.isOpen &&
        (session.content == rejection.content);
  }

  @override
  String get filename => _th2File.filename;

  @override
  String get defaultLineEnding => _th2File.lineEnding;

  /// The text controller's Save: logs failures, as the page's Save does.
  @override
  Future<void> save() async {
    try {
      await saveTH2File();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[TH2FileEditController] save failed for ${_th2File.filename}',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Switches between the canvas and text mode. A broken file opens a raw
  /// session on its disk text.
  Future<void> toggleEditMode() async {
    if (_editMode == TH2EditMode.canvas) {
      await enterTextMode();
    } else {
      await leaveTextMode();
    }
  }

  /// For UI callbacks: [toggleEditMode], unawaited, logging failures.
  void requestToggleEditMode() {
    _runLoggedUIOperation(toggleEditMode, 'toggle the edit mode');
  }

  /// For UI callbacks: [enterTextMode], unawaited, logging failures.
  void requestEnterTextMode() {
    _runLoggedUIOperation(enterTextMode, 'enter text mode');
  }

  /// For UI callbacks: [discardTextEdits], unawaited, logging failures.
  void requestDiscardTextEdits() {
    _runLoggedUIOperation(discardTextEdits, 'discard the text edits');
  }

  void _runLoggedUIOperation(
    Future<void> Function() operation,
    String description,
  ) {
    unawaited(
      operation().catchError((Object error, StackTrace stackTrace) {
        mpLocator.mpLog.e(
          'Failed to $description for ${_th2File.filename}',
          error: error,
          stackTrace: stackTrace,
        );
      }),
    );
  }

  /// Enters text mode, as a gated operation.
  Future<void> enterTextMode() async {
    await _operationGate.run<void>(_enterTextModeGated);
  }

  Future<void> _enterTextModeGated() async {
    /// A new file is never loaded: it has a model from its creation.
    if (_disposed ||
        (!_isFileLoaded && !_th2File.isNewFile) ||
        (_loadError != null) ||
        !mpLocator.mpGeneralController.hasOpenTab(_th2File.filename) ||
        (_editMode == TH2EditMode.text)) {
      return;
    }

    assert(
      !isInteractiveLineSimplificationDialogOpen.value,
      'Text mode entered while the line simplification dialog is open.',
    );

    if (_isBroken) {
      await _enterBrokenTextModeGated();

      return;
    }

    /// The text source check, before any state changes.
    try {
      serializeForTextMode();
    } on TH2UnsupportedLineEndingException catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Text mode refused for ${_th2File.filename}',
        error: error,
        stackTrace: stackTrace,
      );
      _showUserMessage(
        mpLocator.appLocalizations.th2TextUnsupportedLineEndingMessage,
      );

      return;
    }

    /// Leaves the canvas state as the tree does; finishing a line or area
    /// being drawn may run its normal canvas commands.
    if (!_isEditLineMode) {
      stateController.onButtonPressed(MPButtonType.select);
    }
    overlayWindowController.clearOverlayWindows();

    final String content;
    final TH2TextLineMap lineMap;

    try {
      (content, lineMap) = serializeForTextMode();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Text mode serialization failed for ${_th2File.filename}',
        error: error,
        stackTrace: stackTrace,
      );
      _showUserMessage(_textSessionFailureMessage(error));

      return;
    }

    final int? cursorLine = _entryCursorLine(lineMap);
    final TH2TextEditBaseline baseline;

    if (cursorLine == null) {
      baseline = TH2TextEditBaseline(content: content, lineMap: lineMap);
    } else {
      final _TH2TextPosition position = _TH2TextPosition.atFirstNonBlank(
        content,
        cursorLine,
      );

      baseline = TH2TextEditBaseline(
        content: content,
        lineMap: lineMap,
        cursorLine: position.line,
        cursorColumn: position.column,
        selection: TextRange.collapsed(position.offset),
        selectionRequestsFocus: true,
      );
    }

    _installTextSessionOnEntry(baseline);

    final List<TH2TextDiagnostic> warnings = TH2TextDiagnostic.warningsOf(
      _th2File,
      lineMap,
    );

    if (warnings.isNotEmpty) {
      _textEditController?.showDiagnostics(warnings, content: content);
    }

    _focusActiveNodeAfterFrame(TH2EditMode.text);
  }

  /// Opens a raw session: the broken file's text as it is on disk, with the
  /// problems of its validation marked.
  Future<void> _enterBrokenTextModeGated() async {
    final String source;

    try {
      source = await _readBrokenFileSource();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Text mode refused for the broken file ${_th2File.filename}',
        error: error,
        stackTrace: stackTrace,
      );

      if (!_isBrokenTextEntryStale()) {
        _showUserMessage(_brokenFileSourceFailureMessage(error));
      }

      return;
    }

    if (_isBrokenTextEntryStale()) {
      return;
    }

    if (TH2TextLineEndingsAux.loneCarriageReturnOffset(source) != null) {
      _showUserMessage(
        mpLocator.appLocalizations.th2TextUnsupportedLineEndingMessage,
      );

      return;
    }

    await beforeBrokenTextEntryValidationForTesting?.call();

    final TH2TextValidationCache cache = TH2TextValidationCache();
    final TH2TextValidationResult result = await cache.validate(
      source,
      filename: _th2File.filename,
      th2FileMPID: _th2File.mpID,
      lineEnding: _th2File.lineEnding,
    );

    if (_isBrokenTextEntryStale()) {
      return;
    }

    int cursorLine = 0;

    for (final TH2TextDiagnostic diagnostic in result.diagnostics) {
      final int? line = diagnostic.line;

      if (diagnostic.isError && (line != null)) {
        cursorLine = line;
        break;
      }
    }

    final _TH2TextPosition position = _TH2TextPosition.atFirstNonBlank(
      source,
      cursorLine,
    );

    _installTextSessionOnEntry(
      TH2TextEditBaseline(
        content: source,
        lineMap: TH2TextLineMap.unowned(
          lineCount: TH2TextLineEndingsAux.lineStartOffsets(source).length,
        ),
        validationCache: cache,
        cursorLine: position.line,
        cursorColumn: position.column,
        selection: TextRange.collapsed(position.offset),
        selectionRequestsFocus: true,
      ),
    );
    _textEditController?.showDiagnostics(result.diagnostics, content: source);
    _focusActiveNodeAfterFrame(TH2EditMode.text);
  }

  /// Whether a broken-file entry that awaited must stop: the controller was
  /// disposed, the tab closed, text mode already entered or the file is no
  /// longer broken.
  bool _isBrokenTextEntryStale() {
    return _disposed ||
        !mpLocator.mpGeneralController.hasOpenTab(_th2File.filename) ||
        (_editMode == TH2EditMode.text) ||
        !_isBroken;
  }

  /// The broken file's text as the load parsed it: its bytes, from
  /// [TH2File.fileBytes] or read from disk again, decoded as a load decodes
  /// them.
  ///
  /// Throws [TH2SourceDecodingException] when the bytes aren't valid in the
  /// file's encoding, and the read's exception when the file can't be read.
  Future<String> _readBrokenFileSource() async {
    final Uint8List bytes =
        _th2File.fileBytes ?? await fileSystem.readAsBytes(_th2File.filename);

    return TH2FileParser.decodeSourceBytes(bytes);
  }

  /// Read from disk only when the drawing has unsaved changes: otherwise the
  /// session's text is the saved one. A broken file's session starts with the
  /// text on disk.
  @override
  String savedTextFor(String sessionContent) {
    if (_isBroken ||
        _th2File.isNewFile ||
        (!_hasUnsavedSteps && !_hasUnsavedBaseline)) {
      return sessionContent;
    }

    try {
      return TH2FileParser.decodeSourceBytes(
        fileSystem.readAsBytesSync(_th2File.filename),
      );
    } on Object catch (error, stackTrace) {
      mpLocator.mpLog.w(
        "Can't read the saved text of ${_th2File.filename} to mark its "
        'changed lines',
        error: error,
        stackTrace: stackTrace,
      );

      return sessionContent;
    }
  }

  /// The message shown when a broken file's text can't be read.
  String _brokenFileSourceFailureMessage(Object error) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String basename = p.basename(_th2File.filename);

    if (error is TH2SourceDecodingException) {
      return error.isKnownEncoding
          ? appLocalizations.th2BrokenFileTextInvalidEncodingMessage(
              basename,
              error.encoding,
            )
          : appLocalizations.th2BrokenFileTextUnknownEncodingMessage(
              basename,
              error.encoding,
            );
    }

    return appLocalizations.th2BrokenFileTextUnreadableMessage(basename);
  }

  @action
  void _installTextSessionOnEntry(TH2TextEditBaseline baseline) {
    final TH2TextEditController textEditController =
        _textEditController ??
        TH2TextEditController(owner: this as TH2FileEditController);

    _textEditController = textEditController;
    _textApplyRejection = null;
    textEditController.installBaseline(baseline);
    textEditController.isPendingEntryReveal = true;
    _editMode = TH2EditMode.text;
  }

  /// The entry cursor line: the selected element nearest the top, or the
  /// edited line in _Line edit_ mode; with no selection, the active scrap's
  /// line; `null` when there is none either.
  int? _entryCursorLine(TH2TextLineMap lineMap) {
    final Map<int, MPSelectedEndControlPoint> selectedEndControlPoints =
        selectionController.selectedEndControlPoints;

    /// In _Line edit_ mode the selected line points, or the edited line
    /// when none is selected.
    final Set<int> mpIDs = _isEditLineMode
        ? <int>{
            for (final MPSelectedEndControlPoint endControlPoint
                in selectedEndControlPoints.values)
              endControlPoint.originalLineSegmentClone.mpID,
            if (selectedEndControlPoints.isEmpty &&
                selectionController.isSingleLineSelected())
              selectionController.getSelectedLine().mpID,
          }
        : <int>{
            ...selectionController.mpSelectedElementsLogical.keys,
            for (final MPSelectedEndControlPoint endControlPoint
                in selectedEndControlPoints.values)
              endControlPoint.originalLineSegmentClone.mpID,
            ...selectionController.selectedScrapMPIDs,
          };

    int? cursorLine;

    for (final int mpID in mpIDs) {
      final int? line = lineMap.firstOwnLineOf(mpID);

      if ((line != null) && ((cursorLine == null) || (line < cursorLine))) {
        cursorLine = line;
      }
    }

    /// With nothing selected, the active scrap's line: leaving text mode
    /// without moving the cursor then keeps that scrap active. Without a
    /// cursor position, the text field would put its caret at the end of the
    /// text when it takes the focus, and leaving would activate the last
    /// scrap.
    if ((cursorLine == null) && (_activeScrapID != 0)) {
      cursorLine = lineMap.firstOwnLineOf(_activeScrapID);
    }

    return cursorLine;
  }

  /// Leaves text mode, applying the buffer, as a gated operation.
  /// Enters text mode, once per load, when the loaded file has warnings and
  /// the TH2Edit_OpenFilesWithWarningsInTextMode setting is on, so that the
  /// warning markers show the lines Therion reads differently. Called when
  /// the file's tab shows it.
  Future<void> enterTextModeIfOpenedWithWarnings() async {
    if (_isOpenedWithWarningsChecked || !_isFileLoaded) {
      return;
    }

    _isOpenedWithWarningsChecked = true;

    if (_isBroken ||
        _th2File.isNewFile ||
        !mpLocator.mpSettingsController.getBoolWithDefault(
          MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
        ) ||
        TH2FileWarningAux.warningsOf(_th2File).isEmpty) {
      return;
    }

    await enterTextMode();
  }

  Future<void> leaveTextMode() async {
    await _operationGate.run<void>(_leaveTextModeGated);
  }

  Future<void> _leaveTextModeGated() async {
    final TH2TextEditController? session = _openTextSession;

    if (session == null) {
      return;
    }

    acquireBufferLock();

    try {
      /// An unchanged raw buffer of broken text returns to the broken-file
      /// body, with no apply and no banner.
      if (_isBroken && (session.content == session.initialContent)) {
        final int revision = session.sessionRevision;
        final TH2TextValidationResult validation = await session.validationCache
            .validate(
              session.initialContent,
              filename: _th2File.filename,
              th2FileMPID: _th2File.mpID,
              lineEnding: _th2File.lineEnding,
            );

        if (_disposed ||
            !session.isOpen ||
            (session.sessionRevision != revision)) {
          return;
        }

        if (!validation.isValid) {
          _returnToCanvas();
          _focusActiveNodeAfterFrame(TH2EditMode.canvas);

          return;
        }
      }

      final TH2TextApplyResult result = await applyTextContent(
        session.content,
        session: session,
        lockBufferOnAccept: true,
      );

      if (_disposed || !session.isOpen) {
        return;
      }

      final TH2TextLineMap lineMap;
      final int cursorLine;

      switch (result) {
        case TH2TextApplyRejected():
          _publishTextApplyRejection(session, result);

          return;
        case TH2TextApplyCancelled():
          return;
        case TH2TextApplyApplied():
          lineMap = result.lineMap;
          cursorLine = result.cursorLine;
        case TH2TextApplyUnchanged():
          lineMap = result.lineMap;
          cursorLine = result.cursorLine;
      }

      final TH2TextLocation location = TH2TextElementLocator.locate(
        line: cursorLine,
        lineMap: lineMap,
        th2File: _th2File,
      );

      _returnToCanvas();
      applyTextLocation(location);
      _revealSelectionAfterFrame();
      _focusActiveNodeAfterFrame(TH2EditMode.canvas);
    } finally {
      releaseBufferLock();
    }
  }

  /// Ends the session without an apply and returns to the canvas, as a
  /// gated operation. The model is untouched.
  @override
  Future<void> discardTextEdits() async {
    await _operationGate.run<void>(_discardTextEditsGated);
  }

  Future<void> _discardTextEditsGated() async {
    final TH2TextEditController? session = _openTextSession;

    if (session == null) {
      return;
    }

    acquireBufferLock();

    try {
      undoRedoController.dropUndoneText();
      _returnToCanvas();
      _focusActiveNodeAfterFrame(TH2EditMode.canvas);
    } finally {
      releaseBufferLock();
    }
  }

  /// Hides the "can't apply" banner and focuses the text field.
  @action
  void keepEditingAfterRejection() {
    _textApplyRejection = null;
    _openTextSession?.textFieldFocusNode.requestFocus();
  }

  /// Called for every closing tab: ends the session and returns to the
  /// canvas at once, even while a gated operation runs. Applies nothing.
  @action
  void onTabClosed() {
    final TH2TextEditController? session = _textEditController;

    if ((session != null) && session.isOpen) {
      session.endSession();
    }
    _textApplyRejection = null;
    undoRedoController.dropUndoneText();
    _editMode = TH2EditMode.canvas;
  }

  @action
  void _returnToCanvas() {
    _textEditController?.endSession();
    _textApplyRejection = null;
    _editMode = TH2EditMode.canvas;

    /// Text typed and undone can be redone on the canvas too.
    updateUndoRedoStatus();
  }

  @action
  void _publishTextApplyRejection(
    TH2TextEditController session,
    TH2TextApplyRejected rejected,
  ) {
    _textApplyRejection = TH2TextApplyRejection(
      content: rejected.content,
      diagnostics: rejected.diagnostics,
    );
    session.showDiagnostics(rejected.diagnostics, content: rejected.content);
  }

  /// Selects on the canvas what the text cursor named when leaving text
  /// mode. The cursor decides the active scrap, since only the active
  /// scrap's elements can be selected.
  @action
  void applyTextLocation(TH2TextLocation location) {
    /// Entry keeps _Line edit_ mode; any target but a line point leaves it
    /// first, as `Esc` does, so no line edit state outlives its line.
    if (_isEditLineMode && (location is! TH2TextLocationSelectLinePoint)) {
      stateController.setState(MPTH2FileEditStateType.selectEmptySelection);
    }

    switch (location) {
      case TH2TextLocationSelectElement():
        setActiveScrap(location.scrapMPID);
        selectionController.setSelectedElements(<THElement>[
          _th2File.elementByMPID(location.mpID),
        ], setState: true);
      case TH2TextLocationSelectLinePoint():
        setActiveScrap(location.scrapMPID);
        selectionController.setSelectedElements(<THElement>[
          _th2File.lineByMPID(location.lineMPID),
        ], setState: true);
        stateController.setState(MPTH2FileEditStateType.editSingleLine);

        for (final MPSelectableEndControlPoint endControlPoint
            in selectionController.getMPSelectableEndControlPoints()) {
          if ((endControlPoint.lineSegment.mpID == location.lineSegmentMPID) &&
              ((endControlPoint.type ==
                      MPEndControlPointType.endPointStraight) ||
                  (endControlPoint.type ==
                      MPEndControlPointType.endPointBezierCurve))) {
            selectionController.setSelectedEndControlPoint(endControlPoint);
            break;
          }
        }
        selectionController.updateSelectableEndAndControlPoints();
        triggerEditLineRedraw();
      case TH2TextLocationActivateScrap():
        setActiveScrap(location.scrapMPID);
        selectionController.setSelectedElements(
          const <THElement>[],
          setState: true,
        );
      case TH2TextLocationFileLevel():
        selectionController.setSelectedElements(
          const <THElement>[],
          setState: true,
        );
    }
  }

  /// Moves the view to show the selection: pans as little as needed, and
  /// zooms out only when the selection doesn't fit at the current scale.
  @action
  void revealSelection() {
    _reveal(const TH2CanvasRevealSelection());
  }

  /// Moves the view to show the scraps [scrapMPIDs], as [revealSelection]
  /// does for the selection.
  @action
  void revealScraps(Iterable<int> scrapMPIDs) {
    _reveal(TH2CanvasRevealScraps(scrapMPIDs.toList()));
  }

  /// Applies, once, a reveal requested before the canvas was laid out.
  @action
  void applyPendingReveal() {
    final TH2CanvasRevealRequest? pending = _pendingReveal;

    if ((pending == null) || !_isCanvasLaidOut) {
      return;
    }

    _pendingReveal = null;
    _reveal(pending);
  }

  bool get _isCanvasLaidOut =>
      !_screenSize.isEmpty && !_canvasScaleTranslationUndefined;

  void _reveal(TH2CanvasRevealRequest request) {
    if (!_isCanvasLaidOut) {
      _pendingReveal = request;

      return;
    }

    _pendingReveal = null;

    final Rect? target = switch (request) {
      TH2CanvasRevealSelection() => _selectionRevealRect(),
      TH2CanvasRevealScraps(:final List<int> scrapMPIDs) => _scrapsRevealRect(
        scrapMPIDs,
      ),
    };

    if (target == null) {
      return;
    }

    _revealCanvasRect(target);
  }

  void _revealCanvasRect(Rect target) {
    final Rect visible = Rect.fromPoints(
      offsetScreenToCanvas(Offset.zero),
      offsetScreenToCanvas(Offset(_screenSize.width, _screenSize.height)),
    );
    final MPCanvasRevealResult? result = MPCanvasRevealAux.reveal(
      visible: visible,
      target: target,
      scale: _canvasScale,
      screenSize: _screenSize,
    );

    if (result == null) {
      return;
    }

    _setCanvasCenter(result.center);

    if (result.scale == _canvasScale) {
      _changedCanvasTransform();
    } else {
      setCanvasScale(result.scale);
    }
  }

  /// The union of the bounding boxes of the scraps [scrapMPIDs] that still
  /// exist, or `null` when none has one.
  Rect? _scrapsRevealRect(List<int> scrapMPIDs) {
    Rect? union;

    for (final int scrapMPID in scrapMPIDs) {
      final THElement? element = _th2File.tryElementByMPID(scrapMPID);

      if (element is! THScrap) {
        continue;
      }

      final Rect? box = element.getBoundingBox(this as TH2FileEditController);

      if (box == null) {
        continue;
      }

      union = (union == null) ? box : union.expandToInclude(box);
    }

    return union;
  }

  /// The selected line point's position, or the selection's bounding box.
  Rect? _selectionRevealRect() {
    final Map<int, MPSelectedEndControlPoint> selectedEndControlPoints =
        selectionController.selectedEndControlPoints;

    if (_isEditLineMode && selectedEndControlPoints.isNotEmpty) {
      final THLineSegment lineSegment =
          selectedEndControlPoints.values.first.originalLineSegmentClone;
      final Offset position = lineSegment.endPoint.coordinates;

      return Rect.fromCenter(center: position, width: 0, height: 0);
    }

    if (selectionController.mpSelectedElementsLogical.isEmpty) {
      return null;
    }

    return selectionController.getSelectedElementsBoundingBoxOnCanvas();
  }

  void _revealSelectionAfterFrame() {
    final TH2EditMode expectedMode = _editMode;

    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (_disposed || (_editMode != expectedMode)) {
        return;
      }

      revealSelection();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Focuses [activeFocusNode] after the frame, unless the controller was
  /// disposed or the mode is no longer [expectedMode].
  void _focusActiveNodeAfterFrame(TH2EditMode expectedMode) {
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (_disposed || (_editMode != expectedMode)) {
        return;
      }

      activeFocusNode.requestFocus();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// The message shown when a text session couldn't be prepared.
  String _textSessionFailureMessage(Object error) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    return (error is TH2UnsupportedLineEndingException)
        ? appLocalizations.th2TextUnsupportedLineEndingMessage
        : appLocalizations.th2TextEditorReopenFailedMessage;
  }

  /// Moves the text cursor to [mpID]'s first own line, at its first
  /// non-blank column, mapped through the buffer's edits. Does nothing while
  /// a gated operation runs or without an open session.
  @action
  void moveTextCursorToElement(int mpID, {bool requestFocus = true}) {
    final TH2TextEditController? session = _openTextSession;

    if (_operationGate.isBusy || (session == null)) {
      return;
    }

    final int? initialLine = session.initialLineMap.firstOwnLineOf(mpID);

    if (initialLine == null) {
      return;
    }

    final String content = session.content;
    int line = initialLine;

    if (content != session.initialContent) {
      line = session.lineTracker?.currentLineOf(initialLine) ?? 0;
    }

    final _TH2TextPosition position = _TH2TextPosition.atFirstNonBlank(
      content,
      line,
    );

    session.scrollToLine(position.line);
    session.revealRange(
      TextRange.collapsed(position.offset),
      requestFocus: requestFocus,
    );
  }

  /// Copies the text of [mpIDs] from the session's baseline to the system
  /// clipboard: each element's lines with its descendants, in text order,
  /// with an area's border lines before it, as the canvas copy adds them.
  /// Mapiah's own clipboard is not touched; failures are only logged.
  Future<void> copyTextFragment(List<int> mpIDs) async {
    final TH2TextEditController? session = _openTextSession;

    if (session == null) {
      return;
    }

    final String fragment = _textFragmentOf(
      mpIDs,
      content: session.initialContent,
      lineMap: session.initialLineMap,
    );

    if (fragment.isEmpty) {
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: fragment));
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Failed to copy the text of ${mpIDs.length} element(s)',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String _textFragmentOf(
    List<int> mpIDs, {
    required String content,
    required TH2TextLineMap lineMap,
  }) {
    final List<int> requested =
        mpIDs.where((int mpID) => lineMap.rangeOf(mpID) != null).toList()..sort(
          (int a, int b) =>
              lineMap.rangeOf(a)!.$1.compareTo(lineMap.rangeOf(b)!.$1),
        );

    bool isInsideAnother(int mpID, Iterable<int> others) {
      final (int first, int last) = lineMap.rangeOf(mpID)!;

      for (final int other in others) {
        if (other == mpID) {
          continue;
        }

        final (int otherFirst, int otherLast) = lineMap.rangeOf(other)!;

        if ((otherFirst <= first) &&
            (last <= otherLast) &&
            ((otherFirst != first) || (otherLast != last))) {
          return true;
        }
      }

      return false;
    }

    final List<int> topLevel = requested
        .where((int mpID) => !isInsideAnother(mpID, requested))
        .toList();
    final List<int> blocks = <int>[];
    final Set<int> added = <int>{};

    for (final int mpID in topLevel) {
      final THElement? element = _th2File.tryElementByMPID(mpID);

      if (element is THArea) {
        for (final int borderLineMPID
            in copyPasteController.borderLineMPIDsOfArea(element)) {
          if ((lineMap.rangeOf(borderLineMPID) == null) ||
              isInsideAnother(borderLineMPID, topLevel) ||
              topLevel.contains(borderLineMPID) ||
              !added.add(borderLineMPID)) {
            continue;
          }

          blocks.add(borderLineMPID);
        }
      }

      if (added.add(mpID)) {
        blocks.add(mpID);
      }
    }

    final List<int> lineStarts = _TH2TextPosition._lineStarts(content);
    final StringBuffer fragment = StringBuffer();

    for (int index = 0; index < blocks.length; index++) {
      final (int first, int last) = lineMap.rangeOf(blocks[index])!;
      final int start = lineStarts[first.clamp(0, lineStarts.length - 1)];
      final int end = (last + 1 < lineStarts.length)
          ? lineStarts[last + 1]
          : content.length;
      final String block = content.substring(start, max(start, end));

      fragment.write(block);

      if ((index < blocks.length - 1) && !block.endsWith('\n')) {
        fragment.write(_th2File.lineEnding);
      }
    }

    return fragment.toString();
  }

  /// Called at the start of [_prepareTextSession].
  @visibleForTesting
  static void Function()? beforePrepareTextSessionForTesting;

  /// A baseline from the live model, with the cursor at [cursorLine]
  /// clamped (or at [anchor]'s own line when it still owns lines), without
  /// touching the installed session. Throws what serialization throws.
  TH2TextEditBaseline _prepareTextSession({
    required int cursorLine,
    int? cursorColumn,
    ({int mpID, int ownLineIndex})? anchor,
  }) {
    beforePrepareTextSessionForTesting?.call();

    final (String content, TH2TextLineMap lineMap) = serializeForTextMode();
    int line = cursorLine;
    int? column = cursorColumn;

    if (anchor != null) {
      final List<int> ownLines = lineMap.ownLinesOf(anchor.mpID);

      if (ownLines.isNotEmpty) {
        line = ownLines[min(anchor.ownLineIndex, ownLines.length - 1)];
      }
    }

    final _TH2TextPosition position = (column == null)
        ? _TH2TextPosition.atFirstNonBlank(content, line)
        : _TH2TextPosition.at(content, line, column);
    final TH2TextEditController? session = _textEditController;
    final bool requestsFocus =
        (session != null) && session.textFieldFocusNode.hasFocus;

    return TH2TextEditBaseline(
      content: content,
      lineMap: lineMap,
      cursorLine: position.line,
      cursorColumn: position.column,
      selection: TextRange.collapsed(position.offset),
      selectionRequestsFocus: requestsFocus,
    );
  }

  /// Replaces the open session by one prepared from the live model. When
  /// preparation fails, returns to the canvas with a message instead.
  /// Runs inside a gated operation that holds the buffer lock.
  void _replaceTextSession({
    required int cursorLine,
    int? cursorColumn,
    ({int mpID, int ownLineIndex})? anchor,
  }) {
    final TH2TextEditController? session = _textEditController;

    if (session == null) {
      return;
    }

    try {
      final TH2TextEditBaseline baseline = _prepareTextSession(
        cursorLine: cursorLine,
        cursorColumn: cursorColumn,
        anchor: anchor,
      );

      _installReplacementBaseline(session, baseline);
    } catch (error, stackTrace) {
      _exitTextModeAfterRegenerationFailure(error, stackTrace);
    }
  }

  @action
  void _installReplacementBaseline(
    TH2TextEditController session,
    TH2TextEditBaseline baseline,
  ) {
    _textApplyRejection = null;
    session.installBaseline(baseline);
  }

  /// A replacement session couldn't be prepared: back to the canvas. The
  /// model holds the applied text, so nothing is lost.
  void _exitTextModeAfterRegenerationFailure(
    Object error,
    StackTrace stackTrace,
  ) {
    mpLocator.mpLog.e(
      'The text editor of ${_th2File.filename} could not be reopened',
      error: error,
      stackTrace: stackTrace,
    );
    _returnToCanvas();
    _showUserMessage(_textSessionFailureMessage(error));
    _focusActiveNodeAfterFrame(TH2EditMode.canvas);
  }

  /// The undo or redo of the drawing's history in text mode, as a gated
  /// operation: a text edit by its small steps, any other change whole.
  @override
  Future<void> requestCanvasHistory({required bool redo}) async {
    await _operationGate.run<void>(
      () => _requestCanvasHistoryGated(redo: redo),
    );
  }

  Future<void> _requestCanvasHistoryGated({required bool redo}) async {
    final TH2TextEditController? session = _openTextSession;

    if ((session == null) ||
        !session.wantsCanvasHistory(redo: redo) ||
        _isBroken) {
      return;
    }

    if (redo) {
      final List<MPTextUndoStep> undoneText = undoRedoController.undoneText;

      if (undoneText.isNotEmpty) {
        undoRedoController.dropUndoneText();
        session.redoUndoneText(undoneText);

        return;
      }
    }

    final MPUndoStep? step = redo
        ? undoRedoController.nextRedo
        : undoRedoController.nextUndo;

    if (step == null) {
      return;
    }

    if (!redo) {
      undoRedoController.keepUndoneText(session.undoneTextSteps);
    }

    if (step.textSteps.isEmpty ||
        !session.stepIntoTextEdit(step.textSteps, redo: redo)) {
      _traverseHistoryInTextMode(session, redo: redo, followsText: false);
    } else if (session.isLoadedTextEditFinished(redo: redo)) {
      _traverseHistoryInTextMode(session, redo: redo, followsText: true);
    }
  }

  @override
  bool hasCanvasHistory({required bool redo}) =>
      !_isBroken && (redo ? hasRedo : hasUndo);

  /// The canvas' undo, for its key and button: a text edit by its small
  /// steps, any other change whole.
  void requestUndo() => _requestCanvasStep(redo: false);

  /// The canvas' redo, as [requestUndo].
  void requestRedo() => _requestCanvasStep(redo: true);

  void _requestCanvasStep({required bool redo}) {
    /// Ignored, not queued, while a text is being read.
    if (_operationGate.isBusy) {
      return;
    }

    if ((_editMode == TH2EditMode.canvas) &&
        !_isFileRenameNext(redo: redo) &&
        _isNextStepInText(redo: redo)) {
      _runLoggedUIOperation(
        () => stepTextHistoryOnCanvas(redo: redo),
        'undo or redo a text edit',
      );
    } else {
      MPProjectUndoAux.undoOrRedo(
        filePath: filename,
        redo: redo,
        onlyHere: () => _isNextStepInText(redo: redo)
            ? _requestCanvasStep(redo: redo)
            : _undoOrRedoWhole(redo: redo),
      );
    }
  }

  void _undoOrRedoWhole({required bool redo}) {
    if (redo) {
      this.redo();
    } else {
      undo();
    }
  }

  bool _isNextStepInText({required bool redo}) {
    if (redo && undoRedoController.undoneText.isNotEmpty) {
      return true;
    }

    final MPUndoStep? step = redo
        ? undoRedoController.nextRedo
        : undoRedoController.nextUndo;

    return (step != null) && step.textSteps.isNotEmpty;
  }

  /// Goes back to selecting. Finishing a line or area being drawn may change
  /// the history.
  void _finishCanvasTool() {
    if (_isEditLineMode) {
      stateController.setState(MPTH2FileEditStateType.selectEmptySelection);
    } else {
      stateController.onButtonPressed(MPButtonType.select);
    }
  }

  /// Gets the drawing ready for an undo or redo in several files of the
  /// project. False when its history can't change now, as during a save.
  bool prepareForProjectUndo() {
    if (_disposed ||
        _isBroken ||
        _operationGate.isBusy ||
        (_editMode != TH2EditMode.canvas)) {
      return false;
    }

    _finishCanvasTool();

    return true;
  }

  /// Undoes or redoes one small step of a text edit on the canvas, as a gated
  /// operation. When the text it leads to has errors, shows it in text mode.
  Future<void> stepTextHistoryOnCanvas({required bool redo}) async {
    await _operationGate.run<void>(() async {
      await _stepTextHistoryOnCanvasGated(redo: redo);
      await _dropQueuedHistoryKeys();
    });
  }

  /// Reading a text blocks the app, and the keys pressed meanwhile arrive
  /// when it ends: the operation stays open until they were ignored.
  Future<void> _dropQueuedHistoryKeys() => Future<void>.delayed(
    const Duration(milliseconds: mpTextHistoryQueuedKeysMilliseconds),
  );

  Future<void> _stepTextHistoryOnCanvasGated({required bool redo}) async {
    if (_disposed || _isBroken || (_editMode != TH2EditMode.canvas)) {
      return;
    }

    _finishCanvasTool();

    if (!_isNextStepInText(redo: redo)) {
      _undoOrRedoWhole(redo: redo);

      return;
    }

    final String content;
    final TH2TextLineMap lineMap;

    try {
      (content, lineMap) = serializeForTextMode();
    } on TH2UnsupportedLineEndingException {
      _undoOrRedoWhole(redo: redo);

      return;
    }

    final int state = undoRedoController.currentState;
    final List<MPTextUndoStep> undoneText = redo
        ? undoRedoController.undoneText
        : const <MPTextUndoStep>[];
    final List<MPTextUndoStep> editSteps = undoneText.isNotEmpty
        ? undoneText
        : redo
        ? MPTextUndoStepsAux.inverseOfAll(
            undoRedoController.nextRedo!.textSteps,
          )
        : undoRedoController.nextUndo!.textSteps;

    bool isCurrent() =>
        !_disposed &&
        (_editMode == TH2EditMode.canvas) &&
        (undoRedoController.currentState == state);

    /// More than one step only while the text says the same drawing, as when
    /// a step only is what Mapiah tidied.
    for (int count = 1; count <= editSteps.length; count++) {
      /// The other end of a text edit is a drawing of the history.
      if (undoneText.isEmpty && (count == editSteps.length)) {
        break;
      }

      final TH2CanvasTextStep? step = undoneText.isNotEmpty
          ? TH2CanvasTextStep.intoUndoneText(
              initialContent: content,
              initialLineMap: lineMap,
              undoneText: undoneText,
              count: count,
              isCurrent: isCurrent,
            )
          : TH2CanvasTextStep.intoTextEdit(
              initialContent: content,
              initialLineMap: lineMap,
              editSteps: editSteps,
              count: count,
              redo: redo,
              isCurrent: isCurrent,
            );

      if (step == null) {
        break;
      }

      final TH2TextApplyResult result = await applyTextContent(
        step.content,
        session: step,
      );

      switch (result) {
        case TH2TextApplyUnchanged():
          continue;
        case TH2TextApplyCancelled():
          return;
        case TH2TextApplyApplied():
          _undoRedoDone();
          _selectChangedElements(undoRedoController.lastTextEditMPIDs);
          triggerAllElementsRedraw();

          return;
        case TH2TextApplyRejected():
          _undoRedoDone();
          _showTextOfHistoryStep(
            baseline: TH2TextEditBaseline(content: content, lineMap: lineMap),
            undoneText: undoneText,
            redo: redo,
            count: count,
            rejected: result,
          );

          return;
      }
    }

    if (undoneText.isNotEmpty) {
      undoRedoController.dropUndoneText();
      updateUndoRedoStatus();
    } else {
      _undoOrRedoWhole(redo: redo);
    }
  }

  /// Opens text mode on a text of the history that has errors, [count] steps
  /// away from the drawing's.
  void _showTextOfHistoryStep({
    required TH2TextEditBaseline baseline,
    required List<MPTextUndoStep> undoneText,
    required bool redo,
    required int count,
    required TH2TextApplyRejected rejected,
  }) {
    _installTextSessionOnEntry(baseline);

    final TH2TextEditController session = _textEditController!;

    if (undoneText.isNotEmpty) {
      undoRedoController.dropUndoneText();
      session.redoUndoneText(undoneText, count: count);
    } else {
      session.stepIntoTextEdit(
        (redo ? undoRedoController.nextRedo : undoRedoController.nextUndo)!
            .textSteps,
        redo: redo,
        count: count,
      );
    }

    session.isShownByHistory = true;
    session.showDiagnostics(rejected.diagnostics, content: rejected.content);
    _showUserMessage(mpLocator.appLocalizations.th2TextShownByHistoryMessage);
    _focusActiveNodeAfterFrame(TH2EditMode.text);
  }

  @override
  Future<void> followTextHistory({required bool redo}) async {
    await _operationGate.run<void>(() async {
      await _followTextHistoryGated(redo: redo);
      await _dropQueuedHistoryKeys();
    });
  }

  Future<void> _followTextHistoryGated({required bool redo}) async {
    final TH2TextEditController? session = _openTextSession;

    if ((session == null) || !session.isShownByHistory) {
      return;
    }

    final Set<int> changedMPIDs = <int>{};

    if (session.isLoadedTextEditFinished(redo: redo)) {
      final MPUndoStep? step = redo
          ? undoRedoController.nextRedo
          : undoRedoController.nextUndo;

      if (step != null) {
        changedMPIDs.addAll(
          MPCommandChangedElementsAux.changedElementMPIDs(
            step.command.undoCommand,
            th2File: _th2File,
          ),
        );
      }

      _traverseHistoryInTextMode(session, redo: redo, followsText: true);

      if (!session.isOpen) {
        return;
      }
    }

    acquireBufferLock();

    try {
      final TH2TextApplyResult result = await applyTextContent(
        session.content,
        session: session,
        lockBufferOnAccept: true,
      );

      if (_disposed || !session.isOpen) {
        return;
      }

      switch (result) {
        case TH2TextApplyRejected():
          session.showDiagnostics(result.diagnostics, content: result.content);
        case TH2TextApplyCancelled():
          return;
        case TH2TextApplyApplied():
        case TH2TextApplyUnchanged():
          if (result is TH2TextApplyApplied) {
            changedMPIDs.addAll(undoRedoController.lastTextEditMPIDs);
          }

          _returnToCanvas();
          _undoRedoDone();
          _selectChangedElements(changedMPIDs);
          triggerAllElementsRedraw();
          _focusActiveNodeAfterFrame(TH2EditMode.canvas);
      }
    } finally {
      releaseBufferLock();
    }
  }

  @override
  Future<void> finishLoadedTextEdit({required bool redo}) async {
    await _operationGate.run<void>(() async {
      final TH2TextEditController? session = _openTextSession;

      /// The text may have changed while the operation waited.
      if ((session != null) && session.isLoadedTextEditFinished(redo: redo)) {
        _traverseHistoryInTextMode(session, redo: redo, followsText: true);
      }
    });
  }

  /// Undoes or redoes the drawing's next step in text mode, inside a gated
  /// operation, and starts [session] again from the drawing. With
  /// [followsText], the session's text already is the resulting one.
  void _traverseHistoryInTextMode(
    TH2TextEditController session, {
    required bool redo,
    required bool followsText,
  }) {
    acquireBufferLock();

    try {
      final int cursorLine = session.cursorLine;
      final int cursorColumn = session.cursorColumn;
      final List<MPTextUndoStep> undoneText = session.undoneTextSteps;
      final TH2TextLineMap lineMap = session.initialLineMap;
      final int? ownerMPID = lineMap.ownerOfLine(cursorLine);
      ({int mpID, int ownLineIndex})? anchor;

      /// After a loaded text edit, the cursor is already at its change.
      if (!followsText && (ownerMPID != null) && (ownerMPID != _th2File.mpID)) {
        final int ownLineIndex = lineMap
            .ownLinesOf(ownerMPID)
            .indexOf(cursorLine);

        anchor = (mpID: ownerMPID, ownLineIndex: max(ownLineIndex, 0));
      }

      try {
        runAuthorizedMutation<void>(() {
          if (redo) {
            this.redo();
          } else {
            undo();
          }
        });
        syncControllersWithModel(initialSetup: false);

        if (followsText && !redo) {
          undoRedoController.keepUndoneText(undoneText);
        }

        final TH2TextEditBaseline baseline = _prepareTextSession(
          cursorLine: cursorLine,
          cursorColumn: cursorColumn,
          anchor: anchor,
        );

        _installReplacementBaseline(session, baseline);
      } catch (error, stackTrace) {
        _exitTextModeAfterRegenerationFailure(error, stackTrace);
      }
    } finally {
      releaseBufferLock();
      _focusActiveNodeAfterFrame(_editMode);
    }
  }

  /// The writer options of Save, shared by text mode so its text is the
  /// saved text.
  static const bool _savedIncludeEmptyLines = true;
  static const bool _savedUseOriginalRepresentation = true;

  Uint8List _encodedFileContents() {
    final TH2FileWriter th2FileWriter = TH2FileWriter();
    final Uint8List fileBytes = th2FileWriter.toBytes(
      _th2File,
      includeEmptyLines: _savedIncludeEmptyLines,
      useOriginalRepresentation: _savedUseOriginalRepresentation,
    );

    return fileBytes;
  }

  /// Equal between two reads only when nothing an auto save backup holds
  /// changed in between: the model (through its commands), the unsaved
  /// baseline, and the text session and its buffer.
  Object get autosaveChangeKey {
    final TH2TextEditController? session = _textEditController;

    return (
      _autosaveModelRevision,
      _hasUnsavedBaseline,
      _isBroken,
      session,
      session?.isOpen,
      session?.content,
    );
  }

  /// What an auto save backup of this file holds (decision 2 of
  /// `docs/plans/2026-12-08-auto-save-backups.md`): the text session's
  /// buffer while it has edits or the file is broken, otherwise the model
  /// as Save writes it. The encoding of the file may lack some of its
  /// characters. Null when there is nothing to back up (a broken file without
  /// an open text session) or the model can't be serialized (logged); the
  /// caller then keeps the previous backup.
  ({MPAutosaveEntryKind kind, String text})? autosaveText() {
    final TH2TextEditController? session = _textEditController;
    final bool isSessionOpen = (session != null) && session.isOpen;
    final bool isText = isSessionOpen && (session.isDirty || _isBroken);

    if (!isText && _isBroken) {
      return null;
    }

    try {
      if (isText) {
        return (kind: MPAutosaveEntryKind.th2Text, text: session.content);
      }

      return (
        kind: MPAutosaveEntryKind.th2,
        text: TH2FileWriter().serialize(
          _th2File,
          includeEmptyLines: _savedIncludeEmptyLines,
          useOriginalRepresentation: _savedUseOriginalRepresentation,
        ),
      );
    } on Object catch (error, stackTrace) {
      mpLocator.mpLog.w(
        "Can't serialize ${_th2File.filename} for its auto save backup",
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  /// The live model's text, as Save writes it, and its writer map.
  ///
  /// Throws [TH2UnsupportedLineEndingException] when the text would contain a
  /// lone `\r`.
  (String, TH2TextLineMap) serializeForTextMode() {
    return TH2FileWriter().serializeWithLineMap(
      _th2File,
      includeEmptyLines: _savedIncludeEmptyLines,
      useOriginalRepresentation: _savedUseOriginalRepresentation,
    );
  }

  /// The lines of the file's text as Save would write it now; null when it
  /// has line endings Mapiah can't map.
  TH2TextLineMap? savedLineMap() {
    try {
      return serializeForTextMode().$2;
    } on TH2UnsupportedLineEndingException {
      return null;
    }
  }

  /// Shows the line of the element [mpID] in the file's text, switching to
  /// text mode when needed. The file must have an open tab.
  Future<void> showTextLineOf(int mpID) async {
    await load();

    if (_editMode != TH2EditMode.text) {
      await enterTextMode();
    }

    moveTextCursorToElement(mpID);
  }

  /// For UI callbacks: [showTextLineOf], unawaited, logging failures.
  void requestShowTextLineOf(int mpID) {
    _runLoggedUIOperation(
      () => showTextLineOf(mpID),
      'show a line of the text',
    );
  }

  /// Applies the text buffer [content] of [session] to the model as one
  /// canvas undo step.
  ///
  /// Validation is the only asynchronous part: when the session ends, is
  /// replaced or the controller is disposed meanwhile, nothing changes and
  /// the result is [TH2TextApplyCancelled]; when the buffer changed
  /// meanwhile, the current buffer is validated instead. From the final
  /// check on everything is synchronous. With [lockBufferOnAccept], the
  /// session's buffer lock is taken for an applied or unchanged result,
  /// before any model change. The session is never ended or replaced here.
  Future<TH2TextApplyResult> applyTextContent(
    String content, {
    required TH2TextApplySession session,
    bool lockBufferOnAccept = false,
  }) async {
    assert(
      _operationGate.isBusy,
      'applyTextContent outside a gated operation.',
    );

    /// A raw session's initial text is broken text that the model doesn't
    /// describe: it is always validated, and a valid text installs a new
    /// baseline.
    final bool isRawSession = _isBroken;
    final int revision = session.sessionRevision;
    late TH2TextValidationResult result;

    while (true) {
      /// Unchanged text.
      if (!isRawSession && (content == session.initialContent)) {
        undoRedoController.keepUndoneText(session.undoneTextSteps);

        if (lockBufferOnAccept) {
          session.lockBuffer();
        }

        return TH2TextApplyUnchanged(
          session.initialLineMap,
          session.cursorLine,
        );
      }

      result = await session.validationCache.validate(
        content,
        filename: _th2File.filename,
        th2FileMPID: _th2File.mpID,
        lineEnding: _th2File.lineEnding,
      );

      /// Staleness.
      if (_disposed ||
          !session.isOpen ||
          (session.sessionRevision != revision)) {
        return const TH2TextApplyCancelled();
      }

      if (session.content == content) {
        break;
      }

      content = session.content;
    }

    if (!result.isValid) {
      return TH2TextApplyRejected(result.diagnostics, content: content);
    }

    /// From here on everything is synchronous.
    if (lockBufferOnAccept) {
      session.lockBuffer();
    }

    final int cursorLine = result.cursorMapper.mapRawLine(session.cursorLine);

    if (isRawSession) {
      _installBrokenFileBaseline(result.detachedFile);

      final (String liveText, TH2TextLineMap liveMap) = serializeForTextMode();

      assert(
        liveText == result.normalizedText,
        'The broken-file baseline does not write the normalized text.',
      );

      return TH2TextApplyApplied(liveMap, cursorLine);
    }

    /// The text normalizes back to the live text: the line numbers carry
    /// over.
    /// What Mapiah tidies in the text is a step of its own.
    final List<MPTextUndoStep> tidySteps = MPTextUndoStepsAux.between(
      session.content,
      result.normalizedText,
    );
    final List<MPTextUndoStep> sessionUndoneSteps = session.undoneTextSteps;
    final List<MPTextUndoStep> undoneText = sessionUndoneSteps.isEmpty
        ? sessionUndoneSteps
        : <MPTextUndoStep>[
            ...MPTextUndoStepsAux.inverseOfAll(tidySteps),
            ...sessionUndoneSteps,
          ];

    if (result.normalizedText == session.initialContent) {
      undoRedoController.keepUndoneText(undoneText);

      return TH2TextApplyUnchanged(session.initialLineMap, cursorLine);
    }

    final TH2LoadedTextEdit? loadedEdit = session.loadedTextEdit;

    /// Halfway through a text edit, but the drawing is the one of its other
    /// end: the edit is undone or redone.
    if ((loadedEdit != null) &&
        (result.normalizedText == loadedEdit.otherEndText)) {
      runAuthorizedMutation<void>(() {
        if (loadedEdit.isRedo) {
          redo();
        } else {
          undo();
        }
      });
      syncControllersWithModel(initialSetup: false);
      undoRedoController.keepUndoneText(undoneText);

      return TH2TextApplyApplied(serializeForTextMode().$2, cursorLine);
    }

    final Map<String, dynamic> before = _th2File.toMap();

    /// The matcher reads the live side from the session, which is only right
    /// while the session describes the live model.
    assert(serializeForTextMode().$1 == session.initialContent);

    final Map<int, int> matching = TH2TextIdentityMatcher.match(
      live: (_th2File, session.initialContent, session.initialLineMap),
      detached: (result.detachedFile, result.normalizedText, result.writerMap),
    );
    final Map<String, dynamic> after = TH2TextMPIDRemapper.remap(
      result.detachedFile.toMap(),
      matching,
    );

    assert(
      TH2FileWriter().serialize(
            TH2File.fromMap(after),
            includeEmptyLines: _savedIncludeEmptyLines,
            useOriginalRepresentation: _savedUseOriginalRepresentation,
          ) ==
          result.normalizedText,
      'The remapped snapshot does not write the normalized text.',
    );

    final List<MPTextUndoStep> sessionSteps = session.textSteps;

    runAuthorizedMutation<void>(
      () => _executeTextEdit(
        before: before,
        after: after,
        text: result.normalizedText,

        /// Unknown steps: the edit is undone whole.
        textSteps: sessionSteps.isEmpty
            ? sessionSteps
            : <MPTextUndoStep>[...sessionSteps, ...tidySteps],
        tidySteps: tidySteps,
        loadedEdit: loadedEdit,
      ),
    );
    undoRedoController.keepUndoneText(undoneText);

    final (String liveText, TH2TextLineMap liveMap) = serializeForTextMode();

    assert(
      liveText == result.normalizedText,
      'The applied model does not write the normalized text.',
    );

    return TH2TextApplyApplied(liveMap, cursorLine);
  }

  /// Awaited by a broken file's text mode entry just before it validates
  /// the file's text, inside the operation gate.
  @visibleForTesting
  static Future<void> Function()? beforeBrokenTextEntryValidationForTesting;

  /// Installs [detachedFile], a valid parse of a raw session's text, as the
  /// broken file's new baseline: not an undo step. Clears the broken state
  /// and the undo stack and sets up the controllers as a valid load does.
  /// The file then has unsaved changes until it is saved.
  @action
  void _installBrokenFileBaseline(TH2File detachedFile) {
    /// The detached model's MPIDs are new, so no image runtime cache names a
    /// live image: images load as on a valid load.
    _th2File.replaceContentsFrom(TH2File.fromMap(detachedFile.toMap()));
    _isBroken = false;
    _problems = const <TH2FileProblem>[];
    errorMessages.clear();

    /// Drops a Properties change made on the broken-file body: the model's
    /// encoding comes from the text's `encoding` line.
    undoRedoController.clearUndoRedoStack();
    updateUndoRedoStatus();
    syncControllersWithModel(initialSetup: true);
    userInteractionController.markStationPointNameCoordinateCacheDirty();
    _hasUnsavedBaseline = true;
    _brokenSourceBytes = null;
  }

  /// Called just before Save As renames the picked file to add `.th2`.
  @visibleForTesting
  static void Function()? beforeSaveAsExtensionRenameForTesting;

  /// Called just before Save As rebases the image paths.
  @visibleForTesting
  static void Function()? beforeSaveAsImageRebaseForTesting;

  /// Called just before [_writeFile] writes.
  @visibleForTesting
  static void Function()? beforeWriteFileForTesting;

  /// Receives every message shown to the user through a `SnackBar`.
  @visibleForTesting
  static void Function(String message)? onUserMessageForTesting;

  /// Saves the file, as a gated operation.
  Future<TH2FileSaveStatus> saveTH2File() async {
    final TH2FileSaveStatus? status = await _operationGate.run(
      _saveTH2FileGated,
    );

    return status ?? TH2FileSaveStatus.cancelled;
  }

  Future<TH2FileSaveStatus> _saveTH2FileGated() async {
    if (_th2File.isNewFile) {
      return TH2FileSaveStatus.saveFailed;
    }

    final TH2TextEditController? session = _openTextSession;

    if (session != null) {
      acquireBufferLock();
    }

    try {
      int? acceptedCursorLine;

      if (session != null) {
        final TH2TextApplyResult result = await applyTextContent(
          session.content,
          session: session,
          lockBufferOnAccept: true,
        );

        if (_disposed || !session.isOpen) {
          return TH2FileSaveStatus.cancelled;
        }

        switch (result) {
          case TH2TextApplyRejected():
            _publishTextApplyRejection(session, result);

            return TH2FileSaveStatus.textHasProblems;
          case TH2TextApplyCancelled():
            return TH2FileSaveStatus.cancelled;
          case TH2TextApplyApplied():
            acceptedCursorLine = result.cursorLine;
          case TH2TextApplyUnchanged():
            acceptedCursorLine = result.cursorLine;
        }
      }

      if (_isBroken) {
        return TH2FileSaveStatus.saveFailed;
      }

      try {
        _writeFile(_th2File.filename);
        _commitSave();
        _th2File.isNewFile = false;
        overlayWindowController.closeAutoDismissOverlayWindows();
      } finally {
        /// Whether the write succeeded or threw, the session describes the
        /// live model, which holds the accepted text.
        if (acceptedCursorLine != null) {
          _replaceTextSession(cursorLine: acceptedCursorLine);
        }
      }

      return TH2FileSaveStatus.saved;
    } finally {
      releaseBufferLock();
    }
  }

  /// Saves the file under a name chosen in the file dialog, as a gated
  /// operation for its whole length, the dialog included.
  Future<TH2FileSaveStatus> saveAsTH2File() async {
    final TH2FileSaveStatus? status = await _operationGate.run(
      _saveAsTH2FileGated,
    );

    return status ?? TH2FileSaveStatus.cancelled;
  }

  Future<TH2FileSaveStatus> _saveAsTH2FileGated() async {
    final TH2TextEditController? session = _openTextSession;

    if (session == null) {
      if (_isBroken) {
        return TH2FileSaveStatus.saveFailed;
      }

      return _saveAsTH2FileBody(null);
    }

    /// The buffer stays read-only from here, the file dialog included, so
    /// the text applied after the dialog is the text validated before it.
    acquireBufferLock();

    try {
      return await _saveAsTH2FileBody(session);
    } finally {
      releaseBufferLock();
    }
  }

  Future<TH2FileSaveStatus> _saveAsTH2FileBody(
    TH2TextEditController? session,
  ) async {
    if (session != null) {
      final String content = session.content;

      /// A raw session's initial text is broken text: it is validated too,
      /// so the file dialog never opens, and empties the picked file, for
      /// text that can't be applied.
      if (_isBroken || (content != session.initialContent)) {
        final TH2TextValidationResult validation = await session.validationCache
            .validate(
              content,
              filename: _th2File.filename,
              th2FileMPID: _th2File.mpID,
              lineEnding: _th2File.lineEnding,
            );

        if (_disposed || !session.isOpen) {
          return TH2FileSaveStatus.cancelled;
        }

        if (!validation.isValid) {
          _publishTextApplyRejection(
            session,
            TH2TextApplyRejected(validation.diagnostics, content: content),
          );

          return TH2FileSaveStatus.textHasProblems;
        }
      }
    }

    /// The controller's registry key: a placeholder for a new file.
    final String originalFilename = _th2File.filename;
    final String filename = _th2File.isNewFile ? '' : originalFilename;
    final MPGeneralController mpGeneralController =
        mpLocator.mpGeneralController;
    final String? suggestedPath = _th2File.isNewFile
        ? saveAsSuggestedPath
        : null;
    final String? suggestedDirectory = (suggestedPath == null)
        ? null
        : await MPDirectoryAux.pickerInitialDirectory(p.dirname(suggestedPath));
    final String? initialDirectory =
        suggestedDirectory ??
        await MPDirectoryAux.pickerInitialDirectory(
          mpGeneralController.lastAccessedDirectory.isEmpty
              ? (filename.isEmpty ? null : p.dirname(filename))
              : mpGeneralController.lastAccessedDirectory,
        );
    final String initialFileName = (suggestedPath != null)
        ? p.basename(suggestedPath)
        : (filename.isEmpty ? mpUntitledTH2FileName : p.basename(filename));

    final Uri? savedFileUri = await FilePicker.saveFile(
      dialogTitle: mpLocator.appLocalizations.th2FileEditPageSaveAsDialogTitle,
      fileName: initialFileName,
      initialDirectory: initialDirectory,
      bytes: Uint8List(0),
    );
    final String? pickedPath = savedFileUri?.toFilePath();

    if ((pickedPath == null) ||
        _disposed ||
        ((session != null) && !session.isOpen)) {
      return TH2FileSaveStatus.cancelled;
    }

    final bool appendsExtension = !pickedPath.toLowerCase().endsWith('.th2');
    final String filePath = appendsExtension ? '$pickedPath.th2' : pickedPath;

    if (_handleSaveAsTargetCollision(
      filePath: filePath,
      appendsExtension: appendsExtension,
    )) {
      return TH2FileSaveStatus.cancelled;
    }

    int? acceptedCursorLine;

    if (session != null) {
      final TH2TextApplyResult result = await applyTextContent(
        session.content,
        session: session,
        lockBufferOnAccept: true,
      );

      if (_disposed || !session.isOpen) {
        return TH2FileSaveStatus.cancelled;
      }

      switch (result) {
        case TH2TextApplyRejected():
          _publishTextApplyRejection(session, result);

          return TH2FileSaveStatus.textHasProblems;
        case TH2TextApplyCancelled():
          return TH2FileSaveStatus.cancelled;
        case TH2TextApplyApplied():
          acceptedCursorLine = result.cursorLine;
        case TH2TextApplyUnchanged():
          acceptedCursorLine = result.cursorLine;
      }
    }

    /// From here to the end of the write everything is synchronous.
    final String previousFilename = _th2File.isNewFile ? '' : originalFilename;
    final List<THElement> replacedImages = <THElement>[];
    final ({List<MPUndoStep> undos, List<MPUndoStep> redos}) rebasedSteps;

    try {
      if (appendsExtension) {
        beforeSaveAsExtensionRenameForTesting?.call();

        if (fileSystem.fileExistsSync(pickedPath)) {
          fileSystem.renameFileSync(source: pickedPath, destination: filePath);
        }
      }

      _th2File.filename = filePath;
      beforeSaveAsImageRebaseForTesting?.call();
      _rebaseImportedImagePathsForSaveAs(
        oldTH2Filename: previousFilename,
        newTH2Filename: filePath,
        replacedImages: replacedImages,
      );
      rebasedSteps = undoRedoController.stepsWithImagePaths(
        newPathOf: (String imageFilename) => _rebasedImagePath(
          imageFilename,
          oldTH2Filename: previousFilename,
          newTH2Filename: filePath,
        ),
        changedImageMPIDs: replacedImages.map((THElement image) => image.mpID),
        textOf: (Map<String, dynamic> contents) => TH2FileWriter().serialize(
          TH2File.fromMap(contents),
          includeEmptyLines: _savedIncludeEmptyLines,
          useOriginalRepresentation: _savedUseOriginalRepresentation,
        ),
      );
      _writeFile(filePath);
    } catch (_) {
      _restoreAfterFailedSaveAs(
        originalFilename: originalFilename,
        replacedImages: replacedImages,
      );

      if (acceptedCursorLine != null) {
        _replaceTextSession(cursorLine: acceptedCursorLine);
      }
      rethrow;
    }

    mpGeneralController.renameFileController(
      oldFilename: originalFilename,
      newFilename: filePath,
    );
    undoRedoController.installSteps(rebasedSteps);
    _commitSave();

    if (acceptedCursorLine != null) {
      _replaceTextSession(cursorLine: acceptedCursorLine);
    }
    _th2File.isNewFile = false;
    _markLoadedAfterSaveAs();
    mpGeneralController.lastAccessedDirectory = p.dirname(filePath);
    overlayWindowController.closeAutoDismissOverlayWindows();

    return TH2FileSaveStatus.saved;
  }

  /// Whether [filePath] is the registered file of another open TH2
  /// controller. Then nothing is applied or renamed here; the file dialog
  /// already emptied the picked file, so a clean other controller's file is
  /// rewritten from its model, a broken one's from the bytes its load
  /// parsed, and the user is told.
  bool _handleSaveAsTargetCollision({
    required String filePath,
    required bool appendsExtension,
  }) {
    final TH2FileEditController? other = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(filePath);

    if ((other == null) || identical(other, this)) {
      return false;
    }

    bool restored = false;
    final Uint8List? otherBrokenSourceBytes = other._brokenSourceBytes;

    if (other.isBroken) {
      /// The file dialog emptied it: its loaded bytes are written back. Its
      /// raw session, if any, is left as it is.
      if (!appendsExtension && (otherBrokenSourceBytes != null)) {
        try {
          other.fileSystem.writeAsBytesSync(
            other.th2File.filename,
            otherBrokenSourceBytes,
            flush: true,
          );
          restored = true;
        } catch (error, stackTrace) {
          mpLocator.mpLog.e(
            'Failed to restore the broken file ${other.th2File.filename} '
            'after a Save As collision',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
    } else if (other.isFileLoaded &&
        (other.loadError == null) &&
        !other.hasUnsavedChanges) {
      try {
        other._writeFile(other.th2File.filename);
        restored = true;
      } catch (error, stackTrace) {
        mpLocator.mpLog.e(
          'Failed to restore ${other.th2File.filename} after a Save As '
          'collision',
          error: error,
          stackTrace: stackTrace,
        );
      }
    } else if (other.hasUnsavedChanges) {
      /// Already marked dirty: saving it from its tab writes it again.
      restored = true;
    }

    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String displayName = p.basename(filePath);

    _showUserMessage(
      (restored || appendsExtension)
          ? appLocalizations.th2SaveAsTargetOpenMessage(displayName)
          : appLocalizations.th2SaveAsTargetOpenEmptiedMessage(displayName),
    );

    return true;
  }

  /// Puts back what a failed Save As changed before or during its write.
  void _restoreAfterFailedSaveAs({
    required String originalFilename,
    required List<THElement> replacedImages,
  }) {
    try {
      for (final THElement image in replacedImages) {
        _th2File.substituteElement(image);
      }
      _th2File.filename = originalFilename;
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Failed to restore ${_th2File.filename} after a failed Save As',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Shows [message] in a `SnackBar` through the app's navigator.
  void showUserMessage(String message) => _showUserMessage(message);

  void _showUserMessage(String message) {
    onUserMessageForTesting?.call(message);

    final BuildContext? context = mpLocator.mpGeneralController
        .navigatorKeyForFile(filename)
        .currentContext;

    if (context == null) {
      return;
    }

    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Marks a file saved under a new name as loaded, in one transition.
  @action
  void _markLoadedAfterSaveAs() {
    _isFileLoaded = true;
    setFilename(_th2File.filename);
  }

  /// The path of the image [imageFilename] of the file [oldTH2Filename],
  /// empty for a new file, once the file is [newTH2Filename].
  static String _rebasedImagePath(
    String imageFilename, {
    required String oldTH2Filename,
    required String newTH2Filename,
  }) => oldTH2Filename.isEmpty
      ? MPDirectoryAux.relativePathFromReferencePath(
          referencePath: newTH2Filename,
          targetPath: imageFilename,
        )
      : MPDirectoryAux.rebaseRelativePath(
          oldReferencePath: oldTH2Filename,
          newReferencePath: newTH2Filename,
          filename: imageFilename,
        );

  /// Rebases the image paths for the new file name, adding each replaced
  /// image object to [replacedImages].
  void _rebaseImportedImagePathsForSaveAs({
    required String oldTH2Filename,
    required String newTH2Filename,
    required List<THElement> replacedImages,
  }) {
    final List<MPRuntimeImageInsertConfigMixin> images = _th2File
        .getImages()
        .toList();

    for (final MPRuntimeImageInsertConfigMixin image in images) {
      final String rebasedFilename = _rebasedImagePath(
        image.filename,
        oldTH2Filename: oldTH2Filename,
        newTH2Filename: newTH2Filename,
      );

      if (rebasedFilename == image.filename) {
        continue;
      }

      final MPRuntimeImageInsertConfigMixin updatedImage = image
          .copyWithImageInsertConfigBase(
            filename: rebasedFilename,
            originalLineInTH2File: '',
          );

      image.copyRuntimeImageCacheTo(
        targetImage: updatedImage,
        th2FileEditController: this as TH2FileEditController,
      );

      replacedImages.add(image as THElement);
      _th2File.substituteElement(updatedImage as THElement);
    }
  }

  /// Encodes the model and writes it to the file at [path]. Changes nothing
  /// else.
  void _writeFile(String path) {
    if (keepsDiskLineMaps) {
      _writeFileKeepingLineMap(path);

      return;
    }

    final Uint8List encodedContent = _encodedFileContents();

    beforeWriteFileForTesting?.call();
    fileSystem.writeAsBytesSync(path, encodedContent, flush: true);
  }

  /// Writes the file as [_writeFile] does and keeps the writer's map of the
  /// written text as [diskLineMap]. A text that can't have a line map (a
  /// lone `\r` line ending) is written all the same, without a map.
  void _writeFileKeepingLineMap(String path) {
    final String lineEnding = _th2File.lineEnding;
    final bool canMapLines =
        (lineEnding == mpUnixLineBreak) || (lineEnding == mpWindowsLineBreak);
    String? text;
    TH2TextLineMap? lineMap;

    if (canMapLines) {
      try {
        (text, lineMap) = serializeForTextMode();
      } on TH2UnsupportedLineEndingException {
        lineMap = null;
      }
    }

    final Uint8List encodedContent = (text == null)
        ? _encodedFileContents()
        : MPEncodingAux.encode(text, _th2File.encoding);

    beforeWriteFileForTesting?.call();
    fileSystem.writeAsBytesSync(path, encodedContent, flush: true);
    _diskLineMap = lineMap;
  }

  /// The bookkeeping of a successful write. The undo history is kept.
  @action
  void _commitSave() {
    undoRedoController.markSaved();
    _hasUnsavedBaseline = false;
    updateUndoRedoStatus();
    _diskTextRevision++;
  }

  @action
  void updateHasMultipleScraps() {
    _hasMultipleScraps = _th2File.scrapMPIDs.length > 1;
  }

  @action
  void _executeTextEdit({
    required Map<String, dynamic> before,
    required Map<String, dynamic> after,
    required String text,
    required List<MPTextUndoStep> textSteps,
    required List<MPTextUndoStep> tidySteps,
    required TH2LoadedTextEdit? loadedEdit,
  }) {
    undoRedoController.executeTextEdit(
      before: before,
      after: after,
      text: text,
      textSteps: textSteps,
      tidySteps: tidySteps,
      loadedEdit: loadedEdit,
    );
    elementEditController.updateControllersAfterElementEditPartial();
    elementEditController.updateControllersAfterElementEditFinal();
    updateUndoRedoStatus();
  }

  /// [undoGroupID] is the run of the project command [command] is part of.
  @action
  void execute(MPCommand command, {int? undoGroupID}) {
    final int revisionBefore = _modelRevision;

    undoRedoController.execute(command, groupID: undoGroupID);
    elementEditController.updateControllersAfterElementEditPartial();

    /// What a move changes is known, and is usually only what is selected:
    /// the rest of the drawing isn't drawn again.
    final Set<int>? movedMPIDs =
        MPCommandChangedElementsAux.movedPointAndLineMPIDs(
          command,
          th2File: _th2File,
        );
    final bool isMoveHandled =
        (movedMPIDs != null) &&
        baseLayersRecordingAux.updateAfterMove(
          movedMPIDs,
          revisionBefore: revisionBefore,
        );

    elementEditController.updateControllersAfterElementEditFinal(
      redrawsNonSelectedElements: !isMoveHandled,
    );
    updateUndoRedoStatus();
  }

  @action
  void executeSubstitutingLastUndo(MPCommand command) {
    undoRedoController.executeSubstitutingLastUndo(command);
    updateUndoRedoStatus();
  }

  @action
  void updateUndoRedoStatus() {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    _autosaveModelRevision++;

    _hasUndoStep = undoRedoController.hasUndo;
    _hasRedoStep =
        undoRedoController.hasRedo || undoRedoController.undoneText.isNotEmpty;
    _hasUnsavedSteps = undoRedoController.hasUnsavedSteps;
    _undoStepDescription = MPShortcut.undo.tooltip(
      appLocalizations.th2FileEditPageUndo(undoRedoController.undoDescription),
    );
    _redoStepDescription = MPShortcut.redo.tooltip(
      appLocalizations.th2FileEditPageRedo(undoRedoController.redoDescription),
    );
  }

  @action
  void _undoRedoDone() {
    updateUndoRedoStatus();
    selectionController.clearSelectedElementsAndSelectionHandleCenters();
    overlayWindowController.clearOverlayWindows();
  }

  /// What undoing or redoing [step] will change. Null when nothing should be
  /// selected after it.
  _TH2HistoryChange? _changeOfStep(MPUndoStep? step) {
    final MPTH2FileEditStateType stateType = stateController.state.type;

    if ((step == null) ||
        (_editMode != TH2EditMode.canvas) ||
        _draggingStates.contains(stateType)) {
      return null;
    }

    final bool isEditingLine =
        (stateType == MPTH2FileEditStateType.editSingleLine) &&
        selectionController.isSingleLineSelected();

    return (
      changedMPIDs: MPCommandChangedElementsAux.changedElementMPIDs(
        step.command.undoCommand,
        th2File: _th2File,
      ),
      editedLineMPID: isEditingLine
          ? selectionController.mpSelectedElementsLogical.keys.first
          : null,
      lineSegments: isEditingLine
          ? selectionController
                .getSelectedLine()
                .getLineSegments(_th2File)
                .map((THLineSegment lineSegment) => lineSegment.copyWith())
                .toList()
          : const <THLineSegment>[],
      endControlPointTypes: selectionController.selectedEndControlPoints.map(
        (int mpID, MPSelectedEndControlPoint point) =>
            MapEntry<int, MPEndControlPointType>(mpID, point.type),
      ),
    );
  }

  /// Selects what an undo or a redo changed. Goes on editing a line when it is
  /// all that changed.
  void _selectChange(_TH2HistoryChange? change) {
    if (change == null) {
      return;
    }

    _selectChangedElements(change.changedMPIDs);

    if ((change.editedLineMPID != null) &&
        selectionController.isSingleLineSelected() &&
        selectionController.isElementSelectedByMPID(change.editedLineMPID!)) {
      final Map<int, MPEndControlPointType> changedPoints =
          MPCommandChangedElementsAux.changedLinePoints(
            before: change.lineSegments,
            after: selectionController.getSelectedLine().getLineSegments(
              _th2File,
            ),
            selected: change.endControlPointTypes,
          );

      _editSelectedLineAgain(
        changedPoints.isEmpty ? change.endControlPointTypes : changedPoints,
      );
    }
  }

  /// Selects the visible elements of [mpIDs] that are still in the drawing.
  /// Only the elements of the active scrap can be selected: when none of them
  /// is in it, the scrap of the first one becomes the active one. Without
  /// points, lines and areas, selects the scraps.
  @action
  void _selectChangedElements(Set<int> mpIDs) {
    final List<THElement> scraps = <THElement>[];
    final List<THElement> elements = <THElement>[];

    for (final THElement element
        in MPCommandChangedElementsAux.selectableElements(
          mpIDs,
          th2File: _th2File,
        )) {
      if (element is THScrap) {
        scraps.add(element);
      } else if (hideElementController.isElementVisible(element.mpID) &&
          hideElementController.isScrapVisible(element.parentMPID)) {
        elements.add(element);
      }
    }

    if (elements.isEmpty) {
      if (scraps.isNotEmpty) {
        selectionController.clearSelectedScraps();
        for (final THElement scrap in scraps) {
          selectionController.toggleSelectedScrap(scrap.mpID);
        }
      }

      return;
    }

    elementEditController.updateControllersAfterElementEditPartial();

    if (!elements.any(isFromActiveScrap)) {
      setActiveScrap(elements.first.parentMPID);
    }

    selectionController.setSelectedElements(
      elements.where(isFromActiveScrap).toList(),
      setState: true,
    );
  }

  /// Goes back to editing the selected line, and selects the end and control
  /// points of [endControlPointTypes] that it still has.
  @action
  void _editSelectedLineAgain(
    Map<int, MPEndControlPointType> endControlPointTypes,
  ) {
    stateController.setState(MPTH2FileEditStateType.editSingleLine);

    for (final THLineSegment lineSegment
        in selectionController.getSelectedLine().getLineSegments(_th2File)) {
      final MPEndControlPointType? type =
          endControlPointTypes[lineSegment.mpID];

      if (type == null) {
        continue;
      }

      /// An end point stays selected when its line segment changes between
      /// straight and Bézier curve.
      if (MPElementEditAux.isEndPoint(type)) {
        selectionController.addSelectedEndPoints(<THLineSegment>[lineSegment]);
      } else if (lineSegment is THBezierCurveLineSegment) {
        selectionController.addSelectedEndControlPoint(
          MPSelectableEndControlPoint(
            lineSegment: lineSegment,
            position: (type == MPEndControlPointType.controlPoint1)
                ? lineSegment.controlPoint1.coordinates
                : lineSegment.controlPoint2.coordinates,
            type: type,
            th2fileEditController: this as TH2FileEditController,
          ),
        );
      }
    }

    selectionController.updateSelectableEndAndControlPoints();
    triggerEditLineRedraw();
  }

  /// Does nothing in text mode, outside an authorized canvas traversal.
  void undo() {
    if (!isModelMutationAllowed) {
      return;
    }

    final _TH2HistoryChange? change = _changeOfStep(
      undoRedoController.nextUndo,
    );

    undoRedoController.undo();
    _undoRedoDone();
    _selectChange(change);
  }

  /// Does nothing in text mode, outside an authorized canvas traversal.
  void redo() {
    if (!isModelMutationAllowed) {
      return;
    }

    final _TH2HistoryChange? change = _changeOfStep(
      undoRedoController.nextRedo,
    );

    undoRedoController.redo();
    _undoRedoDone();
    _selectChange(change);
  }

  int get undoCount => undoRedoController.undoCount;

  void revertLastUndoWithoutRedo() {
    undoRedoController.revertLastUndoWithoutRedo();
    updateUndoRedoStatus();
  }

  Future<void> openInteractiveLineSimplificationDialog() async {
    if (isInteractiveLineSimplificationDialogOpen.value) {
      return;
    }

    final bool canOpen =
        hasSelectedLines ||
        (stateController.state is MPTH2FileEditStateEditSingleLine);

    if (!canOpen) {
      return;
    }

    overlayWindowController.clearOverlayWindows();

    elementEditController.startInteractiveLineSimplification();
    isInteractiveLineSimplificationDialogOpen.value = true;

    final BuildContext context = getTH2FileWidgetBuildContext();
    final bool opensInPanel = mpLocator.mpWindowHost.supportsDetachedPanels;
    final MPInteractiveLineSimplificationDialogResult? result =
        await showDialog<MPInteractiveLineSimplificationDialogResult>(
          context: context,
          barrierDismissible: !opensInPanel,
          barrierColor: opensInPanel ? Colors.transparent : null,
          useSafeArea: !opensInPanel,
          builder: (BuildContext dialogContext) {
            return opensInPanel
                ? MPDetachedLineSimplificationWidget(
                    th2FileEditController: this as TH2FileEditController,
                  )
                : MPInteractiveLineSimplificationDialogWidget(
                    th2FileEditController: this as TH2FileEditController,
                    onResult: Navigator.of(dialogContext).pop,
                  );
          },
        );

    final MPInteractiveLineSimplificationDialogResult finalResult =
        result ?? MPInteractiveLineSimplificationDialogResult.close;

    switch (finalResult) {
      case MPInteractiveLineSimplificationDialogResult.close:
        elementEditController.finishInteractiveLineSimplification();
      case MPInteractiveLineSimplificationDialogResult.cancel:
        elementEditController.cancelInteractiveLineSimplification();
    }

    isInteractiveLineSimplificationDialogOpen.value = false;
  }

  /// Sets where the zoom loupe centers its view. A [position] outside the
  /// drawing area, such as [mpMousePositionOutsideCanvas] or a drag that
  /// left it, is ignored: the loupe keeps showing the last focus.
  @action
  void performSetLoupeFocus(Offset position) {
    if (!_screenBoundingBox.contains(position)) {
      return;
    }

    _loupeFocus = position;
  }

  @action
  void performStartLoupeDrag() {
    _loupeDragRect = loupeRect;
  }

  @action
  void performUpdateLoupeDrag(Offset delta) {
    final Rect? dragRect = _loupeDragRect;

    if (dragRect == null) {
      return;
    }

    _loupeDragRect = MPLoupeAux.clampRect(dragRect.shift(delta), _screenSize);
  }

  /// Ends a drag of the zoom loupe's grip, saving where the loupe was left.
  @action
  void performEndLoupeDrag() {
    final Rect? dragRect = _loupeDragRect;

    if (dragRect == null) {
      return;
    }

    mpLocator.mpSettingsController.setString(
      MPSettingID.Internal_LoupePosition,
      MPLoupeAux.formatPosition(MPLoupeAux.fractionFor(dragRect, _screenSize)),
    );
    _loupeDragRect = null;
  }

  /// Puts the zoom loupe back in its default place.
  @action
  void performResetLoupePosition() {
    mpLocator.mpSettingsController.setString(
      MPSettingID.Internal_LoupePosition,
      '',
    );
  }

  @action
  void performSetMousePosition(Offset position) {
    _mousePosition = position;
    _isMousePositionOnCanvas = (position != mpMousePositionOutsideCanvas);
    _isMousePositionOutsideCanvas = !_isMousePositionOnCanvas;
    stateController.state.setCursor();
  }

  /// Works out the mouse pointer again after the frame, once for all the
  /// changes made until then.
  void _scheduleCursorRefresh() {
    if (_isCursorRefreshScheduled || !_isMousePositionOnCanvas) {
      return;
    }

    _isCursorRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      _isCursorRefreshScheduled = false;

      if (_disposed || !_isMousePositionOnCanvas) {
        return;
      }

      stateController.state.setCursor();
    });
  }

  /// The mouse position isn't updated during a drag: this is where it ends.
  /// Outside the drawing area, the last position remains.
  void performSetMousePositionAfterDrag(Offset position) {
    if (_isMousePositionOnCanvas && _screenBoundingBox.contains(position)) {
      performSetMousePosition(position);
    }
  }

  @action
  void executeMPCommandList(
    List<MPCommand> commandList,
    MPMultipleElementsCommandCompletionType completionType,
  ) {
    for (final MPCommand command in commandList) {
      command.execute(this as TH2FileEditController);
    }

    switch (completionType) {
      case MPMultipleElementsCommandCompletionType.elementsEdited:
      case MPMultipleElementsCommandCompletionType.elementsListChanged:
      case MPMultipleElementsCommandCompletionType.optionsEdited:
      case MPMultipleElementsCommandCompletionType.lineSegmentsEdited:
        elementEditController.updateControllersAfterElementEditPartial();
    }
  }

  @action
  void setFilename(String filename) {
    _th2File.filename = filename;

    updateCurrentScrapName();
  }

  /// Updates the displayed scrap name to match the active scrap.
  @action
  void updateCurrentScrapName() {
    if (_activeScrapID > 0) {
      final THScrap scrap = _th2File.scrapByMPID(_activeScrapID);

      _currentScrapName = scrap.thID;
    } else {
      _currentScrapName = '';
    }
  }

  @action
  void setMovingMousePosition(Offset? position) {
    _movingMousePosition = position;
  }

  @action
  void updateEnableSelectButton() {
    final bool newEnableSelectButton = selectionController
        .getMPSelectableElements()
        .isNotEmpty;

    if (newEnableSelectButton == _enableSelectButton) {
      return;
    }

    _enableSelectButton = newEnableSelectButton;
  }

  double getScrapBackgroundPaddingOnCanvas() {
    final Rect fileBoundingBox = _th2File.getBoundingBox(
      this as TH2FileEditController,
    )!;
    final double largerDimension = max(
      fileBoundingBox.width,
      fileBoundingBox.height,
    );
    final double canvasPadding = largerDimension * mpScrapBackgroundPadding;

    return canvasPadding;
  }

  GlobalKey<State<StatefulWidget>> getTH2FileWidgetGlobalKey() {
    if (!overlayWindowController.globalKeyWidgetKeyByType.containsKey(
      MPGlobalKeyWidgetType.th2FileWidget,
    )) {
      throw Exception(
        'At TH2FileEditController.getTH2FileWidgetGlobalKey(): TH2FileWidget global key not found in overlayWindowController.',
      );
    }

    return overlayWindowController
        .globalKeyWidgetKeyByType[MPGlobalKeyWidgetType.th2FileWidget]!;
  }

  /// Moves the mouse pointer to [canvasPosition], unless it is outside the
  /// visible part of the canvas.
  void movePointerToCanvasPosition(Offset canvasPosition) {
    final RenderObject? canvasRenderObject = overlayWindowController
        .globalKeyWidgetKeyByType[MPGlobalKeyWidgetType.th2FileWidget]
        ?.currentContext
        ?.findRenderObject();
    final Offset screenPosition = offsetCanvasToScreen(canvasPosition);

    if ((canvasRenderObject is! RenderBox) ||
        !canvasRenderObject.size.contains(screenPosition)) {
      return;
    }

    MPDesktopAux.movePointer(canvasRenderObject.localToGlobal(screenPosition));
  }

  BuildContext getTH2FileWidgetBuildContext() {
    final GlobalKey<State<StatefulWidget>> globalKey =
        getTH2FileWidgetGlobalKey();

    if (globalKey.currentContext == null) {
      throw Exception(
        'At TH2FileEditController.getTH2FileWidgetBuildContext(): TH2FileWidget global key context is null.',
      );
    }

    return globalKey.currentContext!;
  }
}

class TH2FileEditControllerCreateResult {
  final bool isSuccessful;
  final List<String> errors;
  final List<TH2FileProblem> problems;

  TH2FileEditControllerCreateResult(
    this.isSuccessful,
    this.errors, [
    this.problems = const <TH2FileProblem>[],
  ]);
}

/// A position in a TH2 text: 0-based line and column, and its offset.
class _TH2TextPosition {
  final int line;

  final int column;

  final int offset;

  const _TH2TextPosition._(this.line, this.column, this.offset);

  /// The start offset of each line of [text].
  static List<int> _lineStarts(String text) {
    final List<int> starts = <int>[0];

    for (int index = 0; index < text.length; index++) {
      if (text.codeUnitAt(index) == 0x0A) {
        starts.add(index + 1);
      }
    }

    return starts;
  }

  /// The length of [line]'s content, without its line ending.
  static int _contentLength(String text, List<int> starts, int line) {
    final int start = starts[line];
    int end = (line + 1 < starts.length) ? starts[line + 1] : text.length;

    if ((end > start) && (text.codeUnitAt(end - 1) == 0x0A)) {
      end--;
    }
    if ((end > start) && (text.codeUnitAt(end - 1) == 0x0D)) {
      end--;
    }

    return end - start;
  }

  /// [line], clamped to the text, at [column] clamped to its content.
  factory _TH2TextPosition.at(String text, int line, int column) {
    final List<int> starts = _lineStarts(text);
    final int clampedLine = line.clamp(0, starts.length - 1);
    final int clampedColumn = column.clamp(
      0,
      _contentLength(text, starts, clampedLine),
    );

    return _TH2TextPosition._(
      clampedLine,
      clampedColumn,
      starts[clampedLine] + clampedColumn,
    );
  }

  /// [line], clamped to the text, at its first non-blank column.
  factory _TH2TextPosition.atFirstNonBlank(String text, int line) {
    final List<int> starts = _lineStarts(text);
    final int clampedLine = line.clamp(0, starts.length - 1);
    final int start = starts[clampedLine];
    final int length = _contentLength(text, starts, clampedLine);
    int column = 0;

    while ((column < length) &&
        ((text.codeUnitAt(start + column) == 0x20) ||
            (text.codeUnitAt(start + column) == 0x09))) {
      column++;
    }

    return _TH2TextPosition._(clampedLine, column, start + column);
  }
}
