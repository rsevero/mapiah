// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';

void main() {
  group('MPEncodingAux keeps invalid UTF-8 bytes', () {
    test('decodes valid UTF-8 as the standard decoder does', () {
      final List<int> bytes = utf8.encode('café ж € 𝄞 ﻿ end');

      expect(
        MPEncodingAux.decode(bytes, 'UTF-8', escapeInvalidBytes: true),
        utf8.decode(bytes),
      );
    });

    test('turns each invalid byte into U+F700 + byte', () {
      // "# " + cp1251 "Пе" + "\n".
      final List<int> bytes = <int>[0x23, 0x20, 0xCF, 0xE5, 0x0A];

      expect(
        MPEncodingAux.decode(bytes, 'UTF-8', escapeInvalidBytes: true),
        '# \n',
      );
    });

    test('rejects what the standard decoder rejects', () {
      final List<List<int>> invalidSequences = <List<int>>[
        <int>[0xC0, 0xAF], // overlong "/"
        <int>[0xE0, 0x80, 0xAF], // overlong
        <int>[0xED, 0xA0, 0x80], // surrogate U+D800
        <int>[0xF4, 0x90, 0x80, 0x80], // above U+10FFFF
        <int>[0xF5, 0x80, 0x80, 0x80], // invalid lead byte
        <int>[0xE2, 0x82], // truncated "€"
        <int>[0x80], // lone continuation byte
      ];

      for (final List<int> bytes in invalidSequences) {
        expect(
          () => utf8.decode(bytes),
          throwsFormatException,
          reason: bytes.toString(),
        );

        final String decoded = MPEncodingAux.decode(
          bytes,
          'UTF-8',
          escapeInvalidBytes: true,
        );

        expect(
          decoded.codeUnits.first,
          0xF700 + bytes.first,
          reason: bytes.toString(),
        );
        expect(
          MPEncodingAux.encode(decoded, 'UTF-8'),
          bytes,
          reason: bytes.toString(),
        );
      }
    });

    test('writes a file with invalid bytes back byte for byte', () {
      final List<int> bytes = <int>[
        ...utf8.encode('survey t1 -title "Geb"\n  # '),
        0xC3, 0xEB, 0xE0, 0xE2, 0xED, 0xFB, 0xE9, // cp1251 "Главный"
        ...utf8.encode(' — ok\nendsurvey\n'),
        0xFF,
      ];

      final String decoded = MPEncodingAux.decode(
        bytes,
        'UTF-8',
        escapeInvalidBytes: true,
      );

      expect(decoded, contains('— ok'));
      expect(MPEncodingAux.encode(decoded, 'UTF-8'), bytes);
    });

    test('keeps the bytes when the file is later saved as cp1251', () {
      final List<int> bytes = <int>[0x23, 0x20, 0xCF, 0xE5, 0x0A];
      final String decoded = MPEncodingAux.decode(
        bytes,
        'UTF-8',
        escapeInvalidBytes: true,
      );

      final List<int> reencoded = MPEncodingAux.encode(
        'encoding cp1251\n$decoded',
        'CP1251',
      );

      expect(
        MPEncodingAux.decode(reencoded, 'CP1251'),
        'encoding cp1251\n# Пе\n',
      );
    });

    test('without escapeInvalidBytes, invalid UTF-8 still throws', () {
      expect(
        () => MPEncodingAux.decode(<int>[0xCF, 0xE5], 'UTF-8'),
        throwsFormatException,
      );
    });
  });
}
