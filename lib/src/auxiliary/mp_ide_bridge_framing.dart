// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:mapiah/src/constants/mp_constants.dart';

/// A stream of IDE bridge bytes that can't be read as framed messages.
class MPIDEBridgeFramingException implements Exception {
  final String message;

  const MPIDEBridgeFramingException(this.message);

  @override
  String toString() => 'MPIDEBridgeFramingException: $message';
}

/// Frames IDE bridge messages as the Language Server Protocol does: a
/// `Content-Length: <bytes>` header, an empty line, then the UTF-8 JSON
/// body. See `docs/ide_bridge_protocol.md`.
class MPIDEBridgeFraming {
  static const String contentLengthHeader = 'content-length';
  static const List<int> _headerEnd = <int>[13, 10, 13, 10];

  /// The bytes of the framed [message].
  static Uint8List encode(Map<String, Object?> message) {
    final List<int> body = utf8.encode(jsonEncode(message));
    final List<int> header = ascii.encode(
      'Content-Length: ${body.length}\r\n\r\n',
    );
    final BytesBuilder builder = BytesBuilder(copy: false)
      ..add(header)
      ..add(body);

    return builder.takeBytes();
  }

  /// The index of the first byte of the empty line that ends the header in
  /// [bytes], or -1 when it isn't there yet.
  static int headerEndIndex(List<int> bytes) {
    final int lastStart = bytes.length - _headerEnd.length;

    for (int index = 0; index <= lastStart; index++) {
      if ((bytes[index] == _headerEnd[0]) &&
          (bytes[index + 1] == _headerEnd[1]) &&
          (bytes[index + 2] == _headerEnd[2]) &&
          (bytes[index + 3] == _headerEnd[3])) {
        return index;
      }
    }

    return -1;
  }

  /// The body length a header announces. Other header fields are ignored.
  ///
  /// Throws [MPIDEBridgeFramingException] when the header has no valid
  /// `Content-Length` or announces a body larger than
  /// [mpIDEBridgeMaxMessageBytes].
  static int contentLengthOf(String header) {
    final List<String> lines = header.split('\r\n');

    for (final String line in lines) {
      final int colon = line.indexOf(':');

      if (colon <= 0) {
        continue;
      }

      final String name = line.substring(0, colon).trim().toLowerCase();

      if (name != contentLengthHeader) {
        continue;
      }

      final int? length = int.tryParse(line.substring(colon + 1).trim());

      if ((length == null) || (length < 0)) {
        throw MPIDEBridgeFramingException('Invalid header line: "$line"');
      }

      if (length > mpIDEBridgeMaxMessageBytes) {
        throw MPIDEBridgeFramingException('Message too large: $length bytes');
      }

      return length;
    }

    throw const MPIDEBridgeFramingException('No Content-Length header');
  }
}

/// Splits a byte stream into framed message bodies, however the bytes
/// arrive: one message over several chunks, several in one chunk, or a
/// multi-byte character split between chunks.
class MPIDEBridgeFrameDecoder {
  final BytesBuilder _pending = BytesBuilder(copy: true);

  /// Adds [chunk] and returns the bodies it completed, decoded from UTF-8
  /// but not parsed, in arrival order.
  ///
  /// Throws [MPIDEBridgeFramingException] when the stream can't be framed;
  /// the stream is unusable after that.
  List<String> add(List<int> chunk) {
    _pending.add(chunk);

    Uint8List bytes = _pending.takeBytes();
    final List<String> bodies = <String>[];

    /// Every message consumes at least its header end, so there are never
    /// more iterations than bytes.
    final int maxIterations = bytes.length + 1;

    for (int iteration = 0; iteration < maxIterations; iteration++) {
      final int headerEnd = MPIDEBridgeFraming.headerEndIndex(bytes);

      if (headerEnd < 0) {
        if (bytes.length > mpIDEBridgeMaxHeaderBytes) {
          throw const MPIDEBridgeFramingException('Header too large');
        }

        break;
      }

      final String header = ascii.decode(
        bytes.sublist(0, headerEnd),
        allowInvalid: true,
      );
      final int bodyLength = MPIDEBridgeFraming.contentLengthOf(header);
      final int bodyStart = headerEnd + 4;
      final int bodyEnd = bodyStart + bodyLength;

      if (bytes.length < bodyEnd) {
        break;
      }

      bodies.add(utf8.decode(bytes.sublist(bodyStart, bodyEnd)));
      bytes = bytes.sublist(bodyEnd);
    }

    _pending.add(bytes);

    return bodies;
  }

  /// Bytes received that don't make a whole message yet.
  int get pendingLength => _pending.length;
}
