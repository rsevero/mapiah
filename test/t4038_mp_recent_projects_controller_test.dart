// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_recent_projects_controller.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

/// Open recent projects plan (§4.1, §5): the setting and the list.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  /// An absolute path on every platform.
  String project(String name) =>
      p.join(p.current, 'projects', name, 'thconfig');

  void useStoredValues(Map<String, Object> values) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(values);
  }

  setUp(() => useStoredValues(<String, Object>{}));

  Future<MPSettingsController> freshSettings() async {
    final MPSettingsController settings = MPSettingsController();

    await settings.initialized;

    return settings;
  }

  Future<MPRecentProjectsController> freshList(
    MPSettingsController settings,
  ) async {
    final MPRecentProjectsController controller = MPRecentProjectsController(
      settingsController: settings,
    );

    await controller.loaded;

    return controller;
  }

  void recordAll(MPRecentProjectsController controller, int count) {
    for (int i = 0; i < count; i++) {
      controller.recordOpened(project('p$i'));
    }
  }

  group('Recent projects setting', () {
    test('is 5 by default', () async {
      final MPSettingsController settings = await freshSettings();

      expect(settings.recentProjectsCount, mpRecentProjectsDefaultCount);
      expect(settings.recentProjectsCount, 5);
    });

    test('clamps stored values to 1–20', () async {
      final MPSettingsController settings = await freshSettings();

      settings.setInt(MPSettingID.Main_RecentProjectsCount, 0);
      expect(settings.recentProjectsCount, 1);

      settings.setInt(MPSettingID.Main_RecentProjectsCount, 21);
      expect(settings.recentProjectsCount, 20);

      settings.setInt(MPSettingID.Main_RecentProjectsCount, 8);
      expect(settings.recentProjectsCount, 8);
    });

    test('has the range 1–20', () {
      expect(MPSettingID.intRanges[MPSettingID.Main_RecentProjectsCount], (
        min: 1,
        max: 20,
      ));
    });
  });

  group('MPRecentProjectsController', () {
    test('recording puts a path first', () async {
      final MPRecentProjectsController controller = await freshList(
        await freshSettings(),
      );

      controller.recordOpened(project('a'));
      controller.recordOpened(project('b'));

      expect(controller.paths, <String>[project('b'), project('a')]);
    });

    test('recording a path again moves it to the top without repeating '
        'it', () async {
      final MPRecentProjectsController controller = await freshList(
        await freshSettings(),
      );

      controller.recordOpened(project('a'));
      controller.recordOpened(project('b'));
      controller.recordOpened(project('c'));
      controller.recordOpened(project('a'));

      expect(controller.paths, <String>[
        project('a'),
        project('c'),
        project('b'),
      ]);
    });

    test('keeps 5 by default, dropping the oldest', () async {
      final MPRecentProjectsController controller = await freshList(
        await freshSettings(),
      );

      recordAll(controller, 7);

      expect(controller.paths, <String>[
        for (int i = 6; i >= 2; i--) project('p$i'),
      ]);
    });

    test('keeps 8 with the setting at 8', () async {
      final MPSettingsController settings = await freshSettings();

      settings.setInt(MPSettingID.Main_RecentProjectsCount, 8);

      final MPRecentProjectsController controller = await freshList(settings);

      recordAll(controller, 10);

      expect(controller.paths, hasLength(8));
      expect(controller.paths.first, project('p9'));
      expect(controller.paths.last, project('p2'));
    });

    test('lowering the setting and trimming drops the oldest; raising it '
        "doesn't bring them back", () async {
      final MPSettingsController settings = await freshSettings();
      final MPRecentProjectsController controller = await freshList(settings);

      recordAll(controller, 5);
      settings.setInt(MPSettingID.Main_RecentProjectsCount, 2);
      controller.trimToCount();

      expect(controller.paths, <String>[project('p4'), project('p3')]);
      expect(
        settings.getStringListWithDefault(MPSettingID.Internal_RecentProjects),
        <String>[project('p4'), project('p3')],
      );

      settings.setInt(MPSettingID.Main_RecentProjectsCount, 5);
      controller.trimToCount();

      expect(controller.paths, <String>[project('p4'), project('p3')]);
    });

    test('clear empties the list', () async {
      final MPSettingsController settings = await freshSettings();
      final MPRecentProjectsController controller = await freshList(settings);

      recordAll(controller, 3);
      controller.clear();

      expect(controller.paths, isEmpty);
      expect(
        settings.getStringListWithDefault(MPSettingID.Internal_RecentProjects),
        isEmpty,
      );
    });

    test(
      'the list is saved to Internal_RecentProjects and loaded back',
      () async {
        final MPRecentProjectsController controller = await freshList(
          await freshSettings(),
        );

        controller.recordOpened(project('a'));
        controller.recordOpened(project('b'));

        // A new settings controller reads the same stored preferences.
        final MPRecentProjectsController reloaded = await freshList(
          await freshSettings(),
        );

        expect(reloaded.paths, <String>[project('b'), project('a')]);
      },
    );

    test(
      'relative and repeated stored paths are dropped when loading',
      () async {
        useStoredValues(<String, Object>{
          MPSettingID.Internal_RecentProjects.name: <String>[
            project('a'),
            p.join('relative', 'thconfig'),
            '',
            project('b'),
            project('a'),
          ],
        });

        final MPRecentProjectsController controller = await freshList(
          await freshSettings(),
        );

        expect(controller.paths, <String>[project('a'), project('b')]);
      },
    );

    test('loading trims a stored list longer than the setting', () async {
      useStoredValues(<String, Object>{
        MPSettingID.Main_RecentProjectsCount.name: 2,
        MPSettingID.Internal_RecentProjects.name: <String>[
          project('a'),
          project('b'),
          project('c'),
        ],
      });

      final MPRecentProjectsController controller = await freshList(
        await freshSettings(),
      );

      expect(controller.paths, <String>[project('a'), project('b')]);
    });

    test(
      'a project recorded before the settings load is kept, first',
      () async {
        useStoredValues(<String, Object>{
          MPSettingID.Internal_RecentProjects.name: <String>[
            project('a'),
            project('b'),
          ],
        });

        final MPSettingsController settings = MPSettingsController();
        final MPRecentProjectsController controller =
            MPRecentProjectsController(settingsController: settings);

        controller.recordOpened(project('b'));
        await controller.loaded;

        expect(controller.paths, <String>[project('b'), project('a')]);
        expect(
          settings.getStringListWithDefault(
            MPSettingID.Internal_RecentProjects,
          ),
          <String>[project('b'), project('a')],
        );
      },
    );
  });
}
