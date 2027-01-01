// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/auxiliary/mp_painter_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/painters/mp_loupe_crosshair_painter.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/widgets/th2_file_canvas_layers_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

/// The zoom loupe: a small window over the drawing area with the drawing
/// magnified around the mouse cursor, which is always at its center. It
/// shows while the drawing does: before the cursor first comes over the
/// drawing, it shows the middle of the drawing area, and after the cursor
/// leaves, where the cursor last was. It draws the canvas layers again
/// inside a [Transform], so the view stays sharp at any magnification. Its
/// magnified view ignores pointer input, so the canvas below gets every
/// click and drag.
class MPLoupeWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  const MPLoupeWidget({super.key, required this.th2FileEditController});

  @override
  State<MPLoupeWidget> createState() => _MPLoupeWidgetState();
}

class _MPLoupeWidgetState extends State<MPLoupeWidget> {
  late final TH2FileEditController th2FileEditController =
      widget.th2FileEditController;
  late final int thFileMPID = th2FileEditController.th2FileMPID;

  /// What the loupe shows, for the images the base layers keep.
  late final ValueNotifier<MPMagnifiedArea> _magnifiedArea =
      ValueNotifier<MPMagnifiedArea>(_currentMagnifiedArea());
  late final ReactionDisposer _disposeMagnifiedAreaReaction;

  /// Where the pointer was in the last update of the grip's drag.
  Offset _gripDragPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _disposeMagnifiedAreaReaction = reaction<MPMagnifiedArea>(
      (_) => _currentMagnifiedArea(),
      (MPMagnifiedArea area) => _magnifiedArea.value = area,
    );
  }

  @override
  void dispose() {
    _disposeMagnifiedAreaReaction();
    _magnifiedArea.dispose();
    super.dispose();
  }

  MPMagnifiedArea _currentMagnifiedArea() {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.getTrigger(MPSettingID.TH2Edit_LoupeMagnification);

    return MPLoupeAux.magnifiedArea(
      focus: th2FileEditController.loupeViewFocus,
      magnification: settingsController.loupeMagnification,
    );
  }

  /// Built once and passed unchanged to every [Transform], so a cursor move
  /// changes the transform and, in the base layers, only which of their
  /// images are drawn: the layers are not rebuilt. Each layer observes its own redraw triggers, as on the
  /// drawing area.
  late final Widget _layers = TH2FileCanvasLayersWidget(
    key: ValueKey('TH2FileCanvasLayersWidget|loupe|$thFileMPID'),
    th2FileEditController: th2FileEditController,
    keyPrefix: 'loupe|',
    magnifiedArea: _magnifiedArea,
  );

  @override
  Widget build(BuildContext context) {
    // Fills the editor's stack: the parts not covered by the grip let the
    // pointer through to the canvas below.
    return Positioned.fill(
      child: Observer(
        builder: (BuildContext context) {
          if (!th2FileEditController.showLoupe) {
            return const SizedBox.shrink();
          }

          final Offset focus = th2FileEditController.loupeViewFocus;
          final Rect loupeRect = th2FileEditController.loupeRect;

          return Stack(
            children: <Widget>[
              Positioned.fromRect(
                rect: loupeRect,
                child: _buildMagnifiedView(context, focus),
              ),
              Positioned.fromRect(
                rect: MPLoupeAux.gripRect(loupeRect),
                child: _buildGrip(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onGripDragStart(DragStartDetails details) {
    _gripDragPosition = details.globalPosition;
    th2FileEditController.performStartLoupeDrag();
  }

  /// Uses the pointer's position, not [DragUpdateDetails.delta]: on macOS,
  /// Flutter counts the move that starts the drag twice when another one
  /// comes in the same frame.
  void _onGripDragUpdate(DragUpdateDetails details) {
    final Offset delta = details.globalPosition - _gripDragPosition;

    _gripDragPosition = details.globalPosition;
    th2FileEditController.performUpdateLoupeDrag(delta);
  }

  /// The tab on the loupe's top edge that drags it, and puts it back in its
  /// default place on a double click.
  Widget _buildGrip(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDragging = th2FileEditController.loupeDragRect != null;

    return MouseRegion(
      key: ValueKey('MPLoupeGrip|$thFileMPID'),
      cursor: isDragging
          ? SystemMouseCursors.grabbing
          : SystemMouseCursors.grab,
      child: Tooltip(
        message: mpLocator.appLocalizations.th2FileEditLoupeGripTooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // The loupe follows the pointer from where it went down, not from
          // where the drag was recognized.
          dragStartBehavior: DragStartBehavior.down,
          onPanStart: _onGripDragStart,
          onPanUpdate: _onGripDragUpdate,
          onPanEnd: (_) => th2FileEditController.performEndLoupeDrag(),
          onPanCancel: th2FileEditController.performEndLoupeDrag,
          onDoubleTap: th2FileEditController.performResetLoupePosition,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(mpLoupeCornerRadius),
              ),
              border: Border.all(
                color: colorScheme.outline,
                width: mpLoupeBorderWidth,
              ),
            ),
            child: Icon(
              Icons.drag_handle,
              size: mpLoupeGripIconSize,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  /// The magnified drawing, centered on [focus], with the crosshair. It
  /// ignores the pointer, which goes to the canvas below.
  Widget _buildMagnifiedView(BuildContext context, Offset focus) {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.getTrigger(MPSettingID.TH2Edit_LoupeMagnification);
    settingsController.getTrigger(MPSettingID.TH2Edit_VisualizationMethod);

    final double magnification = settingsController.loupeMagnification;
    final Size screenSize = th2FileEditController.screenSize;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color backgroundColor = MPPainterAux.canvasInteriorColor(
      theme.brightness,
      settingsController.tH2EditVisualizationMethod,
    );
    const BorderRadius borderRadius = BorderRadius.all(
      Radius.circular(mpLoupeCornerRadius),
    );

    return IgnorePointer(
      key: ValueKey('MPLoupe|$thFileMPID'),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(
            color: colorScheme.outline,
            width: mpLoupeBorderWidth,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: borderRadius,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: mpLoupeShadowAlpha),
                blurRadius: mpLoupeShadowBlurRadius,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              children: <Widget>[
                OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: screenSize.width,
                  maxHeight: screenSize.height,
                  child: Transform(
                    key: ValueKey('MPLoupeTransform|$thFileMPID'),
                    transform: MPLoupeAux.contentTransform(
                      focus: focus,
                      magnification: magnification,
                    ),
                    child: _layers,
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: MPLoupeCrosshairPainter(
                      lineColor: colorScheme.onSurface,
                      haloColor: colorScheme.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
