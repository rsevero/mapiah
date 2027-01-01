// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_project_folder_tree_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_flatten_aux.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:path/path.dart' as p;

class _FakeNode extends THProjectNode {
  _FakeNode({required super.id, required super.label, super.lineNumber = 0})
    : super(sourceFilePath: '/tmp/fake.th');
}

/// The project's files in their folders
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 4: the folders
/// and the rows. Every path is written for a given system, so the tests give
/// the same result on all of them.
void main() {
  THProjectFileNode file(String path, {p.Context? context}) =>
      THMissingFileNode(
        id: 'file:$path',
        label: (context ?? p.posix).basename(path),
        sourceFilePath: path,
        lineNumber: 0,
        absolutePath: path,
        relativePathToProjectRoot: path,
        encoding: 'UTF-8',
        requestedPath: path,
      );

  List<THProjectFolder> build(
    List<String> paths, {
    p.Context? context,
    bool ignoresCase = false,
  }) => THProjectFolderTreeAux.build(
    <THProjectFileNode>[
      for (final String path in paths) file(path, context: context),
    ],
    ignoresCase: ignoresCase,
    pathContext: context ?? p.posix,
  );

  List<String> describe(List<THProjectFolder> folders, [String indent = '']) =>
      <String>[
        for (final THProjectFolder folder in folders) ...<String>[
          '$indent${folder.label}/',
          ...describe(folder.folders, '$indent  '),
          for (final THProjectFileNode node in folder.files)
            '$indent  ${node.label}',
        ],
      ];

  group('folders', () {
    test('without files there are none', () {
      expect(build(<String>[]), isEmpty);
    });

    test('one folder', () {
      final List<THProjectFolder> folders = build(<String>[
        '/home/me/cave/thconfig',
        '/home/me/cave/cave.th',
      ]);

      expect(describe(folders), <String>['cave/', '  cave.th', '  thconfig']);
      expect(folders.single.path, '/home/me/cave');
    });

    test('folders come before files, each in order, ignoring case', () {
      expect(
        describe(
          build(<String>[
            '/cave/b.th',
            '/cave/A.th',
            '/cave/c.th',
            '/cave/Zulu/z.th',
            '/cave/alpha/a.th',
          ]),
        ),
        <String>[
          'cave/',
          '  alpha/',
          '    a.th',
          '  Zulu/',
          '    z.th',
          '  A.th',
          '  b.th',
          '  c.th',
        ],
      );
    });

    test('a folder with only another folder shares its row', () {
      final List<THProjectFolder> folders = build(<String>[
        '/cave/thconfig',
        '/cave/data/2024/june/a.th',
        '/cave/data/2024/june/b.th',
      ]);

      expect(describe(folders), <String>[
        'cave/',
        '  data/2024/june/',
        '    a.th',
        '    b.th',
        '  thconfig',
      ]);
      expect(folders.single.folders.single.path, '/cave/data/2024/june');
    });

    test('files above and beside the folder of the root file', () {
      expect(
        describe(
          build(<String>[
            '/home/caves/one/thconfig',
            '/home/caves/shared/grades.th',
            '/home/caves/index.th',
          ]),
        ),
        <String>[
          'caves/',
          '  one/',
          '    thconfig',
          '  shared/',
          '    grades.th',
          '  index.th',
        ],
      );
    });

    test('a file read twice is shown once', () {
      expect(
        describe(build(<String>['/cave/a.th', '/cave/b.th', '/cave/a.th'])),
        <String>['cave/', '  a.th', '  b.th'],
      );
    });

    test('two Windows drives have a top row each', () {
      final List<THProjectFolder> folders = build(
        <String>[
          r'D:\shared\grades.th',
          r'C:\caves\one\thconfig',
          r'C:\caves\one\data\a.th',
        ],
        context: p.windows,
        ignoresCase: true,
      );

      expect(describe(folders), <String>[
        'one/',
        '  data/',
        '    a.th',
        '  thconfig',
        'shared/',
        '  grades.th',
      ]);
      expect(folders.first.path, r'C:\caves\one');
      expect(folders.last.path, r'D:\shared');
    });

    test('names that differ only in case are one folder where the system '
        'ignores case', () {
      const List<String> paths = <String>[
        r'C:\cave\Data\a.th',
        r'C:\cave\data\b.th',
        r'C:\cave\thconfig',
      ];

      expect(
        describe(build(paths, context: p.windows, ignoresCase: true)),
        <String>['cave/', '  Data/', '    a.th', '    b.th', '  thconfig'],
      );
      expect(
        build(<String>['/cave/Data/a.th', '/cave/data/b.th']).single.folders,
        hasLength(2),
      );
    });

    test('the folders above a file, from the top one', () {
      final List<THProjectFolder> folders = build(<String>[
        '/cave/thconfig',
        '/cave/data/a.th',
      ]);

      List<String> above(String path) => <String>[
        for (final THProjectFolder folder
            in THProjectFolderTreeAux.foldersAbove(folders, file(path)))
          folder.path,
      ];

      expect(above('/cave/data/a.th'), <String>['/cave', '/cave/data']);
      expect(above('/cave/thconfig'), <String>['/cave']);
      expect(above('/cave/other.th'), isEmpty);
    });
  });

  group('rows', () {
    late THProjectFileNode root;
    late THProjectFileNode data;

    setUp(() {
      root = file('/cave/thconfig');
      data = file('/cave/data/a.th');
      root.addChild(data);
      data.addChild(_FakeNode(id: 'survey', label: 'entrance'));
    });

    List<String> rows({
      Set<String> expanded = const <String>{},
      Set<String> collapsedFolders = const <String>{},
      String filter = '',
    }) {
      bool matches(String text) => filter.isNotEmpty && text.contains(filter);

      return <String>[
        for (final THProjectTreeVisibleRow row in flattenProjectFolders(
          folders: THProjectFolderTreeAux.build(
            <THProjectFileNode>[root, data],
            ignoresCase: false,
            pathContext: p.posix,
          ),
          isFolderExpanded: (THProjectFolder folder) =>
              !collapsedFolders.contains(folder.path),
          isExpanded: (THProjectNode node) => expanded.contains(node.id),
          matchesFilter: (THProjectNode node) => matches(node.label),
          matchesFilterText: matches,
          filterActive: filter.isNotEmpty,
        ))
          '${row.depth} ${row.rowId}',
      ];
    }

    test('a file shows what is in it, but not the files it reads', () {
      expect(
        rows(expanded: <String>{'file:/cave/thconfig', 'file:/cave/data/a.th'}),
        <String>[
          '0 folder:/cave',
          '1 folder:/cave/data',
          '2 file:/cave/data/a.th',
          '3 survey',
          '1 file:/cave/thconfig',
        ],
      );
    });

    test('collapsed folders and files hide their rows', () {
      expect(rows(collapsedFolders: <String>{'/cave/data'}), <String>[
        '0 folder:/cave',
        '1 folder:/cave/data',
        '1 file:/cave/thconfig',
      ]);
      expect(rows(collapsedFolders: <String>{'/cave'}), <String>[
        '0 folder:/cave',
      ]);
    });

    test('the filter finds rows inside collapsed folders and files', () {
      expect(
        rows(filter: 'entr', collapsedFolders: <String>{'/cave'}),
        <String>[
          '0 folder:/cave',
          '1 folder:/cave/data',
          '2 file:/cave/data/a.th',
          '3 survey',
        ],
      );
    });

    test('the filter with the name of a folder shows all its files', () {
      expect(rows(filter: 'data'), <String>[
        '0 folder:/cave',
        '1 folder:/cave/data',
        '2 file:/cave/data/a.th',
      ]);
    });

    test('the name of the top folder doesn\'t match', () {
      expect(rows(filter: 'cave'), isEmpty);
    });
  });
}
