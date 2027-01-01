// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_system_open_files_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_window_title.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_aux.dart';
import 'package:mapiah/src/widgets/mp_telemetry_consent_dialog.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

/// The main window's page: the startup work (crash recovery, the files and
/// project from the command line, the telemetry consent and the update
/// check) around the main window's `MPWorkspaceWindowWidget`. See
/// `docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`.
class TH2FileTabsPage extends StatefulWidget {
  /// Files given without a flag, as file managers pass them.
  final List<String> positionalFilePaths;
  final List<String> th2FilePaths;
  final String? thConfigFilePath;
  final MPPickProjectAndRunTherion? pickProjectAndRunTherion;
  final MPRerunTherionForOpenProject? rerunTherionForOpenProject;

  const TH2FileTabsPage({
    super.key,
    this.positionalFilePaths = const <String>[],
    this.th2FilePaths = const <String>[],
    this.thConfigFilePath,
    this.pickProjectAndRunTherion,
    this.rerunTherionForOpenProject,
  });

  @override
  State<TH2FileTabsPage> createState() => _TH2FileTabsPageState();
}

class _TH2FileTabsPageState extends State<TH2FileTabsPage> {
  ReactionDisposer? _disposeTitle;

  @override
  void initState() {
    super.initState();

    /// The Multiwindow build's host follows the titles of all its windows.
    if (!mpMultiWindowBuild) {
      final MPWorkspaceWindowController window =
          mpLocator.mpGeneralController.mainWindow;

      _disposeTitle = reaction<MPWindowTitleState>(
        (_) => MPWindowTitleAux.stateOf(window),
        (MPWindowTitleState _) => mpLocator.mpWindowHost.updateTitle(window),
      );
    }

    /// Before the startup takes the pending files: from then on macOS sends
    /// new ones at once.
    MPSystemOpenFilesAux.listen(
      MPDialogAux.openSystemFiles,
      onOpenCommandLine: MPDialogAux.openReceivedCommandLine,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _runStartupFileActions();

      /// Command lines later launches sent while this Mapiah was starting:
      /// see `docs/plans/2026-12-13-file-associations.md`, decision 13.
      for (final MPReceivedCommandLine commandLine
          in await MPSystemOpenFilesAux.takePendingCommandLines()) {
        await MPDialogAux.openReceivedCommandLine(commandLine);
      }

      if (!mounted) {
        return;
      }

      /// The startup dialogs may have taken the focus.
      mpLocator.mpGeneralController.mainWindow.requestTabFocus();

      if (!mpDebugTelemetrySkipConsent &&
          (mpDebugTelemetryAlwaysShowConsent ||
              !mpLocator.mpSettingsController.isBoolSet(
                MPSettingID.Main_TelemetryConsent,
              ))) {
        await MPTelemetryConsentDialog.show(context);
      }

      if (!mounted) {
        return;
      }

      /// The Multiwindow build says that it runs as a single window under
      /// Linux X11. After the telemetry consent, which would hide it.
      if (mpMultiWindowBuild && MPMultiWindowAux.isSingleWindowFallback) {
        await MPDialogAux.showSingleWindowNotice(context);
      }

      MPDialogAux.checkForUpdates();
    });
  }

  Future<void> _runStartupFileActions() async {
    final bool isTherionDebugLog1Enabled =
        mpLocator.mpSettingsController.isTherionDebugLog1Enabled;

    /// Crash recovery comes first: a project opened after it would close
    /// the recovered tabs. See `docs/plans/2026-12-08-auto-save-backups.md`,
    /// decision 11.
    final String? recoveredProjectRootPath =
        await MPAutosaveRecoveryAux.runAtStartup(context);

    if (!mounted) {
      return;
    }

    // Handle --th2 files (named argument)
    if (widget.th2FilePaths.isNotEmpty) {
      if (isTherionDebugLog1Enabled) {
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix opening TH2 files from startup '
          'arguments: ${widget.th2FilePaths.join(' | ')} '
          'currentDirectory=${Directory.current.path}',
        );
      }

      for (final String filePath in widget.th2FilePaths) {
        /// A `.th` given with `--th2` opens as a project without a
        /// configuration file, not as a broken canvas tab.
        if (MPOpenFileAux.kindOf(filePath) == MPOpenFileKind.th2) {
          await _openTH2FileFromPath(filePath);

          continue;
        }

        if (recoveredProjectRootPath != null) {
          await _skipCommandLineProject(filePath, recoveredProjectRootPath);

          continue;
        }

        await mpLocator.thProjectController.openProject(
          filePath,
          rootShape: MPOpenFileAux.shapeForPath(filePath),
        );
      }
    }

    // Handle --thconfig file (named argument)
    if (widget.thConfigFilePath != null) {
      if (isTherionDebugLog1Enabled) {
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix startup launch mode=--thconfig '
          'path=${widget.thConfigFilePath} '
          'currentDirectory=${Directory.current.path}',
        );
      }

      if (!mounted) {
        return;
      }

      /// A `.th2` opens as a tab, which can't lose recovered work.
      if ((recoveredProjectRootPath != null) &&
          (MPOpenFileAux.kindOf(widget.thConfigFilePath!) !=
              MPOpenFileKind.th2)) {
        await _skipCommandLineProject(
          widget.thConfigFilePath!,
          recoveredProjectRootPath,
        );

        return;
      }

      await MPDialogAux.runTherionAndOpenProjectInBackground(
        context,
        widget.thConfigFilePath!,
      );

      return;
    }

    /// Files given without a flag, and on macOS the files Finder sent before
    /// Mapiah was ready: see `docs/plans/2026-12-13-file-associations.md`,
    /// decisions 5 and 8.
    final List<String> positionalFilePaths = <String>[
      ...widget.positionalFilePaths,
      ...await MPSystemOpenFilesAux.takePendingFiles(),
    ];

    if (positionalFilePaths.isEmpty || widget.th2FilePaths.isNotEmpty) {
      return;
    }

    final MPStartupFiles startupFiles = MPOpenFileAux.startupFilesFrom(
      positionalFilePaths,
    );

    for (final String th2Path in startupFiles.th2Paths) {
      if (isTherionDebugLog1Enabled) {
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix startup launch mode=positional-th2 '
          'path=$th2Path '
          'currentDirectory=${Directory.current.path}',
        );
      }
      await _openTH2FileFromPath(th2Path);
    }

    for (final String skippedPath in startupFiles.skippedProjectPaths) {
      mpLocator.mpLog.i(
        'Startup: not opening $skippedPath, '
        '${startupFiles.projectPath} is the project.',
      );
    }

    final String? projectPath = startupFiles.projectPath;

    if (projectPath == null) {
      return;
    }

    if (isTherionDebugLog1Enabled) {
      mpLocator.mpLog.i(
        '$mpTherionStartupDebugPrefix '
        'startup launch mode=positional-thconfig '
        'path=$projectPath '
        'currentDirectory=${Directory.current.path}',
      );
    }

    if (!mounted) {
      return;
    }

    if (recoveredProjectRootPath != null) {
      await _skipCommandLineProject(projectPath, recoveredProjectRootPath);

      return;
    }

    /// Opened as from the project picker: no Therion run, and no message
    /// for a `.th` (decisions 10 and 11).
    await mpLocator.thProjectController.openProject(
      projectPath,
      rootShape: MPOpenFileAux.shapeForPath(projectPath),
    );
  }

  /// The command line named [commandLineProject], but the recovery opened
  /// [recoveredProjectRootPath] with unsaved work in it. Opening another
  /// project now would only ask about that work, so it isn't opened; a
  /// message says so, unless it is the same project.
  Future<void> _skipCommandLineProject(
    String commandLineProject,
    String recoveredProjectRootPath,
  ) async {
    final String? skippedProject =
        MPAutosaveRecoveryAux.skippedCommandLineProject(
          commandLineProject,
          recoveredProjectRootPath,
        );

    if ((skippedProject == null) || !mounted) {
      return;
    }

    await MPAutosaveRecoveryAux.showMessage(
      context,
      mpLocator.appLocalizations.autosaveRecoveryCommandLineProjectSkipped(
        skippedProject,
      ),
    );
  }

  Future<void> _openTH2FileFromPath(String filePath) async {
    try {
      mpLocator.mpGeneralController.openStandaloneTH2File(filePath);
    } catch (e) {
      mpLocator.mpLog.e('Error opening file: $e');
    }
  }

  @override
  void dispose() {
    _disposeTitle?.call();
    MPSystemOpenFilesAux.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    mpLocator.resetAppLocalizations(context);
    MPTextToUser.initialize();

    // Also after a change of language.
    mpLocator.mpWindowHost.updateTitle(
      mpLocator.mpGeneralController.mainWindow,
    );

    return MPWorkspaceWindowWidget(
      window: mpLocator.mpGeneralController.mainWindow,
      pickProjectAndRunTherion: widget.pickProjectAndRunTherion,
      rerunTherionForOpenProject: widget.rerunTherionForOpenProject,
    );
  }
}
