// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ffi' as ffi;

/// The console Mapiah was started from on Windows, if any, which
/// `windows/runner/main.cpp` attaches it to.
///
/// Windows gives a program with windows no output to that console, and its
/// shell doesn't wait for the program: it shows its next prompt at once. So
/// [write] writes to the console itself. In the Command Prompt, it does it in
/// the place of that prompt, and then makes the shell show a new one.
///
/// Only call it on Windows.
class MPWin32Console {
  MPWin32Console._();

  /// `GENERIC_READ | GENERIC_WRITE`.
  static const int _readAndWrite = 0x80000000 | 0x40000000;

  /// `FILE_SHARE_READ | FILE_SHARE_WRITE`.
  static const int _shareReadAndWrite = 0x00000001 | 0x00000002;

  /// `OPEN_EXISTING`.
  static const int _openExisting = 3;

  /// `INVALID_HANDLE_VALUE`.
  static const int _invalidHandle = -1;

  /// `LPTR`: fixed memory, set to zero.
  static const int _zeroedMemory = 0x0040;

  /// `CONSOLE_SCREEN_BUFFER_INFO`, in 16-bit units: its size, and where the
  /// width of the console and the cursor are in it.
  static const int _screenInfoLength = 11;
  static const int _widthIndex = 0;
  static const int _cursorXIndex = 2;
  static const int _cursorYIndex = 3;

  /// `INPUT_RECORD` of a key, in 16-bit units: its size, and where its fields
  /// are in it.
  static const int _keyRecordLength = 10;
  static const int _eventTypeIndex = 0;
  static const int _isKeyDownIndex = 2;
  static const int _repeatCountIndex = 4;
  static const int _virtualKeyIndex = 5;
  static const int _scanCodeIndex = 6;
  static const int _characterIndex = 7;

  /// `KEY_EVENT`.
  static const int _keyEvent = 0x0001;

  /// `VK_RETURN`, its scan code and its character.
  static const int _enterKey = 0x0D;
  static const int _enterScanCode = 0x1C;
  static const int _enterCharacter = 0x0D;

  static const int _bytesPerUnit = 2;
  static const int _bitsPerUnit = 16;
  static const int _space = 0x20;

  /// How the prompt of the Command Prompt ends, and how PowerShell's starts.
  static const String _promptEnd = '>';
  static const String _powerShellPromptStart = 'PS ';

  static final ffi.DynamicLibrary _kernel32 = ffi.DynamicLibrary.open(
    'kernel32.dll',
  );

  static final ffi.Pointer<ffi.Uint16> Function(int, int) _allocate = _kernel32
      .lookupFunction<
        ffi.Pointer<ffi.Uint16> Function(ffi.Uint32, ffi.IntPtr),
        ffi.Pointer<ffi.Uint16> Function(int, int)
      >('LocalAlloc');
  static final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Uint16>) _free =
      _kernel32.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Uint16>),
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Uint16>)
      >('LocalFree');
  static final int Function(
    ffi.Pointer<ffi.Uint16>,
    int,
    int,
    ffi.Pointer<ffi.Void>,
    int,
    int,
    int,
  )
  _createFile = _kernel32
      .lookupFunction<
        ffi.IntPtr Function(
          ffi.Pointer<ffi.Uint16>,
          ffi.Uint32,
          ffi.Uint32,
          ffi.Pointer<ffi.Void>,
          ffi.Uint32,
          ffi.Uint32,
          ffi.IntPtr,
        ),
        int Function(
          ffi.Pointer<ffi.Uint16>,
          int,
          int,
          ffi.Pointer<ffi.Void>,
          int,
          int,
          int,
        )
      >('CreateFileW');
  static final int Function(int) _closeHandle = _kernel32
      .lookupFunction<ffi.Int32 Function(ffi.IntPtr), int Function(int)>(
        'CloseHandle',
      );
  static final int Function(int, ffi.Pointer<ffi.Uint16>) _getScreenInfo =
      _kernel32.lookupFunction<
        ffi.Int32 Function(ffi.IntPtr, ffi.Pointer<ffi.Uint16>),
        int Function(int, ffi.Pointer<ffi.Uint16>)
      >('GetConsoleScreenBufferInfo');
  static final int Function(
    int,
    ffi.Pointer<ffi.Uint16>,
    int,
    int,
    ffi.Pointer<ffi.Uint16>,
  )
  _readCharacters = _kernel32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.IntPtr,
          ffi.Pointer<ffi.Uint16>,
          ffi.Uint32,
          ffi.Uint32,
          ffi.Pointer<ffi.Uint16>,
        ),
        int Function(
          int,
          ffi.Pointer<ffi.Uint16>,
          int,
          int,
          ffi.Pointer<ffi.Uint16>,
        )
      >('ReadConsoleOutputCharacterW');
  static final int Function(int, int, int, int, ffi.Pointer<ffi.Uint16>)
  _fillCharacters = _kernel32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.IntPtr,
          ffi.Uint16,
          ffi.Uint32,
          ffi.Uint32,
          ffi.Pointer<ffi.Uint16>,
        ),
        int Function(int, int, int, int, ffi.Pointer<ffi.Uint16>)
      >('FillConsoleOutputCharacterW');
  static final int Function(int, int) _setCursor = _kernel32
      .lookupFunction<
        ffi.Int32 Function(ffi.IntPtr, ffi.Uint32),
        int Function(int, int)
      >('SetConsoleCursorPosition');
  static final int Function(
    int,
    ffi.Pointer<ffi.Uint16>,
    int,
    ffi.Pointer<ffi.Uint16>,
    ffi.Pointer<ffi.Void>,
  )
  _writeConsole = _kernel32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.IntPtr,
          ffi.Pointer<ffi.Uint16>,
          ffi.Uint32,
          ffi.Pointer<ffi.Uint16>,
          ffi.Pointer<ffi.Void>,
        ),
        int Function(
          int,
          ffi.Pointer<ffi.Uint16>,
          int,
          ffi.Pointer<ffi.Uint16>,
          ffi.Pointer<ffi.Void>,
        )
      >('WriteConsoleW');
  static final int Function(
    int,
    ffi.Pointer<ffi.Uint16>,
    int,
    ffi.Pointer<ffi.Uint16>,
  )
  _writeInput = _kernel32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.IntPtr,
          ffi.Pointer<ffi.Uint16>,
          ffi.Uint32,
          ffi.Pointer<ffi.Uint16>,
        ),
        int Function(int, ffi.Pointer<ffi.Uint16>, int, ffi.Pointer<ffi.Uint16>)
      >('WriteConsoleInputW');

  /// Writes [text] and a line break. Does nothing without a console.
  static void write(String text) {
    _withDevice(r'CONOUT$', (int output) {
      final ({int width, int x, int y})? cursor = _cursor(output);
      final String line = (cursor == null) ? '' : _lineToCursor(output, cursor);
      final bool isAtPrompt = isEmptyPrompt(line);

      if (isAtPrompt && (cursor != null)) {
        _withMemory(_bytesPerUnit, (ffi.Pointer<ffi.Uint16> count) {
          final int lineStart = _position(0, cursor.y);

          _fillCharacters(output, _space, cursor.x, lineStart, count);
          _setCursor(output, lineStart);
        });
      } else if (line.isNotEmpty) {
        _writeText(output, '\r\n');
      }

      _writeText(output, '${text.replaceAll('\n', '\r\n')}\r\n');

      /// Anything typed meanwhile is after the text: Enter would run it.
      if (isAtPrompt && (_cursor(output)?.x == 0)) {
        _pressEnter();
      }
    });
  }

  /// Whether [line], what the console shows from the start of the line to the
  /// cursor, is a prompt of the Command Prompt with nothing typed after it. A
  /// prompt the user changed to end in another way isn't recognized: Enter is
  /// then left to the user, as it could run a command being typed.
  ///
  /// PowerShell's is left alone: it keeps the row of its prompt, so it would
  /// show the new one over the text.
  static bool isEmptyPrompt(String line) =>
      line.endsWith(_promptEnd) && !line.startsWith(_powerShellPromptStart);

  /// `COORD`, as it is given to a function.
  static int _position(int x, int y) => (y << _bitsPerUnit) | x;

  static ({int width, int x, int y})? _cursor(int output) =>
      _withMemory(_screenInfoLength, (ffi.Pointer<ffi.Uint16> info) {
        return (_getScreenInfo(output, info) == 0)
            ? null
            : (
                width: info[_widthIndex],
                x: info[_cursorXIndex],
                y: info[_cursorYIndex],
              );
      });

  static String _lineToCursor(int output, ({int width, int x, int y}) cursor) {
    if (cursor.x == 0) {
      return '';
    }

    /// The count of characters read, a `DWORD`, comes after them.
    return _withMemory(cursor.x + _bytesPerUnit, (
          ffi.Pointer<ffi.Uint16> line,
        ) {
          final bool isRead =
              _readCharacters(
                output,
                line,
                cursor.x,
                _position(0, cursor.y),
                line + cursor.x,
              ) !=
              0;

          return isRead
              ? String.fromCharCodes(<int>[
                  for (int i = 0; i < cursor.x; i++) line[i],
                ])
              : '';
        }) ??
        '';
  }

  static void _writeText(int output, String text) {
    _withText(text, (ffi.Pointer<ffi.Uint16> characters) {
      _withMemory(_bytesPerUnit, (ffi.Pointer<ffi.Uint16> count) {
        _writeConsole(output, characters, text.length, count, ffi.nullptr);
      });
    });
  }

  /// Makes the shell show a new prompt.
  static void _pressEnter() {
    _withDevice(r'CONIN$', (int input) {
      _withMemory(2 * _keyRecordLength + _bytesPerUnit, (
        ffi.Pointer<ffi.Uint16> records,
      ) {
        for (int i = 0; i < 2; i++) {
          final ffi.Pointer<ffi.Uint16> record = records + i * _keyRecordLength;

          record[_eventTypeIndex] = _keyEvent;
          record[_isKeyDownIndex] = (i == 0) ? 1 : 0;
          record[_repeatCountIndex] = 1;
          record[_virtualKeyIndex] = _enterKey;
          record[_scanCodeIndex] = _enterScanCode;
          record[_characterIndex] = _enterCharacter;
        }

        _writeInput(input, records, 2, records + 2 * _keyRecordLength);
      });
    });
  }

  /// Opens the console's [name], `CONOUT$` or `CONIN$`, for [use].
  static void _withDevice(String name, void Function(int) use) {
    final int device =
        _withText(
          name,
          (ffi.Pointer<ffi.Uint16> characters) => _createFile(
            characters,
            _readAndWrite,
            _shareReadAndWrite,
            ffi.nullptr,
            _openExisting,
            0,
            0,
          ),
        ) ??
        _invalidHandle;

    if (device == _invalidHandle) {
      return;
    }

    try {
      use(device);
    } finally {
      _closeHandle(device);
    }
  }

  /// [use] with [text] in memory, ending with a zero.
  static T? _withText<T>(
    String text,
    T? Function(ffi.Pointer<ffi.Uint16>) use,
  ) => _withMemory(text.length + 1, (ffi.Pointer<ffi.Uint16> characters) {
    for (int i = 0; i < text.length; i++) {
      characters[i] = text.codeUnitAt(i);
    }

    return use(characters);
  });

  /// [use] with [length] 16-bit units of memory, all zero, or null without
  /// memory.
  static T? _withMemory<T>(
    int length,
    T? Function(ffi.Pointer<ffi.Uint16>) use,
  ) {
    final ffi.Pointer<ffi.Uint16> memory = _allocate(
      _zeroedMemory,
      length * _bytesPerUnit,
    );

    if (memory == ffi.nullptr) {
      return null;
    }

    try {
      return use(memory);
    } finally {
      _free(memory);
    }
  }
}
