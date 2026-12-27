// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

/// The commands that nearly every state has.
mixin MPTH2FileEditStateKeyDownMixin on MPTH2FileEditState {
  @override
  bool onKeyDownEvent(KeyDownEvent event) => performCommandOfKeys(event);

  @override
  VoidCallback? commandAction(MPShortcut command) {
    switch (command) {
      case MPShortcut.addArea:
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addArea,
          );
        };
      case MPShortcut.selectAll:
        return () {
          onSelectAll();
        };
      case MPShortcut.selectTool:
        return () {
          selectionController.setSelectionState();
        };
      case MPShortcut.addScrap:
        return () {
          th2FileEditController.elementEditController.addScrap();
        };
      case MPShortcut.nextScrap:
        return () {
          th2FileEditController.toggleToNextAvailableScrap();
        };
      case MPShortcut.toggleActiveScrapExpanded:
        return () {
          mpLocator.thProjectTreeUIController.toggleActiveTH2ScrapExpanded(
            th2FileEditController.th2File.filename,
          );
        };
      case MPShortcut.toggleAllScrapsExpanded:
        return () {
          mpLocator.thProjectTreeUIController.toggleAllTH2ScrapsExpanded(
            th2FileEditController.th2File.filename,
          );
        };
      case MPShortcut.addFreehandLine:
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addFreehandLine,
          );
        };
      case MPShortcut.toggleGrids:
        return () {
          th2FileEditController.elementEditController
              .toggleAllGridsVisibility();
        };
      case MPShortcut.toggleHidden:
        return () {
          th2FileEditController.hideElementController
              .performHideSelectedOrClearHidden();
        };
      case MPShortcut.toggleImages:
        return () {
          th2FileEditController.elementEditController
              .toggleAllImagesVisibility();
        };
      case MPShortcut.changeImage:
        return () {
          th2FileEditController.overlayWindowController.toggleOverlayWindow(
            MPWindowType.changeImage,
          );
        };
      case MPShortcut.addImage:
        return () {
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
        };
      case MPShortcut.addLine:
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addLine,
          );
        };
      case MPShortcut.editLine when selectionController.isSingleLineSelected():
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.editSingleLine,
          );
        };
      case MPShortcut.addPoint:
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addPoint,
          );
        };
      case MPShortcut.toggleDirectionTicks:
        return () {
          th2FileEditController
              .toggleShowDirectionTicksOnNonSelectedLinesSetting();
        };
      case MPShortcut.runTherion:
        return () {
          th2FileEditController.stateController.onButtonPressed(
            MPButtonType.runTherion,
          );
        };
      case MPShortcut.paste:
        return () {
          th2FileEditController.copyPasteController.pasteElements();
        };
      case MPShortcut.redo when th2FileEditController.hasRedo:
        return () {
          th2FileEditController.requestRedo();
        };
      case MPShortcut.undo when th2FileEditController.hasUndo:
        return () {
          th2FileEditController.requestUndo();
        };
      case MPShortcut.toggleLoupe:
        return () {
          th2FileEditController.toggleShowLoupeSetting();
        };
      case MPShortcut.toggleSnap:
        return () {
          th2FileEditController.toggleEnableSnapSetting();
        };
      case MPShortcut.remove:
        return () {
          selectionController.removeSelected();
        };
      case MPShortcut.close:
        return () {
          selectionController.deselectAllElements();
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.selectEmptySelection,
          );
        };
      case MPShortcut.zoomOneToOne:
        return () {
          th2FileEditController.zoomOneToOne();
        };
      case MPShortcut.zoomToSelection
          when selectionController.mpSelectedElementsLogical.isNotEmpty:
        return () {
          th2FileEditController.zoomToFit(
            zoomFitToType: MPZoomToFitType.selection,
          );
        };
      case MPShortcut.zoomToScrap:
        return () {
          th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
        };
      case MPShortcut.zoomToFile:
        return () {
          th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
        };
      case MPShortcut.zoomToSelectionWindow:
        return () {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.selectionWindowZoom,
          );
        };
      case MPShortcut.zoomIn:
        return () {
          th2FileEditController.zoomIn(fineZoom: false);
        };
      case MPShortcut.zoomOut:
        return () {
          th2FileEditController.zoomOut(fineZoom: false);
        };
      default:
        return null;
    }
  }
}
