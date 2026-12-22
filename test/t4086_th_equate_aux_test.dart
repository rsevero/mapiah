// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// The equate logic of
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 3
/// to 5 and section 4.2.
void main() {
  late Directory dir;
  late THProjectNode root;
  late THStationIndex index;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  THStationIndexEntry station(String fullName) =>
      index.stationByFullName(fullName)!;

  THSurveyNode survey(String id) {
    THSurveyNode? found;

    void visit(THProjectNode node) {
      if ((node is THSurveyNode) && (node.survey.surveyId == id)) {
        found ??= node;
      }
      node.children.forEach(visit);
    }

    visit(root);

    return found!;
  }

  setUp(() {
    dir = Directory.systemTemp.createTempSync('mapiah_equate_aux_test_');

    void write(String name, String content) =>
        File(p.join(dir.path, name)).writeAsStringSync(content);

    write('thconfig', 'source index.th\nsource other.th\nsource pair.th\n');
    write(
      'index.th',
      'survey main\n'
          '  input first.th\n'
          '  input second.th\n'
          'endsurvey\n',
    );
    write(
      'first.th',
      'survey first\n'
          '  centreline\n'
          '    1 2 10 0 0\n'
          '  endcentreline\n'
          '  survey deep\n'
          '    centreline\n'
          '      a b 1 0 0\n'
          '    endcentreline\n'
          '  endsurvey\n'
          'endsurvey\n',
    );
    write(
      'second.th',
      'survey second\n'
          '  centreline\n'
          '    1 2 10 0 0\n'
          '  endcentreline\n'
          'endsurvey\n',
    );
    write(
      'other.th',
      'survey other\n'
          '  centreline\n'
          '    x y 1 0 0\n'
          '  endcentreline\n'
          'endsurvey\n',
    );
    write('pair.th', 'input p1.th\ninput p2.th\n');
    write(
      'p1.th',
      'survey p1\n  centreline\n    s s2 1 0 0\n  endcentreline\nendsurvey\n',
    );
    write(
      'p2.th',
      'survey p2\n  centreline\n    t t2 1 0 0\n  endcentreline\nendsurvey\n',
    );

    root = THProjectParser.loadProject(p.join(dir.path, 'thconfig')).rootNode;
    index = THStationIndexAux.build(root);
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  group('commonSurvey', () {
    test('siblings share their parent survey', () {
      expect(
        THEquateAux.commonSurvey(<THStationIndexEntry>[
          station('2@first.main'),
          station('1@second.main'),
        ])!.survey.surveyId,
        'main',
      );
    });

    test('a survey and its subsurvey share the survey', () {
      expect(
        THEquateAux.commonSurvey(<THStationIndexEntry>[
          station('1@first.main'),
          station('a@deep.first.main'),
        ])!.survey.surveyId,
        'first',
      );
    });

    test('different top-level surveys share none', () {
      expect(
        THEquateAux.commonSurvey(<THStationIndexEntry>[
          station('2@first.main'),
          station('x@other'),
        ]),
        isNull,
      );
    });
  });

  group('reference', () {
    test('relative to the place\'s survey, leaf first', () {
      final THStationIndexEntry a = station('a@deep.first.main');

      expect(THEquateAux.reference(station: a, context: survey('deep')), 'a');
      expect(
        THEquateAux.reference(station: a, context: survey('first')),
        'a@deep',
      );
      expect(
        THEquateAux.reference(station: a, context: survey('main')),
        'a@deep.first',
      );
      expect(
        THEquateAux.reference(station: a, context: null),
        'a@deep.first.main',
      );
    });

    test('null when the place\'s survey doesn\'t hold the station', () {
      expect(
        THEquateAux.reference(
          station: station('1@second.main'),
          context: survey('first'),
        ),
        isNull,
      );
    });
  });

  group('candidatePlaces', () {
    test('the common survey first, then its parents, then the top-level '
        'files', () {
      final List<THProjectCommandPlace> places = THEquateAux.candidatePlaces(
        stations: <THStationIndexEntry>[
          station('1@first.main'),
          station('a@deep.first.main'),
        ],
        root: root,
      );

      expect(
        places.map((THProjectCommandPlace place) => place.debugName),
        <String>[
          'survey first.main',
          'survey main',
          'file ${pathOf('index.th')}',
          'file ${pathOf('other.th')}',
          'file ${pathOf('pair.th')}',
          'file ${pathOf('p1.th')}',
          'file ${pathOf('p2.th')}',
        ],
      );
      expect(places.first.filePath, pathOf('first.th'));
    });

    test('without a common survey, the file that reads them all', () {
      final List<THProjectCommandPlace> places = THEquateAux.candidatePlaces(
        stations: <THStationIndexEntry>[station('s@p1'), station('t@p2')],
        root: root,
      );

      expect(places.first.kind, THProjectCommandPlaceKind.topLevel);
      expect(places.first.filePath, pathOf('pair.th'));
      expect(
        places.where(
          (THProjectCommandPlace place) =>
              place.kind == THProjectCommandPlaceKind.insideSurvey,
        ),
        isEmpty,
      );
    });

    test('without a file that reads them all, the first top-level file', () {
      final List<THProjectCommandPlace> places = THEquateAux.candidatePlaces(
        stations: <THStationIndexEntry>[
          station('2@first.main'),
          station('x@other'),
        ],
        root: root,
      );

      expect(places.first.filePath, pathOf('index.th'));
    });

    test('typed stations allow only the top-level files', () {
      final List<THProjectCommandPlace> places = THEquateAux.candidatePlaces(
        stations: <THStationIndexEntry>[
          station('1@first.main'),
          station('a@deep.first.main'),
        ],
        root: root,
        hasTypedStations: true,
      );

      expect(
        places.map((THProjectCommandPlace place) => place.kind).toSet(),
        <THProjectCommandPlaceKind>{THProjectCommandPlaceKind.topLevel},
      );
      expect(places.first.filePath, pathOf('index.th'));
    });

    test('a survey without endsurvey is no place', () {
      File(p.join(dir.path, 'second.th'))
          .writeAsStringSync('survey second\n  centreline\n    1 2 10 0 0\n');
      File(p.join(dir.path, 'index.th')).writeAsStringSync(
        'survey main\n  input first.th\nendsurvey\nsurvey loose\n'
        '  input second.th\n',
      );
      root = THProjectParser.loadProject(p.join(dir.path, 'thconfig')).rootNode;
      index = THStationIndexAux.build(root);

      final List<THProjectCommandPlace> places = THEquateAux.candidatePlaces(
        stations: <THStationIndexEntry>[
          station('1@second.loose'),
          station('2@second.loose'),
        ],
        root: root,
      );

      expect(
        places.map(
          (THProjectCommandPlace place) => place.survey?.survey.surveyId,
        ),
        isNot(contains(anyOf('second', 'loose'))),
      );
    });
  });

  group('resolve and suggestions', () {
    test('full names, unambiguous short names and the preferred survey', () {
      expect(
        THEquateAux.resolve('2@first.main', index)!.fullName,
        '2@first.main',
      );
      expect(THEquateAux.resolve('2@first', index)!.fullName, '2@first.main');
      expect(THEquateAux.resolve('a', index)!.fullName, 'a@deep.first.main');
      expect(THEquateAux.resolve('2', index), isNull);
      expect(
        THEquateAux.resolve(
          '2',
          index,
          preferredSurvey: survey('second'),
        )!.fullName,
        '2@second.main',
      );
      expect(THEquateAux.resolve('9', index), isNull);
      expect(THEquateAux.resolve('', index), isNull);
    });

    test('an empty field is offered every station not chosen yet, those of '
        'other surveys first', () {
      List<String> open(List<String> chosen, {String? preferred}) =>
          THEquateAux.openSuggestions(
            <THStationIndexEntry>[
              for (final String name in chosen) index.stationByFullName(name)!,
            ],
            index,
            preferredSurvey: (preferred == null) ? null : survey(preferred),
          ).map((THStationIndexEntry s) => s.fullName).toList();

      final List<String> all = index.stations
          .map((THStationIndexEntry s) => s.fullName)
          .toList();

      expect(open(<String>[]), all);
      expect(
        open(<String>[], preferred: 'second').first,
        endsWith('@second.main'),
      );

      final List<String> afterFirst = open(<String>['1@first.main']);

      expect(afterFirst, hasLength(all.length - 1));
      expect(afterFirst, isNot(contains('1@first.main')));
      expect(afterFirst.last, '2@first.main');
    });

    test('suggestions match any part of the full name, case ignored, the '
        'preferred survey first', () {
      expect(
        THEquateAux.suggestions(
          'FIRST',
          index,
        ).map((THStationIndexEntry s) => s.fullName),
        <String>[
          '1@first.main',
          '2@first.main',
          'a@deep.first.main',
          'b@deep.first.main',
        ],
      );
      expect(
        THEquateAux.suggestions(
          '2@',
          index,
          preferredSurvey: survey('second'),
        ).map((THStationIndexEntry s) => s.fullName),
        <String>['2@second.main', '2@first.main', 's2@p1', 't2@p2'],
      );
    });

    test('suggestions list stations whose name starts with the text before '
        'those that match only through a survey name', () {
      /// `a` is in every full name through `main`; the station `a` must
      /// still come first, as `2R1` must in a survey named `…-2R1-3R1`.
      expect(
        THEquateAux.suggestions(
          'a',
          index,
        ).map((THStationIndexEntry s) => s.fullName).first,
        'a@deep.first.main',
      );
    });
  });

  test('a station named as typed comes before stations whose full name '
      'only starts with it', () {
    /// Like a cave whose survey `b-2R1` has a tie-in station `1R1` to the
    /// survey `a-1R1`, after `a-1R1`'s own `1R10`.
    final Directory tieDir = Directory.systemTemp.createTempSync(
      'mapiah_equate_tie_test_',
    );

    addTearDown(() => tieDir.deleteSync(recursive: true));
    File(p.join(tieDir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(tieDir.path, 'cave.th')).writeAsStringSync(
      'survey a-1R1\n'
      '  centreline\n'
      '    1R10 1R11 1 0 0\n'
      '  endcentreline\n'
      'endsurvey\n'
      'survey b-2R1\n'
      '  centreline\n'
      '    1R1 2R1 1 0 0\n'
      '  endcentreline\n'
      'endsurvey\n',
    );

    final THStationIndex tieIndex = THStationIndexAux.build(
      THProjectParser.loadProject(p.join(tieDir.path, 'thconfig')).rootNode,
    );

    expect(
      THEquateAux.suggestions(
        '1R1',
        tieIndex,
      ).map((THStationIndexEntry s) => s.fullName),
      <String>['1R1@b-2R1', '1R10@a-1R1', '1R11@a-1R1'],
    );
  });

  group('plan', () {
    test('inside a survey, before its endsurvey, at its children\'s '
        'indentation, with relative references', () {
      final THProjectCommandPlace place = THProjectCommandPlace.insideSurvey(
        survey('main'),
      );
      final THProjectCommandPlan plan = THEquateAux.plan(
        stations: <THEquateStation>[
          THEquateStation.known(station('2@first.main')),
          THEquateStation.known(station('1@second.main')),
        ],
        place: place,
        content: File(p.join(dir.path, 'index.th')).readAsStringSync(),
      )!;

      expect(plan.filePath, pathOf('index.th'));
      expect(plan.line, '  equate 2@first 1@second');
      expect(plan.lineNumber, 4);
      expect(
        plan.newContent,
        'survey main\n'
        '  input first.th\n'
        '  input second.th\n'
        '  equate 2@first 1@second\n'
        'endsurvey\n',
      );
    });

    test('inside a survey without children, indented under it', () {
      final String content = 'survey main\nendsurvey\n';
      final THProjectCommandPlan plan = THEquateAux.plan(
        stations: <THEquateStation>[
          THEquateStation.typed('1@a'),
          THEquateStation.typed('1@b'),
        ],
        place: THProjectCommandPlace.insideSurvey(survey('main')),
        content: content,
      )!;

      expect(plan.newContent, 'survey main\n  equate 1@a 1@b\nendsurvey\n');
    });

    test('CRLF content keeps CRLF', () {
      final String content =
          'survey main\r\n  input first.th\r\n  input second.th\r\n'
          'endsurvey\r\n';
      final THProjectCommandPlan plan = THEquateAux.plan(
        stations: <THEquateStation>[
          THEquateStation.known(station('2@first.main')),
          THEquateStation.known(station('1@second.main')),
        ],
        place: THProjectCommandPlace.insideSurvey(survey('main')),
        content: content,
      )!;

      expect(
        plan.newContent,
        'survey main\r\n  input first.th\r\n  input second.th\r\n'
        '  equate 2@first 1@second\r\nendsurvey\r\n',
      );
    });

    test('at the top level, at the end of the file, with full names', () {
      final THProjectCommandPlan plan = THEquateAux.plan(
        stations: <THEquateStation>[
          THEquateStation.known(station('2@first.main')),
          THEquateStation.known(station('x@other')),
        ],
        place: THProjectCommandPlace.topLevel(pathOf('index.th')),
        content: 'survey main\nendsurvey',
      )!;

      expect(plan.line, 'equate 2@first.main x@other');
      expect(plan.lineNumber, 3);
      expect(
        plan.newContent,
        'survey main\nendsurvey\nequate 2@first.main x@other\n',
      );
    });

    test('a typed station is written as typed', () {
      final THProjectCommandPlan plan = THEquateAux.plan(
        stations: <THEquateStation>[
          THEquateStation.known(station('2@first.main')),
          THEquateStation.typed('7@somewhere'),
        ],
        place: THProjectCommandPlace.insideSurvey(survey('main')),
        content: File(p.join(dir.path, 'index.th')).readAsStringSync(),
      )!;

      expect(plan.line, '  equate 2@first 7@somewhere');
    });

    test('null when the place doesn\'t hold a station or its survey has '
        'no endsurvey in the content', () {
      expect(
        THEquateAux.plan(
          stations: <THEquateStation>[
            THEquateStation.known(station('1@first.main')),
            THEquateStation.known(station('1@second.main')),
          ],
          place: THProjectCommandPlace.insideSurvey(survey('first')),
          content: File(p.join(dir.path, 'first.th')).readAsStringSync(),
        ),
        isNull,
      );
      expect(
        THEquateAux.plan(
          stations: <THEquateStation>[
            THEquateStation.known(station('2@first.main')),
            THEquateStation.known(station('1@second.main')),
          ],
          place: THProjectCommandPlace.insideSurvey(survey('main')),
          content: 'survey main\n  input first.th\n',
        ),
        isNull,
      );
    });
  });

  test('equateLine', () {
    expect(
      THEquateAux.equateLine(<String>['2@first', '1@second']),
      'equate 2@first 1@second',
    );
  });
}
