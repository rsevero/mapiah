// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The smallest and largest Dart VM integers (Linux, macOS and Windows): the
/// 64-bit limits.
///
/// Exported by `mp_constants.dart` everywhere except on the web, where
/// `mp_int_limits_web.dart` is. Keep the names the same in both files.
const int mpMinimumInt = -0x7fffffffffffffff - 1;
const int mpMaximumInt = 0x7fffffffffffffff;
