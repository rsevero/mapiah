// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A spin box for a whole number from [min] to [max]: a text field that
/// accepts only digits, with up and down buttons beside it. While it has
/// focus, the up and down arrow keys and the mouse wheel also step the value.
/// The buttons, keys and wheel always give a value inside the range; a typed
/// value outside it is reported by the owner through [errorText].
class MPIntSpinBoxWidget extends StatefulWidget {
  final String label;
  final String initialText;
  final int min;
  final int max;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const MPIntSpinBoxWidget({
    super.key,
    required this.label,
    required this.initialText,
    required this.min,
    required this.max,
    required this.onChanged,
    this.errorText,
  });

  @override
  State<MPIntSpinBoxWidget> createState() => _MPIntSpinBoxWidgetState();
}

class _MPIntSpinBoxWidgetState extends State<MPIntSpinBoxWidget> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _controller.addListener(_onTextChanged);
    _focusNode.onKeyEvent = _onKeyEvent;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// The current value, or null when the text isn't a whole number.
  int? get _value => int.tryParse(_controller.text.trim());

  /// Rebuilds so the buttons follow the text, also while typing.
  void _onTextChanged() {
    setState(() {});
  }

  bool _canStep(int delta) {
    final int? value = _value;

    if (value == null) {
      return true;
    }

    return delta > 0 ? value < widget.max : value > widget.min;
  }

  /// Moves the value by [delta], into the range: a missing or out of range
  /// value goes to the nearest end.
  void _step(int delta) {
    final int? value = _value;
    final int newValue = (value == null)
        ? (delta > 0 ? widget.min : widget.max)
        : (value + delta).clamp(widget.min, widget.max);
    final String newText = newValue.toString();

    if (newText == _controller.text) {
      return;
    }

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
    widget.onChanged(newText);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (((event is! KeyDownEvent) && (event is! KeyRepeatEvent)) ||
        MPInteractionAux.isAnyModifierPressed()) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _step(1);

      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _step(-1);

      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  /// The mouse wheel steps the value only while the field has focus, so
  /// scrolling the page over the field doesn't change it by accident.
  void _onPointerSignal(PointerSignalEvent event) {
    if ((event is! PointerScrollEvent) ||
        !_focusNode.hasFocus ||
        (event.scrollDelta.dy == 0)) {
      return;
    }

    GestureBinding.instance.pointerSignalResolver.register(event, (
      PointerSignalEvent event,
    ) {
      _step((event as PointerScrollEvent).scrollDelta.dy < 0 ? 1 : -1);
    });
  }

  Widget _stepButton({
    required int delta,
    required IconData icon,
    required String tooltip,
  }) {
    return SizedBox(
      height: mpIntSpinBoxButtonHeight,
      child: IconButton(
        onPressed: _canStep(delta) ? () => _step(delta) : null,
        tooltip: tooltip,
        icon: Icon(icon),
        iconSize: mpIntSpinBoxButtonIconSize,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: mpIntSpinBoxButtonWidth,
          minHeight: mpIntSpinBoxButtonHeight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    return Listener(
      onPointerSignal: _onPointerSignal,
      child: TextFormField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: widget.errorText,
          suffixIcon: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _stepButton(
                delta: 1,
                icon: Icons.arrow_drop_up,
                tooltip: appLocalizations.mpIntSpinBoxIncrease,
              ),
              _stepButton(
                delta: -1,
                icon: Icons.arrow_drop_down,
                tooltip: appLocalizations.mpIntSpinBoxDecrease,
              ),
            ],
          ),
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}
