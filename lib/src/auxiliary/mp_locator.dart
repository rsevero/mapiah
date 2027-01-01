// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/painters/helpers/th2_element_type_preview_cache.dart';
import 'package:mapiah/src/painters/th2_element_type_icon_painter.dart';
import 'package:mapiah/src/auxiliary/mp_default_file_system_native.dart'
    if (dart.library.js_interop) 'mp_default_file_system_web.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_project_tree_view_controller.dart';
import 'package:mapiah/src/controllers/mp_recent_projects_controller.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_telemetry_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_search_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MPLocator {
  static final MPLocator _instance = MPLocator._internal();

  factory MPLocator() {
    return _instance;
  }

  MPLocator._internal();

  final MPGeneralController mpGeneralController = MPGeneralController();
  final MPTelemetryController mpTelemetryController = MPTelemetryController();
  final THProjectController thProjectController = THProjectController();

  /// Asks before unsaved changes are dropped. Its prompt is set by the app.
  final MPUnsavedChangesGuard mpUnsavedChangesGuard = MPUnsavedChangesGuard();

  MPSettingsController? _mpSettingsController;
  MPProjectTreeViewController? _mpProjectTreeViewController;
  MPRecentProjectsController? _mpRecentProjectsController;
  MPAutosaveController? _mpAutosaveController;
  THProjectTreeUIController? _thProjectTreeUIController;
  THProjectSearchController? _thProjectSearchController;
  THProjectUnincludedFilesController? _thProjectUnincludedFilesController;
  TH2ElementTypePreviewCache<TH2ElementTypePreviewKey>?
  _th2ElementTypePreviewCache;

  MPSettingsController get mpSettingsController =>
      _mpSettingsController ??= MPSettingsController();

  /// How the open project is shown in the project tree.
  MPProjectTreeViewController get mpProjectTreeViewController =>
      _mpProjectTreeViewController ??= MPProjectTreeViewController(
        settingsController: mpSettingsController,
        projectController: thProjectController,
      );

  /// The recently opened projects, read from the settings once they load.
  MPRecentProjectsController get mpRecentProjectsController =>
      _mpRecentProjectsController ??= MPRecentProjectsController(
        settingsController: mpSettingsController,
      );

  /// Writes the auto save backups. Started by the app, once the settings
  /// load; see `docs/plans/2026-12-08-auto-save-backups.md`.
  MPAutosaveController get mpAutosaveController =>
      _mpAutosaveController ??= MPAutosaveController(
        settingsController: mpSettingsController,
        generalController: mpGeneralController,
        projectController: thProjectController,
      );

  MPIDEBridgeController? _mpIDEBridgeController;

  /// The live link with an IDE, created when Mapiah is started with
  /// `--ide_bridge`; see `docs/plans/2026-12-10-ide-bridge.md`.
  MPIDEBridgeController get mpIDEBridgeController =>
      _mpIDEBridgeController ??= MPIDEBridgeController();

  /// [mpIDEBridgeController] if it was created, without creating it: `null`
  /// unless Mapiah was started with `--ide_bridge`.
  MPIDEBridgeController? get mpIDEBridgeControllerIfCreated =>
      _mpIDEBridgeController;

  /// Makes [controller] the IDE bridge controller, as `main` does when
  /// Mapiah is started with `--ide_bridge`, or removes it with `null`: for
  /// tests that link a controller of their own. File edit controllers keep
  /// their disk line maps only while one is set.
  @visibleForTesting
  void setIDEBridgeControllerForTesting(MPIDEBridgeController? controller) {
    _mpIDEBridgeController = controller;
  }

  THProjectTreeUIController get thProjectTreeUIController =>
      _thProjectTreeUIController ??= THProjectTreeUIController();

  THProjectSearchController get thProjectSearchController =>
      _thProjectSearchController ??= THProjectSearchController();

  /// The `.th` and `.th2` files in the project folder that the project
  /// doesn't read.
  THProjectUnincludedFilesController get thProjectUnincludedFilesController =>
      _thProjectUnincludedFilesController ??=
          THProjectUnincludedFilesController();

  /// The app-wide cache of element-tree type previews, created when the
  /// first icon paints.
  TH2ElementTypePreviewCache<TH2ElementTypePreviewKey>
  get th2ElementTypePreviewCache => _th2ElementTypePreviewCache ??=
      TH2ElementTypePreviewCache<TH2ElementTypePreviewKey>();

  /// Disposes the type preview cache, if created. Unmount every type icon
  /// first; a later [th2ElementTypePreviewCache] read creates a new cache.
  void disposeTH2ElementTypePreviewCache() {
    _th2ElementTypePreviewCache?.dispose();
    _th2ElementTypePreviewCache = null;
  }

  final MPLog mpLog = MPLog.instance;

  late AppLocalizations appLocalizations;

  /// The files and directories Mapiah reads and writes: the computer's disk
  /// on Linux, macOS and Windows, an empty one in memory on the web. Set it
  /// once, at startup, before any file is read. Parsers and controllers
  /// take an optional file system that defaults to it, so a test passes its
  /// own instead of changing this one.
  MPFileSystem mpFileSystem = mpDefaultFileSystem();

  /// What shows the workspace windows. Tests set a fake.
  MPWindowHost mpWindowHost = const MPSingleWindowHost();

  void resetAppLocalizations(BuildContext context) {
    appLocalizations = AppLocalizations.of(context);
  }
}
