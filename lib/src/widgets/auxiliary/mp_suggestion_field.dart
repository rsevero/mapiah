// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';

/// The text and focus of a `RawAutocomplete` field that lists suggestions
/// even before anything is typed.
class MPSuggestionField {
  final TextEditingController controller;

  final FocusNode focusNode = FocusNode();

  bool _hadFocus = false;

  MPSuggestionField([String text = ''])
    : controller = TextEditingController(text: text) {
    focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (focusNode.hasFocus == _hadFocus) {
      return;
    }

    _hadFocus = focusNode.hasFocus;

    if (_hadFocus) {
      refreshOpenSuggestions();
    }
  }

  /// Shows the suggestions of the field when it is empty, which may depend
  /// on the other fields. `RawAutocomplete` only asks for them again when
  /// the text changes, so it changes and comes back.
  void refreshOpenSuggestions() {
    if (controller.text.isNotEmpty) {
      return;
    }

    controller.text = ' ';
    controller.value = const TextEditingValue(
      selection: TextSelection.collapsed(offset: 0),
    );
  }

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}
