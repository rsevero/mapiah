// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:mapiah/src/elements/th_config/th_config_comment.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/elements/th_data/th_data_comment.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_input.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_rewrite_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// [path] as the project controller would canonicalize it: unchanged on
/// Linux and macOS, with the current drive and '\' separators on Windows,
/// where a path without a drive isn't a whole one.
String _canonical(String path) =>
    THProjectPathResolver.canonicalize(p.absolute(path));

/// A move in a project whose files all exist. The file rewritten is taken
/// for the root one, so its `source` lines start from its own folder. Therion
/// knows [namesWithDirectory] by a name with a folder, before the move, and
/// [newNamesWithDirectory] after it.
THDirectiveMove _move({
  required String oldPath,
  required String newPath,
  required String oldRootPath,
  required String newRootPath,
  List<String> namesWithDirectory = const <String>[],
  List<String> newNamesWithDirectory = const <String>[],
}) {
  THIncludePathResolver resolver(String rootPath, List<String> names) =>
      THIncludePathResolver(
        projectRootDirectory: p.dirname(rootPath),
        fileExists: (String path) => true,
        namesWithDirectory: names,
      );

  return THDirectiveMove(
    oldPath: oldPath,
    newPath: newPath,
    newRootPath: newRootPath,
    oldResolver: resolver(oldRootPath, namesWithDirectory),
    newResolver: resolver(newRootPath, newNamesWithDirectory),
  );
}

/// The lines of a file that moves.
int _rewriteOwnOutgoingConfigDirectives({
  required THConfigFile configFile,
  required String oldAbsolutePath,
  required String newAbsolutePath,
}) => THDirectiveRewriteAux.rewriteConfigDirectives(
  configFile: configFile,
  canonicalPath: _canonical(oldAbsolutePath),
  move: _move(
    oldPath: _canonical(oldAbsolutePath),
    newPath: _canonical(newAbsolutePath),
    oldRootPath: _canonical(oldAbsolutePath),
    newRootPath: _canonical(newAbsolutePath),
  ),
);

int _rewriteOwnOutgoingDataDirectives({
  required THDataFile dataFile,
  required String oldAbsolutePath,
  required String newAbsolutePath,
}) => THDirectiveRewriteAux.rewriteDataDirectives(
  dataFile: dataFile,
  canonicalPath: _canonical(oldAbsolutePath),
  move: _move(
    oldPath: _canonical(oldAbsolutePath),
    newPath: _canonical(newAbsolutePath),
    oldRootPath: _canonical(oldAbsolutePath),
    newRootPath: _canonical(newAbsolutePath),
  ),
);

/// The lines that read a file that moves.
int _rewriteIncomingConfigDirectives({
  required THConfigFile dependentConfigFile,
  required String dependentAbsolutePath,
  required String oldTargetCanonicalPath,
  required String newTargetCanonicalPath,
}) => THDirectiveRewriteAux.rewriteConfigDirectives(
  configFile: dependentConfigFile,
  canonicalPath: _canonical(dependentAbsolutePath),
  move: _move(
    oldPath: oldTargetCanonicalPath,
    newPath: newTargetCanonicalPath,
    oldRootPath: _canonical(dependentAbsolutePath),
    newRootPath: _canonical(dependentAbsolutePath),
  ),
);

int _rewriteIncomingDataDirectives({
  required THDataFile dependentDataFile,
  required String dependentAbsolutePath,
  required String oldTargetCanonicalPath,
  required String newTargetCanonicalPath,
}) => THDirectiveRewriteAux.rewriteDataDirectives(
  dataFile: dependentDataFile,
  canonicalPath: _canonical(dependentAbsolutePath),
  move: _move(
    oldPath: oldTargetCanonicalPath,
    newPath: newTargetCanonicalPath,
    oldRootPath: _canonical(dependentAbsolutePath),
    newRootPath: _canonical(dependentAbsolutePath),
  ),
);

/// Rewrites [dataFile], a .th file at `/project/sub.th` that moves to
/// `/project/other/sub.th`, where its name has a folder. It had one before too
/// when [hadDirectory].
int _rewriteMovedIncludedData({
  required THDataFile dataFile,
  required bool hadDirectory,
}) {
  final String from = _canonical('/project/sub.th');
  final String to = _canonical('/project/other/sub.th');
  final String root = _canonical('/project/thconfig');

  return THDirectiveRewriteAux.rewriteDataDirectives(
    dataFile: dataFile,
    canonicalPath: from,
    move: _move(
      oldPath: from,
      newPath: to,
      oldRootPath: root,
      newRootPath: root,
      namesWithDirectory: <String>[if (hadDirectory) from],
      newNamesWithDirectory: <String>[to],
    ),
  );
}

void main() {
  group('THDirectiveRewriteAux own-outgoing (config)', () {
    test('rewrites a relative source/input when the file moves directory', () {
      final THConfigFile configFile = THConfigFile(
        lineEnding: '\n',
        elements: [
          THConfigComment(
            commentText: '# a project',
            originalLine: '# a project',
          ),
          THConfigSource(
            filePath: 'mammoth.th',
            originalLine: 'source mammoth.th',
          ),
          THConfigInput(
            filePath: 'shared.thconfig',
            originalLine: 'input shared.thconfig',
          ),
        ],
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/cave.thconfig',
        newAbsolutePath: '/project/moved/cave.thconfig',
      );

      expect(count, 2);
      expect(
        (configFile.elements[1] as THConfigSource).filePath,
        '../mammoth.th',
      );
      expect(
        (configFile.elements[2] as THConfigInput).filePath,
        '../shared.thconfig',
      );
      // Untouched elements keep their originalLine (byte-for-byte round trip).
      expect(configFile.elements[0].originalLine, '# a project');
      expect(configFile.elements[0].isModified, isFalse);
    });

    test('leaves absolute directive paths untouched', () {
      final THConfigFile configFile = THConfigFile(
        lineEnding: '\n',
        elements: [
          THConfigSource(
            filePath: '/elsewhere/mammoth.th',
            originalLine: 'source /elsewhere/mammoth.th',
          ),
        ],
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/cave.thconfig',
        newAbsolutePath: '/project/moved/cave.thconfig',
      );

      expect(count, 0);
      expect(configFile.elements[0].isModified, isFalse);
      expect(
        (configFile.elements[0] as THConfigSource).filePath,
        '/elsewhere/mammoth.th',
      );
    });

    test('leaves an absolute path in a multi-line source block untouched', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        'source\n'
        '  input /elsewhere/mammoth.th\n'
        'endsource\n',
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/cave.thconfig',
        newAbsolutePath: '/project/moved/cave.thconfig',
      );

      expect(count, 0);
      expect(configFile.elements[0].isModified, isFalse);
      expect(
        THConfigFileWriter().serialize(configFile),
        'source\n'
        '  input /elsewhere/mammoth.th\n'
        'endsource\n',
      );
    });

    test('reserializes with only the rewritten line changed', () {
      final THConfigFile configFile = THConfigFile(
        lineEnding: '\n',
        elements: [
          THConfigComment(commentText: '# header', originalLine: '# header'),
          THConfigSource(
            filePath: 'mammoth.th',
            originalLine: 'source mammoth.th',
          ),
          THConfigComment(commentText: '', originalLine: '', isEmptyLine: true),
          THConfigInput(
            filePath: 'shared.thconfig',
            originalLine: 'input shared.thconfig',
          ),
        ],
      );

      _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/cave.thconfig',
        newAbsolutePath: '/project/moved/cave.thconfig',
      );

      final String serialized = THConfigFileWriter().serialize(configFile);
      expect(
        serialized,
        '# header\nsource ../mammoth.th\n\ninput ../shared.thconfig',
      );
    });
  });

  group('THDirectiveRewriteAux multi-line source blocks', () {
    test('rewrites the relative paths in a block when the file moves', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        '# header\n'
        'source # inline data\n'
        '  input cave.th # main cave\n'
        '  survey deep\n'
        '    input "deep/one.th"\n'
        '    input \\\n'
        '      deep/two.th\n'
        '  endsurvey\n'
        '  import plan.th2 -surveys use\n'
        '  input /elsewhere/fixed.th\n'
        'endsource\n'
        'input other.thconfig\n',
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/thconfig',
        newAbsolutePath: '/project/sub/thconfig',
      );

      expect(count, 5);

      final THConfigSource block = configFile.elements[1] as THConfigSource;

      expect(block.isMultiLine, isTrue);
      expect(block.isModified, isFalse);
      expect(block.inlineCommands, <String>[
        '  input ../cave.th # main cave',
        '  survey deep',
        '    input ../deep/one.th',
        '    input \\',
        '      ../deep/two.th',
        '  endsurvey',
        '  import ../plan.th2 -surveys use',
        '  input /elsewhere/fixed.th',
      ]);
      expect(
        THConfigFileWriter().serialize(configFile),
        '# header\n'
        'source # inline data\n'
        '  input ../cave.th # main cave\n'
        '  survey deep\n'
        '    input ../deep/one.th\n'
        '    input \\\n'
        '      ../deep/two.th\n'
        '  endsurvey\n'
        '  import ../plan.th2 -surveys use\n'
        '  input /elsewhere/fixed.th\n'
        'endsource\n'
        'input ../other.thconfig\n',
      );
    });

    test('rewrites a block path that points at a moved file', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        'source\r\n'
        '\tinput cave.th\r\n'
        '\tinput other.th\r\n'
        'endsource\r\n',
      );

      final int count = _rewriteIncomingConfigDirectives(
        dependentConfigFile: configFile,
        dependentAbsolutePath: '/project/thconfig',
        oldTargetCanonicalPath: _canonical('/project/cave.th'),
        newTargetCanonicalPath: _canonical('/project/new folder/cave.th'),
      );

      expect(count, 1);
      expect(configFile.elements[0].isModified, isFalse);
      expect(
        THConfigFileWriter().serialize(configFile),
        'source\r\n'
        '\tinput "./new folder/cave.th"\r\n'
        '\tinput other.th\r\n'
        'endsource\r\n',
      );
    });

    test('rewrites a block without endsource', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        'source\n'
        'input cave.th',
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/thconfig',
        newAbsolutePath: '/project/sub/thconfig',
      );

      expect(count, 1);
      expect(
        THConfigFileWriter().serialize(configFile),
        'source\n'
        'input ../cave.th',
      );
    });

    test('rewrites a block built without an original line', () {
      final THConfigFile configFile = THConfigFile(
        lineEnding: '\n',
        elements: [
          THConfigSource(
            isMultiLine: true,
            inlineCommands: <String>['  input cave.th'],
          ),
        ],
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/thconfig',
        newAbsolutePath: '/project/sub/thconfig',
      );

      expect(count, 1);
      expect(
        THConfigFileWriter().serialize(configFile),
        'source\n'
        '  input ../cave.th\n'
        'endsource',
      );
    });
  });

  group('THDirectiveRewriteAux incoming (config)', () {
    test(
      'rewrites every directive referencing the moved target, ignores others',
      () {
        final THConfigFile dependentConfigFile = THConfigFile(
          lineEnding: '\n',
          elements: [
            THConfigInput(
              filePath: 'cave.thconfig',
              originalLine: 'input cave.thconfig',
            ),
            THConfigInput(
              filePath: 'unrelated.thconfig',
              originalLine: 'input unrelated.thconfig',
            ),
            // A second directive reaching the same target via a different spelling.
            THConfigInput(
              filePath: './cave.thconfig',
              originalLine: 'input ./cave.thconfig',
            ),
          ],
        );

        final int count = _rewriteIncomingConfigDirectives(
          dependentConfigFile: dependentConfigFile,
          dependentAbsolutePath: '/project/root.thconfig',
          oldTargetCanonicalPath: _canonical('/project/cave.thconfig'),
          newTargetCanonicalPath: _canonical('/project/moved/cave.thconfig'),
        );

        expect(count, 2);
        expect(
          (dependentConfigFile.elements[0] as THConfigInput).filePath,
          './moved/cave.thconfig',
        );
        expect(
          (dependentConfigFile.elements[1] as THConfigInput).filePath,
          'unrelated.thconfig',
        );
        expect(dependentConfigFile.elements[1].isModified, isFalse);
        expect(
          (dependentConfigFile.elements[2] as THConfigInput).filePath,
          './moved/cave.thconfig',
        );
      },
    );

    test('writes ./ before a file name only where there was one, or a '
        'folder', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        'input cave.thconfig\n'
        'input "cave.thconfig"\n'
        'input ./cave.thconfig\n'
        'input sub/../cave.thconfig\n'
        'source\n'
        '  input cave.thconfig\n'
        '  input ./cave.thconfig\n'
        'endsource\n',
      );

      final int count = _rewriteIncomingConfigDirectives(
        dependentConfigFile: configFile,
        dependentAbsolutePath: '/project/root.thconfig',
        oldTargetCanonicalPath: _canonical('/project/cave.thconfig'),
        newTargetCanonicalPath: _canonical('/project/new.thconfig'),
      );

      expect(count, 6);
      expect(
        THConfigFileWriter().serialize(configFile),
        'input new.thconfig\n'
        'input new.thconfig\n'
        'input ./new.thconfig\n'
        'input ./new.thconfig\n'
        'source\n'
        '  input new.thconfig\n'
        '  input ./new.thconfig\n'
        'endsource\n',
      );
    });

    test('keeps an absolute reference to the moved target absolute', () {
      final THConfigFile dependentConfigFile = THConfigFile(
        lineEnding: '\n',
        elements: [
          THConfigInput(
            filePath: '/project/cave.thconfig',
            originalLine: 'input /project/cave.thconfig',
          ),
        ],
      );

      _rewriteIncomingConfigDirectives(
        dependentConfigFile: dependentConfigFile,
        dependentAbsolutePath: '/project/root.thconfig',
        oldTargetCanonicalPath: _canonical('/project/cave.thconfig'),
        newTargetCanonicalPath: _canonical('/project/moved/cave.thconfig'),
      );

      // Written with '/' on every platform: Therion finds the directory of
      // an included file, against which its own relative paths resolve,
      // only up to the last '/'.
      final String newPath = MPDirectoryAux.forwardSlashPath(
        _canonical('/project/moved/cave.thconfig'),
      );

      expect(newPath, endsWith('/project/moved/cave.thconfig'));
      expect(
        (dependentConfigFile.elements[0] as THConfigInput).filePath,
        newPath,
      );
      expect(
        THConfigFileWriter().serialize(dependentConfigFile),
        'input $newPath',
      );
    });
  });

  group('THDirectiveRewriteAux own-outgoing (data)', () {
    test(
      'rewrites a relative input/import, including inside a nested survey',
      () {
        final THDataFile dataFile = THDataFile(
          lineEnding: '\n',
          elements: [
            THDataInput(rawPath: 'extra.th', originalLine: 'input extra.th'),
            THSurvey(
              surveyId: 'cave',
              originalLine: 'survey cave',
              endLine: 'endsurvey',
              children: [
                THImport(
                  filePath: 'scraps/plan.th2',
                  originalLine: 'import scraps/plan.th2',
                ),
              ],
            ),
          ],
        );

        final int count = _rewriteOwnOutgoingDataDirectives(
          dataFile: dataFile,
          oldAbsolutePath: '/project/cave.th',
          newAbsolutePath: '/project/moved/cave.th',
        );

        expect(count, 2);
        expect((dataFile.elements[0] as THDataInput).rawPath, '../extra.th');

        final THSurvey survey = dataFile.elements[1] as THSurvey;
        expect((survey.children[0] as THImport).filePath, '../scraps/plan.th2');
      },
    );
  });

  group('THDirectiveRewriteAux absolute paths of a file whose name has a '
      'folder after the move', () {
    /// An absolute path on every platform, as Therion files write it.
    String absolute(String path) =>
        MPDirectoryAux.forwardSlashPath(_canonical(path));

    test('become relative in an input line that Therion read before, and stay '
        'in the others', () {
      final String import = 'import ${absolute('/project/plan.th2')} # plan\n';
      final String text =
          'input ${absolute('/project/b.th')} # b\n'
          '$import';
      final THDataFile dataFile = THFileParser().parseString(text);

      expect(
        _rewriteMovedIncludedData(dataFile: dataFile, hadDirectory: false),
        1,
      );
      expect(
        THFileWriter().serialize(dataFile),
        'input ../b.th # b\n'
        '$import',
      );

      final THDataFile unreadDataFile = THFileParser().parseString(text);

      expect(
        _rewriteMovedIncludedData(dataFile: unreadDataFile, hadDirectory: true),
        0,
      );
      expect(THFileWriter().serialize(unreadDataFile), text);
    });
  });

  group('THDirectiveRewriteAux incoming (data)', () {
    test('rewrites a nested import referencing the moved target', () {
      final THDataFile dependentDataFile = THDataFile(
        lineEnding: '\n',
        elements: [
          THSurvey(
            surveyId: 'cave',
            originalLine: 'survey cave',
            endLine: 'endsurvey',
            children: [
              THDataInput(rawPath: 'annex.th', originalLine: 'input annex.th'),
              THDataComment(
                commentText: '# unrelated',
                originalLine: '# unrelated',
              ),
            ],
          ),
        ],
      );

      final int count = _rewriteIncomingDataDirectives(
        dependentDataFile: dependentDataFile,
        dependentAbsolutePath: '/project/root.th',
        oldTargetCanonicalPath: _canonical('/project/annex.th'),
        newTargetCanonicalPath: _canonical('/project/moved/annex.th'),
      );

      expect(count, 1);

      final THSurvey survey = dependentDataFile.elements[0] as THSurvey;
      expect((survey.children[0] as THDataInput).rawPath, './moved/annex.th');
      expect(survey.children[1].isModified, isFalse);
    });

    test(
      'reserializes a moved-into data file with only the target line changed',
      () {
        final THDataFile dependentDataFile = THDataFile(
          lineEnding: '\n',
          elements: [
            THDataInput(rawPath: 'annex.th', originalLine: 'input annex.th'),
            THDataComment(
              commentText: '# unrelated',
              originalLine: '# unrelated',
            ),
          ],
        );

        _rewriteIncomingDataDirectives(
          dependentDataFile: dependentDataFile,
          dependentAbsolutePath: '/project/root.th',
          oldTargetCanonicalPath: _canonical('/project/annex.th'),
          newTargetCanonicalPath: _canonical('/project/moved/annex.th'),
        );

        final String serialized = THFileWriter().serialize(dependentDataFile);
        expect(serialized, 'input ./moved/annex.th\n# unrelated');
      },
    );
  });

  group('THDirectiveRewriteAux keeps the rest of a rewritten line', () {
    test('in a config file moved to a folder with a space in its name', () {
      final THConfigFile configFile = THConfigFileParser().parseString(
        '# header\n'
        '  source   "sub dir/cave.th"   # main cave\n'
        'input \\\n'
        '    shared.thconfig  # layouts\n'
        'source [annex.th]\n',
      );

      final int count = _rewriteOwnOutgoingConfigDirectives(
        configFile: configFile,
        oldAbsolutePath: '/project/cave.thconfig',
        newAbsolutePath: '/project/new folder/cave.thconfig',
      );

      expect(count, 3);
      expect(
        THConfigFileWriter().serialize(configFile),
        '# header\n'
        '  source   "../sub dir/cave.th"   # main cave\n'
        'input \\\n'
        '    ../shared.thconfig  # layouts\n'
        'source ../annex.th\n',
      );
    });

    test('in a data file, for nested inputs and imports with options', () {
      final THDataFile dataFile = THFileParser().parseString(
        'survey cave\n'
        '\tinput  passage.th   # the main passage\n'
        '\timport  plan.th2  -surveys  use  # plan\n'
        'endsurvey\n',
      );

      final int count = _rewriteOwnOutgoingDataDirectives(
        dataFile: dataFile,
        oldAbsolutePath: '/project/cave.th',
        newAbsolutePath: '/project/moved/cave.th',
      );

      expect(count, 2);
      expect(
        THFileWriter().serialize(dataFile),
        'survey cave\n'
        '\tinput  ../passage.th   # the main passage\n'
        '\timport  ../plan.th2  -surveys  use  # plan\n'
        'endsurvey\n',
      );
    });

    test('quotes a path that gains a space when its target moves', () {
      final THDataFile dependentDataFile = THFileParser().parseString(
        'input annex.th # annex\n',
      );

      _rewriteIncomingDataDirectives(
        dependentDataFile: dependentDataFile,
        dependentAbsolutePath: '/project/root.th',
        oldTargetCanonicalPath: _canonical('/project/annex.th'),
        newTargetCanonicalPath: _canonical('/project/new folder/annex.th'),
      );

      expect(
        THFileWriter().serialize(dependentDataFile),
        'input "./new folder/annex.th" # annex\n',
      );
    });

    test('keeps the indentation and comment of a line it builds anew', () {
      // A continuation splits the path, so it can't be replaced in place.
      final THDataFile dataFile = THFileParser().parseString(
        'survey s\n'
        '\tinput pass\\\n'
        'age.th   # main passage\n'
        'endsurvey\n',
      );

      _rewriteOwnOutgoingDataDirectives(
        dataFile: dataFile,
        oldAbsolutePath: '/project/cave.th',
        newAbsolutePath: '/project/sub/cave.th',
      );

      expect(
        THFileWriter().serialize(dataFile),
        'survey s\n'
        '\tinput ../passage.th   # main passage\n'
        'endsurvey\n',
      );
    });

    test('builds a line it cannot find the path in, quoting the path', () {
      final THDataFile dataFile = THDataFile(
        lineEnding: '\n',
        elements: <THDataElement>[
          THImport(
            filePath: 'plan.th2',
            rawOptions: <String>['-surveys', 'use'],
          ),
        ],
      );

      _rewriteOwnOutgoingDataDirectives(
        dataFile: dataFile,
        oldAbsolutePath: '/project/cave.th',
        newAbsolutePath: '/project/new folder/sub/cave.th',
      );

      expect(dataFile.elements.single.isModified, isTrue);
      expect(
        THFileWriter().serialize(dataFile),
        'import ../../plan.th2 -surveys use',
      );

      _rewriteIncomingDataDirectives(
        dependentDataFile: dataFile,
        dependentAbsolutePath: '/project/new folder/sub/cave.th',
        oldTargetCanonicalPath: _canonical('/project/plan.th2'),
        newTargetCanonicalPath: _canonical('/project/new folder/my plan.th2'),
      );

      expect(
        THFileWriter().serialize(dataFile),
        'import "../my plan.th2" -surveys use',
      );
    });
  });
}
