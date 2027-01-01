// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_file_parse_error.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// The rows of a `lookup` can start with a bracketed or quoted word, which no
/// command can. See https://github.com/rsevero/mapiah/issues/94.
void main() {
  // From the file attached to the issue, whose lines end in CR LF.
  const String issueLookup =
      'lookup altitude:FloodLower -title "Passage coloured by Hazard"\r\n'
      '# Use for maps:\r\n'
      '    [430 800] [098 100 098] [Above 430 m not observed]  #greeny white\r\n'
      '\t[420 430] [086 100 100] [430 m - 10 yr<br> 90 cumec, Riuwaka] #blue\r\n'
      '\r\n'
      '\t[402.5 403.5]   [100 000 000] [normal level]\r\n'
      'endlookup\r\n';

  final Map<String, List<THFileParseError> Function(String)> parsers =
      <String, List<THFileParseError> Function(String)>{
        'thconfig': (String content) =>
            THConfigFileParser().parseString(content).parseErrors,
        '.th': (String content) =>
            THFileParser().parseString(content).parseErrors,
      };

  parsers.forEach((
    String name,
    List<THFileParseError> Function(String) errorsOf,
  ) {
    List<int> errorLines(String content) =>
        errorsOf(content)
            .map((THFileParseError error) => error.lineNumber)
            .toList();

    group('lookup rows in a $name file', () {
      test('the lookup of the issue has no errors', () {
        expect(errorLines(issueLookup), isEmpty);
      });

      for (final String row in <String>[
        '"420 430" [86 100 100] [b]',
        '[420 430][86 100 100][b]',
        '[420 430]',
        '[] [86 100 100] "not specified"',
        '[420 430] \\\n  [86 100 100] [b]',
        '700 [] []',
        '- [86 100 100]',
      ]) {
        test('accepts $row', () {
          expect(errorLines('lookup altitude:a\n$row\nendlookup\n'), isEmpty);
        });
      }

      test('the same rows outside a lookup are still errors', () {
        expect(
          errorLines(
            '[1 2] [3 4 5]\n'
            'lookup altitude:a\n'
            '[1 2] [3 4 5]\n'
            'endlookup\n'
            '[1 2] [3 4 5]\n'
            '"1 2" [3 4 5]\n',
          ),
          <int>[1, 5, 6],
        );
      });
    });
  });

  test('the rows in a survey of a .th file have no errors', () {
    expect(
      THFileParser()
          .parseString('survey s\n${issueLookup}endsurvey\n')
          .parseErrors,
      isEmpty,
    );
  });

  test('a row keeps its words as written', () {
    final THConfigFile file = THConfigFileParser().parseString(
      'lookup altitude:a\n[1 2] [3 4 5] "b c" # d\nendlookup',
    );
    final THConfigSetting row = file.elements[1] as THConfigSetting;

    expect(row.keyword, '[1 2]');
    expect(row.arguments, <String>['[3 4 5]', '"b c"']);
  });

  test('a configuration file with a lookup is written back unchanged', () {
    expect(
      THConfigFileWriter().serialize(
        THConfigFileParser().parseString(issueLookup),
      ),
      issueLookup,
    );
  });
}
