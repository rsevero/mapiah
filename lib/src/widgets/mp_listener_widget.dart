// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_overlay_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/widgets/interfaces/mp_actuator_interface.dart';

class MPListenerWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;
  final MPActuatorInterface actuator;
  final Widget child;

  MPListenerWidget({
    super.key,
    required this.th2FileEditController,
    required this.actuator,
    required this.child,
  });

  @override
  State<MPListenerWidget> createState() => MPListenerWidgetState();
}

class MPListenerWidgetState extends State<MPListenerWidget> {
  late final TH2FileEditController th2FileEditController;
  late final TH2FileEditOverlayWindowController overlayWindowController;
  late final FocusNode _focusNode;
  Duration? _lastPrimaryClickTimeStamp;
  Offset? _lastPrimaryClickPosition;
  int currentPressedMouseButton = 0;
  Offset primaryButtonDragStartScreenCoordinates = Offset.zero;
  Offset secondaryButtonDragStartScreenCoordinates = Offset.zero;
  Offset tertiaryButtonDragStartScreenCoordinates = Offset.zero;
  bool isPrimaryButtonDragging = false;
  bool isSecondaryButtonDragging = false;
  bool isTertiaryButtonDragging = false;
  LogicalKeyboardKey? logicalKeyPressed;

  /// The pointer of the trackpad two-finger gesture this canvas is handling,
  /// if any.
  int? _panZoomPointer;

  /// Whether [_panZoomPointer] arrives through [_onGlobalPointerEvent]
  /// instead of the [Listener].
  bool _isPanZoomFromGlobalRoute = false;

  @override
  void initState() {
    super.initState();
    th2FileEditController = widget.th2FileEditController;
    overlayWindowController = th2FileEditController.overlayWindowController;
    _focusNode = th2FileEditController.th2FileFocusNode;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onGlobalPointerEvent);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(
      _onGlobalPointerEvent,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (PointerDownEvent event) {
        switch (event.buttons) {
          case kPrimaryButton:
            currentPressedMouseButton = kPrimaryButton;
            primaryButtonDragStartScreenCoordinates = event.localPosition;
            isPrimaryButtonDragging = false;
            widget.actuator.onPrimaryButtonPointerDown(event);
          case kSecondaryButton:
            currentPressedMouseButton = kSecondaryButton;
            secondaryButtonDragStartScreenCoordinates = event.localPosition;
            isSecondaryButtonDragging = false;
            widget.actuator.onSecondaryButtonPointerDown(event);
          case kTertiaryButton:
            currentPressedMouseButton = kTertiaryButton;
            tertiaryButtonDragStartScreenCoordinates = event.localPosition;
            isTertiaryButtonDragging = false;
            widget.actuator.onTertiaryButtonPointerDown(event);
        }
      },
      onPointerMove: (PointerMoveEvent event) {
        th2FileEditController.performSetLoupeFocus(event.localPosition);
        switch (event.buttons) {
          case kPrimaryButton:
            if (isPrimaryButtonDragging) {
              widget.actuator.onPrimaryButtonDragUpdate(event);
            } else {
              final double distanceSquared =
                  (event.localPosition -
                          primaryButtonDragStartScreenCoordinates)
                      .distanceSquared;

              if (distanceSquared > mpClickDragThresholdSquared) {
                isPrimaryButtonDragging = true;
                widget.actuator.onPrimaryButtonDragUpdate(event);
              }
            }
          case kSecondaryButton:
            if (isSecondaryButtonDragging) {
              widget.actuator.onSecondaryButtonDragUpdate(event);
            } else {
              final double distanceSquared =
                  (event.localPosition -
                          secondaryButtonDragStartScreenCoordinates)
                      .distanceSquared;

              if (distanceSquared > mpClickDragThresholdSquared) {
                isSecondaryButtonDragging = true;
                widget.actuator.onSecondaryButtonDragUpdate(event);
              }
            }
          case kTertiaryButton:
            if (isTertiaryButtonDragging) {
              widget.actuator.onTertiaryButtonDragUpdate(event);
            } else {
              final double distanceSquared =
                  (event.localPosition -
                          tertiaryButtonDragStartScreenCoordinates)
                      .distanceSquared;

              if (distanceSquared > mpClickDragThresholdSquared) {
                isTertiaryButtonDragging = true;
                widget.actuator.onTertiaryButtonDragUpdate(event);
              }
            }
        }
      },
      onPointerUp: (PointerUpEvent event) async {
        final bool wasDragging =
            isPrimaryButtonDragging ||
            isSecondaryButtonDragging ||
            isTertiaryButtonDragging;
        final bool shouldKeepOverlayOpen = th2FileEditController
            .stateController
            .state
            .shouldKeepOverlayOpenOnCanvasPointerUp(
              event,
              wasDragging: wasDragging,
            );

        if (overlayWindowController.isAutoDismissWindowOpen &&
            !shouldKeepOverlayOpen) {
          if (overlayWindowController.getIsOverlayWindowShown(
                MPWindowType.changeImage,
              ) &&
              th2FileEditController
                  .stateController
                  .state
                  .keepOverlayOpenOnCanvasClick) {
            th2FileEditController.stateController.clearImageOperationState();
          }

          overlayWindowController.closeAutoDismissOverlayWindows();
        }

        switch (currentPressedMouseButton) {
          case kPrimaryButton:
            currentPressedMouseButton = 0;
            if (isPrimaryButtonDragging) {
              widget.actuator.onPrimaryButtonDragEnd(event);
              isPrimaryButtonDragging = false;
            } else {
              await widget.actuator.onPrimaryButtonClick(event);
              if (_isPrimaryButtonDoubleClick(event)) {
                await widget.actuator.onPrimaryButtonDoubleClick(event);
              }
              _storePrimaryButtonClick(event);
            }
          case kSecondaryButton:
            currentPressedMouseButton = 0;
            if (isSecondaryButtonDragging) {
              widget.actuator.onSecondaryButtonDragEnd(event);
              isSecondaryButtonDragging = false;
            } else {
              widget.actuator.onSecondaryButtonClick(event);
            }
          case kTertiaryButton:
            currentPressedMouseButton = 0;
            if (isTertiaryButtonDragging) {
              widget.actuator.onTertiaryButtonDragEnd(event);
              isTertiaryButtonDragging = false;
            } else {
              widget.actuator.onTertiaryButtonClick(event);
            }
        }
      },
      onPointerSignal: (PointerSignalEvent event) {
        if (event is PointerScrollEvent) {
          widget.actuator.onTertiaryButtonScroll(event);
        }
      },
      onPointerPanZoomStart: (PointerPanZoomStartEvent event) {
        /// Linux's GTK embedder reports a pinch at the last click, which can
        /// be on the canvas while the mouse pointer is elsewhere.
        if (th2FileEditController.isMousePositionOutsideCanvas) {
          return;
        }

        _panZoomPointer = event.pointer;
        _isPanZoomFromGlobalRoute = false;
        widget.actuator.onTrackpadPanZoomStart(event);
      },
      onPointerPanZoomUpdate: (PointerPanZoomUpdateEvent event) {
        if (_isHandledPanZoom(event, fromGlobalRoute: false)) {
          widget.actuator.onTrackpadPanZoomUpdate(event);
        }
      },
      onPointerPanZoomEnd: (PointerPanZoomEndEvent event) {
        if (_isHandledPanZoom(event, fromGlobalRoute: false)) {
          _panZoomPointer = null;
          widget.actuator.onTrackpadPanZoomEnd(event);
        }
      },
      onPointerCancel: (PointerCancelEvent event) {
        switch (currentPressedMouseButton) {
          case kPrimaryButton:
            currentPressedMouseButton = 0;
            isPrimaryButtonDragging = false;
            widget.actuator.onPrimaryButtonPointerCancel(event);
          case kSecondaryButton:
            currentPressedMouseButton = 0;
            isSecondaryButtonDragging = false;
          case kTertiaryButton:
            currentPressedMouseButton = 0;
            isTertiaryButtonDragging = false;
        }
      },
      child: Focus(
        autofocus: true,
        focusNode: _focusNode,
        onKeyEvent: (node, event) {
          final bool isArrowKey = _isArrowKey(event.logicalKey);

          /// A text field elsewhere (e.g. an option's text/mark/title
          /// editor) can hold keyboard focus while this Focus node's
          /// ancestor still receives the bubbled, unhandled key event.
          /// Canvas/state-machine shortcuts must not fire in that case, or
          /// every keystroke that happens to match a shortcut letter (e.g.
          /// "o", re-toggling the very options window being edited) would
          /// also run its canvas side effect and clobber the in-progress
          /// edit.
          if (MPInteractionAux.isTextInputFocused()) {
            return KeyEventResult.ignored;
          }

          bool isUsed = false;

          if (event is KeyDownEvent) {
            logicalKeyPressed = event.logicalKey;
            isUsed = widget.actuator.onKeyDownEvent(event);
          } else if (event is KeyRepeatEvent) {
            logicalKeyPressed = event.logicalKey;
            isUsed = widget.actuator.onKeyRepeatEvent(event);
          } else if (event is KeyUpEvent) {
            logicalKeyPressed = null;
            isUsed = widget.actuator.onKeyUpEvent(event);
          }

          return (isUsed || isArrowKey)
              ? KeyEventResult.handled
              : KeyEventResult.ignored;
        },
        child: widget.child,
      ),
    );
  }

  bool _isHandledPanZoom(PointerEvent event, {required bool fromGlobalRoute}) {
    return (event.pointer == _panZoomPointer) &&
        (_isPanZoomFromGlobalRoute == fromGlobalRoute);
  }

  /// Receives every pointer event of the app, after the widgets under it.
  ///
  /// Takes a trackpad two-finger gesture that didn't start over the canvas
  /// while the mouse pointer hovers over it. Linux's GTK embedder reports a
  /// pinch at the position of the last click, not at the pointer, so after
  /// a click on a toolbar button or a tab the [Listener] never gets it.
  void _onGlobalPointerEvent(PointerEvent event) {
    if (!mounted) {
      return;
    }

    switch (event) {
      case PointerPanZoomStartEvent():
        if ((event.pointer == _panZoomPointer) ||
            !th2FileEditController.isMousePositionOnCanvas) {
          return;
        }

        final PointerEvent? localEvent = _toLocalEvent(event);

        if (localEvent is! PointerPanZoomStartEvent) {
          return;
        }

        _panZoomPointer = event.pointer;
        _isPanZoomFromGlobalRoute = true;
        widget.actuator.onTrackpadPanZoomStart(localEvent);
      case PointerPanZoomUpdateEvent():
        if (!_isHandledPanZoom(event, fromGlobalRoute: true)) {
          return;
        }

        final PointerEvent? localEvent = _toLocalEvent(event);

        if (localEvent is PointerPanZoomUpdateEvent) {
          widget.actuator.onTrackpadPanZoomUpdate(localEvent);
        }
      case PointerPanZoomEndEvent():
        if (!_isHandledPanZoom(event, fromGlobalRoute: true)) {
          return;
        }

        _panZoomPointer = null;
        _isPanZoomFromGlobalRoute = false;

        final PointerEvent? localEvent = _toLocalEvent(event);

        if (localEvent is PointerPanZoomEndEvent) {
          widget.actuator.onTrackpadPanZoomEnd(localEvent);
        }
      default:
        return;
    }
  }

  /// [event], received in global coordinates, in this widget's coordinates,
  /// as the [Listener] would receive it.
  PointerEvent? _toLocalEvent(PointerEvent event) {
    final RenderObject? renderObject = context.findRenderObject();

    if ((renderObject is! RenderBox) || !renderObject.attached) {
      return null;
    }

    final Matrix4? globalToLocal = Matrix4.tryInvert(
      PointerEvent.removePerspectiveTransform(
        renderObject.getTransformTo(null),
      ),
    );

    if (globalToLocal == null) {
      return null;
    }

    return event.transformed(globalToLocal);
  }

  bool _isArrowKey(LogicalKeyboardKey key) {
    switch (key) {
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.arrowDown:
        return true;
      default:
        return false;
    }
  }

  bool _isPrimaryButtonDoubleClick(PointerUpEvent event) {
    if ((_lastPrimaryClickTimeStamp == null) ||
        (_lastPrimaryClickPosition == null)) {
      return false;
    }

    final Duration elapsed = event.timeStamp - _lastPrimaryClickTimeStamp!;

    if (elapsed > kDoubleTapTimeout) {
      return false;
    }

    final double distance =
        (event.localPosition - _lastPrimaryClickPosition!).distance;

    return distance <= kDoubleTapSlop;
  }

  void _storePrimaryButtonClick(PointerUpEvent event) {
    _lastPrimaryClickTimeStamp = event.timeStamp;
    _lastPrimaryClickPosition = event.localPosition;
  }
}
