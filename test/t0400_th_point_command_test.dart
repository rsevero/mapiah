// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'th_test_aux.dart';

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp'; // or any fake path
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();
  final MPLocator mpLocator = MPLocator();
  group('point', () {
    const successes = [
      {
        'file': 'th_file_parser-00070-point_only.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 296 468 debris
endscrap
''',
      },
      {
        'file': '2025-08-09-001-mutiple_backslashes.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test -projection plan
  point 1.2 3.4 u:testwrap
endscrap
''',
      },
      {
        'file': '2025-08-10-001-double_quote_inside_double_quotes.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1.2 3.4 label -text "First ""line"""
endscrap
''',
        'quoted_content': r'''First "line"''',
      },
      {
        'file': '2025-08-10-002-double_quote_inside_square_brackets.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1.2 3.4 label -text "First ""line"""
endscrap
''',
        'quoted_content': r'''First "line"''',
      },
      {
        'file': '2025-08-10-003-square_braket_inside_double_quotes.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1.2 3.4 label -text "First [line]"
endscrap
''',
        'quoted_content': r'''First [line]''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);
        if (success.containsKey('quoted_content')) {
          final THPoint point = file.pointByMPID(3);

          expect(
            (point.getOption(THCommandOptionType.text) as THTextCommandOption)
                .text
                .content,
            success['quoted_content'],
          );
        }

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point original representation', () {
    const successes = [
      {
        'file': 'th_file_parser-00070-point_only.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
point 296.0 468.0 debris
endscrap
''',
      },
      {
        'file': '2025-08-09-001-mutiple_backslashes.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding utf-8
scrap test -projection plan
  point \
    1.2 3.4 \
    u:testwrap
endscrap
''',
      },
      {
        'file': '2025-08-10-002-double_quote_inside_square_brackets.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding  utf-8
scrap test
point 1.2 3.4 label -text [First "line"]
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);

        final asFile = writer.serialize(file, useOriginalRepresentation: true);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point unknown type', () {
    const successes = [
      {
        'file': 'th_file_parser-00074-point_unknown_type.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 2596 -468 alienship
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -align', () {
    const successes = [
      {
        'file': 'th_file_parser-02200-point_with_align_main_choice_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 ex-voto -align top-right
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02201-point_with_align_alternate_choice_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 ex-voto -align center
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -attr', () {
    const successes = [
      {
        'file': '2025-06-16-002-point_with_attr_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap 343-plan1.1
  point 1327.1991 139.7524 u:mappe -attr text "35"
endscrap
''',
        'attrs': {'text': '35'},
      },
      {
        'file': '2025-08-10-004-point_with_multiple_attr_options.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1.2 3.4 u:test -attr bar "the bar value" -attr foo "the foo value"
endscrap
''',
        'attrs': {'foo': 'the foo value', 'bar': 'the bar value'},
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);
        if (success.containsKey('attrs')) {
          final THPoint point = file.pointByMPID(3);

          for (var entry in (success['attrs'] as Map<String, String>).entries) {
            final String name = entry.key;
            final String value = entry.value;
            final String? readValue = point.getAttrOptionValue(name);

            expect(readValue, value);
          }
        }

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }

    test('a double quote in a value is written doubled', () async {
      mpLocator.mpGeneralController.reset();

      final (TH2File file, bool isSuccessful, _) = await TH2FileParser().parse(
        '/tmp/t0400_attr_quote.th2',
        contents:
            'encoding UTF-8\n'
            'scrap s1\n'
            '  point 1 2 label -attr k "c""d"\n'
            'endscrap\n',
      );

      expect(isSuccessful, isTrue);

      final THPoint point = file.getPoints().single;

      expect(point.getAttrOptionValue('k'), 'c"d');
      expect(point.optionsAsString(), '-attr k "c""d"');
    });
  });

  group('point -clip', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02230-point_with_clip_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 mud -clip off
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -clip failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02231-point_with_invalid_clip_option_failure.th2',
      // 'th_file_parser-02232-point_with_clip_option_on_invalid_point_type_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -context', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00140-point_with_context_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -104.04 75 date -context line fault
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -context failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-00141-point_with_invalid_context_type_failure.th2',
      'th_file_parser-00142-point_with_incomplete_context_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -dist', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00150-point_with_dist_option.th2',
        'length': 6,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4882 -2163 extra -dist 18
endscrap
''',
      },
      {
        'file': 'th_file_parser-00151-point_with_dist_option_with_unit.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4381 -253 extra -dist [ 2450 cm ]
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -dist failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-00152-point_with_invalid_dist_option_unsupported_unit_failure.th2',
      'th_file_parser-00153-point_with_invalid_dist_option_no_number_failure.th2',
      // 'th_file_parser-00154-point_with_invalid_type_for_dist_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -explored', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02280-point_with_explored_option.th2',
        'length': 6,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4882 -2163 continuation -explored 18
endscrap
''',
      },
      {
        'file': 'th_file_parser-02281-point_with_explored_option_with_unit.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4381 -253 continuation -explored [ 2450 cm ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02285-point_with_explored_option_with_attached_unit.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4381 -253 continuation -explored [ 2450 cm ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02286-point_with_explored_option_with_attached_unit_and_other_options.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 317.5 -572.5 continuation -attr Code "narrow rift" -explored [ 10 m ] \
      -text "Francis: narrow rift explored 10m"
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }

    test('Therion\'s NaN values: -, ., nan, NAN', () async {
      final (file, isSuccessful, _) = await parser.parse(
        THTestAux.testPath(
          'th_file_parser-02288-point_with_nan_explored_option.th2',
        ),
      );
      expect(isSuccessful, true);

      final List<THPoint> points = file.getPoints().toList();
      expect(points.length, 4);

      for (final THPoint point in points) {
        final THExploredCommandOption explored =
            point.getOption(THCommandOptionType.explored)!
                as THExploredCommandOption;

        expect(explored.isNan, true);
        expect(
          THExploredCommandOption.fromMap(explored.toMap()),
          explored,
        );
        expect(explored.copyWith(isNan: false).isNan, false);
      }

      expect(writer.serialize(file), r'''encoding UTF-8
scrap test
  point 10 10 continuation -explored NaN
  point 20 20 continuation -explored NaN
  point 30 30 continuation -explored NaN
  point 40 40 continuation -explored NaN
endscrap
''');
    });
  });

  group('point -explored failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02282-point_with_invalid_explored_option_unsupported_unit_failure.th2',
      'th_file_parser-02283-point_with_invalid_explored_option_no_number_failure.th2',
      'th_file_parser-02287-point_with_invalid_explored_option_attached_unsupported_unit_failure.th2',
      'th_file_parser-02289-point_with_invalid_explored_option_hyphen_word_failure.th2',
      // 'th_file_parser-02284-point_with_invalid_type_for_explored_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -extend failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-00160-point_with_extend_option_without_previous_station.th2',
      'th_file_parser-00161-point_with_extend_option_with_previous_station.th2',
      'th_file_parser-00162-point_with_extend_option_with_alternate_previous_station.th2',
      'th_file_parser-00163-point_with_extend_option_with_alternate_previous_missing_station_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -from', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02240-point_with_from_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -4882 -2163 extra -from a18
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -from failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-02241-point_with_from_option_on_invalid_point_type_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -id', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00072-point_with_option_and_id.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 station:fixed -id A2
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final pointStation = file.elementByTHID('A2');
        expect(pointStation, isA<THPoint>());
        expect((pointStation as THPoint).plaType, 'station');

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -id failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02250-point_with_incomplete_option_id_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point station name option', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02263-point_with_only_option_name.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 station -name A2@final_de_semana
endscrap
''',
      },
      {
        'file': 'th_file_parser-02260-point_with_option_name.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 station:fixed -id A2 -name A2@final_de_semana
endscrap
''',
      },
      {
        'file': 'th_file_parser-02264-point_with_quoted_option_name.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 station:fixed -id A2 -name A2@final_de_semana
endscrap
''',
      },
      {
        'file': '2026-04-06-002-point_with_station_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 station:fixed -id A2 -name A2@final_de_semana
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point station name option failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-02261-point_with_option_name_with_unsupported_point_type_failure.th2',
      'th_file_parser-02262-point_with_option_name_without_reference_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -narrow-end', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': '2025-05-24-point_narrow-end.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap 37_Anos_1R1-2p -projection plan -scale [ 0 0 39.3701 0 0 0 1 0 m ]
  point 78.15 -318.44 narrow-end
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -orientation', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00126-point_with_orientation_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 ex-voto -orientation 173.23
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00127-point_with_alternative_id_for_orientation_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 4122 9321 electric-light -orientation 297
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -orientation failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-00128-point_with_invalid_orientation_option_value_failure.th2',
      'th_file_parser-00129-point_with_orientation_option_with_unit_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -place', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02210-point_with_place_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 vegetable-debris -place bottom
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -place failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02211-point_with_invalid_place_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -scale', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00130-point_with_preset_scale_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -949.68 -354.61 altitude -scale xs
endscrap
''',
      },
      {
        'file': 'th_file_parser-00131-point_with_numeric_scale_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 717.49 552.12 date -scale 2.84
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -scale failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-00132-point_with_invalid_scale_value_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -scrap', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02270-point_with_option_section.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 782 -1740 section -scrap end_tunnel
endscrap
''',
      },
      {
        'file': '2025-06-13-point-section-test-1.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap undeclaredroadSP1 -projection plan -scale [ 0 0 393.7 393.7 0 0 10 10 m ]
  point 501.75 54.75 section -scrap urSX19
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -scrap failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-02271-point_with_option_section_on_invalid_point_type_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -subtype', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00122-point_with_inline_subtype.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 43 336 water-flow:paleo
endscrap
''',
      },
      {
        'file': 'th_file_parser-00123-point_with_subtype_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 43 336 water-flow:paleo
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00127-point_duplicate_index_with_type_as_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 432 911 air-draught:winter
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -subtype failures', () {
    final parser = TH2FileParser();

    const failures = [
      // 'th_file_parser-00124-point_with_invalid_subtype_for_type_failure.th2',
      // 'th_file_parser-00125-point_with_subtype_for_type_with_no_support_failure.th2',
      'th_file_parser-00126-point_outside_scrap_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -text', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02290-point_with_title_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap araras3
  point 822 9012 label -text "Buraco das Araras - Salão Seco"
endscrap
''',
      },
      {
        'file': 'th_file_parser-02294-point_with_title_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap araras3
  point 822 9012 label -text PERIGO
endscrap
''',
      },
      {
        'file': 'th_file_parser-02296-point_with_text_on_square_brackets.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap extranotesSP -projection plan -scale [ -128 -128 698.865 -128 0 0 \
    21.002371 0 m ]
  point 284.25 34.25 label -align bottom -text "Anchor SEB7529X"
endscrap
''',
      },
      {
        'file': '2026-09-22-002-point_with_null_chars_in_text_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 822 9012 label -text TBCM
endscrap
''',
        'quoted_content': 'TBCM',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        mpLocator.mpGeneralController.reset();

        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        if (success.containsKey('quoted_content')) {
          final THPoint point = file.pointByMPID(3);

          expect(
            (point.getOption(THCommandOptionType.text) as THTextCommandOption)
                .text
                .content,
            success['quoted_content'],
          );
        }

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -text failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02292-point_with_faulty_title_option_failure.th2',
      // 'th_file_parser-02295-point_with_faulty_title_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point u', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00190-point_user_with_subtype.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap U23-U28 -projection plan -scale [ -128 -2644 3414 -2644 0 0 89.9668 0 m ]
  point 2311 -1386 u:brokenstal -scale xs
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value (altitude)', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-00170-point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -2885 604 altitude -value 46
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00353-altitude_point_with_value_option_set_as_nan.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1758 -1030 altitude -value NaN
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02321-altitude_point_with_value_option_with_fix.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1758 -1030 altitude -value [ fix 1300 ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02322-altitude_point_with_value_option_with_fix.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1758 -1030 altitude -value [ fix 1300 m ]
endscrap
''',
      },
      {
        'file': 'th_file_parser-00174-altitude_point_with_hyphen.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 3852 -2159 altitude -value NaN
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value failures (altitude)', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02320-altitude_point_with_invalid_value_option-failure.th2',
      'th_file_parser-02330-height_point_with_value_option_set_as_nan-failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -value (date)', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file':
            'th_file_parser-00380-point_of_type_date_with_date_only_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 2282 80 date -value 2022.02.05
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00381-point_of_type_date_with_date_value_and_other_options.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 2282 80 date -align bottom-left -scale xs -value 2022.02.05
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00382-point_of_type_date_with_date_option_as_hyphen.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 2282 80 date -value -
endscrap
''',
      },
      {
        'file': '2025-06-20-point_date_quoted_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile':
            'encoding UTF-8\r\nscrap 141c-TradeElevEXT-s1\r\n  point 16235 903.25 date -align bottom-right -scale xs -value 2024.06.08\r\nendscrap\r\n',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value failures (date)', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02340-point_of_type_date_with_invalid_date_value_option-failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -value (dimensions)', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02360-dimensions_point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1758 -1030 dimensions -value [ 7 3.3 ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02361-dimensions_point_with_value_option_with_unit.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 1758 -1030 dimensions -value [ 7 3.3 yd ]
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value failures (dimensions)', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02362-dimensions_point_with_value_option_with_unit_without_brackets_failure.th2',
      'th_file_parser-02363-anchor_point_with_value_option_with_unit_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -value (height)', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02350-height_point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -2885 604 height -value [ 40? ft ]
endscrap
''',
      },
      {
        'file': 'th_file_parser-02353-height_point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -2885 604 height -value 40
endscrap
''',
      },
      {
        'file': 'th_file_parser-03270-point_with_height_plus_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value +13
endscrap
''',
      },
      {
        'file': 'th_file_parser-03271-point_with_height_minus_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value -7.3
endscrap
''',
      },
      {
        'file': 'th_file_parser-03272-point_with_height_no_signal_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value [ 11 in ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-03273-point_with_height_no_signal_presumed_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value 11?
endscrap
''',
      },
      {
        'file':
            'th_file_parser-03274-point_with_height_minus_presumed_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value -7.3?
endscrap
''',
      },
      {
        'file':
            'th_file_parser-03275-point_with_height_plus_presumed_unit_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -42 3 height -value [ +13? ft ]
endscrap
''',
      },
      {
        'file':
            '2026-01-05-004-height-point_with_presumed_no_number_positive_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap scrap1 -scale [ -28 416 728 416 0 0 19.2024 0 m ]
  point 300 603 height -value +?
endscrap
''',
      },
      {
        'file':
            '2026-01-05-005-height-point_with_presumed_no_number_negative_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap scrap1 -scale [ -28 416 728 416 0 0 19.2024 0 m ]
  point 300 603 height -value -?
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value failures (height)', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02351-height_point_with_invalid_value_option-failure.th2',
      'th_file_parser-02352-passage-height_point_with_invalid_value_option-failure.th2',
      '2026-01-05-006-height-point_with_presumed_no_number_no_sign_value-failure.th2',
      '2026-01-05-007-height-point_with_batatinha_value-failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -value (passage-height)', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file':
            'th_file_parser-02310-passage_height_point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -3081 799 passage-height -value [ +6 -71 m ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02312-passage_height_point_with_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -3081 799 passage-height -value [ +6 m ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00195-passage_height_point_with_value_option_with_unit.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap U20-U23 -projection plan -scale [ -128 -2644 3414 -2644 0 0 89.96 0 m ]
  point 777 -1224 passage-height -value [ 7 ft ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-00196-passage_height_point_with_value_option_with_unit_with_plus.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap U20-U23 -projection plan -scale [ -128 -2644 3414 -2644 0 0 89.96 0 m ]
  point 777 -1224 passage-height -value [ +7 ft ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02311-passage_height_point_with_value_option_with_invalid_unit-failure.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point -3081 799 passage-height -value [ +6 -71 in ]
endscrap
''',
      },
      {
        'file':
            'th_file_parser-02313-passage_height_point_with_bracket_value_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap U20-U23 -projection plan
  point 223.3 -2142.9 passage-height -value [ 6 ft ]
endscrap
''',
      },
      {
        'file': '2026-01-05-001-passage-height-point_with_negative_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap scrap1 -scale [ -28 416 728 416 0 0 19.2024 0 m ]
  point 389.5 1033 passage-height -value [ -4 m ]
endscrap
''',
      },
      {
        'file': '2026-01-05-002-passage-height-point_with_positive_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap scrap1 -scale [ -28 416 728 416 0 0 19.2024 0 m ]
  point 389.5 1033 passage-height -value [ +4 m ]
endscrap
''',
      },
      {
        'file': '2026-01-05-003-passage-height-point_with_no_sign_value.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap scrap1 -scale [ -28 416 728 416 0 0 19.2024 0 m ]
  point 389.5 1033 passage-height -value [ 4 m ]
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -value failures (passage-height)', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-00185-passage_height_point_with_value_option_without_brackets-failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });

  group('point -visibility', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-02220-point_with_visibility_option.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  point 122.0031 321.9712 masonry -visibility on
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('point -visibility failures', () {
    final parser = TH2FileParser();

    const failures = [
      'th_file_parser-02221-point_with_invalid_visibility_option_failure.th2',
    ];

    for (var failure in failures) {
      test(failure, () async {
        final (_, isSuccessful, error) = await parser.parse(
          THTestAux.testPath(failure),
        );
        expect(isSuccessful, false);
      });
    }
  });
}
