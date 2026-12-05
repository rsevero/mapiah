// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

void main() {
  group('THProjectParser', () {
    late String fixtureRoot;

    setUp(() {
      fixtureRoot = p.join(
        Directory.current.path,
        'test',
        'auxiliary',
        'th_project',
      );
    });

    String fixturePath(String relativePath) {
      return p.join(fixtureRoot, relativePath);
    }

    String canonicalPath(String path) {
      return THProjectPathResolver.canonicalize(p.absolute(path));
    }

    List<T> nodesOfType<T extends THProjectNode>(THProjectFileNode root) {
      final List<T> result = <T>[];

      void visit(THProjectNode node) {
        for (final dynamic child in node.children) {
          if (child is T) {
            result.add(child);
          }
          if (child is THProjectNode) {
            visit(child);
          }
        }
      }

      visit(root);

      return result;
    }

    test('loads a single-file thconfig project', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('single-config/thconfig'),
      );

      expect(result.rootNode, isA<THConfigFileNode>());
      expect(result.rootNode.children, isEmpty);
      expect(result.projectErrors, isEmpty);
    });

    test('loads a root .th file when there is no thconfig', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('root-th/cave.th'),
      );

      expect(result.rootNode, isA<THDataFileNode>());
      expect(result.projectErrors, isEmpty);
    });

    test('loads a two-level config to data to th2 chain', () {
      final String thconfigPath = fixturePath('two-level/thconfig');
      final String dataPath = fixturePath('two-level/cave.th');
      final String th2Path = fixturePath('two-level/passage.th2');

      final THProjectLoadResult result = THProjectParser.loadProject(
        thconfigPath,
      );

      expect(result.rootNode, isA<THConfigFileNode>());
      expect(result.rootNode.children, hasLength(1));

      final THDataFileNode dataNode =
          result.rootNode.children.single as THDataFileNode;
      expect(dataNode.absolutePath, canonicalPath(dataPath));
      expect(dataNode.relativePathToProjectRoot, 'cave.th');

      final THSurveyNode surveyNode =
          dataNode.children.whereType<THSurveyNode>().single;
      final TH2FileNode th2Node =
          surveyNode.children.whereType<TH2FileNode>().single;
      expect(th2Node.absolutePath, canonicalPath(th2Path));
      expect(th2Node.isLoaded, isTrue);
      expect(result.projectErrors, isEmpty);
    });

    test('computes nested survey namespaces leaf-to-root', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('nested-surveys/cave.th'),
      );

      final List<THSurveyNode> surveyNodes =
          nodesOfType<THSurveyNode>(result.rootNode);

      expect(surveyNodes.map((THSurveyNode node) => node.fullNamespace), [
        'cave',
        'passage.cave',
        'room.passage.cave',
      ]);
    });

    test('loads multiple source files as siblings', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('multiple-sources/thconfig'),
      );

      expect(result.rootNode.children, hasLength(2));
      expect(
        result.rootNode.children.whereType<THDataFileNode>(),
        hasLength(2),
      );
    });

    test('creates a missing-file node and continues loading', () {
      final String thconfigPath = fixturePath('missing-file/thconfig');
      final THProjectLoadResult result = THProjectParser.loadProject(
        thconfigPath,
      );

      final THMissingFileNode missingNode = result.rootNode.children
          .whereType<THMissingFileNode>()
          .single;

      expect(missingNode.requestedPath, 'missing.th');
      expect(missingNode.lineNumber, 2);
      expect(missingNode.hasErrors, isFalse);

      final THProjectParseError missingError = result.projectErrors.singleWhere(
        (THProjectParseError error) =>
            error.severity == THProjectParseErrorSeverity.error,
      );
      expect(missingError.filePath, canonicalPath(thconfigPath));
      expect(missingError.lineNumber, 2);
      expect(result.rootNode.parseErrors, contains(missingError));

      expect(
        result.rootNode.children.whereType<THDataFileNode>(),
        hasLength(1),
      );
    });

    test(
      'reports a missing .th2 input on the file naming it, not on the .th2',
      () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_missing_th2_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String dataPath = p.join(tempDirectory.path, 'cave.th');
        final String th2Path = p.join(tempDirectory.path, 'present.th2');

        File(dataPath).writeAsStringSync(
          'survey cave\n'
          '  input "present.th2"\n'
          '  input "absent.th2"\n'
          'endsurvey\n',
        );
        File(th2Path).writeAsStringSync('encoding utf-8\n');

        final THProjectLoadResult result = THProjectParser.loadProject(
          dataPath,
        );

        expect(
          nodesOfType<TH2FileNode>(result.rootNode).map(
            (TH2FileNode node) => node.label,
          ),
          <String>['present.th2'],
        );

        final THMissingFileNode missingNode = nodesOfType<THMissingFileNode>(
          result.rootNode,
        ).single;
        expect(missingNode.requestedPath, 'absent.th2');
        expect(missingNode.hasErrors, isFalse);

        final THProjectParseError missingError = result.projectErrors
            .singleWhere(
              (THProjectParseError error) =>
                  error.kind == THProjectParseErrorKind.fileNotFound,
            );
        expect(missingError.filePath, canonicalPath(dataPath));
        expect(missingError.lineNumber, 3);
        expect(missingError.arguments, <String>['absent.th2']);
        expect(result.rootNode.parseErrors, contains(missingError));
      },
    );

    test('detects a circular include without infinite recursion', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('circular-include/a.th'),
      );

      final THDataFileNode aNode = result.rootNode as THDataFileNode;
      final THDataFileNode bNode = aNode.children.single as THDataFileNode;

      expect(bNode.children.single, same(aNode));
      expect(
        result.projectErrors.any(
          (THProjectParseError error) =>
              error.severity == THProjectParseErrorSeverity.warning,
        ),
        isTrue,
      );
    });

    test('detects a self-include', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('self-include/self.th'),
      );

      expect(result.rootNode.children.single, same(result.rootNode));
      expect(
        result.projectErrors.any(
          (THProjectParseError error) =>
              error.severity == THProjectParseErrorSeverity.warning,
        ),
        isTrue,
      );
    });

    test('applies default .th extension for extensionless inputs', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('default-extension/cave.th'),
      );

      final THSurveyNode surveyNode = result.rootNode.children
          .whereType<THSurveyNode>()
          .single;
      final List<THProjectFileNode> inputs = surveyNode.children
          .whereType<THProjectFileNode>()
          .toList();

      expect(inputs, hasLength(2));
      expect(inputs.first, isA<THDataFileNode>());
      expect(
        (inputs.first as THDataFileNode).absolutePath,
        canonicalPath(fixturePath('default-extension/passage.th')),
      );
      expect(inputs.last, isA<TH2FileNode>());
    });

    test('diagnoses import targets without creating tree nodes', () {
      final THProjectLoadResult result = THProjectParser.loadProject(
        fixturePath('import-missing/cave.th'),
      );

      expect(
        result.rootNode.children.whereType<THProjectFileNode>(),
        isEmpty,
      );
      expect(result.rootNode.hasErrors, isTrue);
      expect(
        result.projectErrors.any(
          (THProjectParseError error) => error.message.contains('Import file'),
        ),
        isTrue,
      );
    });

    test('builds forward and reverse dependency maps', () {
      final String thconfigPath = fixturePath('two-level/thconfig');
      final String dataPath = fixturePath('two-level/cave.th');
      final String th2Path = fixturePath('two-level/passage.th2');

      final THProjectLoadResult result = THProjectParser.loadProject(
        thconfigPath,
      );

      final String thconfigKey = canonicalPath(thconfigPath);
      final String dataKey = canonicalPath(dataPath);
      final String th2Key = canonicalPath(th2Path);

      expect(result.fileDependencies[thconfigKey], {dataKey});
      expect(result.reverseDependencies[dataKey], {thconfigKey});
      expect(result.fileDependencies[dataKey], contains(th2Key));
      expect(result.fileDependencies.containsKey(th2Key), isFalse);
    });

    test('reads a declared non-UTF-8 encoding', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_phase2_encoding_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String dataPath = p.join(tempDirectory.path, 'cave.th');
      final List<int> bytes = latin1.encode(
        'encoding ISO-8859-1\nsurvey café\nendsurvey\n',
      );
      File(dataPath).writeAsBytesSync(bytes);

      final THProjectLoadResult result = THProjectParser.loadProject(dataPath);

      final THDataFileNode dataNode = result.rootNode as THDataFileNode;
      expect(dataNode.dataFile.surveys.single.surveyId, 'café');
    });

    test('detects a config root whose filename ends in .thconfig', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_phase4_thconfig_extension_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(
        tempDirectory.path,
        'therion_uis_showcase.thconfig',
      );
      final String dataPath = p.join(tempDirectory.path, 'cave.th');

      File(configPath).writeAsStringSync(
        'encoding UTF-8\nsource cave.th\n',
      );
      File(dataPath).writeAsStringSync(
        'encoding UTF-8\nsurvey cave\nendsurvey\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      expect(result.rootNode, isA<THConfigFileNode>());
      expect(result.projectErrors, isEmpty);

      final THDataFileNode dataNode =
          result.rootNode.children.single as THDataFileNode;
      expect(dataNode.absolutePath, canonicalPath(dataPath));
    });

    test('loadProject can force an extensionless config root', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_phase4_force_config_parser_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'showcase');
      final String dataPath = p.join(tempDirectory.path, 'cave.th');

      File(configPath).writeAsStringSync(
        'encoding UTF-8\nsource cave.th\n',
      );
      File(dataPath).writeAsStringSync(
        'encoding UTF-8\nsurvey cave\nendsurvey\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
        expectedShape: THProjectShape.config,
      );

      expect(result.rootNode, isA<THConfigFileNode>());
      expect(result.projectErrors, isEmpty);

      final THDataFileNode dataNode =
          result.rootNode.children.single as THDataFileNode;
      expect(dataNode.absolutePath, canonicalPath(dataPath));
    });

    for (final String sourceLine in <String>['source', 'source # inline data']) {
      test('loads the contents of a multi-line "$sourceLine" block', () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_multi_line_source_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String configPath = p.join(tempDirectory.path, 'thconfig');
        final String dataPath = p.join(tempDirectory.path, 'cave.th');
        final String th2Path = p.join(tempDirectory.path, 'cave.th2');

        File(configPath).writeAsStringSync(
          'encoding utf-8\n'
          '$sourceLine\n'
          '  input cave.th\n'
          '  survey inline\n'
          '    input cave.th2\n'
          '  endsurvey\n'
          'endsource\n',
        );
        File(dataPath).writeAsStringSync('survey cave\nendsurvey\n');
        File(th2Path).writeAsStringSync('encoding utf-8\n');

        final THProjectLoadResult result = THProjectParser.loadProject(
          configPath,
        );

        expect(result.projectErrors, isEmpty);

        final THConfigFileNode configNode =
            result.rootNode as THConfigFileNode;
        expect(configNode.children, hasLength(2));

        final THDataFileNode dataNode =
            configNode.children[0] as THDataFileNode;
        expect(dataNode.absolutePath, canonicalPath(dataPath));
        expect(dataNode.lineNumber, 3);

        final THSurveyNode surveyNode =
            configNode.children[1] as THSurveyNode;
        expect(surveyNode.label, 'inline');
        expect(surveyNode.sourceFilePath, canonicalPath(configPath));
        expect(surveyNode.lineNumber, 4);

        final TH2FileNode th2Node = surveyNode.children.single as TH2FileNode;
        expect(th2Node.absolutePath, canonicalPath(th2Path));
        expect(th2Node.lineNumber, 5);
      });
    }

    test(
      'reports a parse error in a multi-line source block on the configuration file',
      () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_multi_line_source_error_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String configPath = p.join(tempDirectory.path, 'thconfig');
        final String dataPath = p.join(tempDirectory.path, 'cave.th');

        File(configPath).writeAsStringSync(
          'encoding utf-8\n'
          'source\n'
          '  input cave.th\n'
          '  "unclosed\n'
          'endsource\n',
        );
        File(dataPath).writeAsStringSync('survey cave\nendsurvey\n');

        final THProjectLoadResult result = THProjectParser.loadProject(
          configPath,
        );

        final THConfigFileNode configNode =
            result.rootNode as THConfigFileNode;
        expect(configNode.parseErrors, hasLength(1));

        final THProjectParseError error = configNode.parseErrors.single;
        expect(error.severity, THProjectParseErrorSeverity.error);
        expect(error.kind, THProjectParseErrorKind.syntaxError);
        expect(error.arguments.first, '4');
        expect(error.filePath, canonicalPath(configPath));
        expect(error.lineNumber, 4);
        expect(result.projectErrors, <THProjectParseError>[error]);

        // The rest of the block still loads.
        final THDataFileNode dataNode =
            configNode.children.single as THDataFileNode;
        expect(dataNode.absolutePath, canonicalPath(dataPath));
        expect(dataNode.parseErrors, isEmpty);
      },
    );

    test('loads inputs and sources followed by trailing whitespace', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_trailing_whitespace_input_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'thconfig');
      final String planPath = p.join(tempDirectory.path, 'plan.th');
      final String dataPath = p.join(tempDirectory.path, 't1.th');
      final String th2Path = p.join(tempDirectory.path, 't1.th2');

      File(configPath).writeAsStringSync(
        'encoding utf-8\r\nsource plan.th   \r\n',
      );
      File(planPath).writeAsStringSync(
        'encoding utf-8\r\n'
        'survey cave\r\n'
        '   input t1.th    \r\n'
        '   input t1.th2   \r\n'
        'endsurvey   \r\n',
      );
      File(dataPath).writeAsStringSync('survey t1\nendsurvey\n');
      File(th2Path).writeAsStringSync('encoding utf-8\n');

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      expect(result.projectErrors, isEmpty);

      final THDataFileNode planNode =
          result.rootNode.children.single as THDataFileNode;
      expect(planNode.absolutePath, canonicalPath(planPath));

      final THSurveyNode surveyNode =
          planNode.children.single as THSurveyNode;
      expect(surveyNode.children, hasLength(2));
      expect(surveyNode.children[0], isA<THDataFileNode>());
      expect(
        (surveyNode.children[0] as THDataFileNode).absolutePath,
        canonicalPath(dataPath),
      );
      expect(surveyNode.children[1], isA<TH2FileNode>());
      expect(
        (surveyNode.children[1] as TH2FileNode).absolutePath,
        canonicalPath(th2Path),
      );
    });

    // Therion expects exactly one file name after `input` (thinput.cxx) and
    // `import` (thimport::get_cmd_nargs, then options), and at most one
    // after `source` (thconfig.cxx; none opens a block).
    test(
      'warns about input, source and import lines without one file name',
      () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_wrong_argument_count_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String configPath = p.join(tempDirectory.path, 'thconfig');
        final String dataPath = p.join(tempDirectory.path, 'data.th');

        File(configPath).writeAsStringSync(
          'source data.th\n'
          'source a b\n'
          'source "a"b\n'
          'input\n'
          'input a b # comment\n'
          'source\n'
          '  input c d\n'
          'endsource\n',
        );
        File(dataPath).writeAsStringSync(
          'survey s\n'
          '  input\n'
          '  input a b\n'
          '  input "a b"\n'
          '  import\n'
          '  import plan.th2 extra -surveys use\n'
          '  import plan.th2 -surveys use\n'
          'endsurvey\n',
        );

        final THProjectLoadResult result = THProjectParser.loadProject(
          configPath,
        );

        final List<THProjectParseError> warnings = result.projectErrors
            .where(
              (THProjectParseError error) =>
                  error.kind == THProjectParseErrorKind.wrongArgumentCount,
            )
            .toList();

        expect(
          warnings.map(
            (THProjectParseError error) =>
                '${p.basename(error.filePath)}:${error.lineNumber}:'
                '${error.arguments.single}',
          ),
          unorderedEquals(<String>[
            'thconfig:2:source',
            'thconfig:3:source',
            'thconfig:4:input',
            'thconfig:5:input',
            'thconfig:7:input',
            'data.th:2:input',
            'data.th:3:input',
            'data.th:5:import',
            'data.th:6:import',
          ]),
        );
        expect(
          warnings.every(
            (THProjectParseError error) =>
                (error.severity == THProjectParseErrorSeverity.warning) &&
                error.message.contains('one file name'),
          ),
          isTrue,
        );
      },
    );

    // Therion requires an id after `survey`, `map` and `scrap`
    // (get_cmd_nargs), and at least two stations or items after `equate`
    // and `join`.
    test('warns about survey, map, scrap, equate and join lines missing '
        'arguments', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_missing_arguments_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'thconfig');
      final String dataPath = p.join(tempDirectory.path, 'data.th');

      File(configPath).writeAsStringSync('source data.th\n');
      File(dataPath).writeAsStringSync(
        'survey\n'
        'endsurvey\n'
        'survey s\n'
        '  equate\n'
        '  equate 1\n'
        '  equate 1 2\n'
        '  join\n'
        '  join l1\n'
        '  join l1 l2\n'
        '  map\n'
        '  endmap\n'
        '  scrap\n'
        '  endscrap\n'
        'endsurvey\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      final List<THProjectParseError> warnings = result.projectErrors
          .where(
            (THProjectParseError error) =>
                error.kind == THProjectParseErrorKind.missingArguments,
          )
          .toList();

      expect(
        warnings.map(
          (THProjectParseError error) =>
              '${error.lineNumber}:${error.arguments.join(',')}',
        ),
        unorderedEquals(<String>[
          '1:survey,1',
          '4:equate,2',
          '5:equate,2',
          '7:join,2',
          '8:join,2',
          '10:map,1',
          '12:scrap,1',
        ]),
      );
      expect(
        warnings.every(
          (THProjectParseError error) =>
              (error.severity == THProjectParseErrorSeverity.warning) &&
              (p.basename(error.filePath) == 'data.th') &&
              error.message.contains('at least'),
        ),
        isTrue,
      );
    });

    // Therion passes a word after a data command's positional arguments that
    // isn't an option to the command as one more argument
    // (thdatareader.cxx), which `survey`, `map`, `scrap`, `surface` and
    // `centreline` reject as an unknown option.
    test('warns about survey, map, scrap, surface and centreline lines with '
        'extra arguments', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_extra_arguments_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'thconfig');
      final String dataPath = p.join(tempDirectory.path, 'data.th');

      File(configPath).writeAsStringSync('source data.th\n');
      File(dataPath).writeAsStringSync(
        'survey s extra -title "A b"\n'
        '  map m1 -projection plan\n'
        '    s1\n'
        '  endmap\n'
        '  map m2 extra\n'
        '    s1\n'
        '  endmap\n'
        '  scrap s1 \\\n'
        '    extra # comment\n'
        '  endscrap\n'
        '  scrap s2 -projection plan\n'
        '  endscrap\n'
        '  surface extra\n'
        '  endsurface\n'
        '  centreline\n'
        '  endcentreline\n'
        '  centreline extra\n'
        '  endcentreline\n'
        'endsurvey\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      final List<THProjectParseError> warnings = result.projectErrors
          .where(
            (THProjectParseError error) =>
                error.kind == THProjectParseErrorKind.extraArguments,
          )
          .toList();

      expect(
        warnings.map(
          (THProjectParseError error) =>
              '${error.lineNumber}:${error.arguments.join(',')}',
        ),
        unorderedEquals(<String>[
          '1:survey,extra',
          '5:map,extra',
          '8:scrap,extra',
          '13:surface,extra',
          '17:centreline,extra',
        ]),
      );
      expect(
        warnings.every(
          (THProjectParseError error) =>
              (error.severity == THProjectParseErrorSeverity.warning) &&
              (p.basename(error.filePath) == 'data.th') &&
              error.message.contains('unknown option'),
        ),
        isTrue,
      );
    });

    // `endsurvey` takes an optional id (thendsurvey::set); Therion rejects
    // a further word as an unknown option. Mapiah keeps such a line as an
    // unknown command, so the survey stays open.
    test('warns about an endsurvey line with more than an id', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_endsurvey_extra_arguments_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'thconfig');
      final String dataPath = p.join(tempDirectory.path, 'data.th');

      File(configPath).writeAsStringSync('source data.th\n');
      File(dataPath).writeAsStringSync(
        'survey a\n'
        'endsurvey a\n'
        'survey b\n'
        'endsurvey\n'
        'survey c\n'
        'endsurvey c extra # comment\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      final List<THProjectParseError> warnings = result.projectErrors
          .where(
            (THProjectParseError error) =>
                error.kind == THProjectParseErrorKind.extraArguments,
          )
          .toList();

      expect(
        warnings.map(
          (THProjectParseError error) =>
              '${p.basename(error.filePath)}:${error.lineNumber}:'
              '${error.arguments.join(',')}',
        ),
        <String>['data.th:6:endsurvey,extra'],
      );
    });

    // Therion's thinput::open_file puts the directory part of the including
    // file's name, as Therion knows it, in front of every input path,
    // absolute ones too. The configuration file is given by name, and a
    // source file by its path as written, so an absolute input works only in
    // files whose name has no directory part, all the way from the root.
    test('resolves absolute input paths as Therion does', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_absolute_input_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String root = tempDirectory.path;
      final String absoluteData = p.join(root, 'abs', 'a.th');
      final String absoluteConfig = p.join(root, 'abs', 'other.thconfig');

      Directory(p.join(root, 'abs')).createSync();
      Directory(p.join(root, 'sub')).createSync();
      Directory(p.join(root, 'dir')).createSync();
      File(absoluteData).writeAsStringSync('');
      File(absoluteConfig).writeAsStringSync('');
      File(p.join(root, 'thconfig')).writeAsStringSync(
        'input $absoluteConfig\n'
        'source data.th\n'
        'source sub/other.th\n',
      );
      File(p.join(root, 'data.th')).writeAsStringSync(
        'input $absoluteData\n'
        'input inc.th\n'
        'input dir/inc2.th\n',
      );
      File(p.join(root, 'inc.th')).writeAsStringSync('input $absoluteData\n');
      File(
        p.join(root, 'dir', 'inc2.th'),
      ).writeAsStringSync('input $absoluteData\n');
      File(
        p.join(root, 'sub', 'other.th'),
      ).writeAsStringSync('input $absoluteData\n');

      final THProjectLoadResult result = THProjectParser.loadProject(
        p.join(root, 'thconfig'),
      );

      expect(
        result.projectErrors
            .where(
              (THProjectParseError error) =>
                  error.kind == THProjectParseErrorKind.fileNotFound,
            )
            .map(
              (THProjectParseError error) =>
                  '${p.relative(error.filePath, from: root)}:'
                  '${error.lineNumber}',
            ),
        unorderedEquals(<String>[
          '${p.join('dir', 'inc2.th')}:1',
          '${p.join('sub', 'other.th')}:1',
        ]),
      );
    });

    // Therion matches command words with thmatch_token, which is
    // case-sensitive; Mapiah reads them in any case.
    test('warns about command words not in lowercase', () async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_command_case_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));

      final String configPath = p.join(tempDirectory.path, 'thconfig');
      final String dataPath = p.join(tempDirectory.path, 'data.th');

      File(configPath).writeAsStringSync(
        'SOURCE data.th\n'
        'source\n'
        '  Survey inline\n'
        '  endsurvey\n'
        'endsource\n'
        'layout l\n'
        '  Maps on\n'
        'ENDLAYOUT\n'
        '# INPUT x\n'
        'Unknown x\n',
      );
      File(dataPath).writeAsStringSync(
        'survey s\n'
        '  Map m\n'
        '    Scrap_1\n'
        '  EndMap\n'
        '  comment\n'
        '    INPUT x\n'
        '  endcomment\n'
        '  Centre\\\n'
        'line\n'
        '  endcentreline\n'
        'endsurvey\n',
      );

      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
      );

      final List<THProjectParseError> warnings = result.projectErrors
          .where(
            (THProjectParseError error) =>
                error.kind == THProjectParseErrorKind.commandCase,
          )
          .toList();

      expect(
        warnings.map(
          (THProjectParseError error) =>
              '${p.basename(error.filePath)}:${error.lineNumber}:'
              '${error.arguments.join(',')}',
        ),
        unorderedEquals(<String>[
          'thconfig:1:SOURCE,source',
          'thconfig:3:Survey,survey',
          'thconfig:8:ENDLAYOUT,endlayout',
          'data.th:2:Map,map',
          'data.th:4:EndMap,endmap',
          'data.th:8:Centreline,centreline',
        ]),
      );
      expect(
        warnings.every(
          (THProjectParseError error) =>
              (error.severity == THProjectParseErrorSeverity.warning) &&
              error.message.contains('lowercase'),
        ),
        isTrue,
      );
    });

    // Therion's thinput::read_line strips trailing bytes below 33 compared
    // as signed char, so where char is signed (x86-64 Linux, Windows, macOS)
    // it drops any non-ASCII character ending a line, and where it isn't
    // (ARM Linux) it keeps it. A path ending the line with one opens a
    // different file depending on the platform.
    test(
      'warns about a path ending its line in a non-ASCII character',
      () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_path_trailing_non_ascii_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String configPath = p.join(tempDirectory.path, 'thconfig');
        final String dataPath = p.join(tempDirectory.path, 'data.th');

        File(configPath).writeAsStringSync(
          'source cave \n'
          'source "quoted "\n'
          'source cavá # comment\n'
          'input other.thconfigá\n'
          'source data.th\n',
        );
        File(dataPath).writeAsStringSync(
          'survey s\n'
          '  input passá\n'
          '  import plans/planá\n'
          '  import planá.th2\n'
          '  import plan.th2 -title á\n'
          'endsurvey\n',
        );

        final THProjectLoadResult result = THProjectParser.loadProject(
          configPath,
        );

        final List<THProjectParseError> warnings = result.projectErrors
            .where(
              (THProjectParseError error) =>
                  error.severity == THProjectParseErrorSeverity.warning,
            )
            .toList();

        expect(
          warnings.map(
            (THProjectParseError error) =>
                '${p.basename(error.filePath)}:${error.lineNumber}',
          ),
          unorderedEquals(<String>[
            'thconfig:1',
            'thconfig:4',
            'data.th:2',
            'data.th:3',
          ]),
        );
        expect(
          warnings.every(
            (THProjectParseError error) =>
                (error.kind == THProjectParseErrorKind.pathEndsInNonAscii) &&
                error.message.contains('quote'),
          ),
          isTrue,
        );
        expect(
          result.projectErrors
              .where(
                (THProjectParseError error) =>
                    error.kind == THProjectParseErrorKind.fileNotFound,
              )
              .map((THProjectParseError error) => error.arguments.single),
          contains('other.thconfigá'),
        );
      },
    );

    test(
      'loads a file with invalid UTF-8 bytes, keeping them, with a warning',
      () async {
        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_invalid_utf8_',
        );
        addTearDown(() => tempDirectory.delete(recursive: true));

        final String configPath = p.join(tempDirectory.path, 'thconfig');
        final String dataPath = p.join(tempDirectory.path, 'cave.th');
        final String th2Path = p.join(tempDirectory.path, 'cave.th2');

        File(configPath).writeAsStringSync('source cave.th\n');
        // No encoding line (so UTF-8), but a cp1251 comment: 0xCF 0xE5 is
        // not valid UTF-8.
        File(dataPath).writeAsBytesSync(<int>[
          ...ascii.encode('survey cave\n# '),
          0xCF,
          0xE5,
          ...ascii.encode('\ninput cave.th2\nendsurvey\n'),
        ]);
        File(th2Path).writeAsStringSync('encoding utf-8\n');

        final THProjectLoadResult result = THProjectParser.loadProject(
          configPath,
        );

        final THDataFileNode dataNode =
            result.rootNode.children.single as THDataFileNode;
        expect(dataNode.parseErrors, hasLength(1));
        expect(
          dataNode.parseErrors.single.severity,
          THProjectParseErrorSeverity.warning,
        );
        expect(result.projectErrors, hasLength(1));

        final THSurveyNode surveyNode =
            dataNode.children.single as THSurveyNode;
        expect(surveyNode.children.single, isA<TH2FileNode>());
        expect(
          THProjectParser.readFileContent(dataPath).content,
          contains('\uF7CF\uF7E5'),
        );
      },
    );
  });
}
