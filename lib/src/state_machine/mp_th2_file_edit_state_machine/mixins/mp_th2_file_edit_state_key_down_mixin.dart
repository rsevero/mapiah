// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditStateKeyDownMixin on MPTH2FileEditState {
  @override
  void onKeyDownEvent(KeyDownEvent event) {
    _onKeyDownEvent(event);
  }

  void _onKeyDownEvent(KeyDownEvent event) {
    final bool isAltPressed = MPInteractionAux.isAltPressed();
    final bool isCtrlPressed = MPInteractionAux.isCtrlPressed();
    final bool isMetaPressed = MPInteractionAux.isMetaPressed();
    final bool isShiftPressed = MPInteractionAux.isShiftPressed();

    bool keyProcessed = false;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyA:
        if (!isCtrlPressed &&
            !isMetaPressed &&
            !isAltPressed &&
            !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addArea,
          );
          keyProcessed = true;
        } else if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          onSelectAll();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyC:
        if (!isAltPressed &&
            !isCtrlPressed &&
            !isMetaPressed &&
            !isShiftPressed) {
          selectionController.setSelectionState();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyK:
        if (!isCtrlPressed && !isMetaPressed && !isShiftPressed) {
          if (isAltPressed) {
            th2FileEditController.toggleToNextAvailableScrap();
          } else {
            th2FileEditController.elementEditController.addScrap();
          }
          keyProcessed = true;
        } else if (isCtrlPressed || isMetaPressed) {
          if (!isAltPressed && !isShiftPressed) {
            final BuildContext? context = th2FileEditController
                .getTH2FileWidgetGlobalKey()
                .currentContext;

            if (context == null) {
              throw Exception(
                'At MPTH2FileEditStateKeyDownMixin._onKeyDownEvent() keyK: unable to get TH file widget context to show help dialog.',
              );
            }

            final AppLocalizations appLocalizations =
                mpLocator.appLocalizations;

            MPDialogAux.showHelpDialog(
              context,
              mpHelpPageKeyboardShortcutsEdit,
              appLocalizations.mapiahKeyboardShortcutsTitle,
            );
            keyProcessed = true;
          }
        }
      case LogicalKeyboardKey.keyF:
        if (!isAltPressed &&
            !isCtrlPressed &&
            !isMetaPressed &&
            !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addFreehandLine,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyG:
        if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          th2FileEditController.elementEditController
              .toggleAllGridsVisibility();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyH:
        if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          th2FileEditController.hideElementController
              .performHideSelectedOrClearHidden();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyI:
        if (isCtrlPressed || isMetaPressed) {
          if (!isAltPressed && !isShiftPressed) {
            th2FileEditController.elementEditController
                .toggleAllImagesVisibility();
            keyProcessed = true;
          }
        } else {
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
        if (!isAltPressed &&
            !isMetaPressed &&
            !isShiftPressed &&
            !isCtrlPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addLine,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyN:
        if (!isAltPressed &&
            !isCtrlPressed &&
            !isMetaPressed &&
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
        if (!isAltPressed &&
            !isCtrlPressed &&
            !isMetaPressed &&
            !isShiftPressed) {
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.addPoint,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyR:
        if ((isCtrlPressed || isMetaPressed) &&
            isAltPressed &&
            !isShiftPressed) {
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
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyT:
        if (!isAltPressed &&
            !isShiftPressed &&
            !isCtrlPressed &&
            !isMetaPressed) {
          th2FileEditController.stateController.onButtonPressed(
            MPButtonType.runTherion,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyV:
        if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          th2FileEditController.copyPasteController.pasteElements();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyZ:
        if ((isCtrlPressed || isMetaPressed) && !isAltPressed) {
          if (isShiftPressed) {
            if (th2FileEditController.hasRedo) {
              th2FileEditController.redo();
              keyProcessed = true;
            }
          } else if (th2FileEditController.hasUndo) {
            th2FileEditController.undo();
            keyProcessed = true;
          }
        } else if ((isCtrlPressed || isMetaPressed) &&
            isAltPressed &&
            !isShiftPressed) {
          final MPSettingsController settingsController =
              mpLocator.mpSettingsController;

          settingsController.setBool(
            MPSettingID.TH2Edit_ShowLoupe,
            !settingsController.showLoupe,
          );
          keyProcessed = true;
        }
      case LogicalKeyboardKey.backspace:
      case LogicalKeyboardKey.delete:
        selectionController.removeSelected();
        keyProcessed = true;
      case LogicalKeyboardKey.escape:
        selectionController.deselectAllElements();
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.selectEmptySelection,
        );
        keyProcessed = true;
    }

    if (!keyProcessed) {
      switch (event.character) {
        case '1':
          th2FileEditController.zoomOneToOne();
        case '2':
          if (selectionController.mpSelectedElementsLogical.isNotEmpty) {
            th2FileEditController.zoomToFit(
              zoomFitToType: MPZoomToFitType.selection,
            );
          }
        case '3':
          th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
        case '4':
          th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
        case '5':
          th2FileEditController.stateController.setState(
            MPTH2FileEditStateType.selectionWindowZoom,
          );

        /// Shift doesn't block the zoom keys: most layouts need it to type
        /// '+' and '_'.
        case '=':
        case '+':
          if (!isAltPressed && !isCtrlPressed && !isMetaPressed) {
            th2FileEditController.zoomIn(fineZoom: false);
          }
        case '-':
        case '_':
          if (!isAltPressed && !isCtrlPressed && !isMetaPressed) {
            th2FileEditController.zoomOut(fineZoom: false);
          }
      }
    }
  }
}
