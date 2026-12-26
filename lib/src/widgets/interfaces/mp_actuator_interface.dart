// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

abstract interface class MPActuatorInterface {
  /// These methods are used to allow the Actuator to actually actuate on the
  /// selected events. These are the methods where the actual desired actions
  /// should be performed when the events are triggered.
  Future<void> onPrimaryButtonPointerDown(PointerDownEvent event) {
    return Future.value();
  }

  void onSecondaryButtonPointerDown(PointerDownEvent event);

  void onTertiaryButtonPointerDown(PointerDownEvent event);

  void onPrimaryButtonDragUpdate(PointerMoveEvent event);

  void onSecondaryButtonDragUpdate(PointerMoveEvent event);

  void onTertiaryButtonDragUpdate(PointerMoveEvent event);

  void onPrimaryButtonDragEnd(PointerUpEvent event);

  /// Called when the primary pointer is cancelled (focus loss, gesture-arena
  /// cancellation, interrupted touch/stylus input) instead of reaching a
  /// normal pointer-up. Implementations must not treat this as a click or
  /// commit any partial action.
  void onPrimaryButtonPointerCancel(PointerCancelEvent event) {}

  void onSecondaryButtonDragEnd(PointerUpEvent event);

  void onTertiaryButtonDragEnd(PointerUpEvent event);

  Future<void> onPrimaryButtonClick(PointerUpEvent event);

  Future<void> onPrimaryButtonDoubleClick(PointerUpEvent event) {
    return Future.value();
  }

  void onSecondaryButtonClick(PointerUpEvent event);

  void onSelectAll();

  void onTertiaryButtonClick(PointerUpEvent event);

  void onTertiaryButtonScroll(PointerScrollEvent event);

  /// A trackpad two-finger gesture (drag and/or pinch) starts.
  void onTrackpadPanZoomStart(PointerPanZoomStartEvent event);

  /// A trackpad two-finger gesture moves: [PointerPanZoomUpdateEvent.panDelta]
  /// is the finger movement since the last update and
  /// [PointerPanZoomUpdateEvent.scale] the finger distance ratio since the
  /// start.
  void onTrackpadPanZoomUpdate(PointerPanZoomUpdateEvent event);

  /// A trackpad two-finger gesture ends.
  void onTrackpadPanZoomEnd(PointerPanZoomEndEvent event);

  void onDeselectAll();

  /// Handles a pressed key. Returns whether it was used, so that nothing else,
  /// in Mapiah or in the system, acts on it too.
  bool onKeyDownEvent(KeyDownEvent event);

  /// Handles a key still held. Returns whether it was used: a key whose press
  /// was used stays used while it is held, even if it doesn't repeat.
  bool onKeyRepeatEvent(KeyRepeatEvent event);

  /// Handles a released key. Returns whether its press was used.
  bool onKeyUpEvent(KeyUpEvent event);
}
