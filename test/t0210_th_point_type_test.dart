// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';

void main() {
  group('THPointType', () {
    test('recognizes and serializes borehole point type', () {
      final THPointType pointType = THPointType.fromString('borehole');

      expect(pointType, THPointType.borehole);
      expect(THPointType.hasPointType('borehole'), isTrue);
      expect(pointType.toFileString(), 'borehole');
    });

    test('recognizes and serializes pillars point type', () {
      final THPointType pointType = THPointType.fromString('pillars');

      expect(pointType, THPointType.pillars);
      expect(THPointType.hasPointType('pillars'), isTrue);
      expect(pointType.toFileString(), 'pillars');
    });

    test('recognizes and serializes Therion\'s one-word nameplate', () {
      final THPointType pointType = THPointType.fromString('nameplate');

      expect(pointType, isNot(THPointType.unknown));
      expect(THPointType.hasPointType('nameplate'), isTrue);
      expect(pointType.toFileString(), 'nameplate');
      expect(THPointType.hasPointType('name-plate'), isFalse);
    });
  });
}
