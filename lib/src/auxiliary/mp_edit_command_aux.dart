// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_context_menu_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';

/// Asks the text editor around the focus for one of its commands, by name
/// instead of by its keys.
class MPTextEditorCommandIntent extends Intent {
  final MPShortcut command;

  const MPTextEditorCommandIntent(this.command);
}

/// The answer of a text editor to [MPTextEditorCommandIntent].
class MPTextEditorCommandAction extends Action<MPTextEditorCommandIntent> {
  /// What a command does now, or null when it doesn't apply.
  final VoidCallback? Function(MPShortcut command) commandAction;

  MPTextEditorCommandAction(this.commandAction);

  @override
  bool isEnabled(MPTextEditorCommandIntent intent) =>
      commandAction(intent.command) != null;

  @override
  Object? invoke(MPTextEditorCommandIntent intent) {
    commandAction(intent.command)?.call();

    return null;
  }
}

/// The commands of the _Edit_ menu, which act where the focus is: in the text
/// field that has it, or else in the text or the drawing of the active tab.
class MPEditCommandAux {
  /// What [command] does now, or null when it doesn't apply. [textBuffer] is
  /// the text of the active tab and [drawing] its drawing, when it shows one.
  static VoidCallback? actionOf(
    MPShortcut command, {
    required THTextEditorBuffer? textBuffer,
    required TH2FileEditController? drawing,
  }) {
    final EditableTextState? focusedField = MPTextContextMenuAux.focusedField;
    final BuildContext? mainFieldContext =
        textBuffer?.textFieldFocusNode.context;
    final EditableTextState? field =
        focusedField ??
        mainFieldContext?.findAncestorStateOfType<EditableTextState>();

    switch (command) {
      case MPShortcut.find:
      case MPShortcut.findNext:
      case MPShortcut.findPrevious:
      case MPShortcut.replace:
      case MPShortcut.toggleComment:
      case MPShortcut.autocomplete:
        return _editorAction(mainFieldContext, command);
      case MPShortcut.undo:
      case MPShortcut.redo:
        if (field == null) {
          break;
        }

        return (field.widget.focusNode == textBuffer?.textFieldFocusNode)
            ? _editorAction(mainFieldContext, command)
            : _fieldHistoryAction(field, command);
      default:
        if (field != null) {
          return _fieldAction(field, command);
        }
    }

    return (drawing?.stateController.canPerformCommand(command) ?? false)
        ? () => drawing!.stateController.performCommand(command)
        : null;
  }

  static VoidCallback? _editorAction(
    BuildContext? context,
    MPShortcut command,
  ) {
    if (context == null) {
      return null;
    }

    final MPTextEditorCommandIntent intent = MPTextEditorCommandIntent(command);
    final Action<MPTextEditorCommandIntent>? action =
        Actions.maybeFind<MPTextEditorCommandIntent>(context, intent: intent);

    return (action?.isEnabled(intent) ?? false)
        ? () => Actions.maybeInvoke(context, intent)
        : null;
  }

  /// Flutter keeps the history of a field to itself, so this is null only when
  /// the field can't change.
  static VoidCallback? _fieldHistoryAction(
    EditableTextState field,
    MPShortcut command,
  ) => field.widget.readOnly
      ? null
      : () => _invokeIn(
          field,
          (command == MPShortcut.undo)
              ? const UndoTextIntent(SelectionChangedCause.keyboard)
              : const RedoTextIntent(SelectionChangedCause.keyboard),
        );

  static VoidCallback? _fieldAction(
    EditableTextState field,
    MPShortcut command,
  ) {
    const SelectionChangedCause cause = SelectionChangedCause.keyboard;
    final TextSelection selection = field.textEditingValue.selection;
    final bool hasSelection = selection.isValid && !selection.isCollapsed;
    final bool isReadOnly = field.widget.readOnly;
    final bool canCopy = hasSelection && !field.widget.obscureText;

    switch (command) {
      case MPShortcut.cut when canCopy && !isReadOnly:
        return () => _focused(field, () => field.cutSelection(cause));
      case MPShortcut.copy when canCopy:
        return () => _focused(field, () => field.copySelection(cause));
      case MPShortcut.paste when !isReadOnly:
        return () => _focused(field, () => unawaited(field.pasteText(cause)));
      case MPShortcut.remove when hasSelection && !isReadOnly:
        return () => _focused(
          field,
          () => _invokeIn(field, const DeleteCharacterIntent(forward: true)),
        );
      case MPShortcut.selectAll when field.textEditingValue.text.isNotEmpty:
        return () => _focused(field, () => field.selectAll(cause));
      default:
        return null;
    }
  }

  static void _focused(EditableTextState field, VoidCallback action) {
    field.widget.focusNode.requestFocus();
    action();
  }

  static void _invokeIn(EditableTextState field, Intent intent) {
    final BuildContext? context = field.widget.focusNode.context;

    if (context != null) {
      Actions.maybeInvoke<Intent>(context, intent);
    }
  }
}
