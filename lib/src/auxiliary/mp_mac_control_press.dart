// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';

/// On macOS, a press with the Control key held is one of the right button, for
/// mice and trackpads with a single button. The whole press is, even if the key
/// is released before the button. Nothing changes on the other systems.
class MPMacControlPress {
  final Set<int> _pointers = <int>{};

  /// [event], with the right button instead of the main one when it is part of
  /// such a press.
  PointerEvent convert(PointerEvent event) {
    switch (event) {
      case PointerDownEvent _:
        if ((defaultTargetPlatform != TargetPlatform.macOS) ||
            (event.buttons != kPrimaryButton) ||
            !MPInteractionAux.isCtrlPressed()) {
          return event;
        }

        _pointers.add(event.pointer);

        return event.copyWith(buttons: kSecondaryButton);
      case PointerMoveEvent _:
        return _pointers.contains(event.pointer)
            ? event.copyWith(buttons: kSecondaryButton)
            : event;
      case PointerUpEvent _ || PointerCancelEvent _:
        _pointers.remove(event.pointer);

        return event;
      default:
        return event;
    }
  }
}
