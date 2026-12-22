// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Makes Esc close, in a dialog with `RawAutocomplete` fields, the open list
/// of suggestions, which hides part of the dialog, and the dialog only when
/// no list is open.
class MPSuggestionsDialogDismissWidget extends StatelessWidget {
  final Widget child;

  const MPSuggestionsDialogDismissWidget({super.key, required this.child});

  /// `RawAutocomplete` closes its list on a [DismissIntent], or passes it on
  /// when none is open.
  static void _dismiss(BuildContext context) {
    final BuildContext? focusContext = primaryFocus?.context;

    if (focusContext == null) {
      Navigator.of(context).pop();
    } else {
      Actions.maybeInvoke(focusContext, const DismissIntent());
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.escape): () => _dismiss(context),
    },
    child: Actions(
      actions: <Type, Action<Intent>>{
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            Navigator.of(context).pop();

            return null;
          },
        ),
      },
      child: child,
    ),
  );
}
