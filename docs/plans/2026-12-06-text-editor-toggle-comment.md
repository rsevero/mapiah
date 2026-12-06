<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Text Editor "Toggle comment" Context Menu Option

**Date:** 2026-12-06
**Status:** Implemented on 2026-12-06. Decisions confirmed (see [section 6](#6-decisions)). Unlike [section 4.1](#41-the-line-operation-as-a-pure-function) assumed, `.th2` text can use CRLF line endings: the `\r` stays at the line's end, and a line holding only `\r` counts as empty.

## 1. Goal

Right-clicking in the text editor of a `.th` or `thconfig` file, or of a `.th2` file in text mode, offers a new item, _Toggle comment_. It comments or uncomments every non-empty line the selection touches, the whole line even when only part of it is selected. _Ctrl+/_ (_Cmd+/_ on macOS) does the same.

A line is **commented** when its first character, column 0, is `#`. Commenting a line inserts `#` at column 0; uncommenting it removes that `#`. Nothing else in the line changes, so commenting and then uncommenting gives back the original text.

## 2. Where it goes

All three kinds of file are edited by the same widget, `THTextEditorWidget` (`lib/src/widgets/th_text_editor_widget.dart`):

* `.th` and `thconfig` tabs, through `THTextEditorTabBodyWidget`.
* `.th2` tabs in text mode, through `TH2TextEditBodyWidget`.

Its main `TextField` (`_buildMainTextField`) has no `contextMenuBuilder` today, so right-clicking shows Flutter's default desktop menu: Cut, Copy, Paste, Select all. No widget in `lib/` defines a custom text context menu yet.

## 3. Behaviour

### 3.1 Which lines

* **No selection** (caret only): the caret's line.
* **A selection**: every line from the line of `selection.start` to the line of `selection.end`, as `_handleTabKey` computes them.
* **A selection that ends at column 0 of a line**, as when whole lines are selected with Shift+Down: that last line is left out, unless it is also the first line. This is what VS Code and most editors do; without it, selecting three whole lines would toggle four.

### 3.2 Comment or uncomment

**Empty lines are always skipped**: a line that is empty or holds only spaces and tabs is never changed and doesn't count in the decision below. A selection with only empty lines changes nothing.

The other lines in the range are toggled one way, as in VS Code, Kate and Sublime Text:

* If every one of them is commented, all of them are uncommented: each loses its first `#`.
* Otherwise, all of them are commented, including those already commented, which get a second `#`.

Only a `#` in column 0 makes a line commented. `  # note` counts as uncommented, so commenting it gives `#  # note`. Therion itself treats `#` anywhere outside a quoted string as the start of a comment, but the column-0 rule makes every toggle exactly reversible.

`##XTHERION##` settings lines in `.th2` files get no special treatment. Selecting only them uncomments them to `#XTHERION##…`, which XTherion no longer reads as a setting. The user selected them, and undo restores them.

### 3.3 Selection after toggling

The selection keeps covering the same text, as with Tab and Shift+Tab: each end moves by the change made to the lines before it, and by the change to its own line when it isn't at column 0. A caret stays on the same character of its line. A skipped empty line changes nothing, so the first changed line may not be the first line of the range; the offsets must be computed per line, not from "the first line's change" as `_handleTabKey` does.

### 3.4 Undo

The change is made with one `_textEditingController.value` assignment, as `_handleTabKey` does, so it is one undo step:

* In `.th` and `thconfig` tabs, through the field's `UndoHistoryController`.
* In `.th2` text mode, through `_handleHistory`, which already handles the text history from the first text edit on. Toggling counts as a text edit, so from then on Ctrl+Z acts on the text, as typing does.

### 3.5 When the menu items appear

Flutter's menu doesn't show unavailable items disabled: it leaves them out (`EditableText.getEditableButtonItems` adds an item only when its callback isn't `null`). Reusing `state.contextMenuButtonItems` (see [section 4.2](#42-the-menu-item)) keeps these rules exactly as they are now, on Linux and Windows:

| Item | Shown when |
|---|---|
| Cut | The field isn't read-only and there is a selection, not just a caret. |
| Copy | There is a selection, not just a caret. |
| Paste | The field isn't read-only and the clipboard holds text. |
| Select all | The text isn't empty and isn't all selected already. On macOS, Flutter never shows it. |

So clicking on a line without selecting anything shows only Paste and Select all, as now.

_Toggle comment_ follows the same pattern and is left out when it can't do anything:

* the buffer is read-only (`_buffer.isReadOnly`), which also covers a `.th2` text tab while Mapiah is applying or saving the text;
* every line the caret or selection touches is empty or holds only spaces and tabs ([section 3.2](#32-comment-or-uncomment)).

Otherwise it is shown, also with just a caret, since it acts on the caret's line. The shortcut follows the same rules: in those two cases it does nothing.

### 3.6 Effects on the file's content

Nothing special is needed: the edit goes through `_onTextEditingChanged` like typing, so

* `.th` and `thconfig` tabs become dirty, and their debounced re-parse refreshes the project tree;
* in `.th2` text mode, the text is checked when it is applied, as after any edit. Commenting out a `scrap` or `endscrap` line, for example, gives a problem that the banner reports, as it would if the user typed the `#`.

## 4. Implementation

### 4.1 The line operation, as a pure function

New file `lib/src/auxiliary/th_text_toggle_comment_aux.dart`:

```dart
class THTextToggleCommentAux {
  /// The text and selection after toggling the comment of every line
  /// [selection] touches in [text].
  static TextEditingValue toggle(TextEditingValue value);
}
```

A second method, `static bool canToggle(TextEditingValue value)`, says whether `toggle` would change anything: `false` when every line the selection touches is empty or whitespace-only. The menu uses it to decide whether to show the item ([section 3.5](#35-when-the-menu-items-appear)).

* It works on `\n` line breaks: the editor's text always uses them (`THTextEditorController.lineEnding` is `mpUnixLineBreak`, and a `.th2` file with a lone carriage return can't be opened in text mode).
* The `#` character goes in `mp_constants.dart` (for example `thCommentChar`) if there isn't already a constant for it, per the "no magic numbers" rule.
* Keeping the logic out of the widget lets it be unit tested without a widget tree.

### 4.2 The menu item

In `_buildMainTextField`, give the `TextField` a `contextMenuBuilder`:

```dart
contextMenuBuilder: (BuildContext context, EditableTextState state) {
  final List<ContextMenuButtonItem> items =
      state.contextMenuButtonItems.toList();

  if (!isReadOnly &&
      THTextToggleCommentAux.canToggle(state.textEditingValue)) {
    items.add(ContextMenuButtonItem(
      label: appLocalizations.textEditorToggleComment,
      onPressed: () {
        state.hideToolbar();
        _handleToggleComment();
      },
    ));
  }

  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: state.contextMenuAnchors,
    buttonItems: items,
  );
},
```

* `state.contextMenuButtonItems` is the list Flutter's own default menu uses (`AdaptiveTextSelectionToolbar.editableText` takes its items from it), so Cut, Copy, Paste and Select all keep the rules of [section 3.5](#35-when-the-menu-items-appear), and any item a later Flutter version adds comes along too.
* Use `toList()` before adding: the getter builds a new list each time, but copying makes that independent of Flutter's implementation.
* Check that right-clicking outside the selection moves the caret before the menu opens, and that right-clicking inside it keeps the selection, as Flutter does by default, so the item acts on what the user sees.

`_handleToggleComment()` returns at once when the buffer is read-only or `canToggle` is `false`. Otherwise it assigns `THTextToggleCommentAux.toggle(_textEditingController.value)` to `_textEditingController.value` and gives the focus back to the field.

### 4.3 The keyboard shortcut

_Ctrl+/_ and _Cmd+/_, both accepted on every platform as the editor does for Ctrl/Cmd+S, F and Z, call the same `_handleToggleComment()`.

* Add a `_THTextEditorToggleCommentIntent` and bind it in the `Shortcuts` of `THTextEditorWidget.build`, next to the save and find intents, so it works in `.th`, `thconfig` and `.th2` text tabs, and not in the find and replace fields.
* Bind it three ways, each with `control: true` and again with `meta: true`, so it works on every keyboard layout:
  * `CharacterActivator('/')`: matches the key that types `/` on the current layout, whatever it is, and ignores Shift. This covers German (Shift+7) and other layouts where `/` needs Shift, which a key binding alone would miss because Shift is held too.
  * `SingleActivator(LogicalKeyboardKey.slash)`: the `/` key of US-like layouts, in case the platform doesn't report a character while Ctrl is held.
  * `SingleActivator(LogicalKeyboardKey.numpadDivide)`: the numeric keypad's `/`, on every layout.
* One key press can match more than one of these, for example Ctrl+/ on a US layout matches both the character and the key. That is safe: `Shortcuts` invokes only the first intent that matches an event, so the lines are toggled once. A widget test checks it.
* Test the German case by sending Shift+7 with character `/` and Ctrl held.
* No other Mapiah shortcut uses `/` today (`LogicalKeyboardKey.slash` appears nowhere in `lib/`).
* The menu item shows the shortcut, if `ContextMenuButtonItem` allows it; otherwise the help is enough.

### 4.4 Localization

New `.arb` key `textEditorToggleComment`, kept in key order:

* `intl_en.arb`: "Toggle comment", with a description naming `THTextEditorWidget._buildMainTextField`.
* `intl_pt.arb`: "Alternar comentário".

Then run `flutter gen-l10n`.

### 4.5 Help

* `assets/help/{en,pt}/th2_file_edit_page_help.md`:
  * the "Project text editor" section: right-clicking offers _Toggle comment_, and _Ctrl+/_ does the same. It adds or removes `#` at the start of every non-empty line the selection touches, with the rules of [section 3.2](#32-comment-or-uncomment);
  * the "Text mode" section: one line saying the same works in `.th2` text mode.
* `assets/help/{en,pt}/keyboard_shortcuts_main.md`, "Text editor" table: add _Toggle comment of the selected lines_ / _Alternar comentário das linhas selecionadas_, _Ctrl+/_, in alphabetical order. Its sentence says the table applies to `thconfig` and `.th` tabs; make it include `.th2` tabs in text mode, where Ctrl+F, Ctrl+S and the new shortcut work too.

### 4.6 CHANGELOG

A "New features" entry in the unreleased version of `CHANGELOG.md`.

## 5. Tests

Write them before the code.

**Unit tests**, in a new `test/t4013_th_text_toggle_comment_aux_test.dart` (the next free number when this plan was written; check again before creating it):

1. A caret on an uncommented line comments it; on a commented line it uncomments it; the caret stays on the same character.
2. A partial selection inside one line toggles the whole line.
3. A selection over several lines, all uncommented: all get `#`.
4. Several lines, all commented: all lose one `#`.
5. Mixed lines: all get `#`, and the commented ones end up with `##`.
6. A selection that ends at column 0 of the next line leaves that line out.
7. Lines indented with spaces get `#` at column 0, before the spaces; a line whose `#` comes after leading spaces counts as uncommented.
8. Empty and whitespace-only lines inside the range are left unchanged, and don't keep the other lines from being uncommented: `#a`, an empty line and `#b` give `a`, the empty line and `b`.
9. The first and the last line of the text, a text with no trailing line break, and an empty text.
10. Toggling twice gives back the original text and selection.
11. A selection with only empty or whitespace-only lines changes nothing, and `canToggle` is `false` for it; it is `true` as soon as one touched line has text.

**Widget tests**, in `t4014_th_text_editor_toggle_comment_test.dart`:

1. Right-clicking in a `.th` tab shows _Toggle comment_ together with Cut, Copy, Paste and Select all.
2. Choosing it toggles the selected lines, makes the tab dirty, and Ctrl+Z undoes it in one step.
3. In a `.th2` tab in text mode it toggles the lines, and Ctrl+Z undoes it through the TH2 text history.
4. With a read-only buffer it isn't shown, and the shortcut changes nothing.
5. PT strings: the item reads "Alternar comentário".
6. _Ctrl+/_ and _Cmd+/_ toggle the selected lines in a `.th`, a `thconfig` and a `.th2` text tab, and do nothing in the find field.
7. Right-clicking in a `thconfig` tab shows the item too.
8. The shortcut fires for the `/` key, for the numeric keypad's `/`, and for Shift+7 producing `/` (German layout), and one press toggles the lines once, not twice.
9. Which items appear: with just a caret, the menu shows Paste (with text in the clipboard), Select all and _Toggle comment_, but not Cut or Copy; with a selection it also shows Cut and Copy; with the caret on an empty line, _Toggle comment_ is left out; with a read-only buffer, Cut, Paste and _Toggle comment_ are left out.

## 6. Decisions

Confirmed on 2026-12-06:

1. **Empty lines** (empty or only spaces and tabs) are always skipped, even when only empty lines are selected.
2. **`thconfig` files** get the item and the shortcut too.
3. **Keyboard shortcut**: _Ctrl+/_ (_Cmd+/_ on macOS), matched by character, by the `/` key and by the keypad `/`, so every keyboard layout works.
6. **Menu items** follow Flutter's rules: unavailable items are left out, not shown disabled. _Toggle comment_ is left out when the buffer is read-only or every touched line is empty.
4. **Indented comments**: only a `#` in column 0 makes a line commented.
5. **XTherion lines**: no special treatment; undo restores them.
