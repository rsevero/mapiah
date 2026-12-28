// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/auxiliary/mp_widgets_binding.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_output_aux.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_custom_mouse_cursor_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_settings_migration_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_aux.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_main.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_reload_dialog.dart';
import 'package:mapiah/src/widgets/mp_material_app_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

// /// For mobx debugging with spy().
// import 'package:mobx/mobx.dart';

MPLocator? _mpLocator;

MPLocator get mpLocator => _mpLocator ??= MPLocator();

/// When a window gets the focus back, a file the project misses may have
/// been created meanwhile, in another program.
void _recheckMissingFiles() {
  unawaited(mpLocator.thProjectController.recheckMissingFiles());
}

/// Restores the desktop window before building Mapiah's widget tree.
Future<void> _initializeDesktopWindow() async {
  if (!MPPlatform.isLinux && !MPPlatform.isMacOS && !MPPlatform.isWindows) {
    return;
  }

  final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform();
  final MPWindowPlacementController controller = MPWindowPlacementController(
    settingsController: mpLocator.mpSettingsController,
    platformWindow: platformWindow,
    onError: (String message, Object error, StackTrace stackTrace) {
      mpLocator.mpLog.e(message, error: error, stackTrace: stackTrace);
    },
  );

  /// Quitting asks about every file with unsaved changes first, however
  /// the quit comes: see `docs/plans/2026-12-07-unsaved-changes-guard.md`.
  controller.confirmClose = mpLocator.mpUnsavedChangesGuard.confirmDiscardAll;

  /// A confirmed quit no longer needs the auto save backups.
  controller.onQuitConfirmed = mpLocator.mpAutosaveController.endSession;

  /// App exit requests (Cmd+Q and the Dock's Quit on macOS, and on some
  /// platforms the last window closing) don't reach the window's close
  /// handler. The listener registers itself with the binding, which keeps
  /// it for the app's lifetime.
  ///
  AppLifecycleListener(
    onExitRequested: controller.handleExitRequest,
    onResume: _recheckMissingFiles,
  );

  try {
    await controller.initialize();
  } on Object catch (error, stackTrace) {
    mpLocator.mpLog.e(
      'Failed to restore the desktop window placement',
      error: error,
      stackTrace: stackTrace,
    );

    try {
      await platformWindow.maximize();
    } on Object catch (fallbackError, fallbackStackTrace) {
      mpLocator.mpLog.e(
        'Failed to apply the default maximized window state',
        error: fallbackError,
        stackTrace: fallbackStackTrace,
      );
    }
  }
}

/// Raises Mapiah's window, for the IDE bridge's `window/focus`.
Future<void> _raiseDesktopWindow() async {
  final Window? window = WindowManager.instance.getCurrent();

  if (window == null) {
    return;
  }

  if (window.isMinimized) {
    window.restore();
  }
  window.show();
  window.focus();
}

/// Sets up the live link with an IDE when `--ide_bridge` names a loopback
/// endpoint, before any file loads. Returns the endpoint, or `null` when
/// there is no link. See `docs/plans/2026-12-10-ide-bridge.md`.
///
/// [raisesWithWindowManager] is false in the Multiwindow build, which
/// doesn't initialize window_manager: there the IDE's `window/focus` raises
/// the active window through the window host.
MPIDEBridgeEndpoint? _prepareIDEBridge(
  String? optionValue, {
  required bool raisesWithWindowManager,
}) {
  if (optionValue == null) {
    return null;
  }

  final MPIDEBridgeEndpoint? endpoint = MPIDEBridgeEndpoint.tryParse(
    optionValue,
  );

  if (endpoint == null) {
    mpLocator.mpLog.w(
      'IDE bridge: ignoring "$optionValue": not a loopback host:port',
    );

    return null;
  }

  final MPIDEBridgeController bridge = mpLocator.mpIDEBridgeController;

  bridge.confirmReload = MPIDEBridgeReloadDialog.prompt;
  bridge.raiseWindow = raisesWithWindowManager
      ? _raiseDesktopWindow
      : () async => mpLocator.mpWindowHost.activate(
          mpLocator.mpGeneralController.activeWindow,
        );

  return endpoint;
}

/// Connects to the IDE once the window shows. A failure is only logged.
Future<void> _startIDEBridge(MPIDEBridgeEndpoint endpoint) async {
  final MPIDEBridgeController bridge = mpLocator.mpIDEBridgeController;

  try {
    bridge.clientVersion = (await PackageInfo.fromPlatform()).version;
  } on Object catch (error) {
    mpLocator.mpLog.w('IDE bridge: no version to report', error: error);
  }

  await bridge.start(
    endpoint: endpoint,
    token: MPPlatform.environment[mpIDEBridgeTokenEnvironmentVariable] ?? '',
  );
}

Future<void> main(List<String> arguments) async {
  late final MPCommandLine commandLine;

  try {
    commandLine = MPCommandLineAux.parse(arguments);
  } on MPCommandLineException catch (e) {
    await MPCommandLineOutputAux.writeError(e.message);
    exit(1);
  }

  if (commandLine.asksForHelp || commandLine.asksForVersion) {
    await MPCommandLineOutputAux.writeInformationAndExit(commandLine);
  }

  if (commandLine.unknownOptions.isNotEmpty) {
    await MPCommandLineOutputAux.writeUnknownOptions(
      commandLine.unknownOptions,
    );
  }

  /// Files given without a flag, as file managers pass them: see
  /// `docs/plans/2026-12-13-file-associations.md`, decision 5.
  final List<String> positionalFiles = commandLine.positionalFiles;
  final List<String> th2Files = commandLine.th2Files;
  final String? thConfigFile = commandLine.thConfigFile;
  final String? therionRunParametersArg = commandLine.therionRunParameters;

  // /// For mobx debugging with spy().
  // mainContext.config = mainContext.config.clone(
  //   isSpyEnabled: true,
  // );
  // mainContext.spy((spyEvent) {
  //   switch (spyEvent.type) {
  //     case 'action':
  //       print('Action: ${spyEvent}');
  //     // case 'transaction':
  //     //   print('Transaction: ${spyEvent.name}');
  //     case 'reaction':
  //       print('Reaction: ${spyEvent.name}');
  //     case 'computed':
  //       print('Computed: ${spyEvent}');
  //     // case 'error':
  //     //   print('Error: ${spyEvent.name}');
  //     default:
  //     // print('Unknown: $spyEvent');
  //   }
  //   // Uncomment and modify the following lines as needed for debugging:
  //   // print("Spy event: $spyEvent");
  //   // if (spyEvent.type == 'compute') {
  //   //   print('Compute: ${spyEvent.name}');
  //   // }
  // });

  runZonedGuarded(
    () async {
      /// The Mapiah Multiwindow build shows real windows, except under Linux
      /// X11, where Flutter's multi-window code crashes: there it runs as a
      /// single window, as the regular build does. See
      /// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
      final bool isMultiWindow =
          mpMultiWindowBuild &&
          MPMultiWindowAux.canShowMultipleWindows(
            isLinux: MPPlatform.isLinux,
            environment: MPPlatform.environment,
          );

      if (mpMultiWindowBuild) {
        MPMultiWindowAux.isSingleWindowFallback = !isMultiWindow;

        /// Before the binding exists: it creates the windowing owner.
        if (isMultiWindow) {
          mpEnableWindowing();
        }
      }

      MPWidgetsBinding.ensureInitialized();

      /// The macOS app isn't sandboxed, so it doesn't have the entitlements
      /// file_picker asks for before every dialog. Does nothing elsewhere.
      await FilePicker.skipEntitlementsChecks();

      /// Before the settings controller exists: it reads the settings from the
      /// store this sets.
      MPSettingsMigrationAux.useLinuxSettingsStoreIfNeeded();

      // Wait for settings initialization (reads config file and SharedPreferences)
      await mpLocator.mpSettingsController.initialized;

      /// `window_manager` doesn't reach the windows of Flutter's
      /// multi-window code: the Multiwindow build handles its main window's
      /// close itself.
      if (!(mpMultiWindowBuild && isMultiWindow)) {
        await _initializeDesktopWindow();
      }

      /// Backups run in the background; a failure only turns them off.
      unawaited(mpLocator.mpAutosaveController.start());

      final bool isTherionDebugLog1Enabled =
          mpLocator.mpSettingsController.isTherionDebugLog1Enabled;

      if (isTherionDebugLog1Enabled) {
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix rawArguments=${arguments.join(' | ')}',
        );
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix parsed positionalFiles=${positionalFiles.join(' | ')} '
          'thConfigFilePath=$thConfigFile '
          'th2Files=${th2Files.join(' | ')} '
          'currentDirectory=${Directory.current.path}',
        );
      }

      if (therionRunParametersArg != null) {
        mpLocator.mpSettingsController.setString(
          MPSettingID.Therion_RunParameters,
          therionRunParametersArg,
        );
      }

      unawaited(mpLocator.mpTelemetryController.initialize());

      // /// For layout debugging.
      // debugPaintSizeEnabled = true;

      FlutterError.onError = (FlutterErrorDetails details) {
        if (isMultiWindow &&
            MPMultiWindowAux.isTextInputOfClosedWindowError(
              details.exception,
            )) {
          mpLocator.mpLog.d('Text input of a closed window ignored.');

          return;
        }

        FlutterError.presentError(details);
        MPDialogAux.showUnhandledErrorDialog(details.exception, details.stack);
      };

      ui.PlatformDispatcher.instance.onError =
          (Object error, StackTrace stack) {
            MPDialogAux.showUnhandledErrorDialog(error, stack);
            return true;
          };

      // Finds the fonts the text editor can use while the app is idle, so
      // the settings page lists them as soon as it opens.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(MPFontAux.findMonospacedFamilies());
      });

      final bool runsMultiWindow = mpMultiWindowBuild && isMultiWindow;
      final MPIDEBridgeEndpoint? ideBridgeEndpoint = _prepareIDEBridge(
        MPIDEBridgeEndpoint.optionValue(arguments),
        raisesWithWindowManager: !runsMultiWindow,
      );

      /// Not in the Multiwindow build: under Linux, plugins can't reach the
      /// window the pointer is in, so the cursor wouldn't change. The constant
      /// is in the condition, instead of using [runsMultiWindow], because that
      /// made Dart's compiler crash in the release build for macOS:
      /// https://github.com/flutter/flutter/issues/191575.
      if (!(mpMultiWindowBuild && isMultiWindow)) {
        MPCustomMouseCursorAux.register(
          devicePixelRatio:
              ui.PlatformDispatcher.instance.views.first.devicePixelRatio,
        );
      }

      MPMenuBarController().start();

      if (runsMultiWindow) {
        mpRunMultiWindowApp(
          buildMainWindowHome: () => TH2FileTabsPage(
            positionalFilePaths: positionalFiles,
            th2FilePaths: th2Files,
            thConfigFilePath: thConfigFile,
          ),
          onResume: _recheckMissingFiles,
        );
      } else {
        runApp(
          MapiahApp(
            positionalFilePaths: positionalFiles,
            th2FilePaths: th2Files,
            thConfigFilePath: thConfigFile,
          ),
        );
      }

      if (ideBridgeEndpoint != null) {
        WidgetsBinding.instance.addPostFrameCallback((Duration _) {
          unawaited(_startIDEBridge(ideBridgeEndpoint));
        });
      }
    },
    (Object error, StackTrace stack) {
      MPDialogAux.showUnhandledErrorDialog(error, stack);
    },
  );
}

class MapiahApp extends StatelessWidget {
  final List<String> positionalFilePaths;
  final List<String> th2FilePaths;
  final String? thConfigFilePath;

  const MapiahApp({
    super.key,
    this.positionalFilePaths = const <String>[],
    this.th2FilePaths = const <String>[],
    this.thConfigFilePath,
  });

  @override
  Widget build(BuildContext context) {
    return MPMaterialAppWidget(
      navigatorKey: mpLocator.mpGeneralController.mainWindow.navigatorKey,
      home: TH2FileTabsPage(
        positionalFilePaths: positionalFilePaths,
        th2FilePaths: th2FilePaths,
        thConfigFilePath: thConfigFilePath,
      ),
    );
  }
}
