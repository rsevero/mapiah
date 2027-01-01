// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mobx/mobx.dart';

/// How the open project is shown in the project tree: as the user last chose
/// for that project or, without a choice, as the `ProjectTree_DefaultView`
/// setting says.
///
/// The choices are kept only in the `Internal_ProjectTreeViews` setting, one
/// text per project, the one changed last at the end: the view's name, a
/// colon and the path of the project's root file. See
/// `docs/plans/2027-01-01-project-file-locations.md`, decisions 15 and 16.
class MPProjectTreeViewController {
  final MPSettingsController _settingsController;

  final THProjectController _projectController;

  /// Whether the settings were read. Observed by [view], which changes then.
  final Observable<bool> _isLoaded = Observable<bool>(false);

  /// Completes once the settings were read. No choice is kept before that.
  late final Future<void> loaded;

  MPProjectTreeViewController({
    required MPSettingsController settingsController,
    required THProjectController projectController,
  }) : _settingsController = settingsController,
       _projectController = projectController {
    loaded = _load();
  }

  Future<void> _load() async {
    await _settingsController.initialized;
    runInAction(() => _isLoaded.value = true);
  }

  /// How the open project is shown, or how a new one would be without one
  /// open. Observable.
  MPProjectTreeView get view {
    if (!_isLoaded.value) {
      return MPProjectTreeView.projectStructure;
    }

    /// Read for MobX: the settings themselves aren't observable.
    _settingsController
      ..getTrigger(MPSettingID.Internal_ProjectTreeViews)
      ..getTrigger(MPSettingID.ProjectTree_DefaultView);

    return _choices()[_projectController.rootConfigPath] ??
        (_settingsController.getEnumWithDefault(
          MPSettingID.ProjectTree_DefaultView,
        ) as MPProjectTreeView);
  }

  /// Shows the open project the other way, and remembers it. Does nothing
  /// without a project.
  void toggle() => choose(switch (view) {
    MPProjectTreeView.projectStructure => MPProjectTreeView.folder,
    MPProjectTreeView.folder => MPProjectTreeView.projectStructure,
  });

  /// Shows the open project as [view] says, and remembers it, even when it
  /// is the default, which may change. Does nothing without a project.
  void choose(MPProjectTreeView view) {
    final String rootPath = _projectController.rootConfigPath;

    if (!_isLoaded.value || rootPath.isEmpty) {
      return;
    }

    _save(
      _choices()
        ..remove(rootPath)
        ..[rootPath] = view,
    );
  }

  /// The root file [oldPath] of a project was renamed to [newPath]: its
  /// choice goes with it.
  void moveChoice(String oldPath, String newPath) =>
      _passChoice(oldPath, newPath, keepsOld: false);

  /// The root file [oldPath] of a project was saved as [newPath], now the
  /// root file. The old file stays on disk, and keeps its choice too.
  void copyChoice(String oldPath, String newPath) =>
      _passChoice(oldPath, newPath, keepsOld: true);

  void _passChoice(String oldPath, String newPath, {required bool keepsOld}) {
    if (!_isLoaded.value || (oldPath == newPath)) {
      return;
    }

    final Map<String, MPProjectTreeView> choices = _choices();
    final MPProjectTreeView? choice = choices[oldPath];
    final bool hadNewChoice = choices.remove(newPath) != null;

    if ((choice == null) && !hadNewChoice) {
      return;
    }

    if (choice != null) {
      if (!keepsOld) {
        choices.remove(oldPath);
      }

      choices[newPath] = choice;
    }

    _save(choices);
  }

  /// The stored choices by root file, the one changed last at the end.
  /// Entries this version can't read are left out.
  Map<String, MPProjectTreeView> _choices() {
    final Map<String, MPProjectTreeView> choices =
        <String, MPProjectTreeView>{};
    final Map<String, MPProjectTreeView> viewsByName = MPProjectTreeView.values
        .asNameMap();

    for (final String entry in _settingsController.getStringListWithDefault(
      MPSettingID.Internal_ProjectTreeViews,
    )) {
      final int separator = entry.indexOf(mpProjectTreeViewSeparator);

      if (separator < 0) {
        continue;
      }

      final MPProjectTreeView? view =
          viewsByName[entry.substring(0, separator)];
      final String rootPath = entry.substring(
        separator + mpProjectTreeViewSeparator.length,
      );

      if ((view != null) && rootPath.isNotEmpty) {
        choices[rootPath] = view;
      }
    }

    return choices;
  }

  /// Stores [choices], without the oldest beyond [mpProjectTreeViewsMaxCount].
  void _save(Map<String, MPProjectTreeView> choices) {
    final List<String> entries = <String>[
      for (final MapEntry<String, MPProjectTreeView> choice in choices.entries)
        '${choice.value.name}$mpProjectTreeViewSeparator${choice.key}',
    ];
    final int excess = entries.length - mpProjectTreeViewsMaxCount;

    _settingsController.setStringList(
      MPSettingID.Internal_ProjectTreeViews,
      (excess > 0) ? entries.sublist(excess) : entries,
    );
  }
}
