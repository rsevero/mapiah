// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditPageSimplifyLineMixin on MPTH2FileEditState {
  bool onSimplifyLinesKeyDownEvent(KeyDownEvent event) {
    if (MPShortcut.simplifyLinesInteractively.matches(event)) {
      th2FileEditController.openInteractiveLineSimplificationDialog();

      return true;
    }

    final MPLineSimplificationMethod? method =
        MPShortcut.simplifyLines.matches(event)
        ? MPLineSimplificationMethod.keepOriginalTypes
        : MPShortcut.simplifyLinesToBezier.matches(event)
        ? MPLineSimplificationMethod.forceBezier
        : MPShortcut.simplifyLinesToStraight.matches(event)
        ? MPLineSimplificationMethod.forceStraight
        : null;

    if (method == null) {
      if (event.logicalKey == LogicalKeyboardKey.keyL) {
        elementEditController.resetOriginalFileForLineSimplification();
      }

      return false;
    }

    elementEditController.setLineSimplificationMethod(method);
    elementEditController.simplifySelectedLines();

    return true;
  }
}
