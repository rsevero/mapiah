// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditStateKeyDownMixin on MPTH2FileEditState {
  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    return _onKeyDownEvent(event);
  }

  bool _onKeyDownEvent(KeyDownEvent event) {
    if (MPShortcut.addArea.matches(event)) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.addArea,
      );
    } else if (MPShortcut.selectAll.matches(event)) {
      onSelectAll();
    } else if (MPShortcut.selectTool.matches(event)) {
      selectionController.setSelectionState();
    } else if (MPShortcut.addScrap.matches(event)) {
      th2FileEditController.elementEditController.addScrap();
    } else if (MPShortcut.nextScrap.matches(event)) {
      th2FileEditController.toggleToNextAvailableScrap();
    } else if (MPShortcut.toggleActiveScrapExpanded.matches(event)) {
      mpLocator.thProjectTreeUIController.toggleActiveTH2ScrapExpanded(
        th2FileEditController.th2File.filename,
      );
    } else if (MPShortcut.toggleAllScrapsExpanded.matches(event)) {
      mpLocator.thProjectTreeUIController.toggleAllTH2ScrapsExpanded(
        th2FileEditController.th2File.filename,
      );
    } else if (MPShortcut.addFreehandLine.matches(event)) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.addFreehandLine,
      );
    } else if (MPShortcut.toggleGrids.matches(event)) {
      th2FileEditController.elementEditController.toggleAllGridsVisibility();
    } else if (MPShortcut.toggleHidden.matches(event)) {
      th2FileEditController.hideElementController
          .performHideSelectedOrClearHidden();
    } else if (MPShortcut.toggleImages.matches(event)) {
      th2FileEditController.elementEditController.toggleAllImagesVisibility();
    } else if (MPShortcut.changeImage.matches(event)) {
      th2FileEditController.overlayWindowController.toggleOverlayWindow(
        MPWindowType.changeImage,
      );
    } else if (MPShortcut.addImage.matches(event)) {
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
    } else if (MPShortcut.addLine.matches(event)) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.addLine,
      );
    } else if (MPShortcut.editLine.matches(event)) {
      final Iterable<MPSelectedElement> selectedElements =
          selectionController.mpSelectedElementsLogical.values;

      if ((selectedElements.length != 1) ||
          (selectedElements.first is! MPSelectedLine)) {
        return false;
      }

      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
    } else if (MPShortcut.addPoint.matches(event)) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.addPoint,
      );
    } else if (MPShortcut.toggleDirectionTicks.matches(event)) {
      th2FileEditController.toggleShowDirectionTicksOnNonSelectedLinesSetting();
    } else if (MPShortcut.runTherion.matches(event)) {
      th2FileEditController.stateController.onButtonPressed(
        MPButtonType.runTherion,
      );
    } else if (MPShortcut.paste.matches(event)) {
      th2FileEditController.copyPasteController.pasteElements();
    } else if (MPShortcut.redo.matches(event)) {
      if (!th2FileEditController.hasRedo) {
        return false;
      }

      th2FileEditController.redo();
    } else if (MPShortcut.undo.matches(event)) {
      if (!th2FileEditController.hasUndo) {
        return false;
      }

      th2FileEditController.undo();
    } else if (MPShortcut.toggleLoupe.matches(event)) {
      th2FileEditController.toggleShowLoupeSetting();
    } else if (MPShortcut.remove.matches(event)) {
      selectionController.removeSelected();
    } else if (MPShortcut.close.matches(event)) {
      selectionController.deselectAllElements();
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.selectEmptySelection,
      );
    } else if (MPShortcut.zoomOneToOne.matches(event)) {
      th2FileEditController.zoomOneToOne();
    } else if (MPShortcut.zoomToSelection.matches(event)) {
      if (selectionController.mpSelectedElementsLogical.isEmpty) {
        return false;
      }

      th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.selection);
    } else if (MPShortcut.zoomToScrap.matches(event)) {
      th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
    } else if (MPShortcut.zoomToFile.matches(event)) {
      th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
    } else if (MPShortcut.zoomToSelectionWindow.matches(event)) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.selectionWindowZoom,
      );
    } else if (MPShortcut.zoomIn.matches(event)) {
      th2FileEditController.zoomIn(fineZoom: false);
    } else if (MPShortcut.zoomOut.matches(event)) {
      th2FileEditController.zoomOut(fineZoom: false);
    } else {
      return false;
    }

    return true;
  }
}
