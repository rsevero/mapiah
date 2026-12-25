// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_rename_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';

const String _path = '/p/cave.th';

THStationRenamePlan plan(
  String content,
  String fullName,
  String newName, {
  Set<String> existing = const <String>{},
  List<TH2NameReference> th2 = const <TH2NameReference>[],
}) {
  final THNameReferences references = THNameReferences(
    th: THStationReferencesAux(fullName: fullName).find(<THNameReferenceFile>[
      THNameReferenceFile(filePath: _path, content: content),
    ]),
    th2: th2,
  );

  return THStationRenameAux.plan(
    fullName: fullName,
    newName: newName,
    references: references,
    contents: <String, String>{_path: content},
    existingFullNames: existing,
  );
}

/// _Rename station…_, step 2 (`docs/plans/2026-12-16-rename-station.md`):
/// the edits of a rename and its checks.
void main() {
  const String content =
      'survey main\n'
      '  survey cave\n'
      '    centreline\n'
      '      fix 2 0 0 0\n'
      '      1 2 10 90 0\n'
      '      2 3 5 180 -10\n'
      '    endcentreline\n'
      '  endsurvey\n'
      '  equate 2@cave 2@cave # same twice\n'
      'endsurvey\n';

  test('every reference is renamed, keeping its survey part', () {
    final THStationRenamePlan result = plan(content, '2@cave.main', '20');

    expect(result.canRename, isTrue);
    expect(result.mergesWith, isNull);
    expect(
      result.newContents[_path],
      'survey main\n'
      '  survey cave\n'
      '    centreline\n'
      '      fix 20 0 0 0\n'
      '      1 20 10 90 0\n'
      '      20 3 5 180 -10\n'
      '    endcentreline\n'
      '  endsurvey\n'
      '  equate 20@cave 20@cave # same twice\n'
      'endsurvey\n',
    );
    expect(result.textEdits, hasLength(5));
    expect(
      result.textEdits.last.newLine,
      '  equate 20@cave 20@cave # same twice',
    );
  });

  test('the name check follows Therion\'s', () {
    expect(THStationRenameAux.isValidName('a1'), isTrue);
    expect(THStationRenameAux.isValidName('1.6'), isTrue);
    expect(THStationRenameAux.isValidName("a'"), isTrue);
    expect(THStationRenameAux.isValidName('.a'), isFalse);
    expect(THStationRenameAux.isValidName('a b'), isFalse);
    expect(THStationRenameAux.isValidName('a@b'), isFalse);
    expect(THStationRenameAux.isValidName('-'), isFalse);
    expect(
      plan(content, '2@cave.main', '').problem,
      THStationRenameProblem.empty,
    );
    expect(
      plan(content, '2@cave.main', '2@x').problem,
      THStationRenameProblem.invalidName,
    );
    expect(
      plan(content, '2@cave.main', '2').problem,
      THStationRenameProblem.sameName,
    );
    expect(
      plan(content, '9@cave.main', '10').problem,
      THStationRenameProblem.noReferences,
    );
  });

  test('a name already used is allowed, with the station it merges with', () {
    final THStationRenamePlan result = plan(
      content,
      '2@cave.main',
      '3',
      existing: <String>{'1@cave.main', '2@cave.main', '3@cave.main'},
    );

    expect(result.canRename, isTrue);
    expect(result.mergesWith, '3@cave.main');
  });

  test('a station-names prefix: the word is written without it, and a new '
      'name without it is refused', () {
    const String prefixed =
        'survey cave\n'
        '  centreline\n'
        '    station-names p ""\n'
        '    1 2 10 90 0\n'
        '  endcentreline\n'
        'endsurvey\n';

    expect(
      plan(prefixed, 'p2@cave', 'p20').newContents[_path],
      contains('    1 20 10 90 0\n'),
    );

    final THStationRenamePlan refused = plan(prefixed, 'p2@cave', 'q20');

    expect(refused.problem, THStationRenameProblem.prefixMismatch);
    expect(refused.problemFilePath, _path);
  });

  test('.th2 references get their new word, without the scrap prefix and '
      'with their quotes', () {
    final THStationRenamePlan result = plan(
      content,
      '2@cave.main',
      'p20',
      th2: const <TH2NameReference>[
        TH2NameReference(
          filePath: '/p/cave.th2',
          elementMPID: 7,
          optionType: THCommandOptionType.stations,
          index: 1,
          elementType: THElementType.scrap,
          word: '"2"',
          start: 1,
          end: 2,
          affixes: (prefix: 'p', suffix: ''),
        ),
      ],
    );

    expect(result.canRename, isTrue);
    expect(result.th2Edits.single.newWord, '"20"');
    expect(result.newContents[_path], contains('      fix p20 0 0 0\n'));
    expect(
      plan(
        content,
        '2@cave.main',
        'q20',
        th2: const <TH2NameReference>[
          TH2NameReference(
            filePath: '/p/cave.th2',
            elementMPID: 7,
            optionType: THCommandOptionType.station,
            elementType: THElementType.point,
            word: '2',
            start: 0,
            end: 1,
            affixes: (prefix: 'p', suffix: ''),
          ),
        ],
      ).problemFilePath,
      '/p/cave.th2',
    );
  });

  test('CRLF line endings are kept', () {
    final THStationRenamePlan result = plan(
      content.replaceAll('\n', '\r\n'),
      '2@cave.main',
      '20',
    );

    expect(result.newContents[_path], contains('      1 20 10 90 0\r\n'));
    expect(result.textEdits.first.newLine, '      fix 20 0 0 0');
  });
}
