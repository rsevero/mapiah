// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_project_tree_view_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_as_result.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// How each project is shown in the project tree
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 3.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final MPProjectTreeViewController views = locator.mpProjectTreeViewController;

  const MPProjectTreeView structure = MPProjectTreeView.projectStructure;
  const MPProjectTreeView folder = MPProjectTreeView.folder;

  late Directory tempDir;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.join(tempDir.path, name)),
  );

  List<String> stored() => locator.mpSettingsController
      .getStringListWithDefault(MPSettingID.Internal_ProjectTreeViews);

  void store(List<String> entries) => locator.mpSettingsController
      .setStringList(MPSettingID.Internal_ProjectTreeViews, entries);

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    await views.loaded;
    locator.mpSettingsController
      ..resetStringList(MPSettingID.Internal_ProjectTreeViews)
      ..resetEnum(MPSettingID.ProjectTree_DefaultView);
    tempDir = TH2TextModeTestAux.tempDirectory();

    for (final String name in <String>['one.thconfig', 'two.thconfig']) {
      File(inTemp(name)).writeAsStringSync('source cave.th\n');
    }

    File(inTemp('cave.th')).writeAsStringSync('survey cave\nendsurvey\n');
  });

  tearDown(() async {
    await locator.thProjectUnincludedFilesController.scansFinished();
    project.closeProject();
    locator.mpGeneralController.reset();
    locator.mpRecentProjectsController.clear();
    locator.mpSettingsController
      ..resetStringList(MPSettingID.Internal_ProjectTreeViews)
      ..resetEnum(MPSettingID.ProjectTree_DefaultView);
  });

  test('each project keeps its own choice, also after it is closed', () async {
    await project.openProject(inTemp('one.thconfig'));
    expect(views.view, structure);

    views.toggle();
    expect(views.view, folder);

    await project.openProject(inTemp('two.thconfig'));
    expect(views.view, structure);

    await project.openProject(inTemp('one.thconfig'));
    expect(views.view, folder);

    views.toggle();
    expect(views.view, structure);
    expect(stored(), <String>['projectStructure:${inTemp('one.thconfig')}']);
  });

  test('without a project there is nothing to change', () {
    views.toggle();

    expect(views.view, structure);
    expect(stored(), isEmpty);
  });

  test('the default setting changes only the projects without a choice, '
      'at once', () async {
    final List<MPProjectTreeView> seen = <MPProjectTreeView>[];
    final ReactionDisposer dispose = autorun((_) => seen.add(views.view));

    addTearDown(dispose.call);

    await project.openProject(inTemp('one.thconfig'));
    locator.mpSettingsController.setEnum(
      MPSettingID.ProjectTree_DefaultView,
      folder,
    );
    expect(seen.last, folder);

    views.choose(folder);
    locator.mpSettingsController.setEnum(
      MPSettingID.ProjectTree_DefaultView,
      structure,
    );
    expect(seen.last, folder);

    views.toggle();
    expect(seen.last, structure);
  });

  test('the choice follows a rename of the root file', () async {
    await project.openProject(inTemp('one.thconfig'));
    views.choose(folder);
    await project.renameProjectFile(
      filePath: inTemp('one.thconfig'),
      newName: 'new.thconfig',
    );

    expect(project.rootConfigPath, inTemp('new.thconfig'));
    expect(views.view, folder);
    expect(stored(), <String>['folder:${inTemp('new.thconfig')}']);
  });

  test('after Save as of the root file, both files have the choice', () async {
    final String one = inTemp('one.thconfig');
    final String saved = inTemp('saved.thconfig');

    await project.openProject(one);
    views.choose(folder);

    final THTextFileSaveAsResult result = await project.saveTextProjectFileAs(
      oldCanonicalPath: one,
      newCanonicalPath: saved,
      requestedRevision: project.textRevisionOf(one),
      expectedProjectEpoch: project.projectEpoch,
      expectedRootPath: project.rootConfigPath,
    );

    expect(result.status, THTextFileSaveAsStatus.saved);
    expect(project.rootConfigPath, saved);
    expect(views.view, folder);
    expect(stored(), <String>['folder:$one', 'folder:$saved']);
  });

  test('entries that can\'t be read are ignored', () async {
    store(<String>[
      'folder',
      'other:${inTemp('one.thconfig')}',
      'folder:',
      'folder:${inTemp('two.thconfig')}',
    ]);

    await project.openProject(inTemp('one.thconfig'));
    expect(views.view, structure);

    await project.openProject(inTemp('two.thconfig'));
    expect(views.view, folder);
  });

  test('only the projects changed last are kept', () async {
    store(<String>[
      for (int i = 0; i < mpProjectTreeViewsMaxCount; i++)
        'folder:/project$i/thconfig',
    ]);

    await project.openProject(inTemp('one.thconfig'));
    views.choose(folder);

    expect(stored(), hasLength(mpProjectTreeViewsMaxCount));
    expect(stored().first, 'folder:/project1/thconfig');
    expect(stored().last, 'folder:${inTemp('one.thconfig')}');
  });

  test('the settings page doesn\'t show the settings yet', () {
    expect(MPSettingID.Internal_ProjectTreeViews.isInSettingsPage, isFalse);
    expect(MPSettingID.ProjectTree_DefaultView.isInSettingsPage, isFalse);
    expect(MPSettingID.ProjectTree_SidebarWidth.isInSettingsPage, isTrue);
  });
}
