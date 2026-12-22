// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:charset/charset.dart';

/// Encodes and decodes Therion file contents by the encoding name written in
/// the file (`encoding <name>`). Readers and writers share it, so a file is
/// always written with the same encoding it is read with.
class MPEncodingAux {
  /// Therion ISO charset names have no hyphen after "ISO" (`ISO8859-2`), but
  /// charset.dart expects one (`ISO-8859-2`).
  static final RegExp _therionISONameRegex = RegExp(
    r'^iso([^_-].*)$',
    caseSensitive: false,
  );

  /// The encoding for a Therion encoding name, or `null` when there is none.
  static Encoding? encodingByTherionName(String encodingName) {
    final String normalizedName = encodingName.toUpperCase();

    switch (normalizedName) {
      case 'UTF-8':
        return utf8;
      case 'ASCII':
        return ascii;
      case 'ISO8859-1':
      case 'ISO-8859-1':
        return latin1;
    }

    final RegExpMatch? isoMatch = _therionISONameRegex.firstMatch(
      normalizedName,
    );
    final String charsetName = (isoMatch == null)
        ? normalizedName
        : 'ISO-${isoMatch.group(1)}';

    return Charset.getByName(charsetName);
  }

  /// First code point of the private-use range that stands for the invalid
  /// bytes kept by [decode] with `escapeInvalidBytes`: byte `b` (0x80–0xFF)
  /// becomes U+F700 + `b`, i.e. U+F780–U+F7FF. Private-use characters, unlike
  /// the lone surrogates of Python's "surrogateescape", are well-formed
  /// UTF-16, which Flutter's text rendering requires.
  static const int _escapedByteBase = 0xF700;

  static const int _firstEscapedByteCodeUnit = _escapedByteBase + 0x80;

  static const int _lastEscapedByteCodeUnit = _escapedByteBase + 0xFF;

  /// Decodes [bytes] with [encodingName], or as UTF-8 when the name is
  /// unknown.
  ///
  /// With [escapeInvalidBytes], bytes that are not valid UTF-8 don't throw a
  /// [FormatException]: each one becomes its own private-use character
  /// (U+F780–U+F7FF), which [encode] turns back into the same byte, so text
  /// that is not edited is written back byte for byte. Only UTF-8 is
  /// affected; other encodings decode as without it.
  static String decode(
    List<int> bytes,
    String encodingName, {
    bool escapeInvalidBytes = false,
  }) {
    final Encoding encoding = encodingByTherionName(encodingName) ?? utf8;

    if (escapeInvalidBytes && (encoding == utf8)) {
      return _decodeUTF8EscapingInvalidBytes(bytes);
    }

    return encoding.decode(bytes);
  }

  /// Encodes [text] with [encodingName], or as UTF-8 when the name is
  /// unknown. The private-use characters [decode] uses for invalid bytes
  /// (U+F780–U+F7FF) are written as the bytes they stand for.
  static Uint8List encode(String text, String encodingName) {
    final Encoding encoding = encodingByTherionName(encodingName) ?? utf8;

    if (!_hasEscapedByte(text)) {
      return Uint8List.fromList(encoding.encode(text));
    }

    final BytesBuilder builder = BytesBuilder(copy: false);
    final int length = text.length;
    int segmentStart = 0;

    for (int i = 0; i < length; i++) {
      final int codeUnit = text.codeUnitAt(i);

      if (!_isEscapedByte(codeUnit)) {
        continue;
      }

      if (i > segmentStart) {
        builder.add(encoding.encode(text.substring(segmentStart, i)));
      }
      builder.addByte(codeUnit - _escapedByteBase);
      segmentStart = i + 1;
    }

    if (segmentStart < length) {
      builder.add(encoding.encode(text.substring(segmentStart)));
    }

    return builder.takeBytes();
  }

  static bool _isEscapedByte(int codeUnit) {
    return (codeUnit >= _firstEscapedByteCodeUnit) &&
        (codeUnit <= _lastEscapedByteCodeUnit);
  }

  static bool _hasEscapedByte(String text) {
    final int length = text.length;

    for (int i = 0; i < length; i++) {
      if (_isEscapedByte(text.codeUnitAt(i))) {
        return true;
      }
    }

    return false;
  }

  static bool _isContinuationByte(List<int> bytes, int index, int end) {
    return (index < end) && ((bytes[index] & 0xC0) == 0x80);
  }

  /// Decodes UTF-8, turning each byte that doesn't start a valid sequence
  /// into U+F700 + byte. Rejects what [utf8] rejects: overlong forms,
  /// surrogates and code points above U+10FFFF.
  static String _decodeUTF8EscapingInvalidBytes(List<int> bytes) {
    final StringBuffer buffer = StringBuffer();
    final int end = bytes.length;
    int i = 0;

    while (i < end) {
      final int b0 = bytes[i];

      if (b0 < 0x80) {
        buffer.writeCharCode(b0);
        i++;
        continue;
      }

      int sequenceLength = 0;
      int minSecond = 0x80;
      int maxSecond = 0xBF;

      if ((b0 >= 0xC2) && (b0 <= 0xDF)) {
        sequenceLength = 2;
      } else if ((b0 >= 0xE0) && (b0 <= 0xEF)) {
        sequenceLength = 3;
        if (b0 == 0xE0) {
          minSecond = 0xA0;
        } else if (b0 == 0xED) {
          maxSecond = 0x9F;
        }
      } else if ((b0 >= 0xF0) && (b0 <= 0xF4)) {
        sequenceLength = 4;
        if (b0 == 0xF0) {
          minSecond = 0x90;
        } else if (b0 == 0xF4) {
          maxSecond = 0x8F;
        }
      }

      bool isValid =
          (sequenceLength > 0) &&
          ((i + 1) < end) &&
          (bytes[i + 1] >= minSecond) &&
          (bytes[i + 1] <= maxSecond);

      for (int k = 2; isValid && (k < sequenceLength); k++) {
        isValid = _isContinuationByte(bytes, i + k, end);
      }

      if (!isValid) {
        buffer.writeCharCode(_escapedByteBase + b0);
        i++;
        continue;
      }

      int codePoint = b0 & (0xFF >> (sequenceLength + 1));
      for (int k = 1; k < sequenceLength; k++) {
        codePoint = (codePoint << 6) | (bytes[i + k] & 0x3F);
      }
      buffer.writeCharCode(codePoint);
      i += sequenceLength;
    }

    return buffer.toString();
  }
}
