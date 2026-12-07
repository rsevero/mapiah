// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

/// Therion's `adjust_step(len, s)` from `thLine.mp`: the step a line
/// decorator really takes along a line of length `len` when it asks for
/// `s`, so that the line holds a whole number of steps.
abstract final class MPAdjustStepAux {
  /// How many steps `adjust_step(len, s)` divides a line of [length] into:
  /// `floor(len / s)` when `s <= len / 2`, otherwise 2. Never more than
  /// [maximum], and 0 for an empty line or step.
  static int count(double length, double step, {int maximum = 100000}) {
    if ((length <= 0) || (step <= 0)) {
      return 0;
    }

    if (step <= length / 2) {
      return math.min((length / step).floor(), maximum);
    }

    return 2;
  }
}
