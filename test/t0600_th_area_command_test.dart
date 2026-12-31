// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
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

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });
  group('area', () {
    const successes = [
      {
        'file': 'th_file_parser-00090-area_only.th2',
        'length': 4,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
area clay -clip on

endarea
endscrap
''',
      },
      {
        'file': 'th_file_parser-00091-area_with_line_id.th2',
        'length': 4,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
area clay -clip on
  l85-3732--20
endarea
endscrap
''',
      },
      {
        'file': 'th_file_parser-00092-area_with_line_id_and_line.th2',
        'length': 14,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -clip on
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': '2025-09-17-001-line_included_in_area_without_id.th2',
        'length': 10,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap poco_surubim_SCP03 -projection plan -scale [ -164 -2396 3308 -2396 0 0 \
    88.1888 0 m ]
  line wall -close on
    2057.2 -718
    1924.4 -828.8
    2072.7 -924.1
    2197.1 -822
  endline
  area water -id area1
    area1-line1
  endarea
endscrap
''',
      },
      {
        'file': '2025-09-20-001-area_line_exists_but_has_no_id.th2',
        'length': 17,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
  line floor-step
    650 900 827.81 933.28 850 900
    650 900
  endline
endscrap
''',
      },
      {
        'file': '2025-09-20-002-area_line_exists_but_is_empty.th2',
        'length': 15,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay
    l85-3732--20
floor-step-line
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
	line floor-step -id floor-step-line
	endline
endscrap
''',
      },
      {
        'file': '2025-09-20-003-area_border_th_id_exists_but_in_a_point.th2',
        'length': 14,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
  point 296 468 debris -id floor-step-line
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final parser = TH2FileParser();
        final writer = TH2FileWriter();
        mpLocator.mpGeneralController.reset();
        final (file, isSuccessful, errors) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        print(errors);
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('area unknown type', () {
    const successes = [
      {
        'file': 'th_file_parser-00093-area_unknown_type.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area pool -clip on
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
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
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('area -clip', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-03230-area_with_clip_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -clip off
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03231-area_with_command_like_clip_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -clip off
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03232-area_with_invalid_command_like_clip_option-failure.th2',
        'length': 4,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
area clay
clip middle
endarea
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  // group('area -clip failures', () {
  //   final parser = TH2FileParser();

  //   const failures = [
  //     // 'th_file_parser-03232-area_with_invalid_command_like_clip_option-failure.th2',
  //   ];

  //   for (var failure in failures) {
  //     test(failure, () async {
  //       final (_, isSuccessful, error) = await parser.parse(
  //         THTestAux.testPath(failure),
  //       );
  //       expect(isSuccessful, false);
  //     });
  //   }
  // });

  group('area -context', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-03250-area_with_context_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area water -context point anchor
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file':
            'th_file_parser-03251-area_with_command_like_context_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area water -context point anchor
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('area -id', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-03260-area_with_id.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area water -id area51
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03261-area_with_command_like_id.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area water -id area51
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  group('area -place', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-03220-area_with_place_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -place top
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03221-area_with_command_like_place_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -place top
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03223-area_with_command_like_place_option_and_same_line_comment.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -place top # With a same line comment in the command like option
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03222-area_with_invalid_command_like_place_option-failure.th2',
        'length': 4,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
area clay
place right
endarea
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  // group('area -place failures', () {
  //   final parser = TH2FileParser();

  //   const failures = [
  //     'th_file_parser-03222-area_with_invalid_command_like_place_option-failure.th2',
  //   ];

  //   for (var failure in failures) {
  //     test(failure, () async {
  //       final (_, isSuccessful, error) = await parser.parse(
  //         THTestAux.testPath(failure),
  //       );
  //       expect(isSuccessful, false);
  //     });
  //   }
  // });

  group('area -visibility', () {
    final parser = TH2FileParser();
    final writer = TH2FileWriter();

    const successes = [
      {
        'file': 'th_file_parser-03240-area_with_visibility_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -visibility off
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file':
            'th_file_parser-03241-area_with_command_like_visibility_option.th2',
        'length': 13,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
  area clay -visibility off
    l85-3732--20
  endarea
  line border -id l85-3732--20 -close on -visibility off
    3592 208
    3539.45 249.03 3447.39 245.1 3392 208
    3233.22 101.65 3066.45 -131.93 3204 -332
    3266.87 -423.45 3365.54 -513.28 3476 -524
    3929.86 -568.03 3743.42 89.77 3592 208
  endline
endscrap
''',
      },
      {
        'file': 'th_file_parser-03242-area_with_invalid_command_like_visibility_option-failure.th2',
        'length': 4,
        'isSuccessful': false,
        'encoding': 'UTF-8',
        'asFile': r'''encoding UTF-8
scrap test
area clay
visibility middle
endarea
endscrap
''',
      },
    ];

    for (var success in successes) {
      test(success, () async {
        final (file, isSuccessful, _) = await parser.parse(
          THTestAux.testPath(success['file'] as String),
        );
        expect(isSuccessful, success['isSuccessful'] ?? true);
        expect(file, isA<TH2File>());
        expect(file.encoding, (success['encoding'] as String));
        expect(file.countElements(), success['length']);

        final asFile = writer.serialize(file);
        expect(asFile, success['asFile']);
      });
    }
  });

  // group('area -visibility failures', () {
  //   final parser = TH2FileParser();

  //   const failures = [
  //     'th_file_parser-03242-area_with_invalid_command_like_visibility_option-failure.th2',
  //   ];

  //   for (var failure in failures) {
  //     test(failure, () async {
  //       final (_, isSuccessful, error) = await parser.parse(
  //         THTestAux.testPath(failure),
  //       );
  //       expect(isSuccessful, false);
  //     });
  //   }
  // });
}
