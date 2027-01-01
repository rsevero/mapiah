// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/widgets/mp_popped_out_overlay_window_scope.dart';
import 'package:material_ui/material_ui.dart';

class MPTextFieldInputWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final bool selectAllOnFocus;
  final String labelText;
  final String? hintText;
  final ValueChanged<String>? onChanged;

  /// Whether a panel can make this field narrower than its message, which then
  /// takes a second line there. In the drawing area, nothing changes.
  final bool fitsPanelWidth;

  const MPTextFieldInputWidget({
    super.key,
    required this.labelText,
    required this.controller,
    this.errorText,
    this.hintText,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.selectAllOnFocus = true,
    this.onChanged,
    this.fitsPanelWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final double altitudeFieldWidth = max(
      MPInteractionAux.calculateTextFieldWidth(
        MPInteractionAux.insideRange(
          value: controller.text.toString().length,
          min: mpDefaultMinDigitsForTextFields,
          max: mpDefaultMaxCharsForTextFields,
        ),
      ),
      MPInteractionAux.calculateWarningMessageWidth(
        errorText == null ? 0 : errorText!.length,
      ),
    );
    final bool wrapsError =
        fitsPanelWidth &&
        (MPPoppedOutOverlayWindowScope.maybeOf(context) != null);

    return Padding(
      padding: EdgeInsets.only(
        bottom: ((errorText == null) || errorText!.isEmpty) ? 0 : 16,
      ),
      child: SizedBox(
        width: altitudeFieldWidth,
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          autofocus: true,
          selectAllOnFocus: selectAllOnFocus,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            border: OutlineInputBorder(),
            errorText: errorText,
            errorMaxLines: wrapsError ? mpTextFieldErrorMaxLines : null,
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
