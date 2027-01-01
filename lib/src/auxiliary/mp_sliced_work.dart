// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mapiah/src/constants/mp_constants.dart';

/// Thrown by [MPSlicedWork.pauseIfDue] when the work is no longer wanted.
class MPSlicedWorkStoppedException implements Exception {
  const MPSlicedWorkStoppedException();
}

/// Long work on the thread of the interface, done in short slices: between
/// them, keys are handled and frames are drawn. The work calls [pauseIfDue]
/// wherever it can stop for a while.
class MPSlicedWork {
  /// Whether the result of the work is still of use; asked after each pause.
  final bool Function() isWanted;

  final Stopwatch _slice = Stopwatch()..start();

  /// How many pauses were made, so tests can tell that there were some.
  @visibleForTesting
  static int pauseCount = 0;

  MPSlicedWork({required this.isWanted});

  /// Whether the current slice took its time. Asked first where [pauseIfDue]
  /// is called many times, which then waits for nothing most of them.
  bool get isPauseDue =>
      _slice.elapsedMilliseconds >= mpSlicedWorkSliceMilliseconds;

  /// Lets the other events run if the slice took its time. Throws an
  /// [MPSlicedWorkStoppedException] if the work is then no longer wanted.
  Future<void> pauseIfDue() async {
    if (!isPauseDue) {
      return;
    }

    pauseCount++;
    await Future<void>.delayed(Duration.zero);

    if (!isWanted()) {
      throw const MPSlicedWorkStoppedException();
    }

    _slice.reset();
  }
}
