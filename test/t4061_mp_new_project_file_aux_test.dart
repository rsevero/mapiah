// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:path/path.dart' as p;

/// New files inside a project (`docs/plans/2026-12-11-new-files-in-project.md`),
/// §4.2: starter contents, scrap ids, include arguments, where the include
/// line goes, checks and writing the new file.
void main() {
  Directory tempDirectory() {
    final Directory directory = Directory.systemTemp.createTempSync(
      'mapiah_new_project_file_',
    );

    addTearDown(() {
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });

    return directory;
  }

  THDataFile parseData(String content) =>
      THFileParser().parseString(content, filename: 'cave.th');

  THConfigFile parseConfig(String content) =>
      THConfigFileParser().parseString(content, filename: 'thconfig');

  /// [content] with the include line placed by [placement].
  String apply(String content, MPIncludePlacement placement) =>
      THProjectTextEditAux.insertLine(
        content: content,
        line: '${placement.indentation}input new.th2',
        beforeLine: placement.beforeLine,
      );

  group('starterContent', () {
    test('a .th file holds a survey named after it', () {
      expect(
        MPNewProjectFileAux.starterContent(MPNewProjectFileType.th, 'north'),
        'encoding UTF-8\nsurvey north\nendsurvey\n',
      );
    });

    test('a .th2 file holds one scrap, with the given id', () {
      expect(
        MPNewProjectFileAux.starterContent(MPNewProjectFileType.th2, 'north'),
        'encoding UTF-8\nscrap north-s1\nendscrap north-s1\n',
      );
      expect(
        MPNewProjectFileAux.starterContent(
          MPNewProjectFileType.th2,
          'north',
          scrapID: 'north-s3',
        ),
        'encoding UTF-8\nscrap north-s3\nendscrap north-s3\n',
      );
    });

    test('an invalid name gives only the encoding line', () {
      for (final MPNewProjectFileType type in MPNewProjectFileType.values) {
        expect(
          MPNewProjectFileAux.starterContent(type, 'my cave'),
          'encoding UTF-8\n',
        );
      }
    });
  });

  group('freeScrapID', () {
    test('the first free <name>-sN', () {
      expect(MPNewProjectFileAux.freeScrapID('a', <String>{}), 'a-s1');
      expect(MPNewProjectFileAux.freeScrapID('a', <String>{'a-s1'}), 'a-s2');
      expect(
        MPNewProjectFileAux.freeScrapID('a', <String>{'a-s1', 'a-s3'}),
        'a-s2',
      );
      expect(MPNewProjectFileAux.freeScrapID('a', <String>{'b-s1'}), 'a-s1');
    });
  });

  group('includeArgument', () {
    final String root = p.join(p.separator, 'caves', 'cave');
    final String including = p.join(root, 'cave.th');

    test('same folder, subfolder and parent folder, always with /', () {
      expect(
        MPNewProjectFileAux.includeArgument(
          referencePath: including,
          newFilePath: p.join(root, 'north.th2'),
        ),
        'north.th2',
      );
      expect(
        MPNewProjectFileAux.includeArgument(
          referencePath: including,
          newFilePath: p.join(root, 'sections', 'north.th2'),
        ),
        'sections/north.th2',
      );
      expect(
        MPNewProjectFileAux.includeArgument(
          referencePath: including,
          newFilePath: p.join(p.dirname(root), 'other', 'north.th'),
        ),
        '../other/north.th',
      );
    });

    test('a path with a space is quoted', () {
      expect(
        MPNewProjectFileAux.includeArgument(
          referencePath: including,
          newFilePath: p.join(root, 'my sections', 'north.th2'),
        ),
        '"my sections/north.th2"',
      );
    });
  });

  group('insertLine', () {
    test('before a line, keeping LF', () {
      expect(
        THProjectTextEditAux.insertLine(
          content: 'a\nb\n',
          line: 'x',
          beforeLine: 2,
        ),
        'a\nx\nb\n',
      );
    });

    test('CRLF files keep CRLF', () {
      expect(
        THProjectTextEditAux.insertLine(
          content: 'a\r\nb\r\n',
          line: 'x',
          beforeLine: 2,
        ),
        'a\r\nx\r\nb\r\n',
      );
    });

    test('at the end, with and without a final newline', () {
      expect(
        THProjectTextEditAux.insertLine(content: 'a\n', line: 'x'),
        'a\nx\n',
      );
      expect(
        THProjectTextEditAux.insertLine(content: 'a', line: 'x'),
        'a\nx\n',
      );
      expect(THProjectTextEditAux.insertLine(content: '', line: 'x'), 'x\n');
      expect(
        THProjectTextEditAux.insertLine(
          content: 'a\n',
          line: 'x',
          beforeLine: 9,
        ),
        'a\nx\n',
      );
    });
  });

  group('placementInDataFile', () {
    const String content =
        'encoding UTF-8\n'
        'survey cave\n'
        '  input a.th2\n'
        '  survey north\n'
        '  endsurvey\n'
        'endsurvey\n';

    test('inside a file with one top-level survey: after its last input', () {
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInDataFile(
            parseData(content),
            content,
            anchor: MPIncludeAnchor.inside,
          )!;

      expect(
        apply(content, placement),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input a.th2\n'
        '  input new.th2\n'
        '  survey north\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
    });

    test('inside a survey: after its last input line, not a nested one', () {
      const String spread =
          'survey cave\n'
          '  input a.th2\n'
          '  centreline\n'
          '  endcentreline\n'
          '  input b.th2 # east\n'
          '  survey north\n'
          '    input c.th2\n'
          '  endsurvey\n'
          'endsurvey\n';
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInDataFile(
            parseData(spread),
            spread,
            anchor: MPIncludeAnchor.inside,
            elementLineNumber: 1,
          )!;

      expect(
        apply(spread, placement),
        'survey cave\n'
        '  input a.th2\n'
        '  centreline\n'
        '  endcentreline\n'
        '  input b.th2 # east\n'
        '  input new.th2\n'
        '  survey north\n'
        '    input c.th2\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
    });

    test(
      'inside a survey without input lines: right after its survey line',
      () {
        const String noInput =
            'survey cave\n'
            '\n'
            '    centreline\n'
            '    endcentreline\n'
            'endsurvey\n';
        final MPIncludePlacement placement =
            MPNewProjectFileAux.placementInDataFile(
              parseData(noInput),
              noInput,
              anchor: MPIncludeAnchor.inside,
            )!;

        expect(
          apply(noInput, placement),
          'survey cave\n'
          '    input new.th2\n'
          '\n'
          '    centreline\n'
          '    endcentreline\n'
          'endsurvey\n',
        );
      },
    );

    test(
      'inside a file without one top-level survey: after its last input',
      () {
        const String flat =
            'encoding UTF-8\n'
            'input a.th2\n'
            'survey a\n'
            'endsurvey\n'
            'input b.th2\n'
            'survey b\n'
            'endsurvey\n';
        final MPIncludePlacement placement =
            MPNewProjectFileAux.placementInDataFile(
              parseData(flat),
              flat,
              anchor: MPIncludeAnchor.inside,
            )!;

        expect(
          apply(flat, placement),
          'encoding UTF-8\n'
          'input a.th2\n'
          'survey a\n'
          'endsurvey\n'
          'input b.th2\n'
          'input new.th2\n'
          'survey b\n'
          'endsurvey\n',
        );
      },
    );

    test('inside a file without one top-level survey nor input lines: after '
        'its encoding line, or first', () {
      const String withEncoding =
          'encoding UTF-8\n'
          'survey a\n'
          'endsurvey\n'
          'survey b\n'
          'endsurvey\n';
      const String withoutEncoding =
          'survey a\nendsurvey\nsurvey b\nendsurvey\n';

      expect(
        MPNewProjectFileAux.placementInDataFile(
          parseData(withEncoding),
          withEncoding,
          anchor: MPIncludeAnchor.inside,
        )!.beforeLine,
        2,
      );
      expect(
        MPNewProjectFileAux.placementInDataFile(
          parseData(withoutEncoding),
          withoutEncoding,
          anchor: MPIncludeAnchor.inside,
        )!.beforeLine,
        1,
      );
    });

    test('inside a survey without children: its indentation plus two', () {
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInDataFile(
            parseData(content),
            content,
            anchor: MPIncludeAnchor.inside,
            elementLineNumber: 4,
          )!;

      expect(
        apply(content, placement),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input a.th2\n'
        '  survey north\n'
        '    input new.th2\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
    });

    test('before and after an element, at its indentation', () {
      final THDataFile file = parseData(content);
      final MPIncludePlacement before = MPNewProjectFileAux.placementInDataFile(
        file,
        content,
        anchor: MPIncludeAnchor.before,
        elementLineNumber: 3,
      )!;
      final MPIncludePlacement after = MPNewProjectFileAux.placementInDataFile(
        file,
        content,
        anchor: MPIncludeAnchor.after,
        elementLineNumber: 4,
      )!;

      expect(before.beforeLine, 3);
      expect(before.indentation, '  ');
      expect(
        apply(content, after),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input a.th2\n'
        '  survey north\n'
        '  endsurvey\n'
        '  input new.th2\n'
        'endsurvey\n',
      );
    });

    test('after the last element: at the end of the file', () {
      const String noFinalNewline = 'survey cave\nendsurvey';
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInDataFile(
            parseData(noFinalNewline),
            noFinalNewline,
            anchor: MPIncludeAnchor.after,
            elementLineNumber: 1,
          )!;

      expect(
        apply(noFinalNewline, placement),
        'survey cave\nendsurvey\ninput new.th2\n',
      );
    });

    test('no place after or inside a survey without endsurvey', () {
      const String open = 'survey cave\n  input a.th2\n';
      final THDataFile file = parseData(open);

      expect(
        MPNewProjectFileAux.placementInDataFile(
          file,
          open,
          anchor: MPIncludeAnchor.after,
          elementLineNumber: 1,
        ),
        isNull,
      );
      expect(
        MPNewProjectFileAux.placementInDataFile(
          file,
          open,
          anchor: MPIncludeAnchor.inside,
          elementLineNumber: 1,
        ),
        isNull,
      );
    });

    test('no place when no element starts at the line', () {
      expect(
        MPNewProjectFileAux.placementInDataFile(
          parseData(content),
          content,
          anchor: MPIncludeAnchor.before,
          elementLineNumber: 5,
        ),
        isNull,
      );
    });
  });

  group('placementInConfigFile', () {
    test('inside: after the last source or input line', () {
      const String content =
          'encoding UTF-8\n'
          'source a.th\n'
          'export map\n'
          'source \\\n'
          '  b.th\n'
          'input other.thconfig\n'
          'layout l\n'
          'endlayout\n';
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInConfigFile(
            parseConfig(content),
            content,
            anchor: MPIncludeAnchor.inside,
          )!;

      expect(placement.beforeLine, 7);
      expect(placement.indentation, '');
    });

    test('inside: right after the encoding line without source lines', () {
      const String content =
          '# my cave\n'
          'encoding UTF-8\n'
          'export map\n';
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInConfigFile(
            parseConfig(content),
            content,
            anchor: MPIncludeAnchor.inside,
          )!;

      expect(placement.beforeLine, 3);
      expect(placement.indentation, '');
    });

    test('inside: the first line without an encoding nor source line', () {
      const String content = 'export map\n';
      final MPIncludePlacement placement =
          MPNewProjectFileAux.placementInConfigFile(
            parseConfig(content),
            content,
            anchor: MPIncludeAnchor.inside,
          )!;

      expect(placement.beforeLine, 1);
    });

    test('before and after a source line', () {
      const String content =
          'encoding UTF-8\n'
          'source \\\n'
          '  cave.th\n'
          'export map\n';
      final THConfigFile file = parseConfig(content);

      expect(
        MPNewProjectFileAux.placementInConfigFile(
          file,
          content,
          anchor: MPIncludeAnchor.before,
          elementLineNumber: 2,
        )!.beforeLine,
        2,
      );
      expect(
        MPNewProjectFileAux.placementInConfigFile(
          file,
          content,
          anchor: MPIncludeAnchor.after,
          elementLineNumber: 2,
        )!.beforeLine,
        4,
      );
    });
  });

  group('fileProblem', () {
    test('an existing file or folder, or a file already included', () {
      final Directory directory = tempDirectory();
      final String existing = p.join(directory.path, 'a.th2');
      File(existing).writeAsStringSync('');

      expect(
        MPNewProjectFileAux.fileProblem(existing, <String>{}),
        MPNewProjectFileProblem.fileExists,
      );
      expect(
        MPNewProjectFileAux.fileProblem(directory.path, <String>{}),
        MPNewProjectFileProblem.fileExists,
      );

      final String missing = p.join(directory.path, 'b.th2');

      expect(
        MPNewProjectFileAux.fileProblem(missing, <String>{missing}),
        MPNewProjectFileProblem.alreadyIncluded,
      );
      expect(MPNewProjectFileAux.fileProblem(missing, <String>{}), isNull);
    });
  });

  group('writeNewFile', () {
    test('writes a new file and never overwrites', () async {
      final Directory directory = tempDirectory();
      final String path = p.join(directory.path, 'a.th2');

      await MPNewProjectFileAux.writeNewFile(path, 'x\n');

      expect(File(path).readAsStringSync(), 'x\n');
      await expectLater(
        MPNewProjectFileAux.writeNewFile(path, 'y\n'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(File(path).readAsStringSync(), 'x\n');
    });

    test('creates missing folders only when asked, and removes them on '
        'failure', () async {
      final Directory directory = tempDirectory();
      final String path = p.join(directory.path, 'one', 'two', 'a.th2');

      await expectLater(
        MPNewProjectFileAux.writeNewFile(path, 'x\n'),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(Directory(p.join(directory.path, 'one')).existsSync(), isFalse);

      await expectLater(
        MPNewProjectFileAux.writeNewFile(
          path,
          'x\n',
          createFolders: true,
          beforeWriteForTesting: (String _) =>
              throw const FileSystemException('injected'),
        ),
        throwsA(isA<MPNewProjectException>()),
      );
      expect(Directory(p.join(directory.path, 'one')).existsSync(), isFalse);

      await MPNewProjectFileAux.writeNewFile(path, 'x\n', createFolders: true);

      expect(File(path).readAsStringSync(), 'x\n');
    });
  });
}
