// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
library;

import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_image_transform_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_lsize_orientation_aux.dart';
import 'package:mapiah/src/auxiliary/mp_mouse_cursor_aux.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_area_line_creation_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_user_interaction_controller.dart';
import 'package:mapiah/src/controllers/types/mp_pan_mouse_button.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/parts/th_double_part.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/elements/types/mp_pla_type_subtype.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/painters/types/mp_selection_handle_type.dart';
import 'package:mapiah/src/painters/types/mp_lsize_orientation_info.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:material_ui/material_ui.dart';

part 'mixins/mp_th2_file_edit_page_alt_click_mixin.dart';
part 'mixins/mp_th2_file_edit_page_simplify_line_mixin.dart';
part 'mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart';
part 'mixins/mp_th2_file_edit_page_state_add_line_to_area_mixin.dart';
part 'mixins/mp_th2_file_edit_state_clear_selection_on_exit_mixin.dart';
part 'mixins/mp_th2_file_edit_state_get_selected_elements_mixin.dart';
part 'mixins/mp_th2_file_edit_state_key_down_mixin.dart';
part 'mixins/mp_th2_file_edit_state_line_segment_options_edit_mixin.dart';
part 'mixins/mp_th2_file_edit_state_move_canvas_mixin.dart';
part 'mixins/mp_th2_file_edit_state_move_modifiers_mixin.dart';
part 'mixins/mp_th2_file_edit_state_options_edit_mixin.dart';
part 'mixins/mp_th2_file_edit_state_reset_area_border_cycle_mixin.dart';
part 'mp_th2_file_edit_state_add_area.dart';
part 'mp_th2_file_edit_state_add_freehand_line.dart';
part 'mp_th2_file_edit_state_add_line_to_area.dart';
part 'mp_th2_file_edit_state_add_line.dart';
part 'mp_th2_file_edit_state_add_point.dart';
part 'mp_th2_file_edit_state_edit_single_line.dart';
part 'mp_th2_file_edit_state_element_rotate.dart';
part 'mp_th2_file_edit_state_image_move_scale.dart';
part 'mp_th2_file_edit_state_image_operation.dart';
part 'mp_th2_file_edit_state_image_rotate.dart';
part 'mp_th2_file_edit_state_moving_bezier_curve.dart';
part 'mp_th2_file_edit_state_moving_elements.dart';
part 'mp_th2_file_edit_state_moving_end_control_points.dart';
part 'mp_th2_file_edit_state_moving_single_control_point.dart';
part 'mp_th2_file_edit_state_select_empty_selection.dart';
part 'mp_th2_file_edit_state_select_non_empty_selection.dart';
part 'mp_th2_file_edit_state_selection_window_zoom.dart';
part 'types/mp_th2_file_edit_state_type.dart';

abstract class MPTH2FileEditState {
  final TH2FileEditController th2FileEditController;
  final TH2FileEditElementEditController elementEditController;
  final TH2FileEditSelectionController selectionController;
  final TH2FileEditSnapController snapController;
  final TH2FileEditUserInteractionController userInteractionController;
  final TH2File th2File;
  MPTH2FileEditStateType get type;

  MPTH2FileEditState({required this.th2FileEditController})
    : elementEditController = th2FileEditController.elementEditController,
      selectionController = th2FileEditController.selectionController,
      snapController = th2FileEditController.snapController,
      userInteractionController =
          th2FileEditController.userInteractionController,
      th2File = th2FileEditController.th2File;

  /// What [command] does to the drawing order of [ids], or `null` when it is
  /// about something else or there is nothing to order.
  VoidCallback? drawingOrderCommandAction(MPShortcut command, List<int> ids) {
    if (ids.isEmpty) {
      return null;
    }

    return switch (command) {
      MPShortcut.bringForward => () => elementEditController.bringForward(
        elementMPIDs: ids,
      ),
      MPShortcut.sendBackward => () => elementEditController.sendBackward(
        elementMPIDs: ids,
      ),
      MPShortcut.bringToFront => () => elementEditController.bringToFront(
        elementMPIDs: ids,
      ),
      MPShortcut.sendToBack => () => elementEditController.sendToBack(
        elementMPIDs: ids,
      ),
      _ => null,
    };
  }

  static MPTH2FileEditState getState({
    required MPTH2FileEditStateType type,
    required TH2FileEditController th2FileEditController,
    int? imageMPID,
  }) {
    switch (type) {
      case MPTH2FileEditStateType.addArea:
        return MPTH2FileEditStateAddArea(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.addFreehandLine:
        return MPTH2FileEditStateAddFreehandLine(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.addLine:
        return MPTH2FileEditStateAddLine(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.addLineToArea:
        return MPTH2FileEditStateAddLineToArea(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.addPoint:
        return MPTH2FileEditStateAddPoint(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.elementRotate:
        return MPTH2FileEditStateElementRotate(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.editSingleLine:
        return MPTH2FileEditStateEditSingleLine(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.imageMoveScale:
        return MPTH2FileEditStateImageMoveScale(
          th2FileEditController: th2FileEditController,
          imageMPID: imageMPID!,
        );
      case MPTH2FileEditStateType.imageRotate:
        return MPTH2FileEditStateImageRotate(
          th2FileEditController: th2FileEditController,
          imageMPID: imageMPID!,
        );
      case MPTH2FileEditStateType.movingBezierCurve:
        return MPTH2FileEditStateMovingBezierCurve(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.movingElements:
        return MPTH2FileEditStateMovingElements(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.movingEndControlPoints:
        return MPTH2FileEditStateMovingEndControlPoints(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.movingSingleControlPoint:
        return MPTH2FileEditStateMovingSingleControlPoint(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.selectEmptySelection:
        return MPTH2FileEditStateSelectEmptySelection(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.selectionWindowZoom:
        return MPTH2FileEditStateSelectionWindowZoom(
          th2FileEditController: th2FileEditController,
        );
      case MPTH2FileEditStateType.selectNonEmptySelection:
        return MPTH2FileEditStateSelectNonEmptySelection(
          th2FileEditController: th2FileEditController,
        );
    }
  }

  static bool isImageOperationType(MPTH2FileEditStateType type) {
    switch (type) {
      case MPTH2FileEditStateType.imageMoveScale:
      case MPTH2FileEditStateType.imageRotate:
        return true;
      default:
        return false;
    }
  }

  static bool isAddElementType(MPTH2FileEditStateType type) {
    switch (type) {
      case MPTH2FileEditStateType.addArea:
      case MPTH2FileEditStateType.addFreehandLine:
      case MPTH2FileEditStateType.addLine:
      case MPTH2FileEditStateType.addLineToArea:
      case MPTH2FileEditStateType.addPoint:
        return true;
      default:
        return false;
    }
  }

  void setCursor() {
    th2FileEditController.setCanvasCursor(SystemMouseCursors.basic);
  }

  /// Whether the mouse pointer shows what is under it: it is over the canvas
  /// and no selection window is being drawn.
  bool get isPointerShowingWhatIsUnder =>
      th2FileEditController.isMousePositionOnCanvas &&
      !th2FileEditController.showSelectionWindow;

  bool get keepOverlayOpenOnCanvasClick => false;

  bool shouldKeepOverlayOpenOnCanvasPointerUp(
    PointerUpEvent event, {
    required bool wasDragging,
  }) {
    return keepOverlayOpenOnCanvasClick;
  }

  void updateStatusBarMessage() {}

  void onPrimaryButtonPointerDown(PointerDownEvent event) {}

  void onSecondaryButtonPointerDown(PointerDownEvent event) {}

  void onTertiaryButtonPointerDown(PointerDownEvent event) {}

  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {}

  void onSecondaryButtonDragUpdate(PointerMoveEvent event) {}

  void onTertiaryButtonDragUpdate(PointerMoveEvent event) {}

  void onPrimaryButtonDragEnd(PointerUpEvent event) {}

  /// Called when the primary pointer is cancelled instead of reaching a
  /// normal pointer-up (focus loss, gesture-arena cancellation, interrupted
  /// touch/stylus input). Default no-op; states with a transient in-progress
  /// action (e.g. freehand line capture) must override this to abandon it
  /// without committing a partial result.
  void onPrimaryButtonPointerCancel(PointerCancelEvent event) {}

  void onSecondaryButtonDragEnd(PointerUpEvent event) {}

  void onTertiaryButtonDragEnd(PointerUpEvent event) {}

  Future<void> onPrimaryButtonClick(PointerUpEvent event) {
    return Future.value();
  }

  Future<void> onPrimaryButtonDoubleClick(PointerUpEvent event) {
    return Future.value();
  }

  void onSecondaryButtonClick(PointerUpEvent event) {}

  void onTertiaryButtonClick(PointerUpEvent event) {}

  void onTertiaryButtonScroll(PointerScrollEvent event) {}

  void onTrackpadPanZoomStart(PointerPanZoomStartEvent event) {}

  void onTrackpadPanZoomUpdate(PointerPanZoomUpdateEvent event) {}

  void onTrackpadPanZoomEnd(PointerPanZoomEndEvent event) {}

  void onDeselectAll() {}

  /// What [command] does in this state, or `null` when the state doesn't have
  /// it. The keys and the menu bar of macOS both use it, so that a command
  /// does the same by either.
  ///
  /// A command can be here and still have nothing to do, as its keys count as
  /// used anyway: see [isCommandUseful].
  VoidCallback? commandAction(MPShortcut command) => null;

  /// Whether [command], one the state has, would change something now, as the
  /// buttons of the drawing area tell by being enabled.
  bool isCommandUseful(MPShortcut command) {
    switch (command) {
      case MPShortcut.undo:
        return th2FileEditController.hasUndo;
      case MPShortcut.redo:
        return th2FileEditController.hasRedo;
      case MPShortcut.paste:
        return th2FileEditController.hasClipboardContent;
      case MPShortcut.nextScrap:
        return th2File.scrapMPIDs.length > 1;
      case MPShortcut.toggleImages:
        return th2File.getImages().isNotEmpty;
      case MPShortcut.toggleGrids:
        return th2File.getImages().any(
          (MPRuntimeImageInsertConfigMixin image) => image.asXVIImage != null,
        );
      case MPShortcut.toggleHidden:
        return selectionController.mpSelectedElementsLogical.isNotEmpty ||
            !th2FileEditController.hideElementController.allElementsVisible;
      case MPShortcut.remove:
      case MPShortcut.zoomToSelection:
        return selectionController.mpSelectedElementsLogical.isNotEmpty;
      case MPShortcut.convertToBezier:
      case MPShortcut.convertToStraight:
      case MPShortcut.toggleClose:
      case MPShortcut.toggleReverse:
      case MPShortcut.toggleSmooth:
      case MPShortcut.simplifyLines:
      case MPShortcut.simplifyLinesInteractively:
      case MPShortcut.simplifyLinesToBezier:
      case MPShortcut.simplifyLinesToStraight:
        return th2FileEditController.hasSelectedLines;
      case MPShortcut.toggleBorder:
        return selectionController.mpSelectedElementsLogical.values
            .whereType<MPSelectedLine>()
            .any(
              (MPSelectedLine line) =>
                  th2File.lineByMPID(line.mpID).lineType == THLineType.slope,
            );
      case MPShortcut.joinLines:
      case MPShortcut.splitLinesAtCrossings:
        return th2FileEditController.hasAtLeastTwoSelectedLines;
      case MPShortcut.createMapConnectionLines:
        return selectionController.mpSelectedElementsLogical.values.any((
          MPSelectedElement selected,
        ) {
          final THElement element = selected.originalElementClone;

          return (element is THPoint) &&
              (element.pointType == THPointType.section);
        });
      case MPShortcut.mergeAreas:
        return th2FileEditController.canMergeAreas;
      case MPShortcut.panToOtherLineEnd:
        return th2FileEditController.isSingleLineSelected;
      default:
        return true;
    }
  }

  /// Does what the keys of [event] ask for. Returns whether the state has
  /// such a command.
  bool performCommandOfKeys(KeyDownEvent event) {
    for (final MPShortcut command in MPShortcut.values) {
      if (!command.matches(event)) {
        continue;
      }

      final VoidCallback? action = commandAction(command);

      if (action != null) {
        action();

        return true;
      }
    }

    return false;
  }

  /// Whether the state used the key.
  bool onKeyDownEvent(KeyDownEvent event) => false;

  /// Whether the state repeated what the key does.
  bool onKeyRepeatEvent(KeyRepeatEvent event) => false;

  void onKeyUpEvent(KeyUpEvent event) {}

  void onSelectAll() {}

  void onStateEnter(MPTH2FileEditState previousState) {}

  void onStateExit(MPTH2FileEditState nextState) {}

  void onChangeCommandOptionTypeEdited({
    required THCommandOptionType? newOptionType,
    required THCommandOptionType? previousOptionType,
  }) {}

  bool onButtonPressed(MPButtonType buttonType) {
    switch (buttonType) {
      case MPButtonType.addArea:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.addArea,
        );
        return true;
      case MPButtonType.addFreehandLine:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.addFreehandLine,
        );
        return true;
      case MPButtonType.addImage:
        unawaited(
          th2FileEditController.elementEditController.addImage().catchError((
            Object error,
            StackTrace stackTrace,
          ) {
            mpLocator.mpLog.e(
              'Failed to add an image',
              error: error,
              stackTrace: stackTrace,
            );
          }),
        );
        return true;
      case MPButtonType.addLine:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.addLine,
        );
        return true;
      case MPButtonType.addLineSegments:
        elementEditController.applyAddLineSegmentsBetweenSelectedLineSegments();
        return true;
      case MPButtonType.addLineToArea:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.addLineToArea,
        );
        return true;
      case MPButtonType.addPoint:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.addPoint,
        );
        return true;
      case MPButtonType.addScrap:
        th2FileEditController.elementEditController.addScrap();
        return true;
      case MPButtonType.changeScrap:
        th2FileEditController.toggleToNextAvailableScrap();
        return true;
      case MPButtonType.convertLineSegmentsToBezier:
        th2FileEditController.userInteractionController
            .prepareConvertLineSegmentsType(
              selectedLineSegmentType:
                  MPSelectedLineSegmentType.bezierCurveLineSegment,
            );
        return true;
      case MPButtonType.convertLineSegmentsToStraight:
        th2FileEditController.userInteractionController
            .prepareConvertLineSegmentsType(
              selectedLineSegmentType:
                  MPSelectedLineSegmentType.straightLineSegment,
            );
        return true;
      case MPButtonType.copyElements:
        th2FileEditController.copyPasteController.copySelectedElements();
        return true;
      case MPButtonType.createMapConnectionLines:
        return false;
      case MPButtonType.cutElements:
        th2FileEditController.copyPasteController.cutSelectedElements();
        return true;
      case MPButtonType.duplicateElements:
        th2FileEditController.copyPasteController.duplicateSelectedElements();
        return true;
      case MPButtonType.joinLinesAtCoincidingExtremities:
        th2FileEditController.splitMergeController
            .prepareJoinLinesAtCoincidingExtremities();
        return true;
      case MPButtonType.mergeAreas:
        th2FileEditController.splitMergeController.prepareMergeAreas();
        return true;
      case MPButtonType.mirrorImageHorizontally:
        th2FileEditController.moveScaleRotateElementController
            .mirrorImageHorizontally(
              (th2FileEditController.stateController.state
                      as MPTH2FileEditStateImageOperation)
                  .imageMPID,
            );
        return true;
      case MPButtonType.mirrorImageVertically:
        th2FileEditController.moveScaleRotateElementController
            .mirrorImageVertically(
              (th2FileEditController.stateController.state
                      as MPTH2FileEditStateImageOperation)
                  .imageMPID,
            );
        return true;
      case MPButtonType.nodeEdit:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.editSingleLine,
        );
        return true;
      case MPButtonType.openOptionWindow:
        th2FileEditController.optionEditController.showOptionsOverlayWindow();
        return true;
      case MPButtonType.panToOtherLineEnd:
        th2FileEditController.performPanToOtherLineEnd();
        return true;
      case MPButtonType.pasteElements:
        th2FileEditController.copyPasteController.pasteElements();
        return true;
      case MPButtonType.redo:
        th2FileEditController.requestRedo();
        return true;
      case MPButtonType.remove:
        selectionController.removeSelected();
        return true;
      case MPButtonType.reverseLine:
        elementEditController.toggleSelectedLinesReverseOption();
        return true;
      case MPButtonType.toggleClose:
        elementEditController.toggleSelectedLinesCloseOption();
        return true;
      case MPButtonType.runTherion:
        MPDialogAux.rerunTherionForOpenProject(
          th2FileEditController.getTH2FileWidgetBuildContext(),
          window: mpLocator.mpGeneralController.windowForFile(
            th2FileEditController.filename,
          ),
        );
        return true;
      case MPButtonType.select:
        selectionController.setSelectionState();
        return true;
      case MPButtonType.selectAllElements:
        if (th2FileEditController.areAllElementsSelected) {
          selectionController.deselectAllElements();
        } else {
          selectionController.selectAllElements();
        }
        return true;
      case MPButtonType.selectAllEndPoints:
        if (th2FileEditController.areAllEndPointsSelected) {
          selectionController.deselectAllEndPoints();
        } else {
          selectionController.selectAllEndPoints();
        }
        return true;
      case MPButtonType.simplifyLines:
        elementEditController.setLineSimplificationMethod(
          MPLineSimplificationMethod.keepOriginalTypes,
        );
        elementEditController.simplifySelectedLines();
        return true;
      case MPButtonType.simplifyLinesForcingBezier:
        elementEditController.setLineSimplificationMethod(
          MPLineSimplificationMethod.forceBezier,
        );
        elementEditController.simplifySelectedLines();
        return true;
      case MPButtonType.simplifyLinesForcingStraight:
        elementEditController.setLineSimplificationMethod(
          MPLineSimplificationMethod.forceStraight,
        );
        elementEditController.simplifySelectedLines();
        return true;
      case MPButtonType.smoothLineSegments:
        if (th2FileEditController.isInEditSingleLineState) {
          elementEditController.toggleSelectedLinePointsSmoothOption();
        } else {
          elementEditController.toggleSelectedLinesSmoothOption();
        }
        return true;
      case MPButtonType.splitLineAtSelectedEndPoints:
        th2FileEditController.splitMergeController
            .prepareSplitLineAtSelectedEndPoints();
        return true;
      case MPButtonType.splitLinesAtCrossings:
        th2FileEditController.splitMergeController
            .prepareSplitLinesAtCrossings();
        return true;
      case MPButtonType.undo:
        th2FileEditController.requestUndo();
        return true;
      case MPButtonType.zoomAllFile:
        th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
        return true;
      case MPButtonType.zoomAllScrap:
        th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
        return true;
      case MPButtonType.zoomIn:
        th2FileEditController.zoomIn();
        return true;
      case MPButtonType.zoomOneToOne:
        th2FileEditController.zoomOneToOne();
        return true;
      case MPButtonType.zoomOptions:
        return true;
      case MPButtonType.zoomOut:
        th2FileEditController.zoomOut();
        return true;
      case MPButtonType.zoomSelection:
        th2FileEditController.zoomToFit(
          zoomFitToType: MPZoomToFitType.selection,
        );
        return true;
      case MPButtonType.zoomSelectionWindow:
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.selectionWindowZoom,
        );
        return true;
      default:
        return false;
    }
  }
}
