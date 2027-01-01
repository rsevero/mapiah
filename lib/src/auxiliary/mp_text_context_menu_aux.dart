// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_menu_first_item_focus_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The right-click menu of a text field, opened with the keyboard.
///
/// Flutter's own menu of a text field can only be used with the mouse: it
/// closes when the field loses the focus. This one has the same items, takes
/// the focus, and gives it back.
class MPTextContextMenuAux {
  /// The text field with the focus, if any.
  static EditableTextState? get focusedField => FocusManager
      .instance
      .primaryFocus
      ?.context
      ?.findAncestorStateOfType<EditableTextState>();

  /// Opens the menu of [field] at its cursor, with [extraItems] at the end.
  static Future<void> open(
    EditableTextState field, {
    List<ContextMenuButtonItem> extraItems = const <ContextMenuButtonItem>[],
  }) async {
    /// Until the clipboard is read, the field gives no items.
    await field.clipboardStatus.update();

    if (!field.mounted) {
      return;
    }

    final BuildContext context = field.context;
    final List<ContextMenuButtonItem> items = <ContextMenuButtonItem>[
      ...field.contextMenuButtonItems,
      ...extraItems,
    ];

    if (items.isEmpty) {
      return;
    }

    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final TextSelection selection = field.textEditingValue.selection;
    final Rect caret = field.renderEditable.getLocalRectForCaret(
      selection.isValid ? selection.extent : const TextPosition(offset: 0),
    );
    final Offset position = field.renderEditable.localToGlobal(
      caret.bottomLeft,
      ancestor: overlay,
    );
    final int? index = await showMenu<int>(
      context: context,
      position: RelativeRect.fromSize(position & Size.zero, overlay.size),
      items: <PopupMenuEntry<int>>[
        for (int i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            child: MPMenuFirstItemFocusWidget(
              isFirst: i == 0,
              child: Text(
                AdaptiveTextSelectionToolbar.getButtonLabel(context, items[i]),
              ),
            ),
          ),
      ],
    );

    if ((index != null) && field.mounted) {
      field.widget.focusNode.requestFocus();
      items[index].onPressed?.call();
    }
  }
}
