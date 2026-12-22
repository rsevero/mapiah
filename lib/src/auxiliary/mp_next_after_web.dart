// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:mapiah/src/constants/mp_constants.dart';

/// `MPNumericAux.nextUp()` and `nextDown()` for the web build.
///
/// The Linux, macOS and Windows version reads a double's bits as one 64-bit
/// integer, which the web doesn't have: dart2js doesn't support
/// `ByteData.getUint64()`, and its integers are exact only up to 2^53. This
/// version reads the bits as two unsigned 32-bit words instead, so it works on
/// every platform. The tests run it on the Dart VM.
class MPNextAfterWeb {
  /// Scratch buffer for [_stepMagnitude]: reused so [nextUp] and [nextDown]
  /// don't allocate on every call.
  static final ByteData _doubleBits = ByteData(mpDoubleByteSize);

  /// The smallest double greater than [x], as IEEE 754 nextUp: NaN and
  /// infinity stay the same, zero (of either sign) becomes
  /// `double.minPositive`, and `-double.minPositive` becomes `-0.0`.
  static double nextUp(double x) {
    if (x.isNaN || (x == double.infinity)) {
      return x;
    }

    if (x == 0.0) {
      return double.minPositive;
    }

    return _stepMagnitude(x, increase: x > 0.0);
  }

  /// The largest double smaller than [x], as IEEE 754 nextDown: the mirror of
  /// [nextUp].
  static double nextDown(double x) => -nextUp(-x);

  /// Moves [x], which is neither NaN nor zero, to the adjacent double, away
  /// from zero when [increase] is true and toward zero otherwise.
  ///
  /// The sign bit is in the high word, so stepping the other 63 bits as a
  /// 64-bit number, carrying from the low word into the high one, gives the
  /// adjacent double in every case: subnormals, the step from the largest
  /// subnormal to the smallest normal, from `double.maxFinite` to infinity and
  /// from negative infinity to `-double.maxFinite`.
  static double _stepMagnitude(double x, {required bool increase}) {
    _doubleBits.setFloat64(0, x);

    int high = _doubleBits.getUint32(0);
    int low = _doubleBits.getUint32(mpDoubleLowWordByteOffset);

    if (increase) {
      if (low == mpUint32MaxValue) {
        low = 0;
        high++;
      } else {
        low++;
      }
    } else {
      if (low == 0) {
        low = mpUint32MaxValue;
        high--;
      } else {
        low--;
      }
    }

    _doubleBits.setUint32(0, high);
    _doubleBits.setUint32(mpDoubleLowWordByteOffset, low);

    return _doubleBits.getFloat64(0);
  }
}
