// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditPageSimplifyLineMixin on MPTH2FileEditState {
  static const Map<MPShortcut, MPLineSimplificationMethod> _methods =
      <MPShortcut, MPLineSimplificationMethod>{
        MPShortcut.simplifyLines: MPLineSimplificationMethod.keepOriginalTypes,
        MPShortcut.simplifyLinesToBezier:
            MPLineSimplificationMethod.forceBezier,
        MPShortcut.simplifyLinesToStraight:
            MPLineSimplificationMethod.forceStraight,
      };

  /// What [command] does to simplify lines, or `null` when it is about
  /// something else.
  VoidCallback? simplifyLinesCommandAction(MPShortcut command) {
    if (command == MPShortcut.simplifyLinesInteractively) {
      return () =>
          th2FileEditController.openInteractiveLineSimplificationDialog();
    }

    final MPLineSimplificationMethod? method = _methods[command];

    if (method == null) {
      return null;
    }

    return () {
      elementEditController.setLineSimplificationMethod(method);
      elementEditController.simplifySelectedLines();
    };
  }

  /// L with other modifiers starts the simplification over, from the lines
  /// as they are then.
  void resetLineSimplificationOnKey(KeyDownEvent event) {
    if ((event.logicalKey == LogicalKeyboardKey.keyL) &&
        !MPShortcut.simplifyLinesInteractively.matches(event) &&
        !_methods.keys.any((MPShortcut command) => command.matches(event))) {
      elementEditController.resetOriginalFileForLineSimplification();
    }
  }
}
