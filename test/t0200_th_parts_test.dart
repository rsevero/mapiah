// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/parts/th_double_part.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('THDoublePart from double', () {
    var successes = [
      {'value': 9322.91263, 'decimalPositions': 5, 'asString': '9322.91263'},
      {'value': 9322.91263, 'decimalPositions': 3, 'asString': '9322.913'},
      {'value': 9322.9115, 'decimalPositions': 3, 'asString': '9322.912'},
      {'value': 5.550, 'decimalPositions': 1, 'asString': '5.6'},
      {'value': 2.3456789, 'decimalPositions': 2, 'asString': '2.35'},
      {'value': 2.275, 'decimalPositions': 2, 'asString': '2.28'},
      {'value': 312.toDouble(), 'decimalPositions': 2, 'asString': '312'},
      {'value': 312.toDouble(), 'decimalPositions': 1, 'asString': '312'},
      {'value': 312.toDouble(), 'decimalPositions': 0, 'asString': '312'},
      {'value': 312.00, 'decimalPositions': 2, 'asString': '312'},
      {'value': 312.00, 'decimalPositions': 1, 'asString': '312'},
      {'value': 312.00, 'decimalPositions': 0, 'asString': '312'},
    ];

    var id = 1;
    for (var success in successes) {
      test(
        "$id - ${success['value']} - ${success['decimalPositions']} - ${success['asString']}",
        () {
          THDoublePart thDoublePart = THDoublePart(
            value: success['value'] as double,
            decimalPositions: success['decimalPositions'] as int,
          );
          expect(thDoublePart.value, success['value']);
          expect(thDoublePart.decimalPositions, success['decimalPositions']);
          expect(thDoublePart.toString(), success['asString']);
        },
      );
      id++;
    }
  });

  group('THDoublePart from string', () {
    var successes = [
      {
        'value': 9322.91263,
        'decimalPositions': 5,
        'asStringFrom': '9322.91263',
        'asStringFromTo': '9322.91263',
      },
      {
        'value': 9322.9115,
        'decimalPositions': 4,
        'asStringFrom': '9322.9115',
        'asStringFromTo': '9322.9115',
      },
      {
        'value': 5.550,
        'decimalPositions': 2,
        'asStringFrom': '5.55',
        'asStringFromTo': '5.55',
      },
      {
        'value': 2.3456789,
        'decimalPositions': 6,
        'asStringFrom': '2.3456789',
        'asStringFromTo': '2.345679',
      },
      {
        'value': 2.275,
        'decimalPositions': 3,
        'asStringFrom': '2.275',
        'asStringFromTo': '2.275',
      },
      {
        'value': 312,
        'decimalPositions': 0,
        'asStringFrom': '312',
        'asStringFromTo': '312',
      },
      {
        'value': 312.0,
        'decimalPositions': 0,
        'asStringFrom': '312',
        'asStringFromTo': '312',
      },
      {
        'value': 312.00,
        'decimalPositions': 0,
        'asStringFrom': '312',
        'asStringFromTo': '312',
      },
      // Forms Therion's strtod reads: no digit before or after the decimal
      // separator, and exponents.
      {
        'value': 0.5,
        'decimalPositions': 1,
        'asStringFrom': '.5',
        'asStringFromTo': '0.5',
      },
      {
        'value': -0.25,
        'decimalPositions': 2,
        'asStringFrom': '-.25',
        'asStringFromTo': '-0.25',
      },
      {
        'value': 5.0,
        'decimalPositions': 0,
        'asStringFrom': '5.',
        'asStringFromTo': '5',
      },
      {
        'value': 1000.0,
        'decimalPositions': 0,
        'asStringFrom': '1e3',
        'asStringFromTo': '1000',
      },
      {
        'value': 0.015,
        'decimalPositions': 3,
        'asStringFrom': '1.5E-2',
        'asStringFromTo': '0.015',
      },
      {
        'value': 12.5,
        'decimalPositions': 1,
        'asStringFrom': '1.25e1',
        'asStringFromTo': '12.5',
      },
      {
        'value': 25.0,
        'decimalPositions': 0,
        'asStringFrom': '+2.5e+1',
        'asStringFromTo': '25',
      },
    ];
    var id = 1;
    for (var success in successes) {
      test(
        "$id - ${success['value']} - ${success['decimalPositions']} - ${success['asStringFrom']}",
        () {
          var aTHDoublePart = THDoublePart.fromString(
            valueString: success['asStringFrom'] as String,
          );
          expect(aTHDoublePart.value, success['value']);
          expect(aTHDoublePart.decimalPositions, success['decimalPositions']);
          expect(aTHDoublePart.toString(), success['asStringFromTo']);
        },
      );
      id++;
    }
  });
}
