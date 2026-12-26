// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditStateMoveCanvasMixin on MPTH2FileEditState {
  /// Moves the canvas when the right button is the one that pans
  /// (TH2Edit_PanMouseButton).
  @override
  void onSecondaryButtonDragUpdate(PointerMoveEvent event) {
    if (_panMouseButton() == MPPanMouseButton.right) {
      th2FileEditController.onPointerMoveUpdateMoveCanvasMode(event);
    }
  }

  /// Moves the canvas when the middle button is the one that pans
  /// (TH2Edit_PanMouseButton).
  @override
  void onTertiaryButtonDragUpdate(PointerMoveEvent event) {
    if (_panMouseButton() == MPPanMouseButton.middle) {
      th2FileEditController.onPointerMoveUpdateMoveCanvasMode(event);
    }
  }

  MPPanMouseButton _panMouseButton() {
    return mpLocator.mpSettingsController.getEnumWithDefault(
      MPSettingID.TH2Edit_PanMouseButton,
    ) as MPPanMouseButton;
  }

  /// Trackpads send their scroll events only outside a two-finger gesture,
  /// such as the momentum after a flick on macOS: they continue moving the
  /// drawing, as the gesture did, instead of zooming as a mouse wheel does.
  @override
  void onTertiaryButtonScroll(PointerScrollEvent event) {
    if (event.kind == PointerDeviceKind.trackpad) {
      th2FileEditController.moveCanvasByTrackpadScrollDelta(-event.scrollDelta);

      return;
    }

    final bool isShiftPressed = MPInteractionAux.isShiftPressed();
    final bool isMainModifierPressed = MPInteractionAux.isMainModifierPressed();

    if (isShiftPressed && !isMainModifierPressed) {
      th2FileEditController.moveCanvasHorizontally(
        left: event.scrollDelta.dy < 0,
      );
    } else if (isMainModifierPressed && !isShiftPressed) {
      th2FileEditController.moveCanvasVertically(up: event.scrollDelta.dy < 0);
    } else {
      if (event.scrollDelta.dy < 0) {
        th2FileEditController.zoomIn(
          fineZoom: true,
          zoomCenter: event.localPosition,
        );
      } else if (event.scrollDelta.dy > 0) {
        th2FileEditController.zoomOut(
          fineZoom: true,
          zoomCenter: event.localPosition,
        );
      }
    }
    th2FileEditController.triggerAllElementsRedraw();
  }

  @override
  void onTrackpadPanZoomStart(PointerPanZoomStartEvent event) {
    th2FileEditController.startTrackpadPanZoom();
  }

  /// Moving two fingers together drags the drawing; changing the distance
  /// between them zooms around the middle of the canvas, or around the
  /// selection when there is one.
  @override
  void onTrackpadPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    th2FileEditController.updateTrackpadPanZoom(
      panDelta: event.localPanDelta,
      scale: event.scale,
    );
  }

  @override
  void onTrackpadPanZoomEnd(PointerPanZoomEndEvent event) {
    th2FileEditController.endTrackpadPanZoom();
  }
}
