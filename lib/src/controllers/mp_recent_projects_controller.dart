// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'mp_recent_projects_controller.g.dart';

class MPRecentProjectsController = MPRecentProjectsControllerBase
    with _$MPRecentProjectsController;

/// The recently opened projects and files: the canonical paths of the
/// projects' root files (a `thconfig`, or a `.th` opened without one) and of
/// the `.th2` files opened on their own, from the most recently opened to
/// the oldest, each once, at most
/// [MPSettingsControllerBase.recentProjectsCount] of them. Kept in the
/// `Internal_RecentProjects` setting, whose name stays so that stored lists
/// carry over.
///
/// See `docs/plans/2026-12-07-open-recent-projects.md` and
/// `docs/plans/2026-12-09-open-loose-th-th2-files.md`.
abstract class MPRecentProjectsControllerBase with Store {
  MPRecentProjectsControllerBase({MPSettingsController? settingsController})
    : _settingsController =
          settingsController ?? mpLocator.mpSettingsController {
    loaded = _load();
  }

  final MPSettingsController _settingsController;

  /// Completes once the stored list was read. Projects recorded before that
  /// are kept, ahead of the stored ones.
  late final Future<void> loaded;

  bool _isLoaded = false;

  @readonly
  ObservableList<String> _paths = ObservableList<String>();

  Future<void> _load() async {
    await _settingsController.initialized;

    runInAction(() {
      final List<String> stored = _settingsController.getStringListWithDefault(
        MPSettingID.Internal_RecentProjects,
      );

      _replacePaths(<String>[..._paths, ...stored]);
      _isLoaded = true;
      _save();
    });
  }

  /// Puts [canonicalPath] first, removing its older entry, and drops the
  /// oldest beyond the setting. The system's list of recent files gets it
  /// too.
  @action
  void recordOpened(String canonicalPath) {
    MPDesktopAux.addRecentFile(canonicalPath);
    _replacePaths(<String>[canonicalPath, ..._paths]);
    _save();
  }

  /// The file [oldPath] is now [newPath], in the same place of the list. The
  /// system's list gets the new one.
  @action
  void moveFile(String oldPath, String newPath) {
    if (!_paths.contains(oldPath)) {
      return;
    }

    MPDesktopAux.addRecentFile(newPath);
    _replacePaths(<String>[
      for (final String path in _paths) (path == oldPath) ? newPath : path,
    ]);
    _save();
  }

  /// Drops the oldest entries beyond the setting, after it changes.
  @action
  void trimToCount() {
    _replacePaths(_paths.toList());
    _save();
  }

  @action
  void clear() {
    _paths.clear();
    _save();
  }

  /// Sets the list to [candidates] without relative or empty paths and
  /// repeats (the first is kept), trimmed to the setting.
  void _replacePaths(List<String> candidates) {
    final int count = _settingsController.recentProjectsCount;
    final List<String> cleaned = <String>[];

    for (final String path in candidates) {
      if (cleaned.length >= count) {
        break;
      }

      if (path.isEmpty || !p.isAbsolute(path) || cleaned.contains(path)) {
        continue;
      }

      cleaned.add(path);
    }

    _paths
      ..clear()
      ..addAll(cleaned);
  }

  void _save() {
    if (!_isLoaded) {
      return;
    }

    _settingsController.setStringList(
      MPSettingID.Internal_RecentProjects,
      _paths.toList(),
    );
  }
}
