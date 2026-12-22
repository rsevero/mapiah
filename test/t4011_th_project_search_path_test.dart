// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_search_path.dart';
import 'package:path/path.dart' as p;

/// Therion looks for a file named by a data file's `input` line, or by a
/// `source` line, first where it would without a search path, then in each
/// folder of its search path (`thinput::open_file`). The search path holds
/// `$HOME/.therion` and the system folders, then the folder of each
/// configuration file with a single-line `source` line (`thconfig::load`).
void main() {
  group('THProjectSearchPath.defaultFolders', () {
    test('Linux and macOS: the .therion home folder, then the system ones', () {
      expect(
        THProjectSearchPath.defaultFolders(
          environment: <String, String>{'HOME': '/home/u'},
          isWindows: false,
        ),
        <String>[
          '/home/u/.therion',
          '/usr/share/therion',
          '/usr/local/share/therion',
        ],
      );
    });

    test('Linux and macOS without HOME: only the system folders', () {
      expect(
        THProjectSearchPath.defaultFolders(
          environment: <String, String>{},
          isWindows: false,
        ),
        <String>['/usr/share/therion', '/usr/local/share/therion'],
      );
    });

    test('Windows: HOME, then the installation folder', () {
      expect(
        THProjectSearchPath.defaultFolders(
          environment: <String, String>{'HOME': r'C:\Users\u'},
          isWindows: true,
          windowsInstallDirectory: r'D:\Therion',
        ),
        <String>[r'C:\Users\u\.therion', r'D:\Therion'],
      );
    });

    test('Windows without HOME: HOMEDRIVE and HOMEPATH', () {
      expect(
        THProjectSearchPath.defaultFolders(
          environment: <String, String>{
            'HOMEDRIVE': 'C:',
            'HOMEPATH': r'\Users\u',
          },
          isWindows: true,
        ),
        <String>[r'C:\Users\u\.therion', 'C:/Program files/Therion'],
      );
    });

    test('Windows without a home: only the installation folder', () {
      expect(
        THProjectSearchPath.defaultFolders(
          environment: <String, String>{},
          isWindows: true,
        ),
        <String>['C:/Program files/Therion'],
      );
    });
  });

  group('THProjectParser search path', () {
    late String root;
    late String library;
    late String library2;

    setUp(() async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_search_path_',
      );
      addTearDown(() => tempDirectory.delete(recursive: true));
      root = p.join(tempDirectory.path, 'project');
      library = p.join(tempDirectory.path, 'library');
      library2 = p.join(tempDirectory.path, 'library2');
      for (final String directory in <String>[root, library, library2]) {
        Directory(directory).createSync();
      }
    });

    void write(String path, String content) {
      Directory(p.dirname(path)).createSync(recursive: true);
      File(path).writeAsStringSync(content);
    }

    String canonical(String path) {
      return THProjectPathResolver.canonicalize(p.absolute(path));
    }

    List<THProjectFileNode> fileNodes(THProjectNode node) {
      final List<THProjectFileNode> result = <THProjectFileNode>[];

      void visit(THProjectNode current) {
        for (final THProjectNode child in current.children) {
          if (child is THProjectFileNode) {
            result.add(child);
          }
          visit(child);
        }
      }

      visit(node);

      return result;
    }

    Set<String> loadedPaths(THProjectLoadResult result) {
      return fileNodes(result.rootNode)
          .where((THProjectFileNode node) => node is! THMissingFileNode)
          .map((THProjectFileNode node) => node.absolutePath)
          .toSet();
    }

    Set<String> missingPaths(THProjectLoadResult result) {
      return fileNodes(result.rootNode)
          .whereType<THMissingFileNode>()
          .map((THMissingFileNode node) => node.absolutePath)
          .toSet();
    }

    List<String> notFoundErrors(THProjectLoadResult result) {
      return result.projectErrors
          .where(
            (THProjectParseError error) =>
                error.kind == THProjectParseErrorKind.fileNotFound,
          )
          .map((THProjectParseError error) => error.arguments.first)
          .toList();
    }

    THProjectLoadResult load({List<String> folders = const <String>[]}) {
      return THProjectParser.loadProject(
        p.join(root, 'thconfig'),
        defaultSearchFolders: folders,
      );
    }

    test('finds a data input missing next to its file in a folder', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), 'input common\ninput plan.th2\n');
      write(p.join(library, 'common.th'), '');
      write(p.join(library, 'plan.th2'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        containsAll(<String>[
          canonical(p.join(library, 'common.th')),
          canonical(p.join(library, 'plan.th2')),
        ]),
      );
      expect(
        fileNodes(result.rootNode).whereType<TH2FileNode>().single.absolutePath,
        canonical(p.join(library, 'plan.th2')),
      );
    });

    test('prefers the file next to the including file', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), 'input common\n');
      write(p.join(root, 'common.th'), '');
      write(p.join(library, 'common.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(
        loadedPaths(result),
        contains(canonical(p.join(root, 'common.th'))),
      );
      expect(
        loadedPaths(result),
        isNot(contains(canonical(p.join(library, 'common.th')))),
      );
    });

    test('tries the folders in order', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), 'input common\n');
      write(p.join(library, 'common.th'), '');
      write(p.join(library2, 'common.th'), '');

      final THProjectLoadResult result = load(
        folders: <String>[library2, library],
      );

      expect(
        loadedPaths(result),
        contains(canonical(p.join(library2, 'common.th'))),
      );
    });

    test('a file found in a folder resolves its own inputs from there', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), 'input common\n');
      write(p.join(library, 'common.th'), 'input sub/part\n');
      write(p.join(library, 'sub', 'part.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        contains(canonical(p.join(library, 'sub', 'part.th'))),
      );
    });

    test('keeps the missing file next to the including file', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), 'input common\n');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), <String>['common']);
      expect(missingPaths(result), <String>{
        canonical(p.join(root, 'common.th')),
      });
    });

    test('finds a source file in a folder', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(library, 'cave.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        contains(canonical(p.join(library, 'cave.th'))),
      );
    });

    test('the inputs of configuration files do not use the search path', () {
      write(p.join(root, 'thconfig'), 'input layouts.thconfig\n');
      write(p.join(library, 'layouts.thconfig'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), <String>['layouts.thconfig']);
    });

    test('inputs in the source blocks of a configuration file use it', () {
      write(
        p.join(root, 'thconfig'),
        'source\n'
        '  input common\n'
        'endsource\n',
      );
      write(p.join(library, 'common.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        contains(canonical(p.join(library, 'common.th'))),
      );
    });

    test('adds the folder of a configuration file named with a folder that has '
        'a source line, for every data file', () {
      write(p.join(root, 'thconfig'), 'input sub/part.thconfig\n');
      write(p.join(root, 'sub', 'part.thconfig'), 'source cave.th\n');
      write(p.join(root, 'sub', 'cave.th'), 'input other/x\n');
      write(p.join(root, 'sub', 'other', 'x.th'), 'input common\n');
      write(p.join(root, 'sub', 'common.th'), '');

      final THProjectLoadResult result = load();

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        containsAll(<String>[
          canonical(p.join(root, 'sub', 'cave.th')),
          canonical(p.join(root, 'sub', 'common.th')),
        ]),
      );
    });

    test('opens a source file from the root folder first', () {
      write(p.join(root, 'thconfig'), 'input sub/part.thconfig\n');
      write(p.join(root, 'sub', 'part.thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), '');
      write(p.join(root, 'sub', 'cave.th'), '');

      final THProjectLoadResult result = load();

      expect(loadedPaths(result), contains(canonical(p.join(root, 'cave.th'))));
      expect(
        loadedPaths(result),
        isNot(contains(canonical(p.join(root, 'sub', 'cave.th')))),
      );
    });

    test('puts the default folders before the configuration file ones', () {
      write(p.join(root, 'thconfig'), 'input sub/part.thconfig\n');
      write(p.join(root, 'sub', 'part.thconfig'), 'source cave.th\n');
      write(p.join(root, 'sub', 'cave.th'), '');
      write(p.join(library, 'cave.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(
        loadedPaths(result),
        contains(canonical(p.join(library, 'cave.th'))),
      );
    });

    test('does not add the folder of the root configuration file', () {
      write(p.join(root, 'thconfig'), 'source sub/cave.th\n');
      write(p.join(root, 'sub', 'cave.th'), 'input common\n');
      write(p.join(root, 'common.th'), '');

      final THProjectLoadResult result = load();

      expect(notFoundErrors(result), <String>['common']);
    });

    test('a source line adds its folder even after the line that needs it', () {
      write(
        p.join(root, 'thconfig'),
        'source cave.th\n'
        'input sub/part.thconfig\n',
      );
      write(p.join(root, 'cave.th'), 'input common\n');
      write(p.join(root, 'sub', 'part.thconfig'), 'source other.th\n');
      write(p.join(root, 'sub', 'other.th'), '');
      write(p.join(root, 'sub', 'common.th'), '');

      final THProjectLoadResult result = load();

      expect(notFoundErrors(result), isEmpty);
      expect(
        loadedPaths(result),
        contains(canonical(p.join(root, 'sub', 'common.th'))),
      );
    });

    test('the load result gives the search folders, in order', () {
      write(p.join(root, 'thconfig'), 'input sub/part.thconfig\n');
      write(p.join(root, 'sub', 'part.thconfig'), 'source cave.th\n');
      write(p.join(root, 'sub', 'cave.th'), '');

      final THProjectLoadResult result = load(folders: <String>[library]);

      expect(result.searchFolders, <String>[
        library,
        canonical(p.join(root, 'sub')),
      ]);
    });

    test('a splice finds a new input with the given search folders', () {
      write(p.join(root, 'thconfig'), 'source cave.th\n');
      write(p.join(root, 'cave.th'), '');
      write(p.join(library, 'common.th'), '');

      final THProjectFileNode freshNode = THProjectParser.parseFileContent(
        canonicalPath: canonical(p.join(root, 'cave.th')),
        content: 'input common\n',
        shape: THProjectShape.data,
        sourceFilePath: canonical(p.join(root, 'thconfig')),
        lineNumber: 1,
      );

      final THProjectSpliceResult result =
          THProjectParser.spliceFileNodeChildren(
            targetNode: freshNode,
            canonicalPath: canonical(p.join(root, 'cave.th')),
            projectRootDirectory: canonical(root),
            searchFolders: <String>[library],
          );

      expect(result.projectErrors, isEmpty);
      expect(
        fileNodes(result.node).whereType<THDataFileNode>().single.absolutePath,
        canonical(p.join(library, 'common.th')),
      );
    });
  });
}
