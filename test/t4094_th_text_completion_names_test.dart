// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';

/// The names of `docs/plans/2026-12-13-text-editor-autocomplete.md`,
/// phase 4: what the engine suggests from [THTextCompletionNames] and from
/// the text itself.

/// The caret of a test text.
const String _caret = '|';

TextEditingValue _valueOf(String textWithCaret) {
  final int offset = textWithCaret.indexOf(_caret);

  expect(offset, isNot(-1), reason: 'the test text has no caret');

  return TextEditingValue(
    text: textWithCaret.replaceFirst(_caret, ''),
    selection: TextSelection.collapsed(offset: offset),
  );
}

/// A project with two top-level surveys: `main`, holding `first` (holding
/// `deep`) and `second`, and `other`.
THTextCompletionNames _projectNames({
  List<String> fileNamespace = const <String>[],
  THTextCompletionFolderLister? listFolder,
}) {
  return THTextCompletionNames(
    fileNamespace: () => fileNamespace,
    stations: () => const <String>[
      '1@first.main',
      '2@first.main',
      '3@deep.first.main',
      '1@second.main',
      'h1@main',
      'x1@other',
      'top',
    ],
    surveys: () => const <String>[
      'main',
      'first.main',
      'deep.first.main',
      'second.main',
      'other',
    ],
    maps: () => const <String>['m1@main', 'mf@first.main', 'mo@other'],
    scraps: () => const <String>['s1@first.main', 's2@second.main', 'so@other'],
    points: () => const <String>['p1@first.main'],
    lineMarks: () => const <String, List<String>>{
      'l1@first.main': <String>['corner', 'b'],
      'l2@second.main': <String>[],
      'lo@other': <String>[],
    },
    layouts: () => const <String>['project-layout'],
    listFolder: listFolder,
  );
}

THTextCompletionResult? _complete(
  String textWithCaret, {
  required THTextCompletionDialect dialect,
  THTextCompletionNames? names,
  bool isExplicit = true,
}) {
  return THTextCompletionAux.complete(
    value: _valueOf(textWithCaret),
    dialect: dialect,
    names: names ?? _projectNames(),
    isExplicit: isExplicit,
  );
}

List<THTextCompletionItem> _items(
  String textWithCaret, {
  required THTextCompletionDialect dialect,
  THTextCompletionNames? names,
}) {
  return _complete(textWithCaret, dialect: dialect, names: names)?.items ??
      const <THTextCompletionItem>[];
}

List<String> _labels(
  String textWithCaret, {
  required THTextCompletionDialect dialect,
  THTextCompletionNames? names,
}) {
  return _items(
    textWithCaret,
    dialect: dialect,
    names: names,
  ).map((THTextCompletionItem item) => item.label).toList();
}

THTextCompletionItem _item(
  String textWithCaret,
  String label, {
  required THTextCompletionDialect dialect,
  THTextCompletionNames? names,
}) {
  return _items(
    textWithCaret,
    dialect: dialect,
    names: names,
  ).firstWhere((THTextCompletionItem item) => item.label == label);
}

const THTextCompletionDialect _th2 = THTextCompletionDialect.th2;
const THTextCompletionDialect _th = THTextCompletionDialect.thData;
const THTextCompletionDialect _thConfig = THTextCompletionDialect.thConfig;

/// A fake folder listing: [folders] by the folder asked for, as typed.
THTextCompletionFolderLister _lister(
  Map<String, List<THTextCompletionPathEntry>> folders, {
  List<String>? asked,
}) {
  return (String folder) {
    asked?.add(folder);

    return folders[folder];
  };
}

const List<THTextCompletionPathEntry> _topFolder = <THTextCompletionPathEntry>[
  THTextCompletionPathEntry(name: 'caves', isFolder: true),
  THTextCompletionPathEntry(name: 'notes.txt', isFolder: false),
  THTextCompletionPathEntry(name: 'main.th', isFolder: false),
  THTextCompletionPathEntry(name: 'drawing.th2', isFolder: false),
  THTextCompletionPathEntry(name: 'thconfig', isFolder: false),
  THTextCompletionPathEntry(name: '.hidden.th', isFolder: false),
  THTextCompletionPathEntry(name: 'Zeta.TH', isFolder: false),
];

const List<THTextCompletionPathEntry> _cavesFolder =
    <THTextCompletionPathEntry>[
      THTextCompletionPathEntry(name: 'mainland.th', isFolder: false),
      THTextCompletionPathEntry(name: 'maps', isFolder: true),
      THTextCompletionPathEntry(name: 'readme.md', isFolder: false),
    ];

void main() {
  group('.th2: line IDs in an area block', () {
    const String scrap =
        'scrap s1\n'
        '  line wall -id w1\n'
        '    0 0\n'
        '    1 1\n'
        '  endline\n'
        '  line wall -close on -id w2 -subtype bedrock\n'
        '    0 0\n'
        '  endline\n'
        '  line border\n'
        '    0 0\n'
        '  endline\n';

    test('offers the IDs of the scrap\'s lines, and endarea first', () {
      final List<String> labels = _labels(
        '$scrap  area water\n    |\n  endarea\nendscrap\n',
        dialect: _th2,
      );

      expect(labels, <String>['endarea', 'w1', 'w2']);
      expect(
        _item(
          '$scrap  area water\n    w|\n  endarea\nendscrap\n',
          'w2',
          dialect: _th2,
        ).kind,
        THTextCompletionKind.id,
      );
    });

    test('also the lines written after the area', () {
      expect(
        _labels(
          'scrap s1\n'
          '  area water\n'
          '    |\n'
          '  endarea\n'
          '  line wall -id later\n'
          '  endline\n'
          'endscrap\n',
          dialect: _th2,
        ),
        <String>['endarea', 'later'],
      );
    });

    test('not those of another scrap', () {
      expect(
        _labels(
          'scrap s0\n'
          '  line wall -id elsewhere\n'
          '  endline\n'
          'endscrap\n'
          'scrap s1\n'
          '  line wall -id here\n'
          '  endline\n'
          '  area water\n'
          '    |\n'
          '  endarea\n'
          'endscrap\n'
          'scrap s2\n'
          '  line wall -id after\n'
          '  endline\n'
          'endscrap\n',
          dialect: _th2,
        ),
        <String>['endarea', 'here'],
      );
    });

    test('leaves out the IDs the area already lists', () {
      expect(
        _labels(
          '$scrap  area water\n    w1\n    |\n  endarea\nendscrap\n',
          dialect: _th2,
        ),
        <String>['endarea', 'w2'],
      );
    });

    test('an ID after `\\` on a continued line counts', () {
      expect(
        _labels(
          'scrap s1\n'
          '  line wall \\\n'
          '    -id cont\n'
          '  endline\n'
          '  area water\n'
          '    |\n'
          'endscrap\n',
          dialect: _th2,
        ),
        <String>['endarea', 'cont'],
      );
    });

    test('a commented-out ID does not', () {
      expect(
        _labels(
          'scrap s1\n'
          '  line wall # -id old\n'
          '  endline\n'
          '  area water\n'
          '    |\n'
          'endscrap\n',
          dialect: _th2,
        ),
        <String>['endarea'],
      );
    });
  });

  group('.th2: names after point options', () {
    test(
      '-name of a station: the stations, relative to the file\'s survey',
      () {
        final THTextCompletionNames names = _projectNames(
          fileNamespace: const <String>['first', 'main'],
        );

        expect(
          _labels(
            'scrap s1\n  point 0 0 station -name |\nendscrap\n',
            dialect: _th2,
            names: names,
          ),
          <String>['1', '2', '3@deep'],
        );
        expect(
          _item(
            'scrap s1\n  point 0 0 station -name |\nendscrap\n',
            '3@deep',
            dialect: _th2,
            names: names,
          ).kind,
          THTextCompletionKind.station,
        );
      },
    );

    test('outside any survey, the full names', () {
      expect(
        _labels(
          'scrap s1\n  point 0 0 station -name 1|\nendscrap\n',
          dialect: _th2,
        ),
        <String>['1@first.main', '1@second.main'],
      );
    });

    test('-from of an extra point: the stations', () {
      expect(
        _labels(
          'scrap s1\n  point 0 0 extra -from |\nendscrap\n',
          dialect: _th2,
          names: _projectNames(fileNamespace: const <String>['second', 'main']),
        ),
        <String>['1'],
      );
    });

    test(
      '-scrap of a section point: the project\'s and the file\'s scraps',
      () {
        expect(
          _labels(
            'scrap s1\nendscrap\n'
            'scrap here\n  point 0 0 section -scrap |\nendscrap\n',
            dialect: _th2,
            names: _projectNames(fileNamespace: const <String>['main']),
          ),
          <String>['here', 's1', 's1@first', 's2@second'],
        );
      },
    );

    test('those options reopen the list', () {
      final THTextCompletionNames names = _projectNames();

      expect(
        _item(
          'scrap s1\n  point 0 0 station -na|\nendscrap\n',
          '-name',
          dialect: _th2,
          names: names,
        ).reopensCompletion,
        isTrue,
      );
      expect(
        _item(
          'scrap s1\n  point 0 0 section -scr|\nendscrap\n',
          '-scrap',
          dialect: _th2,
          names: names,
        ).reopensCompletion,
        isTrue,
      );
    });
  });

  group('.th2: join', () {
    /// A drawing read by the survey `first`, not saved since `w1` got its ID.
    const String drawing =
        'scrap s1\n'
        '  line wall -id w1\n'
        '    0 0\n'
        '    mark corner\n'
        '    1 1\n'
        '  endline\n'
        '  point 1 1 station -id q1\n';

    List<String> after(String join) => _labels(
      '$drawing  $join|\nendscrap\n',
      dialect: _th2,
      names: _projectNames(fileNamespace: const <String>['first', 'main']),
    );

    const List<String> pointsAndLines = <String>[
      'l1',
      'l1:0',
      'l1:end',
      'l1:corner',
      'l1:b',
      'p1',
      'q1',
      'w1',
      'w1:0',
      'w1:end',
      'w1:corner',
    ];

    test('the objects of the text and of the project', () {
      expect(after('join '), <String>['s1', ...pointsAndLines]);
      expect(after('join w1:'), <String>['w1:0', 'w1:end', 'w1:corner']);
      expect(after('join s1 '), isEmpty);
      expect(after('join q1 w'), <String>['w1', 'w1:0', 'w1:end', 'w1:corner']);
    });

    test('its options and their values', () {
      expect(after('join w1 l1 -'), <String>['-count', '-smooth']);
      expect(after('join w1 l1 -smooth '), <String>['off', 'on']);
      expect(after('join w1 l1 -count '), isEmpty);
    });

    test('outside a scrap too, but not in a line', () {
      expect(
        _labels(
          '${drawing}endscrap\njoin |\n',
          dialect: _th2,
          names: _projectNames(fileNamespace: const <String>['first', 'main']),
        ),
        <String>['s1', ...pointsAndLines],
      );
      expect(
        _labels(
          'scrap s1\n  line wall -id w1\n    0 0\n    join |',
          dialect: _th2,
        ),
        isEmpty,
      );
    });

    test('a file of no project: its own objects', () {
      expect(
        _labels(
          '$drawing  join w|\nendscrap\n',
          dialect: _th2,
          names: THTextCompletionNames.empty,
        ),
        <String>['w1', 'w1:0', 'w1:end', 'w1:corner'],
      );
    });
  });

  group('.th: names relative to the survey at the caret', () {
    test(
      'equate: the stations, inside the file\'s and the text\'s surveys',
      () {
        expect(
          _labels(
            'survey first\n  equate 1 |\nendsurvey\n',
            dialect: _th,
            names: _projectNames(fileNamespace: const <String>['main']),
          ),
          <String>['1', '2', '3@deep'],
        );
      },
    );

    test('a survey with -namespace off adds nothing to the path', () {
      expect(
        _labels(
          'survey first\n  survey flat -namespace off\n'
          '    equate |\n  endsurvey\nendsurvey\n',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ),
        <String>['1', '2', '3@deep'],
      );
    });

    test('a closed survey no longer counts', () {
      expect(
        _labels(
          'survey first\nendsurvey\nequate h|\n',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ),
        <String>['h1'],
      );
    });

    test('join: the scraps, then the lines and points', () {
      expect(
        _labels(
          'join |\n',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ),
        <String>[
          's1@first',
          's2@second',
          'l1@first',
          'l1@first:0',
          'l1@first:end',
          'l1@first:corner',
          'l1@first:b',
          'l2@second',
          'l2@second:0',
          'l2@second:end',
          'p1@first',
        ],
      );
      expect(
        _item(
          'join p|\n',
          'p1@first',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ).kind,
        THTextCompletionKind.pointId,
      );
      expect(
        _item(
          'join s|\n',
          's1@first',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ).kind,
        THTextCompletionKind.scrap,
      );
    });

    test('join: what fits the items already there', () {
      List<String> after(String items) => _labels(
        'join $items |\n',
        dialect: _th,
        names: _projectNames(fileNamespace: const <String>['main']),
      );

      expect(after('s1@first'), <String>['s2@second']);
      expect(after('s1@first s2@second'), isEmpty);
      expect(after('l1@first:end'), <String>[
        'l2@second',
        'l2@second:0',
        'l2@second:end',
        'p1@first',
      ]);
      expect(after('l1@first p1@first'), <String>[
        'l2@second',
        'l2@second:0',
        'l2@second:end',
      ]);
      expect(after('l1@first -smooth on'), <String>[
        'l2@second',
        'l2@second:0',
        'l2@second:end',
        'p1@first',
      ]);
      expect(after('unknown'), <String>[
        's1@first',
        's2@second',
        'l1@first',
        'l1@first:0',
        'l1@first:end',
        'l1@first:corner',
        'l1@first:b',
        'l2@second',
        'l2@second:0',
        'l2@second:end',
        'p1@first',
      ]);
    });

    test('join: the points of a line, after its :', () {
      List<String> points(String item) => _labels(
        'join $item|\n',
        dialect: _th,
        names: _projectNames(fileNamespace: const <String>['main']),
      );

      expect(points('l1@first:'), <String>[
        'l1@first:0',
        'l1@first:end',
        'l1@first:corner',
        'l1@first:b',
      ]);
      expect(points('l1@first:c'), <String>['l1@first:corner']);

      /// The whole name: Enter must end the line, not pick an item.
      expect(points('l1@first'), <String>['l1@first']);
      expect(points('l2@second:'), <String>['l2@second:0', 'l2@second:end']);
      expect(points('s1@first:'), isEmpty);
      expect(points('p1@first:'), isEmpty);
      expect(points('lo:'), isEmpty);
      expect(
        _item(
          'join l2@second l1@first:|\n',
          'l1@first:corner',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ).kind,
        THTextCompletionKind.lineMark,
      );
    });

    test('join options still come after -', () {
      expect(_labels('join s1 -|\n', dialect: _th), <String>[
        '-count',
        '-smooth',
      ]);
    });

    test('a map block: its maps and scraps, and the block\'s own words', () {
      expect(
        _labels(
          'map m2\n  |\nendmap\n',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ),
        <String>[
          'endmap',
          'break',
          'm1',
          'mf@first',
          'preview',
          's1@first',
          's2@second',
        ],
      );
      expect(
        _item(
          'map m2\n  m|\nendmap\n',
          'mf@first',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        ).kind,
        THTextCompletionKind.map,
      );
    });

    test('the commands that take them reopen the list', () {
      for (final String command in <String>['equate', 'join', 'input']) {
        expect(
          _item(
            '${command.substring(0, 3)}|\n',
            command,
            dialect: _th,
          ).reopensCompletion,
          isTrue,
          reason: command,
        );
      }
    });
  });

  group('.th: station names in a centreline', () {
    const String centreline =
        'survey first\n'
        '  centreline\n'
        '    data normal from to length compass clino\n'
        '    a1 a2 10 0 0\n'
        '    a2 a3 5 90 -10 # a9 a9\n'
        '    a3 - 2 0 0\n'
        '    flags splay\n';

    test('fix, station, equate, extend and mark offer its stations', () {
      final THTextCompletionNames names = _projectNames(
        fileNamespace: const <String>['main'],
      );

      for (final String line in <String>[
        'fix |',
        'station |',
        'equate a1 |',
        'extend left |',
        'mark a1 |',
      ]) {
        final List<String> labels = _labels(
          '$centreline    $line\n  endcentreline\nendsurvey\n',
          dialect: _th,
          names: names,
        );

        expect(
          labels,
          containsAll(<String>['a1', 'a2', 'a3', '1', '2', '3@deep']),
          reason: line,
        );
        expect(labels, isNot(contains('-')), reason: line);
        expect(labels, isNot(contains('a9')), reason: line);
      }
    });

    test('the stations of lines after the caret count too', () {
      expect(
        _labels(
          'centreline\n'
          '  data normal from to length compass clino\n'
          '  fix b|\n'
          '  b1 b2 10 0 0\n'
          'endcentreline\n'
          'centreline\n'
          '  data normal from to length compass clino\n'
          '  bx by 10 0 0\n'
          'endcentreline\n',
          dialect: _th,
          names: THTextCompletionNames.empty,
        ),
        <String>['b1', 'b2'],
      );
    });

    test('the from and to columns of each data line', () {
      expect(
        _labels(
          'centreline\n'
          '  data normal length compass clino from to\n'
          '  10 0 0 c1 c2\n'
          '  station |\n'
          'endcentreline\n',
          dialect: _th,
          names: THTextCompletionNames.empty,
        ),
        <String>['c1', 'c2'],
      );
    });

    test('interleaved data: the station lines', () {
      expect(
        _labels(
          'centreline\n'
          '  data diving station newline length compass depthchange\n'
          '  d1\n'
          '  10 0 -1\n'
          '  d2\n'
          '  fix |\n'
          'endcentreline\n',
          dialect: _th,
          names: THTextCompletionNames.empty,
        ),
        <String>['d1', 'd2'],
      );
    });

    test('mark still offers its types', () {
      expect(
        _labels(
          '$centreline    mark a1 fi|\n  endcentreline\nendsurvey\n',
          dialect: _th,
          names: THTextCompletionNames.empty,
        ),
        <String>['fixed'],
      );
    });

    test('no stations on a data line itself', () {
      expect(
        _complete(
          '$centreline    a|\n  endcentreline\nendsurvey\n',
          dialect: _th,
          names: _projectNames(fileNamespace: const <String>['main']),
        )?.items.where(
          (THTextCompletionItem item) =>
              item.kind == THTextCompletionKind.station,
        ),
        anyOf(isNull, isEmpty),
      );
    });
  });

  group('thconfig: names from the top of the project', () {
    test('select: surveys, maps and scraps by their full names', () {
      final List<THTextCompletionItem> items = _items(
        'select |\n',
        dialect: _thConfig,
      );

      expect(items.map((THTextCompletionItem item) => item.label), <String>[
        'deep.first.main',
        'first.main',
        'm1@main',
        'main',
        'mf@first.main',
        'mo@other',
        'other',
        's1@first.main',
        's2@second.main',
        'second.main',
        'so@other',
      ]);
      expect(
        items
            .firstWhere((THTextCompletionItem item) => item.label == 'main')
            .kind,
        THTextCompletionKind.survey,
      );
    });

    test('unselect too, and select reopens the list', () {
      expect(_labels('unselect fir|\n', dialect: _thConfig), <String>[
        'first.main',
      ]);
      expect(
        _item('sel|\n', 'select', dialect: _thConfig).reopensCompletion,
        isTrue,
      );
    });

    test('select options still come after -', () {
      expect(_labels('select main -rec|\n', dialect: _thConfig), <String>[
        '-recursive',
      ]);
    });

    test('-layout: the project\'s layouts and those of the text', () {
      final List<THTextCompletionItem> items = _items(
        'layout local\nendlayout\nexport map -layout |\n',
        dialect: _thConfig,
      );

      expect(items.map((THTextCompletionItem item) => item.label), <String>[
        'local',
        'project-layout',
      ]);
      expect(items.first.kind, THTextCompletionKind.layout);
      expect(
        _item(
          'export map -lay|\n',
          '-layout',
          dialect: _thConfig,
        ).reopensCompletion,
        isTrue,
      );
    });

    test('equate in a source block: relative to its own surveys', () {
      expect(
        _labels(
          'source\n  survey main\n    equate h|\n  endsurvey\nendsource\n',
          dialect: _thConfig,
        ),
        <String>['h1'],
      );
    });
  });

  group('file paths', () {
    test('after input: the folder\'s Therion files, folders, other files', () {
      final List<String> asked = <String>[];
      final List<THTextCompletionItem> items = _items(
        'input |\n',
        dialect: _th,
        names: _projectNames(
          listFolder: _lister(<String, List<THTextCompletionPathEntry>>{
            '': _topFolder,
          }, asked: asked),
        ),
      );

      expect(asked, <String>['']);
      expect(items.map((THTextCompletionItem item) => item.label), <String>[
        'Zeta.TH',
        'drawing.th2',
        'main.th',
        'thconfig',
        'caves/',
        'notes.txt',
      ]);
      expect(items.first.kind, THTextCompletionKind.file);
      expect(items.first.addsSpace, isFalse);
      expect(items.first.reopensCompletion, isFalse);
      expect(items[4].kind, THTextCompletionKind.folder);
      expect(items[4].addsSpace, isFalse);
      expect(items[4].reopensCompletion, isTrue);
    });

    test('a typed folder lists that folder, keeping it in the label', () {
      final List<String> asked = <String>[];
      final THTextCompletionResult result = _complete(
        'input caves/ma|\n',
        dialect: _th,
        names: _projectNames(
          listFolder: _lister(<String, List<THTextCompletionPathEntry>>{
            'caves/': _cavesFolder,
          }, asked: asked),
        ),
      )!;

      expect(asked, <String>['caves/']);
      expect(
        result.items.map((THTextCompletionItem item) => item.label),
        <String>['caves/mainland.th', 'caves/maps/'],
      );
      expect(result.replaceRange, const TextRange(start: 6, end: 14));
    });

    test('hidden entries only when the name starts with .', () {
      final THTextCompletionNames names = _projectNames(
        listFolder: _lister(<String, List<THTextCompletionPathEntry>>{
          '': _topFolder,
        }),
      );

      /// The other names don't start with a `.`, so they are left out.
      expect(
        _labels('input .|\n', dialect: _th, names: names).first,
        '.hidden.th',
      );
      expect(
        _labels('input |\n', dialect: _th, names: names),
        isNot(contains('.hidden.th')),
      );
    });

    test('source in thconfig, and input there too', () {
      final THTextCompletionNames names = _projectNames(
        listFolder: _lister(<String, List<THTextCompletionPathEntry>>{
          '': _topFolder,
        }),
      );

      expect(
        _labels('source ma|\n', dialect: _thConfig, names: names),
        <String>['main.th'],
      );
      expect(_labels('input ma|\n', dialect: _thConfig, names: names), <String>[
        'main.th',
      ]);
      expect(
        _item('sou|\n', 'source', dialect: _thConfig).reopensCompletion,
        isTrue,
      );
    });

    test('a folder not listed yet offers nothing', () {
      expect(
        _complete(
          'input ma|\n',
          dialect: _th,
          names: _projectNames(
            listFolder: _lister(
              const <String, List<THTextCompletionPathEntry>>{},
            ),
          ),
        ),
        isNull,
      );
    });

    test('only the first argument', () {
      final THTextCompletionNames names = _projectNames(
        listFolder: _lister(<String, List<THTextCompletionPathEntry>>{
          '': _topFolder,
        }),
      );

      expect(
        _complete('input main.th ma|\n', dialect: _th, names: names),
        isNull,
      );
    });
  });

  group('names are read only where they are needed', () {
    test('typing a command reads none of them', () {
      final List<String> read = <String>[];

      List<String> Function() reading(String what) => () {
        read.add(what);

        return const <String>[];
      };

      final THTextCompletionNames names = THTextCompletionNames(
        fileNamespace: reading('namespace'),
        stations: reading('stations'),
        surveys: reading('surveys'),
        maps: reading('maps'),
        scraps: reading('scraps'),
        layouts: reading('layouts'),
      );

      _complete('survey a\n  cent|\n', dialect: _th, names: names);
      _complete('scrap s1\n  po|\n', dialect: _th2, names: names);
      _complete('expo|\n', dialect: _thConfig, names: names);

      expect(read, isEmpty);

      _complete('equate |\n', dialect: _th, names: names);

      expect(read, <String>['namespace', 'stations']);
    });
  });
}
