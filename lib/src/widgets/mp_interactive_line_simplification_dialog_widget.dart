// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_panel_title_mover_widget.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';

enum MPInteractiveLineSimplificationDialogResult { close, cancel }

class MPInteractiveLineSimplificationDialogWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  /// Whether it fills a panel, a native window of its own, instead of being a
  /// dialog over the drawing's window.
  final bool isInPanel;

  /// The panel it is in, once open.
  final MPPanelHandle? panel;

  /// Closes the dialog with a result.
  final ValueChanged<MPInteractiveLineSimplificationDialogResult> onResult;

  const MPInteractiveLineSimplificationDialogWidget({
    required this.th2FileEditController,
    required this.onResult,
    this.isInPanel = false,
    this.panel,
    super.key,
  });

  @override
  State<MPInteractiveLineSimplificationDialogWidget> createState() =>
      _MPInteractiveLineSimplificationDialogWidgetState();
}

class _MPInteractiveLineSimplificationDialogWidgetState
    extends State<MPInteractiveLineSimplificationDialogWidget> {
  static const double _dialogWidth = mpInteractiveLineSimplificationDialogWidth;

  late final TH2FileEditElementEditController _elementEditController;
  late final AppLocalizations _appLocalizations;

  late MPLineSimplificationMethod _lineSimplificationMethod;
  late int _intensity;

  // Drag state
  late Offset _dialogPosition;
  bool _dialogPositioned = false;
  bool _isDragging = false;
  Offset? _dragStartGlobal;
  Offset? _dragStartPosition;
  Size _screenSize = Size.zero;
  double _maxDialogHeight = 0;

  @override
  void initState() {
    super.initState();
    _elementEditController = widget.th2FileEditController.elementEditController;
    _appLocalizations = mpLocator.appLocalizations;
    _lineSimplificationMethod = _elementEditController.lineSimplificationMethod;
    _intensity = _elementEditController.interactiveLineSimplificationIntensity;
  }

  Widget _buildSegmentCountsTable(ThemeData theme) {
    final counts = _elementEditController
        .getInteractiveLineSimplificationCounts();

    if (counts == null) {
      return const SizedBox.shrink();
    }

    final TextStyle? headerStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final TextStyle? bodyStyle = theme.textTheme.bodyMedium;

    TableRow buildRow(String label, int before, int after) {
      return TableRow(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(label, style: bodyStyle),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              before.toString(),
              style: bodyStyle,
              textAlign: TextAlign.right,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              after.toString(),
              style: bodyStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _appLocalizations.th2FileEditPageInteractiveSimplifyLinesStatusLabel,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(),
            1: FixedColumnWidth(64),
            2: FixedColumnWidth(64),
          },
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    _appLocalizations
                        .th2FileEditPageInteractiveSimplifyLinesStatusBeforeLabel,
                    style: headerStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    _appLocalizations
                        .th2FileEditPageInteractiveSimplifyLinesStatusAfterLabel,
                    style: headerStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            buildRow(
              _appLocalizations
                  .th2FileEditPageInteractiveSimplifyLinesStatusTotalLabel,
              counts.beforeTotal,
              counts.afterTotal,
            ),
            buildRow(
              _appLocalizations
                  .th2FileEditPageInteractiveSimplifyLinesStatusBezierLabel,
              counts.beforeBezier,
              counts.afterBezier,
            ),
            buildRow(
              _appLocalizations
                  .th2FileEditPageInteractiveSimplifyLinesStatusStraightLabel,
              counts.beforeStraight,
              counts.afterStraight,
            ),
          ],
        ),
      ],
    );
  }

  void _updatePreview() {
    _elementEditController.previewInteractiveLineSimplification(
      lineSimplificationMethod: _lineSimplificationMethod,
      intensity: _intensity,
    );
  }

  void _setLineSimplificationMethod(MPLineSimplificationMethod? method) {
    if ((method == null) || (_lineSimplificationMethod == method)) {
      return;
    }

    setState(() {
      _lineSimplificationMethod = method;
    });

    _updatePreview();
  }

  void _setIntensity(double value) {
    final int roundedValue = value.round();

    if (_intensity == roundedValue) {
      return;
    }

    setState(() {
      _intensity = roundedValue;
    });

    _updatePreview();
  }

  void _onTitlePointerDown(PointerDownEvent event) {
    if ((event.kind != PointerDeviceKind.mouse) ||
        (event.buttons != kSecondaryMouseButton)) {
      return;
    }

    setState(() {
      _isDragging = true;
      _dragStartGlobal = event.position;
      _dragStartPosition = _dialogPosition;
    });
  }

  void _onTitlePointerMove(PointerMoveEvent event) {
    if (!_isDragging) {
      return;
    }

    final Offset? dragStartGlobal = _dragStartGlobal;
    final Offset? dragStartPosition = _dragStartPosition;

    if ((dragStartGlobal == null) || (dragStartPosition == null)) {
      return;
    }

    final Offset delta = event.position - dragStartGlobal;
    Offset newPosition = dragStartPosition + delta;

    newPosition = Offset(
      newPosition.dx.clamp(0.0, _screenSize.width - _dialogWidth),
      newPosition.dy.clamp(0.0, _screenSize.height - _maxDialogHeight),
    );

    setState(() {
      _dialogPosition = newPosition;
    });
  }

  void _stopDrag() {
    if (!_isDragging) {
      return;
    }

    setState(() {
      _isDragging = false;
      _dragStartGlobal = null;
      _dragStartPosition = null;
    });
  }

  Widget _buildTitle(ThemeData theme) {
    final Widget title = Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Text(
        _appLocalizations.th2FileEditPageInteractiveSimplifyLinesTitle,
        style: theme.textTheme.titleMedium,
      ),
    );

    if (widget.isInPanel) {
      return MPPanelTitleMoverWidget(panel: widget.panel, child: title);
    }

    /// No drag pointer here: only the secondary button moves the dialog.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onTitlePointerDown,
      onPointerMove: _onTitlePointerMove,
      onPointerUp: (_) => _stopDrag(),
      onPointerCancel: (_) => _stopDrag(),
      child: title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    _screenSize = MediaQuery.sizeOf(context);
    _maxDialogHeight =
        _screenSize.height -
        (mpOverlayWindowOutsidePadding * 2) -
        (mpOverlayWindowPadding * 2);

    if (!_dialogPositioned) {
      _dialogPosition = Offset(
        (_screenSize.width - _dialogWidth) / 2,
        (_screenSize.height - _maxDialogHeight) / 2,
      );
      _dialogPositioned = true;
    }

    final double canvasTolerance =
        _elementEditController.getLineSimplifyEpsilonOnCanvasIncrease() *
        _intensity;

    Widget buildContent(FlexFit contentFit) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTitle(theme),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Text(
            _appLocalizations
                .th2FileEditPageInteractiveSimplifyLinesDescription,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: mpButtonSpace),
        Flexible(
          fit: contentFit,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _appLocalizations
                      .th2FileEditPageInteractiveSimplifyLinesMethodLabel,
                  style: theme.textTheme.titleSmall,
                ),
                RadioGroup<MPLineSimplificationMethod>(
                  groupValue: _lineSimplificationMethod,
                  onChanged: _setLineSimplificationMethod,
                  child: Column(
                    children: [
                      RadioListTile<MPLineSimplificationMethod>(
                        value: MPLineSimplificationMethod.keepOriginalTypes,
                        title: Text(
                          _appLocalizations
                              .th2FileEditPageInteractiveSimplifyLinesKeepOriginal,
                        ),
                      ),
                      RadioListTile<MPLineSimplificationMethod>(
                        value: MPLineSimplificationMethod.forceBezier,
                        title: Text(
                          _appLocalizations
                              .th2FileEditPageInteractiveSimplifyLinesForceBezier,
                        ),
                      ),
                      RadioListTile<MPLineSimplificationMethod>(
                        value: MPLineSimplificationMethod.forceStraight,
                        title: Text(
                          _appLocalizations
                              .th2FileEditPageInteractiveSimplifyLinesForceStraight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: mpButtonSpace),
                Text(
                  '${_appLocalizations.th2FileEditPageInteractiveSimplifyLinesIntensityLabel}: $_intensity',
                  style: theme.textTheme.titleSmall,
                ),
                Slider(
                  value: _intensity.toDouble(),
                  min: mpInteractiveLineSimplificationInitialIntensity
                      .toDouble(),
                  max: mpInteractiveLineSimplificationMaxIntensity.toDouble(),
                  divisions:
                      mpInteractiveLineSimplificationMaxIntensity -
                      mpInteractiveLineSimplificationInitialIntensity,
                  label: _intensity.toString(),
                  onChanged: _setIntensity,
                ),

                /// The tolerance stays the same on the canvas when the
                /// drawing is zoomed, not on the screen.
                Observer(
                  builder: (_) {
                    final double screenTolerance = widget.th2FileEditController
                        .scaleCanvasToScreen(canvasTolerance);

                    return Text(
                      '${_appLocalizations.th2FileEditPageInteractiveSimplifyLinesScreenToleranceLabel}: ${screenTolerance.toStringAsFixed(1)}',
                      style: theme.textTheme.bodyMedium,
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '${_appLocalizations.th2FileEditPageInteractiveSimplifyLinesCanvasToleranceLabel}: ${canvasTolerance.toStringAsFixed(3)}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: mpButtonSpace),
                _buildSegmentCountsTable(theme),
              ],
            ),
          ),
        ),
        MPDialogBottomWidget(
          child: MPDialogButtonsWidget(
            buttons: <MPDialogButton>[
              MPDialogButton(
                label: _appLocalizations.mpButtonReset,
                onPressed: () {
                  setState(() {
                    _lineSimplificationMethod =
                        MPLineSimplificationMethod.keepOriginalTypes;
                    _intensity =
                        mpInteractiveLineSimplificationInitialIntensity;
                  });
                  _updatePreview();
                },
                role: MPDialogButtonRole.apart,
              ),
              MPDialogButton(
                label: _appLocalizations.buttonClose,
                onPressed: () => widget.onResult(
                  MPInteractiveLineSimplificationDialogResult.close,
                ),
                role: MPDialogButtonRole.other,
                style: MPDialogButtonStyle.elevated,
              ),
              MPDialogButton(
                label: _appLocalizations.mpButtonSave,
                onPressed: () {
                  _elementEditController.commitInteractiveLineSimplification();
                },
                role: MPDialogButtonRole.main,
              ),
              MPDialogButton(
                label: _appLocalizations.mpButtonCancel,
                onPressed: () => widget.onResult(
                  MPInteractiveLineSimplificationDialogResult.cancel,
                ),
                role: MPDialogButtonRole.cancel,
              ),
            ],
          ),
        ),
      ],
    );

    /// Measured first for its panel's size, as low as its content, and then
    /// filling it, with the buttons at the bottom.
    if (widget.isInPanel) {
      return Material(
        color: theme.colorScheme.surfaceContainerHigh,
        child: MPDialogKeysWidget(
          handlesEscape: true,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                buildContent(
                  constraints.hasTightHeight ? FlexFit.tight : FlexFit.loose,
                ),
          ),
        ),
      );
    }

    final Widget dialogContent = Material(
      elevation: 6,
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _dialogWidth,
          maxHeight: _maxDialogHeight,
        ),
        child: MPDialogKeysWidget(
          handlesEscape: true,
          child: buildContent(FlexFit.loose),
        ),
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: _screenSize.width,
        height: _screenSize.height,
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onResult(
                MPInteractiveLineSimplificationDialogResult.close,
              ),
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: _dialogPosition.dx,
              top: _dialogPosition.dy,
              child: dialogContent,
            ),
          ],
        ),
      ),
    );
  }
}
