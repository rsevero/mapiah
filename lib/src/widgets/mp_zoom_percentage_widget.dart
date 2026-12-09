// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The zoom percentage of the status bar. Clicking it turns it into a field
/// where the user types a new percentage: Enter, or leaving the field, applies
/// it; Escape cancels. An invalid value leaves the zoom as it was.
class MPZoomPercentageWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;
  final String canvasScaleAsPercentageText;
  final TextStyle textStyle;

  const MPZoomPercentageWidget({
    required this.th2FileEditController,
    required this.canvasScaleAsPercentageText,
    required this.textStyle,
    super.key,
  });

  @override
  State<MPZoomPercentageWidget> createState() => _MPZoomPercentageWidgetState();
}

class _MPZoomPercentageWidgetState extends State<MPZoomPercentageWidget> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _isEditing) {
      _finishEditing(apply: true, refocusCanvas: false);
    }
  }

  void _startEditing() {
    final String percentageText = widget.canvasScaleAsPercentageText
        .replaceAll('%', '')
        .trim();

    _textController.value = TextEditingValue(
      text: percentageText,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: percentageText.length,
      ),
    );
    setState(() {
      _isEditing = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isEditing) {
        _focusNode.requestFocus();
      }
    });
  }

  void _finishEditing({required bool apply, bool refocusCanvas = true}) {
    if (!_isEditing) {
      return;
    }

    if (apply) {
      final double? newScale = MPNumericAux.parseScalePercentage(
        _textController.text,
      );

      if (newScale != null) {
        widget.th2FileEditController.zoomToScale(newScale);
      }
    }

    setState(() {
      _isEditing = false;
    });

    if (refocusCanvas) {
      widget.th2FileEditController.th2FileFocusNode.requestFocus();
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if ((event is KeyDownEvent) &&
        (event.logicalKey == LogicalKeyboardKey.escape)) {
      _finishEditing(apply: false);

      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final String zoomLabel = '🔍 ';

    if (_isEditing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(zoomLabel, style: widget.textStyle),
          SizedBox(
            width: mpZoomPercentageFieldWidth,
            child: Focus(
              onKeyEvent: _onKeyEvent,
              child: TextField(
                key: const ValueKey('mpZoomPercentageTextField'),
                controller: _textController,
                focusNode: _focusNode,
                style: widget.textStyle,
                cursorColor: widget.textStyle.color,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: mpButtonSpace,
                    vertical: mpButtonSpace / 2,
                  ),
                  suffixText: '%',
                  suffixStyle: widget.textStyle,
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: widget.textStyle.color!),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: widget.textStyle.color!),
                  ),
                ),
                onSubmitted: (_) => _finishEditing(apply: true),
              ),
            ),
          ),
        ],
      );
    }

    return Tooltip(
      message: mpLocator.appLocalizations.mpZoomPercentageTooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          key: const ValueKey('mpZoomPercentageText'),
          behavior: HitTestBehavior.opaque,
          onTap: _startEditing,
          child: Text(
            '$zoomLabel${widget.canvasScaleAsPercentageText}',
            style: widget.textStyle,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
