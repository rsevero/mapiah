// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Finding every line of a project that reads a file
/// (`docs/plans/2026-12-27-rename-project-file.md`, step 1).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;

  late Directory tempDir;

  String inTemp(String path) => THProjectPathResolver.canonicalize(
    p.absolute(p.joinAll(<String>[tempDir.path, ...path.split('/')])),
  );

  void write(String path, String content) {
    final File file = File(inTemp(path));

    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  Future<void> open(Map<String, String> files, {String root = 'thconfig'}) {
    files.forEach(write);

    return controller.openProject(inTemp(root));
  }

  /// The lines that read [target], as `file:first-last command path`.
  List<String> linesReading(String target) => <String>[
    for (final THIncludeLine line in controller.includeLinesReading(
      inTemp(target),
    ))
      '${p.url.joinAll(p.split(p.relative(line.includingPath, from: inTemp('.'))))}'
          ':${line.firstLine}-${line.lastLine} '
          '${line.command.keyword} ${line.rawPath}'
          '${line.isInSourceBlock ? ' (block)' : ''}',
  ];

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    tempDir = Directory.systemTemp.createTempSync('mapiah_include_lines_');
  });

  tearDown(() async {
    await mpLocator.thProjectUnincludedFilesController.scansFinished();
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    tempDir.deleteSync(recursive: true);
  });

  test('source, nested, continued and quoted lines, and comments', () async {
    await open(<String, String>{
      'thconfig': 'source cave.th\n#source cave.th\n',
      'cave.th':
          'survey cave\n'
          '  input "my map.th2" # drawing\n'
          '  survey inner\n'
          '    input \\\n'
          '      other.th\n'
          '  endsurvey\n'
          'endsurvey\n',
      'other.th': 'input "my map.th2"\n',
      'my map.th2': 'encoding UTF-8\n',
    });

    expect(linesReading('cave.th'), <String>['thconfig:1-1 source cave.th']);
    expect(linesReading('other.th'), <String>['cave.th:4-5 input other.th']);
    expect(
      linesReading('my map.th2'),
      unorderedEquals(<String>[
        'cave.th:2-2 input my map.th2',
        'other.th:1-1 input my map.th2',
      ]),
    );
  });

  test('the lines of a source block, at their lines in the file', () async {
    await open(<String, String>{
      'thconfig':
          'encoding UTF-8\n'
          'source\n'
          '  survey s\n'
          '    input a.th\n'
          '  endsurvey\n'
          'endsource\n',
      'a.th': 'encoding UTF-8\n',
    });

    expect(linesReading('a.th'), <String>['thconfig:4-4 input a.th (block)']);
  });

  test('source paths are read from the root folder, also in a configuration '
      'file of another folder', () async {
    await open(<String, String>{
      'thconfig': 'input sub/inc.thc\n',
      'sub/inc.thc': 'source data/a.th\n',
      'data/a.th': 'encoding UTF-8\n',
    });

    expect(linesReading('sub/inc.thc'), <String>[
      'thconfig:1-1 input sub/inc.thc',
    ]);
    expect(linesReading('data/a.th'), <String>[
      'sub/inc.thc:1-1 source data/a.th',
    ]);
  });

  test('a file found through the search path', () async {
    await open(<String, String>{
      'thconfig': 'input sub/inc.thc\nsource cave.th\n',
      'sub/inc.thc': 'source near.th\n',
      'sub/near.th': 'encoding UTF-8\n',
      'sub/lib.th': 'encoding UTF-8\n',
      'cave.th': 'input lib.th\n',
    });

    expect(linesReading('sub/near.th'), <String>[
      'sub/inc.thc:1-1 source near.th',
    ]);
    expect(linesReading('sub/lib.th'), <String>['cave.th:1-1 input lib.th']);
  });

  test('without the extension, CRLF and other folders', () async {
    await open(<String, String>{
      'thconfig': 'source data/cave\r\n',
      'data/cave.th': 'encoding UTF-8\r\ninput ../maps/../a\r\n',
      'a.th': 'encoding UTF-8\r\n',
    });

    expect(linesReading('data/cave.th'), <String>[
      'thconfig:1-1 source data/cave',
    ]);
    expect(linesReading('a.th'), <String>[
      'data/cave.th:2-2 input ../maps/../a',
    ]);
  });

  test('absolute paths', () async {
    final String target = MPDirectoryAux.forwardSlashPath(inTemp('a.th'));

    await open(<String, String>{
      'thconfig': 'source "$target"\n',
      'a.th': 'encoding UTF-8\n',
    });

    expect(linesReading('a.th'), <String>['thconfig:1-1 source $target']);
  });

  test('the lines of a missing file, and none for the root file', () async {
    await open(<String, String>{'thconfig': 'source gone.th\n'});

    expect(linesReading('gone.th'), <String>['thconfig:1-1 source gone.th']);
    expect(linesReading('thconfig'), isEmpty);
  });

  test('unsaved edits count', () async {
    await open(<String, String>{
      'thconfig': 'source cave.th\n',
      'cave.th': 'input a.th\n',
      'a.th': 'encoding UTF-8\n',
    });

    controller.registerTextContentChange(
      canonicalPath: inTemp('cave.th'),
      content: '\ninput a.th\n',
      expectedProjectEpoch: controller.projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    expect(linesReading('a.th'), <String>['cave.th:2-2 input a.th']);
  });

  test('a project opened from a .th file', () async {
    await open(<String, String>{
      'cave.th': 'input a.th2\n',
      'a.th2': 'encoding UTF-8\n',
    }, root: 'cave.th');

    expect(linesReading('a.th2'), <String>['cave.th:1-1 input a.th2']);
  });

  /// Therion puts the directory part of a file's name in front of its
  /// absolute paths too.
  test('an absolute path in a file read through a folder names the same '
      'file after an edit as when the project is opened', () async {
    if (Platform.isWindows) {
      return;
    }

    final String target = inTemp('a.th');

    await open(<String, String>{
      'thconfig': 'source sub/cave.th\n',
      'sub/cave.th': 'input $target\n',
      'a.th': 'encoding UTF-8\n',
    });

    final String nested = THProjectPathResolver.canonicalize(
      p.join(inTemp('sub'), '.$target'),
    );

    expect(controller.nodeByCanonicalPath(nested), isA<THMissingFileNode>());

    final int revision = controller.registerTextContentChange(
      canonicalPath: inTemp('sub/cave.th'),
      content: '# edited\ninput $target\n',
      expectedProjectEpoch: controller.projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    await controller.flushPendingReparse(
      canonicalPath: inTemp('sub/cave.th'),
      expectedRevision: revision,
      expectedProjectEpoch: controller.projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    expect(controller.nodeByCanonicalPath(nested), isA<THMissingFileNode>());
    expect(controller.includeLinesReading(target), isEmpty);
    expect(controller.includeLinesReading(nested), hasLength(1));
  });
}
