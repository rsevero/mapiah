// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_framing.dart';

void main() {
  group('MPIDEBridgeFraming', () {
    test('encode writes the body length in bytes, not characters', () {
      final Uint8List bytes = MPIDEBridgeFraming.encode(<String, Object?>{
        'text': 'Gruta açaí',
      });
      final String asText = utf8.decode(bytes);
      final int headerEnd = asText.indexOf('\r\n\r\n');
      final String header = asText.substring(0, headerEnd);
      final List<int> body = bytes.sublist(utf8.encode(header).length + 4);

      expect(header, 'Content-Length: ${body.length}');
      expect(body.length, greaterThan(utf8.decode(body).length));
      expect(jsonDecode(utf8.decode(body)), <String, Object?>{
        'text': 'Gruta açaí',
      });
    });

    test('a message split over chunks is returned once complete', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
      final Uint8List bytes = MPIDEBridgeFraming.encode(<String, Object?>{
        'method': 'reveal',
      });
      final List<String> bodies = <String>[];

      for (final int byte in bytes) {
        bodies.addAll(decoder.add(<int>[byte]));
      }

      expect(bodies, hasLength(1));
      expect(jsonDecode(bodies.single), <String, Object?>{'method': 'reveal'});
      expect(decoder.pendingLength, 0);
    });

    test('several messages in one chunk are returned in order', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
      final List<int> bytes = <int>[
        ...MPIDEBridgeFraming.encode(<String, Object?>{'n': 1}),
        ...MPIDEBridgeFraming.encode(<String, Object?>{'n': 2}),
        ...MPIDEBridgeFraming.encode(<String, Object?>{'n': 3}),
      ];
      final List<String> bodies = decoder.add(bytes);

      expect(
        bodies.map(
          (String body) => (jsonDecode(body) as Map<String, Object?>)['n'],
        ),
        <int>[1, 2, 3],
      );
    });

    test('a multi-byte character split between chunks is decoded whole', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
      final Uint8List bytes = MPIDEBridgeFraming.encode(<String, Object?>{
        'tooltip': '= 3@entrância ✓',
      });
      final int splitAt = bytes.indexOf(0xC3) + 1;

      expect(splitAt, greaterThan(0));
      expect(decoder.add(bytes.sublist(0, splitAt)), isEmpty);

      final List<String> bodies = decoder.add(bytes.sublist(splitAt));

      expect(jsonDecode(bodies.single), <String, Object?>{
        'tooltip': '= 3@entrância ✓',
      });
    });

    test('a chunk with the end of one message and the start of the next', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
      final List<int> bytes = <int>[
        ...MPIDEBridgeFraming.encode(<String, Object?>{'n': 1}),
        ...MPIDEBridgeFraming.encode(<String, Object?>{'n': 2}),
      ];
      final int splitAt = bytes.length - 5;

      expect(decoder.add(bytes.sublist(0, splitAt)), hasLength(1));
      expect(decoder.pendingLength, greaterThan(0));
      expect(decoder.add(bytes.sublist(splitAt)), hasLength(1));
      expect(decoder.pendingLength, 0);
    });

    test('unknown headers and header case are ignored', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
      final List<int> body = utf8.encode('{"a":1}');
      final List<int> bytes = <int>[
        ...ascii.encode(
          'Content-Type: application/vscode-jsonrpc; charset=utf-8\r\n'
          'content-length: ${body.length}\r\n\r\n',
        ),
        ...body,
      ];

      expect(decoder.add(bytes), <String>['{"a":1}']);
    });

    test('a header without Content-Length is a framing error', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();

      expect(
        () => decoder.add(ascii.encode('X-Other: 1\r\n\r\n{}')),
        throwsA(isA<MPIDEBridgeFramingException>()),
      );
    });

    test('a negative or oversized Content-Length is a framing error', () {
      expect(
        () => MPIDEBridgeFrameDecoder().add(
          ascii.encode('Content-Length: -1\r\n\r\n'),
        ),
        throwsA(isA<MPIDEBridgeFramingException>()),
      );
      expect(
        () => MPIDEBridgeFrameDecoder().add(
          ascii.encode('Content-Length: 999999999999\r\n\r\n'),
        ),
        throwsA(isA<MPIDEBridgeFramingException>()),
      );
    });

    test('a header that never ends is a framing error', () {
      final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();

      expect(
        () => decoder.add(List<int>.filled(10000, 0x41)),
        throwsA(isA<MPIDEBridgeFramingException>()),
      );
    });
  });

  group('MPIDEBridgeEndpoint', () {
    test('accepts loopback hosts only', () {
      expect(
        MPIDEBridgeEndpoint.tryParse('127.0.0.1:4711'),
        const MPIDEBridgeEndpoint(host: '127.0.0.1', port: 4711),
      );
      expect(
        MPIDEBridgeEndpoint.tryParse('localhost:80'),
        const MPIDEBridgeEndpoint(host: 'localhost', port: 80),
      );
      expect(
        MPIDEBridgeEndpoint.tryParse('[::1]:9000'),
        const MPIDEBridgeEndpoint(host: '::1', port: 9000),
      );
      expect(
        MPIDEBridgeEndpoint.tryParse('::1:9000'),
        const MPIDEBridgeEndpoint(host: '::1', port: 9000),
      );
      expect(MPIDEBridgeEndpoint.tryParse('192.168.1.2:4711'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse('example.com:4711'), isNull);
    });

    test('rejects values without a valid port', () {
      expect(MPIDEBridgeEndpoint.tryParse('127.0.0.1'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse('127.0.0.1:'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse('127.0.0.1:0'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse('127.0.0.1:70000'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse(':4711'), isNull);
      expect(MPIDEBridgeEndpoint.tryParse(''), isNull);
    });

    test('reads both forms of the option', () {
      expect(
        MPIDEBridgeEndpoint.optionValue(<String>[
          'cave.th2',
          '--ide_bridge=127.0.0.1:4711',
        ]),
        '127.0.0.1:4711',
      );
      expect(
        MPIDEBridgeEndpoint.optionValue(<String>[
          '--ide_bridge',
          '127.0.0.1:4712',
          'cave.th2',
        ]),
        '127.0.0.1:4712',
      );
      expect(
        MPIDEBridgeEndpoint.optionValue(<String>['--th2', 'cave.th2']),
        isNull,
      );
      expect(MPIDEBridgeEndpoint.optionValue(<String>['--ide_bridge']), isNull);
    });
  });
}
