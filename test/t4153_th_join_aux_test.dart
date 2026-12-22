// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String indexContent =
    'survey main\n'
    '  input first.th\n'
    '  input second.th\n'
    'endsurvey\n';

const String firstTH2Content =
    'encoding utf-8\n'
    'scrap a1\n'
    '  point 0 0 blocks -id p1\n'
    '  point 5 5 blocks\n'
    '  line wall -id w1\n'
    '    0 0\n'
    '    mark low\n'
    '    10 0\n'
    '    20 0\n'
    '  endline\n'
    '  line wall -id w2 -reverse on\n'
    '    0 9\n'
    '    mark low\n'
    '    10 9\n'
    '  endline\n'
    'endscrap\n'
    'scrap a2 -flip horizontal\n'
    '  line wall -id w3\n'
    '    20 0\n'
    '    mark low\n'
    '    30 0\n'
    '  endline\n'
    '  line wall -id w4 -reverse on\n'
    '    40 0\n'
    '    mark low\n'
    '    50 0\n'
    '  endline\n'
    '  line arrow -id r1\n'
    '    20 0\n'
    '    30 0\n'
    '  endline\n'
    'endscrap\n'
    'scrap x1 -projection [elevation:a 10]\n'
    '  line wall -id w5\n'
    '    20 0\n'
    '    30 0\n'
    '  endline\n'
    'endscrap\n';

const String secondTH2Content =
    'encoding utf-8\n'
    'scrap b1 -projection plan\n'
    '  line wall -id w1\n'
    '    0 0\n'
    '    10 0\n'
    '  endline\n'
    'endscrap\n';

/// The index, checks and line of `docs/plans/2026-12-22-join-command.md`,
/// phase 2.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;
  late THJoinIndex index;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  void write(String name, String content) =>
      File(p.join(dir.path, name)).writeAsStringSync(content);

  THJoinObject object(String fullName) => index.objectByFullName(fullName)!;

  THJoinEntry entry(String fullName, [String? mark]) =>
      THJoinEntry.known(object(fullName), mark: mark);

  Future<void> open() async {
    await controller.openProject(p.join(dir.path, 'thconfig'));
    index = (await controller.joinIndex())!;
  }

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    controller.closeProject();
    locator.mpGeneralController.reset();
    dir = Directory.systemTemp.createTempSync('mapiah_join_aux_test_');
    write('thconfig', 'source index.th\n');
    write('index.th', indexContent);
    write(
      'first.th',
      'survey first\n'
          '  input first.th2\n'
          '  scrap inline1\n'
          '  endscrap\n'
          'endsurvey\n',
    );
    write('second.th', 'survey second\n  input second.th2\nendsurvey\n');
    write('first.th2', firstTH2Content);
    write('second.th2', secondTH2Content);
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    THTestAux.deleteTempDirectory(dir);
  });

  group('THJoinIndex', () {
    test('lists scraps, and the points and lines with an id', () async {
      await open();

      expect(
        index.objects.map((THJoinObject object) => object.fullName),
        unorderedEquals(<String>[
          'a1@first.main',
          'p1@first.main',
          'w1@first.main',
          'w2@first.main',
          'a2@first.main',
          'w3@first.main',
          'w4@first.main',
          'r1@first.main',
          'x1@first.main',
          'w5@first.main',
          'inline1@first.main',
          'b1@second.main',
          'w1@second.main',
        ]),
      );
      expect(index.unreadablePaths, isEmpty);
      expect(object('w1@first.main').line!.pointCount, 3);
      expect(object('w1@first.main').line!.marks, <String>['low']);
      expect(object('w2@first.main').line!.isReversed, isTrue);
      expect(object('w3@first.main').isScrapFlipped, isTrue);
      expect(object('w3@first.main').scrapID, 'a2');
      expect(object('p1@first.main').line, isNull);
    });

    test('tells projections apart as Therion does', () async {
      await open();

      expect(object('a1@first.main').projection, 'plan');
      expect(object('b1@second.main').projection, 'plan');
      expect(object('x1@first.main').projection, startsWith('elevation:a:10'));
      expect(object('inline1@first.main').projection, isNull);
    });

    test('lists the files it can\'t read and keeps the others', () async {
      write('second.th2', 'encoding utf-8\nscrap b1\n  nonsense\nendscrap\n');
      await open();

      expect(index.unreadablePaths, hasLength(1));
      expect(p.basename(index.unreadablePaths.single), 'second.th2');
      expect(index.objectByFullName('w1@first.main'), isNotNull);
    });
  });

  group('THJoinAux.problemOf', () {
    test('accepts what Therion joins', () async {
      await open();

      for (final List<THJoinEntry> entries in <List<THJoinEntry>>[
        <THJoinEntry>[entry('w1@first.main'), entry('w1@second.main')],
        <THJoinEntry>[
          entry('w1@first.main', '0'),
          entry('w1@first.main', 'end'),
        ],
        <THJoinEntry>[
          entry('w1@first.main', 'low'),
          entry('w1@second.main', '1'),
          entry('p1@first.main'),
        ],
        <THJoinEntry>[entry('a1@first.main'), entry('b1@second.main')],
        <THJoinEntry>[entry('a1@first.main'), entry('inline1@first.main')],
        <THJoinEntry>[entry('w1@first.main'), THJoinEntry.typed('other:x')],
      ]) {
        expect(
          THJoinAux.problemOf(entries),
          isNull,
          reason: '${entries.map((THJoinEntry e) => e.identity)}',
        );
      }
    });

    test('refuses what Therion stops at', () async {
      await open();

      void expectProblem(
        THJoinProblem problem,
        List<THJoinEntry> entries, {
        int? count,
      }) => expect(THJoinAux.problemOf(entries, count: count), problem);

      final THJoinEntry line = entry('w1@first.main');
      final THJoinEntry scrap = entry('a1@first.main');

      expectProblem(THJoinProblem.tooFewItems, <THJoinEntry>[line]);
      expectProblem(THJoinProblem.repeatedItems, <THJoinEntry>[line, line]);
      expectProblem(THJoinProblem.mixedProjections, <THJoinEntry>[
        line,
        entry('w5@first.main'),
      ]);
      expectProblem(THJoinProblem.scrapsWithOtherObjects, <THJoinEntry>[
        scrap,
        line,
      ]);
      expectProblem(THJoinProblem.tooManyScraps, <THJoinEntry>[
        scrap,
        entry('a2@first.main'),
        entry('b1@second.main'),
      ]);
      expectProblem(THJoinProblem.markWithoutLine, <THJoinEntry>[
        line,
        entry('p1@first.main', '0'),
      ]);
      expectProblem(THJoinProblem.unknownMark, <THJoinEntry>[
        line,
        entry('w1@second.main', 'low'),
      ]);
      expectProblem(THJoinProblem.unknownMark, <THJoinEntry>[
        line,
        entry('w1@second.main', '2'),
      ]);
      expectProblem(THJoinProblem.invalidCount, <THJoinEntry>[
        scrap,
        entry('b1@second.main'),
      ], count: 1);
    });
  });

  // Checked by running Therion 6.3.4: positions are misread in flipped
  // scraps, marks where the line's points end up reversed.
  test('tells the line points Therion 6.3.4 misreads', () async {
    await open();

    final Map<(String, String?), bool> expected = <(String, String?), bool>{
      ('w1', 'end'): false,
      ('w1', 'low'): false,
      ('w2', '0'): false,
      ('w2', 'low'): true,
      ('w3', '0'): true,
      ('w3', 'low'): true,
      ('w3', null): false,
      ('w4', 'end'): true,
      ('w4', 'low'): false,
      ('r1', '0'): false,
    };

    expected.forEach(((String, String?) item, bool isMisread) {
      expect(
        THJoinAux.isPointMisreadByOldTherion(
          entry('${item.$1}@first.main', item.$2),
        ),
        isMisread,
        reason: '$item',
      );
    });
  });

  test('tells the lines Therion joins by itself', () async {
    await open();

    bool isJoined(String first, String second) =>
        THJoinAux.isJoinedByTherion(object(first), object(second));

    expect(isJoined('w1@first.main', 'w3@first.main'), isTrue);
    expect(isJoined('w2@first.main', 'w3@first.main'), isFalse);
    // The same scrap, a line type never joined, another projection and
    // another file.
    expect(isJoined('w1@first.main', 'w2@first.main'), isFalse);
    expect(isJoined('w1@first.main', 'r1@first.main'), isFalse);
    expect(isJoined('w1@first.main', 'w5@first.main'), isFalse);
    expect(isJoined('w1@first.main', 'w1@second.main'), isFalse);
  });

  group('the line', () {
    test('has the options that differ from Therion\'s defaults', () {
      expect(THJoinAux.joinLine(<String>['a:end', 'b@s']), 'join a:end b@s');
      expect(
        THJoinAux.joinLine(<String>['a', 'b'], isSmooth: false, count: 2),
        'join a b -smooth off -count 2',
      );
    });

    test('goes in the survey that holds every item', () async {
      await open();

      final List<THJoinEntry> entries = <THJoinEntry>[
        entry('w1@first.main', 'end'),
        entry('w1@second.main', '0'),
      ];
      final THProjectCommandPlace place = THJoinAux.candidatePlaces(
        entries: entries,
        root: controller.projectRootNode,
      ).first;

      expect(place.debugName, 'survey main');
      expect(
        await controller.addJoin(entries: entries, place: place),
        THProjectCommandStatus.added,
      );
      expect(
        controller.textContentSnapshot(pathOf('index.th')).content,
        'survey main\n'
        '  input first.th\n'
        '  input second.th\n'
        '  join w1@first:end w1@second:0\n'
        'endsurvey\n',
      );
      expect(controller.isFileDirty(pathOf('index.th')), isTrue);
      expect(
        File(p.join(dir.path, 'index.th')).readAsStringSync(),
        indexContent,
      );
    });

    test('with a typed item goes only at the top level', () async {
      await open();

      final List<THJoinEntry> entries = <THJoinEntry>[
        entry('w1@first.main'),
        THJoinEntry.typed(' other@far.main:0 '),
      ];
      final List<THProjectCommandPlace> places = THJoinAux.candidatePlaces(
        entries: entries,
        root: controller.projectRootNode,
      );

      expect(
        places.map((THProjectCommandPlace place) => place.kind).toSet(),
        <THProjectCommandPlaceKind>{THProjectCommandPlaceKind.topLevel},
      );
      expect(
        controller.planJoin(entries: entries, place: places.first)!.line,
        'join w1@first.main other@far.main:0',
      );
    });

    test('isn\'t written for items that can\'t be joined', () async {
      await open();

      final List<THJoinEntry> entries = <THJoinEntry>[
        entry('a1@first.main'),
        entry('w1@first.main'),
      ];

      expect(
        await controller.addJoin(
          entries: entries,
          place: THJoinAux.candidatePlaces(
            entries: entries,
            root: controller.projectRootNode,
          ).first,
        ),
        THProjectCommandStatus.failed,
      );
      expect(controller.dirtyFilePaths, isEmpty);
    });
  });
}
