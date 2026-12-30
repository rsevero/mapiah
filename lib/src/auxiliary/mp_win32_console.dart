// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ffi' as ffi;

/// The console Mapiah was started from on Windows, if any.
///
/// Only call it on Windows.
class MPWin32Console {
  MPWin32Console._();

  /// `CP_UTF8`.
  static const int _utf8CodePage = 65001;

  /// What `GetConsoleOutputCP` returns without a console.
  static const int _noCodePage = 0;

  static final ffi.DynamicLibrary _kernel32 = ffi.DynamicLibrary.open(
    'kernel32.dll',
  );

  static final int Function() _getOutputCodePage = _kernel32
      .lookupFunction<ffi.Uint32 Function(), int Function()>(
        'GetConsoleOutputCP',
      );
  static final int Function(int) _setOutputCodePage = _kernel32
      .lookupFunction<ffi.Int32 Function(ffi.Uint32), int Function(int)>(
        'SetConsoleOutputCP',
      );

  /// Runs [write] with the console reading what is written as UTF-8, as Dart
  /// writes it. The console then gets its own code page back, since it goes on
  /// being used after Mapiah quits.
  static Future<void> runInUTF8(Future<void> Function() write) async {
    final int codePage = _getOutputCodePage();

    if ((codePage == _noCodePage) || (codePage == _utf8CodePage)) {
      return write();
    }

    _setOutputCodePage(_utf8CodePage);

    try {
      await write();
    } finally {
      _setOutputCodePage(codePage);
    }
  }
}
