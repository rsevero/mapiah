// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_suggestions_dialog_dismiss_widget.dart';
import 'package:material_ui/material_ui.dart';

/// What a button of a dialog does, which decides its place.
enum MPDialogButtonRole {
  /// What the dialog is for, such as _Save_ or _Create_.
  main,

  /// Another way of doing it, such as _Save all_.
  other,

  /// Goes on without the user's work, such as _Don't save_.
  discard,

  /// Does nothing.
  cancel,

  /// Does it without closing the window.
  apply,

  /// Apart from the others, at the left, such as _Reset_.
  apart,
}

enum MPDialogButtonStyle { text, elevated, filled, outlined }

class MPDialogButton {
  final Key? key;
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final MPDialogButtonRole role;
  final MPDialogButtonStyle style;

  /// Whether Return presses this button instead of the main one.
  final bool isDefault;
  final FocusNode? focusNode;

  const MPDialogButton({
    this.key,
    required this.label,
    required this.onPressed,
    required this.role,
    this.style = MPDialogButtonStyle.text,
    this.isDefault = false,
    this.focusNode,
  });
}

/// The buttons of a dialog, in the order and the place of the system in use.
/// Every dialog that confirms or cancels something uses it, inside of an
/// [MPDialogKeysWidget], which gives them their keys. See _Dialog buttons_ in
/// `docs/plans/2026-12-26-platform-changes.md`.
class MPDialogButtonsWidget extends StatefulWidget {
  /// In any order: with several of the same role, the most important first.
  final List<MPDialogButton> buttons;

  /// Whether the default button takes the focus as the dialog opens, unless a
  /// text field does.
  final bool autofocusDefault;

  const MPDialogButtonsWidget({
    super.key,
    required this.buttons,
    this.autofocusDefault = true,
  });

  /// The _OK_ and _Cancel_ of the option windows.
  MPDialogButtonsWidget.okCancel({
    super.key,
    required VoidCallback? onPressedOk,
    required VoidCallback? onPressedCancel,
  }) : buttons = _okCancelButtons(onPressedOk, onPressedCancel),
       autofocusDefault = false;

  static List<MPDialogButton> _okCancelButtons(
    VoidCallback? onPressedOk,
    VoidCallback? onPressedCancel,
  ) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return <MPDialogButton>[
      MPDialogButton(
        label: appLocalizations.mpButtonOK,
        onPressed: onPressedOk,
        role: MPDialogButtonRole.main,
        style: MPDialogButtonStyle.elevated,
      ),
      MPDialogButton(
        label: appLocalizations.mpButtonCancel,
        onPressed: onPressedCancel,
        role: MPDialogButtonRole.cancel,
        style: MPDialogButtonStyle.elevated,
      ),
    ];
  }

  /// [buttons], without those apart, from left to right.
  static List<MPDialogButton> ordered(List<MPDialogButton> buttons) {
    List<MPDialogButton> withRole(MPDialogButtonRole role) =>
        buttons.where((MPDialogButton button) => button.role == role).toList();

    final List<MPDialogButton> main = withRole(MPDialogButtonRole.main);
    final List<MPDialogButton> other = withRole(MPDialogButtonRole.other);
    final List<MPDialogButton> discard = withRole(MPDialogButtonRole.discard);
    final List<MPDialogButton> cancel = withRole(MPDialogButtonRole.cancel);
    final List<MPDialogButton> apply = withRole(MPDialogButtonRole.apply);

    return (defaultTargetPlatform == TargetPlatform.windows)
        ? <MPDialogButton>[...main, ...other, ...discard, ...cancel, ...apply]
        : <MPDialogButton>[
            ...discard,
            ...cancel,
            ...apply,
            ...other.reversed,
            ...main,
          ];
  }

  @override
  State<MPDialogButtonsWidget> createState() => _MPDialogButtonsWidgetState();
}

class _MPDialogButtonsWidgetState extends State<MPDialogButtonsWidget> {
  final FocusNode _defaultFocusNode = FocusNode();
  _MPDialogKeysWidgetState? _keys;

  @override
  void initState() {
    super.initState();

    /// Only now, as a text field asks for the focus after the frame too, and
    /// the first to ask gets it.
    if (widget.autofocusDefault) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final FocusNode focusNode =
            defaultButton?.focusNode ?? _defaultFocusNode;

        if (mounted && focusNode.canRequestFocus) {
          FocusScope.of(context).autofocus(focusNode);
        }
      });
    }
  }

  MPDialogButton? _buttonWhere(bool Function(MPDialogButton button) test) =>
      widget.buttons.where(test).firstOrNull;

  MPDialogButton? get defaultButton =>
      _buttonWhere((MPDialogButton button) => button.isDefault) ??
      _buttonWhere(
        (MPDialogButton button) => button.role == MPDialogButtonRole.main,
      );

  MPDialogButton? get cancelButton => _buttonWhere(
    (MPDialogButton button) => button.role == MPDialogButtonRole.cancel,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final _MPDialogKeysWidgetState? keys = context
        .dependOnInheritedWidgetOfExactType<_MPDialogKeysScope>()
        ?.state;

    if (keys != _keys) {
      _keys?.removeButtons(this);
      _keys = keys;
      keys?.addButtons(this);
    }
  }

  @override
  void dispose() {
    _keys?.removeButtons(this);
    _defaultFocusNode.dispose();
    super.dispose();
  }

  Widget _buildButton(MPDialogButton button) {
    final FocusNode? focusNode =
        button.focusNode ??
        (identical(button, defaultButton) ? _defaultFocusNode : null);
    final Widget label = Text(button.label);

    return switch (button.style) {
      MPDialogButtonStyle.text => TextButton(
        key: button.key,
        focusNode: focusNode,
        onPressed: button.onPressed,
        child: label,
      ),
      MPDialogButtonStyle.elevated => ElevatedButton(
        key: button.key,
        focusNode: focusNode,
        onPressed: button.onPressed,
        child: label,
      ),
      MPDialogButtonStyle.filled => FilledButton(
        key: button.key,
        focusNode: focusNode,
        onPressed: button.onPressed,
        child: label,
      ),
      MPDialogButtonStyle.outlined => OutlinedButton(
        key: button.key,
        focusNode: focusNode,
        onPressed: button.onPressed,
        child: label,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> apart = <Widget>[
      for (final MPDialogButton button in widget.buttons)
        if (button.role == MPDialogButtonRole.apart) _buildButton(button),
    ];
    final Widget others = Wrap(
      alignment: WrapAlignment.end,
      runSpacing: mpButtonSpace,
      children: <Widget>[
        /// The space goes in the buttons, as a [Wrap] leaves its `spacing`
        /// out of its width, which some windows take theirs from.
        for (final (int index, MPDialogButton button)
            in MPDialogButtonsWidget.ordered(widget.buttons).indexed)
          Padding(
            padding: EdgeInsets.only(left: (index == 0) ? 0 : mpButtonSpace),
            child: _buildButton(button),
          ),
      ],
    );

    return apart.isEmpty
        ? Align(
            alignment: Alignment.centerRight,
            heightFactor: 1,
            child: others,
          )
        /// On lines of their own where they don't all fit on one.
        : OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: mpButtonSpace,
            overflowSpacing: mpButtonSpace,
            overflowAlignment: OverflowBarAlignment.end,
            children: <Widget>[...apart, others],
          );
  }
}

/// Gives the [MPDialogButtonsWidget] inside of [child] its keys, wherever the
/// focus is in [child]: Return presses the default button, and Esc, or ⌘. on
/// macOS, cancels. Return stays with a button, a menu and a text field that
/// use it themselves.
class MPDialogKeysWidget extends StatefulWidget {
  /// Whether Esc presses the cancel button. Not needed in the dialogs that Esc
  /// closes without an answer, as Flutter does by itself.
  final bool handlesEscape;
  final Widget child;

  const MPDialogKeysWidget({
    super.key,
    this.handlesEscape = false,
    required this.child,
  });

  @override
  State<MPDialogKeysWidget> createState() => _MPDialogKeysWidgetState();
}

class _MPDialogKeysWidgetState extends State<MPDialogKeysWidget> {
  final List<_MPDialogButtonsWidgetState> _buttons =
      <_MPDialogButtonsWidgetState>[];

  void addButtons(_MPDialogButtonsWidgetState buttons) => _buttons.add(buttons);

  void removeButtons(_MPDialogButtonsWidgetState buttons) =>
      _buttons.remove(buttons);

  /// Whether what has the focus uses Return itself.
  bool _isReturnUsedByFocus() {
    final BuildContext? focusContext = primaryFocus?.context;

    if (focusContext == null) {
      return false;
    }

    bool isUsed = false;

    focusContext.visitAncestorElements((Element element) {
      final Widget ancestor = element.widget;

      if (identical(element, context)) {
        return false;
      }

      isUsed =
          (ancestor is ButtonStyleButton) ||
          (ancestor is IconButton) ||
          (ancestor is DropdownMenu) ||
          (ancestor is DropdownButton) ||
          ((ancestor is EditableText) &&
              ((ancestor.onSubmitted != null) ||
                  ancestor.controller.value.composing.isValid));

      return !isUsed;
    });

    return isUsed;
  }

  /// Closes the list of suggestions of the field with the focus, or presses the
  /// cancel button, or else does what Esc does in the dialogs of Flutter.
  KeyEventResult _cancel() {
    final BuildContext? focusContext = primaryFocus?.context;
    final VoidCallback? onPressed =
        _buttons.lastOrNull?.cancelButton?.onPressed;
    final bool hasSuggestions =
        focusContext
            ?.findAncestorWidgetOfExactType<
              MPSuggestionsDialogDismissWidget
            >() !=
        null;

    if ((onPressed != null) && !hasSuggestions) {
      onPressed();

      return KeyEventResult.handled;
    }

    if (focusContext == null) {
      return KeyEventResult.ignored;
    }

    final Action<DismissIntent>? dismiss = Actions.maybeFind<DismissIntent>(
      focusContext,
    );

    if ((dismiss == null) || !dismiss.isEnabled(const DismissIntent())) {
      return KeyEventResult.ignored;
    }

    Actions.invoke(focusContext, const DismissIntent());

    return KeyEventResult.handled;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }

    final LogicalKeyboardKey key = event.logicalKey;
    final bool isPress = event is KeyDownEvent;

    if (isPress &&
        ((widget.handlesEscape &&
                (key == LogicalKeyboardKey.escape) &&
                !MPInteractionAux.isAnyModifierPressed()) ||
            ((defaultTargetPlatform == TargetPlatform.macOS) &&
                (key == LogicalKeyboardKey.period) &&
                MPInteractionAux.isOnlyMainModifierPressed()))) {
      return _cancel();
    }

    if (((key != LogicalKeyboardKey.enter) &&
            (key != LogicalKeyboardKey.numpadEnter)) ||
        MPInteractionAux.isAnyModifierPressed()) {
      return KeyEventResult.ignored;
    }

    /// Held, it presses no button again, such as one of a dialog that opened
    /// with it.
    if (!isPress) {
      return (_buttons.isEmpty || MPInteractionAux.isTextInputFocused())
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }

    if (_isReturnUsedByFocus()) {
      return KeyEventResult.ignored;
    }

    final VoidCallback? onPressed =
        _buttons.lastOrNull?.defaultButton?.onPressed;

    if (onPressed == null) {
      return KeyEventResult.ignored;
    }

    onPressed();

    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _onKeyEvent,
    child: _MPDialogKeysScope(state: this, child: widget.child),
  );
}

class _MPDialogKeysScope extends InheritedWidget {
  final _MPDialogKeysWidgetState state;

  const _MPDialogKeysScope({required this.state, required super.child});

  @override
  bool updateShouldNotify(_MPDialogKeysScope oldWidget) =>
      state != oldWidget.state;
}
