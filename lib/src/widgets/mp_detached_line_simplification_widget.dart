// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_display_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/widgets/mp_interactive_line_simplification_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The route of the interactive line simplification where the host shows
/// panels: its dialog opens in a panel, a native window of its own.
///
/// This widget covers the drawing's window while the panel is open. As the
/// dialog's barrier does in a single window, it lets nothing change the file
/// halfway through a preview, and a click on it closes the dialog, keeping
/// the result. Only what zooms and pans goes through it to the drawing.
class MPDetachedLineSimplificationWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  const MPDetachedLineSimplificationWidget({
    super.key,
    required this.th2FileEditController,
  });

  @override
  State<MPDetachedLineSimplificationWidget> createState() =>
      _MPDetachedLineSimplificationWidgetState();
}

class _MPDetachedLineSimplificationWidgetState
    extends State<MPDetachedLineSimplificationWidget> {
  final GlobalKey _measuredDialogKey = GlobalKey();
  late final TH2FileEditController _th2FileEditController;

  MPPanelHandle? _panel;
  bool _isMeasured = false;
  bool _isClosing = false;

  /// Where a mouse button was pressed, and whether it was then dragged.
  Offset _pointerDownPosition = Offset.zero;
  bool _isDragging = false;
  int _pressedButtons = 0;

  /// Where the mouse pointer was last seen over the drawing's window.
  Offset? _lastHoverPosition;
  bool _isPanZooming = false;

  @override
  void initState() {
    super.initState();
    _th2FileEditController = widget.th2FileEditController;

    /// Outside the frame: on Windows, creating a native window can run a whole
    /// frame before it returns, which breaks the one it is created in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Timer.run(_openPanel);
    });
  }

  @override
  void dispose() {
    _isClosing = true;
    _panel?.close();
    super.dispose();
  }

  void _openPanel() {
    if (!mounted || _isClosing) {
      return;
    }

    final RenderBox measuredDialog =
        _measuredDialogKey.currentContext!.findRenderObject() as RenderBox;
    final Size size = measuredDialog.size;
    final Size windowSize = MediaQuery.sizeOf(context);
    final MPLocator locator = MPLocator();

    _panel = locator.mpWindowHost.openPanel(
      owner:
          locator.mpGeneralController.windowForFile(
            _th2FileEditController.filename,
          ) ??
          locator.mpGeneralController.activeWindow,
      title:
          locator.appLocalizations.th2FileEditPageInteractiveSimplifyLinesTitle,
      size: Size(
        size.width + mpPanelSizeRoundingMargin,
        size.height + mpPanelSizeRoundingMargin,
      ),
      anchorRect:
          Offset(
            math.max(0, (windowSize.width - size.width) / 2),
            math.max(0, (windowSize.height - size.height) / 2),
          ) &
          size,
      builder: _buildPanelContent,
      onClosed: () => _close(MPInteractiveLineSimplificationDialogResult.close),
    );
    setState(() => _isMeasured = true);
  }

  void _close(MPInteractiveLineSimplificationDialogResult result) {
    if (!mounted || _isClosing) {
      return;
    }

    _isClosing = true;
    Navigator.of(context).pop(result);
  }

  Widget _buildPanelContent(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: _buildDialog(),
    );
  }

  Widget _buildDialog() {
    return MPInteractiveLineSimplificationDialogWidget(
      th2FileEditController: _th2FileEditController,
      isInPanel: true,
      panel: _panel,
      onResult: _close,
    );
  }

  /// Esc cancels, as in the dialog, and the keys that zoom act on the drawing.
  /// The others do nothing: they could change the file.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }

    if ((event.logicalKey == LogicalKeyboardKey.escape) &&
        !MPInteractionAux.isAnyModifierPressed()) {
      if (event is KeyDownEvent) {
        _close(MPInteractiveLineSimplificationDialogResult.cancel);
      }

      return KeyEventResult.handled;
    }

    if (MPShortcut.zoomIn.matches(event)) {
      _th2FileEditController.zoomIn();
    } else if (MPShortcut.zoomOut.matches(event)) {
      _th2FileEditController.zoomOut();
    } else if (event is KeyRepeatEvent) {
      return KeyEventResult.ignored;
    } else if (MPShortcut.zoomOneToOne.matches(event)) {
      _th2FileEditController.zoomOneToOne();
    } else if (MPShortcut.zoomToSelection.matches(event)) {
      _th2FileEditController.zoomToFit(
        zoomFitToType: MPZoomToFitType.selection,
      );
    } else if (MPShortcut.zoomToScrap.matches(event)) {
      _th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.scrap);
    } else if (MPShortcut.zoomToFile.matches(event)) {
      _th2FileEditController.zoomToFit(zoomFitToType: MPZoomToFitType.file);
    } else {
      return KeyEventResult.ignored;
    }

    return KeyEventResult.handled;
  }

  RenderBox? get _drawingRenderBox {
    final RenderObject? renderObject = _th2FileEditController
        .getTH2FileWidgetGlobalKey()
        .currentContext
        ?.findRenderObject();

    return ((renderObject is RenderBox) && renderObject.attached)
        ? renderObject
        : null;
  }

  bool _isOverDrawing(Offset globalPosition) {
    final RenderBox? drawing = _drawingRenderBox;

    return (drawing != null) &&
        drawing.size.contains(drawing.globalToLocal(globalPosition));
  }

  /// [event] in the drawing's coordinates, as the drawing would receive it.
  T? _toDrawing<T extends PointerEvent>(T event) {
    final RenderBox? drawing = _drawingRenderBox;

    if (drawing == null) {
      return null;
    }

    final Matrix4? globalToDrawing = Matrix4.tryInvert(
      PointerEvent.removePerspectiveTransform(drawing.getTransformTo(null)),
    );

    return (globalToDrawing == null)
        ? null
        : (event.original ?? event).transformed(globalToDrawing) as T;
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointerDownPosition = event.position;
    _pressedButtons = event.buttons;
    _isDragging = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_isDragging &&
        ((event.position - _pointerDownPosition).distanceSquared <=
            mpClickDragThresholdSquared)) {
      return;
    }

    _isDragging = true;

    if (!_isOverDrawing(_pointerDownPosition)) {
      return;
    }

    final PointerMoveEvent? drawingEvent = _toDrawing(event);

    if (drawingEvent == null) {
      return;
    }

    /// Which of them pans is a setting, which the state checks.
    switch (event.buttons) {
      case kSecondaryButton:
        _th2FileEditController.stateController.onSecondaryButtonDragUpdate(
          drawingEvent,
        );
      case kTertiaryButton:
        _th2FileEditController.stateController.onTertiaryButtonDragUpdate(
          drawingEvent,
        );
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if ((_pressedButtons == kPrimaryButton) && !_isDragging) {
      _close(MPInteractiveLineSimplificationDialogResult.close);
    }

    _pressedButtons = 0;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if ((event is! PointerScrollEvent) || !_isOverDrawing(event.position)) {
      return;
    }

    final PointerScrollEvent? drawingEvent = _toDrawing(event);

    if (drawingEvent != null) {
      _th2FileEditController.stateController.onTertiaryButtonScroll(
        drawingEvent,
      );
    }
  }

  /// Linux's GTK embedder reports a pinch at the last click, not at the mouse
  /// pointer, so where the pointer was last seen decides.
  void _onPanZoomStart(PointerPanZoomStartEvent event) {
    final PointerPanZoomStartEvent? drawingEvent = _toDrawing(event);

    _isPanZooming =
        (drawingEvent != null) &&
        _isOverDrawing(_lastHoverPosition ?? event.position);

    if (_isPanZooming) {
      _th2FileEditController.stateController.onTrackpadPanZoomStart(
        drawingEvent!,
      );
    }
  }

  void _onPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    final PointerPanZoomUpdateEvent? drawingEvent = _toDrawing(event);

    if (_isPanZooming && (drawingEvent != null)) {
      _th2FileEditController.stateController.onTrackpadPanZoomUpdate(
        drawingEvent,
      );
    }
  }

  void _onPanZoomEnd(PointerPanZoomEndEvent event) {
    final PointerPanZoomEndEvent? drawingEvent = _toDrawing(event);

    if (_isPanZooming && (drawingEvent != null)) {
      _th2FileEditController.stateController.onTrackpadPanZoomEnd(drawingEvent);
    }

    _isPanZooming = false;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MPDisplayAux.logicalSize(View.of(context).display);

    return Stack(
      children: <Widget>[
        /// Only to be measured, never seen: the panel gets its size.
        if (!_isMeasured)
          Visibility.maintain(
            visible: false,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 0,
              minHeight: 0,
              maxWidth: math.min(
                mpInteractiveLineSimplificationDialogWidth,
                screenSize.width - mpPanelScreenMargin,
              ),
              maxHeight: screenSize.height - mpPanelScreenMargin,
              child: KeyedSubtree(
                key: _measuredDialogKey,
                child: ExcludeFocus(child: _buildDialog()),
              ),
            ),
          ),
        Positioned.fill(
          child: Focus(
            autofocus: true,
            onKeyEvent: _onKeyEvent,
            child: MouseRegion(
              cursor: SystemMouseCursors.basic,
              onHover: (PointerHoverEvent event) =>
                  _lastHoverPosition = event.position,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUp,
                onPointerCancel: (_) => _pressedButtons = 0,
                onPointerSignal: _onPointerSignal,
                onPointerPanZoomStart: _onPanZoomStart,
                onPointerPanZoomUpdate: _onPanZoomUpdate,
                onPointerPanZoomEnd: _onPanZoomEnd,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
