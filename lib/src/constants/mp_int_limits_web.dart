// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The smallest and largest integers that are exact on the web: ±(2^53 − 1),
/// JavaScript's `Number.MIN_SAFE_INTEGER` and `Number.MAX_SAFE_INTEGER`.
///
/// On the web integers are JavaScript numbers, so the 64-bit limits of
/// `mp_int_limits_native.dart` are not exact there, and the web compiler
/// refuses their literals even in code that never runs: they must stay in a
/// file the web build doesn't read.
///
/// Exported by `mp_constants.dart` instead of `mp_int_limits_native.dart` on
/// the web, when `dart:js_interop` exists. Keep the names the same in both
/// files.
///
/// Written in hex to show 2^53 − 1: 53 one bits. Not as `(1 << 53) - 1`: the
/// web compiler evaluates `<<` with JavaScript's 32-bit operations, even in a
/// constant, which makes it -1 there.
const int mpMinimumInt = -0x1FFFFFFFFFFFFF;
const int mpMaximumInt = 0x1FFFFFFFFFFFFF;
