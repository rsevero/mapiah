// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_survey_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_survey_rename_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';

const String _thPath = '/p/cave.th';

const String _configPath = '/p/thconfig';

const String _thContent =
    'survey cave -entrance 1@main\r\n'
    '  survey main\r\n'
    '  endsurvey main\r\n'
    '  equate 2@main "1@side.main" # main twice\r\n'
    '  map m1 -survey main\r\n'
    '    xs@main\r\n'
    '  endmap\r\n'
    'endsurvey cave\r\n';

const String _configContent =
    'source cave.th\n'
    'select main.cave\n';

const Set<String> _existing = <String>{'cave', 'main.cave', 'side.cave'};

THSurveyRenamePlan plan(
  String newName, {
  List<String> surveyFullPath = const <String>['main', 'cave'],
  List<TH2NameReference> th2 = const <TH2NameReference>[],
}) {
  final THNameReferences references = THNameReferences(
    th: <THNameReference>[
      ...THSurveyReferencesAux.find(
        surveyFullPath: surveyFullPath,
        files: const <THNameReferenceFile>[
          THNameReferenceFile(filePath: _thPath, content: _thContent),
        ],
      ),
      ...THSurveyReferencesAux.findInConfig(
        surveyFullPath: surveyFullPath,
        files: const <THNameReferenceFile>[
          THNameReferenceFile(filePath: _configPath, content: _configContent),
        ],
      ),
    ],
    th2: th2,
  );

  return THSurveyRenameAux.plan(
    surveyFullPath: surveyFullPath,
    newName: newName,
    references: references,
    contents: const <String, String>{
      _thPath: _thContent,
      _configPath: _configContent,
    },
    existingFullNames: _existing,
  );
}

/// _Rename survey…_, step 2 (`docs/plans/2026-12-21-rename-survey.md`):
/// the edits of a rename and its checks.
void main() {
  test('every reference is renamed, keeping the rest of its word', () {
    final THSurveyRenamePlan result = plan('gallery');

    expect(result.canRename, isTrue);
    expect(
      result.textEdits
          .map(
            (THNameRenameTextEdit e) =>
                '${e.reference.filePath}:${e.reference.lineNumber} '
                '${e.newLine}',
          )
          .toList(),
      <String>[
        '/p/cave.th:1 survey cave -entrance 1@gallery',
        '/p/cave.th:2   survey gallery',
        '/p/cave.th:3   endsurvey gallery',
        '/p/cave.th:4   equate 2@gallery "1@side.gallery" # main twice',
        '/p/cave.th:4   equate 2@gallery "1@side.gallery" # main twice',
        '/p/cave.th:5   map m1 -survey gallery',
        '/p/cave.th:6     xs@gallery',
        '/p/thconfig:2 select gallery.cave',
      ],
    );
    expect(
      result.textEdits[3].oldLine,
      '  equate 2@main "1@side.main" # main twice',
    );
    expect(
      result.newContents[_thPath],
      'survey cave -entrance 1@gallery\r\n'
      '  survey gallery\r\n'
      '  endsurvey gallery\r\n'
      '  equate 2@gallery "1@side.gallery" # main twice\r\n'
      '  map m1 -survey gallery\r\n'
      '    xs@gallery\r\n'
      '  endmap\r\n'
      'endsurvey cave\r\n',
    );
    expect(
      result.newContents[_configPath],
      'source cave.th\n'
      'select gallery.cave\n',
    );
  });

  test('a survey in the middle of a path', () {
    final THSurveyRenamePlan result = plan(
      'grotto',
      surveyFullPath: const <String>['cave'],
    );

    expect(result.canRename, isTrue);
    expect(
      result.textEdits.map((THNameRenameTextEdit e) => e.newLine).toList(),
      <String>[
        'survey grotto -entrance 1@main',
        'endsurvey grotto',
        'select main.grotto',
      ],
    );
  });

  test('.th2 options get their new word', () {
    final THSurveyRenamePlan result = plan(
      'gallery',
      th2: const <TH2NameReference>[
        TH2NameReference(
          filePath: '/p/cave.th2',
          elementMPID: 7,
          optionType: THCommandOptionType.from,
          elementType: THElementType.point,
          word: '2@side.main',
          start: 7,
          end: 11,
        ),
        TH2NameReference(
          filePath: '/p/cave.th2',
          elementMPID: 8,
          optionType: THCommandOptionType.stationNames,
          elementType: THElementType.scrap,
          word: '"@main"',
          start: 2,
          end: 6,
          index: 1,
        ),
      ],
    );

    expect(
      result.th2Edits.map((TH2NameRenameEdit e) => e.newWord).toList(),
      <String>['2@side.gallery', '"@gallery"'],
    );
  });

  group('the new name', () {
    test('Therion\'s survey ids', () {
      expect(THSurveyRenameAux.isValidName('main_2'), isTrue);
      expect(THSurveyRenameAux.isValidName('a/b-c'), isTrue);
      expect(THSurveyRenameAux.isValidName('-a'), isFalse);
      expect(THSurveyRenameAux.isValidName('a.b'), isFalse);
      expect(THSurveyRenameAux.isValidName('a@b'), isFalse);
      expect(THSurveyRenameAux.isValidName('a b'), isFalse);
      expect(THSurveyRenameAux.isValidName("a'"), isFalse);
      expect(THSurveyRenameAux.isValidName('gruta-ã'), isFalse);
    });

    test('problems', () {
      expect(plan('  ').problem, THSurveyRenameProblem.empty);
      expect(plan('a.b').problem, THSurveyRenameProblem.invalidName);
      expect(plan('main').problem, THSurveyRenameProblem.sameName);
      expect(plan('side').problem, THSurveyRenameProblem.siblingExists);
      expect(plan(' gallery ').canRename, isTrue);
    });

    test('a name used by a survey elsewhere is fine', () {
      // `cave` exists, but not as a sibling of `main`.
      expect(plan('cave').canRename, isTrue);
    });

    test('nothing found', () {
      expect(
        plan('x', surveyFullPath: const <String>['nowhere']).problem,
        THSurveyRenameProblem.noReferences,
      );
    });
  });
}
