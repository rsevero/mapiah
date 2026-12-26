// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditStateKeyDownMixin on MPTH2FileEditState {
  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    return _onKeyDownEvent(event);
  }

  bool _onKeyDownEvent(KeyDownEvent event) {
    final bool isAltPressed = MPInteractionAux.isAltPressed();
    final bool isCtrlOrMetaPressed = MPInteractionAux.isCtrlOrMetaPressed();
    final bool isMainModifierPressed = MPInteractionAux.isMainModifierPressed();
    final bool isShiftPressed = MPInteractionAux.isShiftPressed();

    bool keyProcessed = false;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyA:
        if (!isCtrlOrMetaPressed && !isAltPressed && !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addArea,
          );
          keyProcessed = true;
        } else if (isMainModifierPressed && !isAltPressed && !isShiftPressed) {
          onSelectAll();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyC:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          selectionController.setSelectionState();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyK:
        if (!isCtrlOrMetaPressed && !isShiftPressed) {
          if (isAltPressed) {
            th2FileEditController.toggleToNextAvailableScrap();
          } else {
            th2FileEditController.elementEditController.addScrap();
          }
          keyProcessed = true;
        } else if (!isCtrlOrMetaPressed) {
          final THProjectTreeUIController treeUIController =
              mpLocator.thProjectTreeUIController;
          final String th2FilePath = th2FileEditController.th2File.filename;

          if (isAltPressed) {
            treeUIController.toggleAllTH2ScrapsExpanded(th2FilePath);
          } else {
            treeUIController.toggleActiveTH2ScrapExpanded(th2FilePath);
          }
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyF:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addFreehandLine,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyG:
        if (isMainModifierPressed && !isAltPressed && !isShiftPressed) {
          th2FileEditController.elementEditController
              .toggleAllGridsVisibility();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyH:
        if (isMainModifierPressed && !isAltPressed && !isShiftPressed) {
          th2FileEditController.hideElementController
              .performHideSelectedOrClearHidden();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyI:
        if (isMainModifierPressed) {
          if (!isAltPressed && !isShiftPressed) {
            th2FileEditController.elementEditController
                .toggleAllImagesVisibility();
            keyProcessed = true;
          }
        } else if (!isCtrlOrMetaPressed) {
          if (!isShiftPressed) {
            if (isAltPressed) {
              th2FileEditController.overlayWindowController.toggleOverlayWindow(
                MPWindowType.changeImage,
              );
            } else {
              unawaited(
                th2FileEditController.elementEditController
                    .addImage()
                    .catchError((Object error, StackTrace stackTrace) {
                      mpLocator.mpLog.e(
                        'Failed to add an image',
                        error: error,
                        stackTrace: stackTrace,
                      );
                    }),
              );
            }
            keyProcessed = true;
          }
        }
      case LogicalKeyboardKey.keyL:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addLine,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyN:
        if (!isAltPressed &&
            !isCtrlOrMetaPressed &&
            !isShiftPressed &&
            (th2FileEditController
                    .selectionController
                    .mpSelectedElementsLogical
                    .length ==
                1) &&
            (th2FileEditController
                    .selectionController
                    .mpSelectedElementsLogical
                    .values
                    .toList()
                    .first
                is MPSelectedLine)) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.editSingleLine,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyP:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addPoint,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyR:
        if (isMainModifierPressed && isAltPressed && !isShiftPressed) {
          th2FileEditController
              .toggleShowDirectionTicksOnNonSelectedLinesSetting();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyT:
        if (!isAltPressed && !isShiftPressed && !isCtrlOrMetaPressed) {
          th2FileEditController.stateController.onButtonPressed(
            MPButtonType.runTherion,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyV:
        if (isMainModifierPressed && !isAltPressed && !isShiftPressed) {
          th2FileEditController.copyPasteController.pasteElements();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyZ:
        if (isMainModifierPressed && !isAltPressed) {
          if (isShiftPressed) {
            if (th2FileEditController.hasRedo) {
              th2FileEditController.redo();
              keyProcessed = true;
            }
          } else if (th2FileEditController.hasUndo) {
            th2FileEditController.undo();
            keyProcessed = true;
          }
        } else if (isMainModifierPressed && isAltPressed && !isShiftPressed) {
          th2FileEditController.toggleShowLoupeSetting();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.backspace:
      case LogicalKeyboardKey.delete:
        if (!MPInteractionAux.isAnyModifierPressed()) {
          selectionController.removeSelected();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.escape:
        if (!MPInteractionAux.isAnyModifierPressed()) {
          selectionController.deselectAllElements();
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.selectEmptySelection,
          );
          keyProcessed = true;
        }
    }

    if (keyProcessed) {
      return true;
    }

    if (isAltPressed || isCtrlOrMetaPressed) {
      return false;
    }

    /// Shift is allowed: most layouts need it to type '+' and '_', and some to
    /// type the digits.
    switch (event.character) {
      case '1':
        th2FileEditController.zoomOneToOne();
        keyProcessed = true;
      case '2':
        if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
          th2FileEditController.zoomToFit(
            zoomFitToType: MPZoomToFitType.selection,
          );
          keyProcessed = true;
        }
      case '3':
        th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
        keyProcessed = true;
      case '4':
        th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
        keyProcessed = true;
      case '5':
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.selectionWindowZoom,
        );
        keyProcessed = true;

      case '=':
      case '+':
        th2FileEditController.zoomIn(fineZoom: false);
        keyProcessed = true;
      case '-':
      case '_':
        th2FileEditController.zoomOut(fineZoom: false);
        keyProcessed = true;
    }

    return keyProcessed;
  }
}
