// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_vocabulary.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_grammar.dart';
import 'package:mapiah/src/mp_file_read_write/th_grammar.dart';
import 'package:path/path.dart' as p;
import 'package:petitparser/petitparser.dart';

import 'th_project_controller_test_aux.dart';
import 'th_test_aux.dart';

/// The caret of a test text.
const String _caret = '|';

/// [textWithCaret] without its [_caret], with the caret where it was.
TextEditingValue _valueOf(String textWithCaret) {
  final int offset = textWithCaret.indexOf(_caret);

  expect(offset, isNot(-1), reason: 'the test text has no caret');

  return TextEditingValue(
    text: textWithCaret.replaceFirst(_caret, ''),
    selection: TextSelection.collapsed(offset: offset),
  );
}

THTextCompletionResult? _complete(
  String textWithCaret, {
  THTextCompletionDialect dialect = THTextCompletionDialect.thData,
  bool isExplicit = false,
}) {
  return THTextCompletionAux.complete(
    value: _valueOf(textWithCaret),
    dialect: dialect,
    isExplicit: isExplicit,
  );
}

List<String> _labels(
  String textWithCaret, {
  THTextCompletionDialect dialect = THTextCompletionDialect.thData,
  bool isExplicit = false,
}) {
  final THTextCompletionResult? result = _complete(
    textWithCaret,
    dialect: dialect,
    isExplicit: isExplicit,
  );

  return (result == null)
      ? const <String>[]
      : result.items.map((THTextCompletionItem item) => item.label).toList();
}

/// [textWithCaret] after inserting its suggestion [label], with the caret
/// marked.
String _applied(
  String textWithCaret,
  String label, {
  THTextCompletionDialect dialect = THTextCompletionDialect.thData,
}) {
  final TextEditingValue value = _valueOf(textWithCaret);
  final THTextCompletionResult? result = THTextCompletionAux.complete(
    value: value,
    dialect: dialect,
    isExplicit: true,
  );

  expect(result, isNotNull);

  final THTextCompletionItem item = result!.items.firstWhere(
    (THTextCompletionItem item) => item.label == label,
  );
  final TextEditingValue applied = THTextCompletionAux.apply(
    value,
    result,
    item,
  );

  expect(applied.selection.isCollapsed, isTrue);

  return applied.text.replaceRange(
    applied.selection.baseOffset,
    applied.selection.baseOffset,
    _caret,
  );
}

const THTextCompletionDialect _config = THTextCompletionDialect.thConfig;

void main() {
  group('.th first words', () {
    test('outside any block', () {
      final List<String> labels = _labels('|', isExplicit: true);

      expect(
        labels,
        containsAll(<String>[
          'survey',
          'centreline',
          'input',
          'encoding',
          'equate',
        ]),
      );
      expect(labels, isNot(contains('data')));
      expect(labels, isNot(contains('endsurvey')));
      expect(_labels('su|'), contains('survey'));
    });

    test('only words that start with the typed text are offered', () {
      expect(_labels('put|'), isEmpty);
      expect(_labels('in|'), <String>['input']);
      expect(_labels('survey cave\n  centreline\n    units pass|'), isEmpty);
    });

    test('only the British spelling of centreline is offered', () {
      expect(_labels('|', isExplicit: true), isNot(contains('centerline')));
      expect(
        _labels('survey cave\n  |', isExplicit: true),
        isNot(contains('centerline')),
      );
      expect(_labels('cen|'), <String>['centreline']);
      expect(
        _labels('survey cave\n  centerline\n    |', isExplicit: true),
        isNot(contains('endcentreline')),
      );
    });

    test('inside survey', () {
      final List<String> labels = _labels('survey cave\n  |', isExplicit: true);

      expect(
        labels,
        containsAll(<String>[
          'survey',
          'centreline',
          'map',
          'scrap',
          'surface',
          'equate',
          'join',
          'input',
          'import',
          'endsurvey',
        ]),
      );
      expect(labels, isNot(contains('data')));
    });

    test('inside centreline', () {
      final List<String> labels = _labels(
        'survey cave\n  centreline\n    |',
        isExplicit: true,
      );

      expect(
        labels,
        containsAll(<String>[
          'data',
          'units',
          'calibrate',
          'date',
          'team',
          'explo-date',
          'explo-team',
          'station',
          'fix',
          'equate',
          'flags',
          'extend',
          'declination',
          'grade',
          'cs',
          'sd',
          'infer',
          'instrument',
          'mark',
          'station-names',
          'walls',
          'endcentreline',
        ]),
      );
      expect(labels, isNot(contains('survey')));
      expect(labels, isNot(contains('endsurvey')));
    });
  });

  group('.th arguments', () {
    test('data styles, then reading names', () {
      expect(
        _labels('data |', isExplicit: true),
        containsAll(<String>[
          'normal',
          'diving',
          'cartesian',
          'cylpolar',
          'dimensions',
          'nosurvey',
          'topofil',
        ]),
      );
      expect(_labels('data no|'), <String>['normal', 'nosurvey']);

      final List<String> readings = _labels(
        'data normal from to |',
        isExplicit: true,
      );

      expect(
        readings,
        containsAll(<String>['length', 'compass', 'bearing', 'clino']),
      );
      expect(readings, isNot(contains('normal')));
    });

    test('flags', () {
      expect(
        _labels('flags |', isExplicit: true),
        containsAll(<String>[
          'surface',
          'duplicate',
          'splay',
          'approximate',
          'not',
        ]),
      );
    });

    test('units take quantities and units', () {
      final List<String> labels = _labels('units |', isExplicit: true);

      expect(
        labels,
        containsAll(<String>['length', 'compass', 'meters', 'degrees']),
      );
    });

    test('an empty word opens nothing unless explicit', () {
      expect(_complete('data |'), isNull);
      expect(_complete('|'), isNull);
    });

    test('a free argument has no suggestions', () {
      expect(_complete('survey ca|'), isNull);
      expect(_complete('survey |', isExplicit: true), isNull);
    });
  });

  group('options', () {
    test('survey options', () {
      expect(
        _labels('survey cave -|'),
        containsAll(<String>[
          '-title',
          '-declination',
          '-person-rename',
          '-namespace',
          '-entrance',
        ]),
      );
    });

    test('centreline options', () {
      expect(
        _labels('survey cave\ncentreline -|'),
        containsAll(<String>['-id', '-author', '-copyright']),
      );
    });

    test('an option already on the line is left out', () {
      final List<String> labels = _labels('survey cave -title "Cave" -|');

      expect(labels, isNot(contains('-title')));
      expect(labels, contains('-declination'));
    });

    test('option values', () {
      expect(_labels('survey cave -namespace |', isExplicit: true), <String>[
        'off',
        'on',
      ]);
    });
  });

  group('thconfig', () {
    test('first words outside a block', () {
      expect(
        _labels('|', dialect: _config, isExplicit: true),
        containsAll(<String>[
          'source',
          'input',
          'layout',
          'export',
          'select',
          'unselect',
          'cs',
          'encoding',
          'language',
          'system',
          'text',
          'setup3d',
          'sketch-warp',
          'maps',
        ]),
      );
    });

    test('inside layout', () {
      final List<String> labels = _labels(
        'layout plan\n  |',
        dialect: _config,
        isExplicit: true,
      );

      expect(labels.first, 'endlayout');
      expect(
        labels,
        containsAll(<String>[
          'scale',
          'base-scale',
          'symbol-hide',
          'symbol-show',
          'color',
          'map-header',
          'legend',
          'grid',
          'north',
          'copy',
          'code',
        ]),
      );
      expect(labels, isNot(contains('export')));
      expect(_labels('layout plan\n  sca|', dialect: _config).first, 'scale');
    });

    test('export types, formats and projections', () {
      expect(
        _labels('export |', dialect: _config, isExplicit: true),
        containsAll(<String>[
          'model',
          'map',
          'atlas',
          'database',
          'continuation-list',
          'survey-list',
          'cave-list',
        ]),
      );

      final List<String> mapFormats = _labels(
        'export map -fmt |',
        dialect: _config,
        isExplicit: true,
      );

      expect(mapFormats, containsAll(<String>['pdf', 'svg', 'xvi']));
      expect(mapFormats, isNot(contains('loch')));

      final List<String> modelFormats = _labels(
        'export model -format |',
        dialect: _config,
        isExplicit: true,
      );

      expect(modelFormats, containsAll(<String>['loch', 'survex']));
      expect(modelFormats, isNot(contains('pdf')));
      expect(
        _labels('export map -proj |', dialect: _config, isExplicit: true),
        <String>['elevation', 'extended', 'none', 'plan'],
      );
    });

    test('a multi-line source block reads .th commands', () {
      final List<String> labels = _labels(
        'source\n  |',
        dialect: _config,
        isExplicit: true,
      );

      expect(labels.first, 'endsource');
      expect(labels, contains('survey'));
      expect(labels, isNot(contains('export')));
    });
  });

  group('end of blocks', () {
    test('the innermost block ends first', () {
      expect(
        _labels('survey cave\n  centreline\n  en|').first,
        'endcentreline',
      );
      expect(
        _labels('survey cave\n  centreline\n  endcentreline\n  en|').first,
        'endsurvey',
      );
      expect(
        _labels('survey cave\n  centerline\n  en|').first,
        'endcenterline',
      );
    });

    test('block keywords in comments and strings are not blocks', () {
      expect(
        _labels('# survey cave\n|', isExplicit: true),
        isNot(contains('endsurvey')),
      );
    });
  });

  group('no suggestions', () {
    test('in a comment', () {
      expect(_complete('# su|'), isNull);
      expect(_complete('data normal # fr|'), isNull);
    });

    test('in a quoted string', () {
      expect(_complete('survey cave -title "su|'), isNull);
      expect(_complete('survey cave -title [su|'), isNull);
    });

    test('with a selection', () {
      expect(
        THTextCompletionAux.complete(
          value: const TextEditingValue(
            text: 'su',
            selection: TextSelection(baseOffset: 0, extentOffset: 2),
          ),
          dialect: THTextCompletionDialect.thData,
          isExplicit: true,
        ),
        isNull,
      );
    });

    test('when the word is the only match and complete', () {
      expect(_complete('survey cave\nendsurvey|'), isNull);
      expect(_complete('survey cave\nendsurvey|', isExplicit: true), isNotNull);
    });
  });

  group('apply', () {
    test('replaces the word up to the caret', () {
      expect(_applied('  su|', 'survey'), '  survey |');
      expect(_applied('su|rvey x', 'survey'), 'survey |rvey x');
    });

    test('adds a space only when something follows', () {
      expect(
        _applied('survey cave\nendsu|', 'endsurvey'),
        'survey cave\nendsurvey|',
      );
      expect(_applied('survey cave -ti|', '-title'), 'survey cave -title |');
    });

    test('uses an existing space instead of adding one', () {
      expect(
        _applied('centreline\nda| normal', 'data'),
        'centreline\ndata |normal',
      );
    });

    test('inserts the canonical spelling', () {
      expect(_applied('SU|', 'survey'), 'survey |');
    });

    test('says whether the next word has suggestions', () {
      final THTextCompletionResult result = _complete('centreline\nda|')!;
      final THTextCompletionItem data = result.items.firstWhere(
        (THTextCompletionItem item) => item.label == 'data',
      );
      final THTextCompletionResult surveyResult = _complete('su|')!;
      final THTextCompletionItem survey = surveyResult.items.firstWhere(
        (THTextCompletionItem item) => item.label == 'survey',
      );

      expect(data.reopensCompletion, isTrue);
      expect(survey.reopensCompletion, isFalse);
    });

    test('the result covers the word', () {
      final THTextCompletionResult result = _complete('  centreline\n  da|')!;

      expect(result.replaceRange, const TextRange(start: 15, end: 17));
    });
  });

  group('matching', () {
    test('is case-insensitive', () {
      expect(_labels('SURV|'), contains('survey'));
    });

    test('contains matches are left out', () {
      /// Not `explo-date`, which only contains `dat`.
      final List<String> labels = _labels('centreline\n  dat|');

      expect(labels, <String>['data', 'date']);
    });

    test('a CRLF text keeps the CR out of the word', () {
      final THTextCompletionResult result = _complete(
        'survey cave\r\n  centreline\r\n    da|\r\n',
      )!;

      expect(result.items.first.label, 'data');
      expect(result.replaceRange.end - result.replaceRange.start, 2);
      expect(_labels('survey cave\r\n  en|').first, 'endsurvey');
    });

    test('a continued line keeps its command', () {
      expect(_labels('survey cave \\\n  -ti|'), contains('-title'));
    });
  });

  group('the vocabulary and the grammars', () {
    /// One statement, as the file parsers read each line.
    final THGrammar thGrammar = THGrammar();
    final Parser thParser = thGrammar.buildFrom(thGrammar.thDataStatement());
    final THConfigGrammar configGrammar = THConfigGrammar();
    final Parser configParser = configGrammar.buildFrom(
      configGrammar.thConfigStatement(),
    );

    String typeOf(Parser parser, String line) {
      final Result<dynamic> result = parser.parse(line);

      expect(result is Success, isTrue, reason: line);

      return (result.value as Map<String, dynamic>)['type'] as String;
    }

    test('.th block and statement keywords parse with their own rules', () {
      const Map<String, String> thLines = <String, String>{
        'survey cave': 'surveyStart',
        'endsurvey': 'surveyEnd',
        'centreline': 'centrelineStart',
        'centerline': 'centrelineStart',
        'endcentreline': 'centrelineEnd',
        'endcenterline': 'centrelineEnd',
        'map m1': 'mapStart',
        'endmap': 'mapEnd',
        'scrap s1': 'scrapStart',
        'endscrap': 'scrapEnd',
        'surface': 'surfaceStart',
        'endsurface': 'surfaceEnd',
        'equate 1 2': 'equate',
        'join a b': 'join',
        'import file.3d': 'import',
        'input file.th': 'input',
      };

      /// Read, but not offered: autocomplete offers only the British
      /// `centreline`.
      const Set<String> readOnlyKeywords = <String>{
        'centerline',
        'endcenterline',
      };

      for (final MapEntry<String, String> entry in thLines.entries) {
        final String keyword = entry.key.split(' ').first;

        if (!readOnlyKeywords.contains(keyword)) {
          expect(
            THTextCompletionVocabulary.allTHDataKeywords,
            contains(keyword),
            reason: keyword,
          );
        }
        expect(typeOf(thParser, entry.key), entry.value, reason: entry.key);
      }
    });

    test('every .th setting keyword of the grammar is offered', () {
      for (final String keyword
          in THTextCompletionVocabulary.allTHDataKeywords) {
        typeOf(thParser, '$keyword x');
      }

      const List<String> grammarSettings = <String>[
        'encoding',
        'cs',
        'declination',
        'grade',
        'revise',
        'require',
        'title',
        'author',
        'copyright',
        'date',
        'explo-date',
        'team',
        'explo-team',
        'units',
        'data',
        'flags',
        'station',
        'fix',
        'extend',
        'station-names',
      ];

      for (final String keyword in grammarSettings) {
        /// The grammar tries `station` first, so `station-names` lines parse
        /// as general commands, which give the same element.
        if (keyword != 'station-names') {
          expect(typeOf(thParser, '$keyword x'), 'setting', reason: keyword);
        }

        expect(
          THTextCompletionVocabulary.allTHDataKeywords,
          contains(keyword),
          reason: keyword,
        );
      }
    });

    test('thconfig keywords parse with their own rules', () {
      const Map<String, String> configLines = <String, String>{
        'source cave.th': 'source',
        'input other.thconfig': 'input',
        'export map': 'export',
        'select cave': 'select',
        'unselect cave': 'select',
      };

      /// `THConfigFileParser` finds `layout` blocks by their lines, not with
      /// the statement grammar.
      expect(THTextCompletionVocabulary.thConfigTopLevel, contains('layout'));

      for (final MapEntry<String, String> entry in configLines.entries) {
        expect(
          THTextCompletionVocabulary.thConfigTopLevel,
          contains(entry.key.split(' ').first),
          reason: entry.key,
        );
        expect(typeOf(configParser, entry.key), entry.value, reason: entry.key);
      }

      const List<String> grammarSettings = <String>[
        'cs',
        'encoding',
        'language',
        'system',
        'maps-offset',
        'maps',
        'scrap-sort',
        'sketch-warp',
        'sketch-colors',
        'log',
        'text',
        'setup3d',
        'lookup',
      ];

      for (final String keyword in grammarSettings) {
        expect(typeOf(configParser, '$keyword x'), 'setting', reason: keyword);
        expect(
          THTextCompletionVocabulary.thConfigTopLevel,
          contains(keyword),
          reason: keyword,
        );
      }
    });
  });

  test('completing in a large file stays fast', () {
    final StringBuffer buffer = StringBuffer('survey big\n  centreline\n');

    for (int index = 0; index < 20000; index++) {
      buffer.writeln('    $index ${index + 1} 5.20 120 -5 # shot $index');
    }

    buffer.write('    da');

    final String text = buffer.toString();
    final TextEditingValue value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final List<int> microseconds = <int>[];

    for (int run = 0; run < 7; run++) {
      final Stopwatch stopwatch = Stopwatch()..start();
      final THTextCompletionResult? result = THTextCompletionAux.complete(
        value: value,
        dialect: THTextCompletionDialect.thData,
      );

      stopwatch.stop();
      microseconds.add(stopwatch.elapsedMicroseconds);
      expect(result!.items.first.label, 'data');
    }

    microseconds.sort();

    /// A guard against a blow-up, such as a scan that grows with the square
    /// of the file: that would take seconds here. The design goal of staying
    /// below one frame is not checked, since `scripts/test_fast.sh` runs this
    /// while every other shard competes for the processor.
    const int maximumMedianMicroseconds = 500000;

    expect(
      microseconds[microseconds.length ~/ 2],
      lessThan(maximumMedianMicroseconds),
    );
  });

  group('the dialect of a project text editor', () {
    final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

    if (!isEnvironmentReady) {
      throw StateError('The test environment could not be initialized.');
    }

    final MPLocator mpLocator = MPLocator();

    Directory? tempDir;
    THTextEditorController? activeController;

    tearDown(() {
      activeController?.dispose();
      activeController = null;
      mpLocator.thProjectController.closeProject();

      final Directory? dir = tempDir;

      if ((dir != null) && dir.existsSync()) {
        dir.deleteSync(recursive: true);
      }

      tempDir = null;
    });

    for (final (String fileName, THTextCompletionDialect dialect)
        in <(String, THTextCompletionDialect)>[
          ('thconfig', THTextCompletionDialect.thConfig),
          ('cave.th', THTextCompletionDialect.thData),
        ]) {
      test('$fileName is ${dialect.name}', () async {
        tempDir = THProjectControllerTestAux.copyFixtureToTemp('missing-file');

        final String path = p.join(tempDir!.path, fileName);

        await mpLocator.thProjectController.openProject(
          p.join(tempDir!.path, 'thconfig'),
        );

        final THTextEditorController controller = THTextEditorController(
          projectController: mpLocator.thProjectController,
        );

        activeController = controller;

        await controller.loadFile(path);

        expect(controller.completionDialect, dialect);
      });
    }
  });
}
