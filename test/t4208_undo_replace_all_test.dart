// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_search_controller.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_preflight.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_replace_result.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_scope.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Map<String, String> _contents = <String, String>{
  'thconfig': 'encoding UTF-8\nsource a.th\nsource b.th\n# marker line\n',
  'a.th': 'survey a\n# marker here\nendsurvey\n',
  'b.th': 'survey b\n# another marker line\nendsurvey\n',
};

/// Step 6 of `docs/plans/2026-12-26-project-undo.md`: _Replace all_ in the
/// project is undone in all the files it changed.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  late Directory dir;
  late THProjectSearchController search;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  Map<String, String> contents() => <String, String>{
    for (final String name in _contents.keys)
      name: project.textContentSnapshot(pathOf(name)).content,
  };

  Map<String, String> onDisk() => <String, String>{
    for (final String name in _contents.keys)
      name: File(p.join(dir.path, name)).readAsStringSync(),
  };

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    project.closeProject();
    locator.mpGeneralController.reset();
    dir = Directory.systemTemp.createTempSync('mapiah_undo_replace_all_');
    _contents.forEach(
      (String name, String content) =>
          File(p.join(dir.path, name)).writeAsStringSync(content),
    );
    await project.openProject(p.join(dir.path, 'thconfig'));
    search = THProjectSearchController()
      ..setScope(THProjectSearchScope.projectFiles)
      ..setQuery('marker')
      ..setReplacement('flag');
    await search.submitQuery();
  });

  tearDown(() {
    search.dispose();
    project.closeProject();
    locator.mpGeneralController.reset();
    THTestAux.deleteTempDirectory(dir);
  });

  test('is undone and redone in all its files, with a tab or not, which are '
      'then unsaved', () async {
    locator.mpGeneralController.addFileTab(pathOf('a.th'));

    final THTextEditorController tab = locator.mpGeneralController
        .getTextEditorController(pathOf('a.th'));

    await tab.loadFile(pathOf('a.th'));
    await search.executeReplaceAll((await search.prepareReplaceAll())!);

    final Map<String, String> replaced = contents();
    final MPProjectUndoGroup group = project.undoGroups.single;

    expect(onDisk(), replaced);
    expect(project.dirtyFilePaths, isEmpty);
    expect(group.type, MPProjectUndoGroupType.replaceAll);
    expect(group.filePaths, _contents.keys.map(pathOf).toSet());

    expect(
      (await project.undoProjectCommand(group)).status,
      THProjectUndoStatus.done,
    );
    expect(contents(), _contents);
    expect(tab.content, _contents['a.th']);
    expect(tab.isDirty, isTrue);
    expect(onDisk(), replaced);
    expect(project.dirtyFilePaths, group.filePaths);

    expect(
      (await project.undoProjectCommand(group, redo: true)).status,
      THProjectUndoStatus.done,
    );
    expect(contents(), replaced);
    expect(project.dirtyFilePaths, isEmpty);
  });

  test('leaves out the files it skipped', () async {
    final THProjectSearchReplacePreflight preflight = (await search
        .prepareReplaceAll())!;

    project.registerTextContentChange(
      canonicalPath: pathOf('a.th'),
      content: '${_contents['a.th']}# note\n',
      expectedProjectEpoch: project.projectEpoch,
      expectedRootPath: project.rootConfigPath,
    );

    final THProjectSearchReplaceReport report = await search.executeReplaceAll(
      preflight,
    );

    expect(report.skipped, hasLength(1));
    expect(project.undoGroups.single.filePaths, <String>{
      pathOf('thconfig'),
      pathOf('b.th'),
    });
  });
}
