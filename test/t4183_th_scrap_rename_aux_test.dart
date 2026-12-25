// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_object_ids_aux.dart';
import 'package:mapiah/src/auxiliary/th_scrap_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_scrap_rename_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

const String _thPath = '/p/cave.th';

const String _configPath = '/p/thconfig';

const String _th2Path = '/p/a.th2';

const String _thContent =
    'survey cave\r\n'
    '  input a.th2\r\n'
    '  survey main\r\n'
    '    scrap xs\r\n'
    '      point 0 0 u -id p1\r\n'
    '    endscrap xs # end\r\n'
    '    centreline -id c1\r\n'
    '    endcentreline\r\n'
    '  endsurvey\r\n'
    '  map m1\r\n'
    '    xs@main\r\n'
    '    "xs@main" [0 5 m] below\r\n'
    '  endmap\r\n'
    '  join xs@main xt\r\n'
    'endsurvey\r\n';

const String _configContent = 'source cave.th\nselect xs@main.cave\n';

const String _th2Content = '''
encoding UTF-8
scrap xt
  point 0 0 section -scrap xs@main
  point 0 0 u -id p2
endscrap xt
scrap xu
endscrap
''';

/// _Rename scrap…_, step 5 (`docs/plans/2026-12-25-rename-scrap.md`): the
/// edits of a rename and its checks.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  late TH2File th2File;

  /// The station `7` of the survey `main`.
  final THStationIndex stationIndex = THStationIndex(
    stations: <THStationIndexEntry>[
      THStationIndexEntry(
        name: '7',
        fullName: '7@main.cave',
        survey: null,
        centreline: THCentrelineNode(
          centreline: THCentreline(),
          id: 'c1',
          label: 'c1',
          sourceFilePath: _thPath,
          lineNumber: 7,
        ),
        filePath: _thPath,
        lineNumber: 8,
      ),
    ],
    fixedStationGroups: const <THFixedStationGroup>[],
    outputCsLines: const <THLocationCs>[],
    otherLocationCs: const <THLocationCs>[],
  );

  setUp(() async {
    final (
      TH2File file,
      bool isSuccessful,
      List<String> errors,
    ) = await TH2FileParser().parse(
      _th2Path,
      fileBytes: Uint8List.fromList(utf8.encode(_th2Content)),
      forceNewController: true,
    );

    expect(isSuccessful, isTrue, reason: errors.join('\n'));
    th2File = file;
  });

  THScrapRenamePlan plan(
    String newID, {
    String scrapID = 'xs',
    List<String> surveyPath = const <String>['main', 'cave'],
    String thContent = _thContent,
    Set<String> off = const <String>{},
  }) {
    final List<THNameReferenceFile> thFiles = <THNameReferenceFile>[
      THNameReferenceFile(filePath: _thPath, content: thContent),
    ];
    final List<TH2NameReferenceFile> th2Files = <TH2NameReferenceFile>[
      TH2NameReferenceFile(
        filePath: _th2Path,
        th2File: th2File,
        surveyPath: const <String>['cave'],
      ),
    ];
    final THObjectIDsAux objects = THObjectIDsAux(
      thFiles: thFiles,
      th2Files: th2Files,
      stationIndex: stationIndex,
      surveysWithoutNamespace: off,
    );

    return THScrapRenameAux.plan(
      scrapID: scrapID,
      newID: newID,
      references:
          THScrapReferencesAux(
            scrapID: scrapID,
            surveyPath: surveyPath,
            surveysWithoutNamespace: off,
          ).findAll(
            thFiles: thFiles,
            configFiles: const <THNameReferenceFile>[
              THNameReferenceFile(
                filePath: _configPath,
                content: _configContent,
              ),
            ],
            th2Files: th2Files,
          ),
      contents: <String, String>{
        _thPath: thContent,
        _configPath: _configContent,
      },
      th2Files: <String, TH2File>{_th2Path: th2File},
      objectWithID: (String id) => objects.objectWithID(id, surveyPath),
    );
  }

  List<String> th2Words(THScrapRenamePlan plan) => <String>[
    for (final TH2NameRenameEdit edit in plan.th2Edits)
      '${th2File.elements[edit.reference.elementMPID]!.elementType.name}:'
          '${edit.reference.word}:${edit.newWord}',
  ];

  test('every reference is renamed, keeping the rest of its word', () {
    final THScrapRenamePlan result = plan('gallery');

    expect(result.canRename, isTrue);
    expect(result.removesEndscrapID, isFalse);
    expect(
      result.newContents[_thPath],
      _thContent
          .replaceAll('scrap xs', 'scrap gallery')
          .replaceAll('xs@main', 'gallery@main'),
    );
    expect(
      result.newContents[_configPath],
      'source cave.th\nselect gallery@main.cave\n',
    );
    expect(th2Words(result), <String>['point:xs@main:gallery@main']);
  });

  group('endscrap in a .th file', () {
    String endscrapLine(String endscrap, String newID) => plan(
      newID,
      surveyPath: const <String>[],
      thContent: 'scrap xs\n$endscrap\n',
    ).newContents[_thPath]!.split('\n')[1];

    test('gets the ID, also when it had none', () {
      expect(endscrapLine('  endscrap xs', 'new'), '  endscrap new');
      expect(endscrapLine('  endscrap # c', 'new'), '  endscrap new # c');
    });

    test('loses one Therion refuses there', () {
      expect(endscrapLine('  endscrap xs # c', 'x.s'), '  endscrap # c');
      expect(endscrapLine('  endscrap "xs"', 'x.s'), '  endscrap');
      expect(endscrapLine('  endscrap', 'x.s'), '  endscrap');
      expect(plan('x.s').removesEndscrapID, isTrue);
    });
  });

  test('a file whose only place stays as it is has no edit', () {
    const THNameReference endscrap = THNameReference(
      filePath: _thPath,
      lineNumber: 1,
      start: 8,
      end: 8,
      word: '',
      kind: THNameReferenceKind.endscrap,
    );
    final THScrapRenamePlan result = THScrapRenameAux.plan(
      scrapID: 'xs',
      newID: 'x.s',
      references: const THNameReferences(
        th: <THNameReference>[endscrap],
        th2: <TH2NameReference>[],
      ),
      contents: const <String, String>{_thPath: 'endscrap\n'},
      th2Files: const <String, TH2File>{},
      objectWithID: (String id) => null,
    );

    expect(result.textEdits, isEmpty);
    expect(result.newContents, isEmpty);
  });

  group('endscrap in a .th2 file', () {
    const List<String> cave = <String>['cave'];

    test('gets the ID, also when it had none', () {
      expect(th2Words(plan('new', scrapID: 'xt', surveyPath: cave)), <String>[
        'scrap:xt:new',
        'endscrap:xt:new',
      ]);
      expect(th2Words(plan('new', scrapID: 'xu', surveyPath: cave)), <String>[
        'scrap:xu:new',
        'endscrap::new',
      ]);
    });

    test('loses one Therion refuses there', () {
      final THScrapRenamePlan removed = plan(
        'x.s',
        scrapID: 'xt',
        surveyPath: cave,
      );
      final THScrapRenamePlan plain = plan(
        'x.s',
        scrapID: 'xu',
        surveyPath: cave,
      );

      expect(th2Words(removed), <String>['scrap:xt:x.s', 'endscrap:xt:']);
      expect(removed.removesEndscrapID, isTrue);
      expect(th2Words(plain), <String>['scrap:xu:x.s']);
      expect(plain.removesEndscrapID, isFalse);
    });
  });

  group('the new ID', () {
    test('problems', () {
      expect(plan('  ').problem, THScrapRenameProblem.empty);
      expect(plan('a b').problem, THScrapRenameProblem.invalidID);
      expect(plan('a@b').problem, THScrapRenameProblem.invalidID);
      expect(plan('xs').problem, THScrapRenameProblem.sameID);
      expect(plan(' new ').canRename, isTrue);
      expect(
        plan('new', surveyPath: const <String>['nowhere']).problem,
        THScrapRenameProblem.noReferences,
      );
    });

    test('one that another object of the namespace has', () {
      void expectTaken(
        String id,
        THObjectWithIDKind kind,
        int? lineNumber, {
        String scrapID = 'xt',
        List<String> surveyPath = const <String>['cave'],
        Set<String> off = const <String>{},
      }) {
        final THScrapRenamePlan result = plan(
          id,
          scrapID: scrapID,
          surveyPath: surveyPath,
          off: off,
        );

        expect(result.problem, THScrapRenameProblem.idTaken, reason: id);
        expect(result.objectWithID!.kind, kind);
        expect(result.objectWithID!.lineNumber, lineNumber);
      }

      const List<String> main = <String>['main', 'cave'];

      expectTaken('main', THObjectWithIDKind.survey, 3);
      expectTaken('m1', THObjectWithIDKind.map, 10);
      expectTaken('xu', THObjectWithIDKind.scrap, null);
      expectTaken('p2', THObjectWithIDKind.point, null);
      expectTaken(
        'p1',
        THObjectWithIDKind.point,
        5,
        scrapID: 'xs',
        surveyPath: main,
      );
      expectTaken(
        '7',
        THObjectWithIDKind.station,
        8,
        scrapID: 'xs',
        surveyPath: main,
      );
      expectTaken(
        'c1',
        THObjectWithIDKind.centreline,
        7,
        scrapID: 'xs',
        surveyPath: main,
      );
      expectTaken(
        'm1',
        THObjectWithIDKind.map,
        10,
        scrapID: 'xs',
        surveyPath: main,
        off: const <String>{'main.cave'},
      );
    });

    test('one that an object of another namespace has is fine', () {
      expect(plan('m1').canRename, isTrue);
      expect(
        plan('7', scrapID: 'xt', surveyPath: const <String>['cave']).canRename,
        isTrue,
      );
      expect(
        plan('p1', scrapID: 'xt', surveyPath: const <String>['cave']).canRename,
        isTrue,
      );
    });
  });
}
