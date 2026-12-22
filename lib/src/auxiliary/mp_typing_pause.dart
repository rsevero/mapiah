// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:mapiah/src/constants/mp_constants.dart';

/// Waits for a pause in typing before acting on what was typed, so typing a
/// word in a search or filter field acts once, not once per letter. Each
/// [schedule] replaces the waiting action and restarts the wait of
/// [mpTypingPauseMilliseconds].
class MPTypingPause {
  Timer? _timer;

  VoidCallback? _action;

  /// Whether an action waits for the pause.
  bool get isPending => _action != null;

  /// Runs [action] once typing pauses, instead of any action waiting.
  void schedule(VoidCallback action) {
    _timer?.cancel();
    _action = action;
    _timer = Timer(
      const Duration(milliseconds: mpTypingPauseMilliseconds),
      flush,
    );
  }

  /// Runs the waiting action now, as on Enter; does nothing when none waits.
  void flush() {
    final VoidCallback? action = _action;

    cancel();
    action?.call();
  }

  /// Drops the waiting action, if any.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _action = null;
  }

  /// Drops the waiting action; for its owner's `dispose`.
  void dispose() => cancel();
}
