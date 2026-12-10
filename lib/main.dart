// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_settings_migration_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_reload_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

// /// For mobx debugging with spy().
// import 'package:mobx/mobx.dart';

MPLocator? _mpLocator;

MPLocator get mpLocator => _mpLocator ??= MPLocator();

/// Restores the desktop window before building Mapiah's widget tree.
Future<void> _initializeDesktopWindow() async {
  if (!Platform.isLinux && !Platform.isMacOS && !Platform.isWindows) {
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
  /// When the window gets the focus back, a file the project misses may
  /// have been created meanwhile, in another program.
  AppLifecycleListener(
    onExitRequested: controller.handleExitRequest,
    onResume: () =>
        unawaited(mpLocator.thProjectController.recheckMissingFiles()),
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
MPIDEBridgeEndpoint? _prepareIDEBridge(String? optionValue) {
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
  bridge.raiseWindow = _raiseDesktopWindow;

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
    token: Platform.environment[mpIDEBridgeTokenEnvironmentVariable] ?? '',
  );
}

void main(List<String> arguments) {
  final List<String> positionalFiles = <String>[];
  String? thConfigFile;
  String? therionRunParametersArg;
  final List<String> th2Files = <String>[];

  // Parse command line arguments
  for (int i = 0; i < arguments.length; i++) {
    final String arg = arguments[i];

    if (arg == '--thconfig') {
      if (thConfigFile != null) {
        print(
          'Error: Multiple --thconfig parameters provided. Only one is allowed.',
        );
        exit(1);
      }
      if (i + 1 < arguments.length) {
        thConfigFile = arguments[i + 1];
        i++; // Skip next argument as it's the value
      } else {
        print('Error: --thconfig requires a file path.');
        exit(1);
      }
    } else if (arg == '--th2') {
      if ((i + 1) < arguments.length) {
        th2Files.add(arguments[i + 1]);
        i++; // Skip next argument as it's the value
      } else {
        print('Error: --th2 requires a file path.');
        exit(1);
      }
    } else if (arg == '--therion_run_parameters') {
      if ((i + 1) < arguments.length) {
        therionRunParametersArg = arguments[i + 1];
        i++; // Skip next argument as it's the value
      } else {
        print('Error: --therion_run_parameters requires a value.');
        exit(1);
      }
    } else if (arg == mpIDEBridgeOption) {
      // Its value is read by MPIDEBridgeEndpoint.optionValue.
      i++;
    } else if (!arg.startsWith('-')) {
      /// Files given without a flag, as file managers pass them: see
      /// `docs/plans/2026-12-13-file-associations.md`, decision 5.
      positionalFiles.add(arg);
    }
  }

  // Ignore positional args if named args are used
  if (th2Files.isNotEmpty) {
    positionalFiles.clear();
  }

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
      WidgetsFlutterBinding.ensureInitialized();

      /// Before the settings controller exists: it reads the settings file
      /// this may copy (`docs/plans/2026-12-08-single-app-id.md`).
      MPSettingsMigrationAux.migrateLinuxSettingsIfNeeded();

      // Wait for settings initialization (reads config file and SharedPreferences)
      await mpLocator.mpSettingsController.initialized;
      await _initializeDesktopWindow();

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

      final MPIDEBridgeEndpoint? ideBridgeEndpoint = _prepareIDEBridge(
        MPIDEBridgeEndpoint.optionValue(arguments),
      );

      runApp(
        MapiahApp(
          positionalFilePaths: positionalFiles,
          th2FilePaths: th2Files,
          thConfigFilePath: thConfigFile,
        ),
      );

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
    return Observer(
      builder: (context) {
        mpLocator.mpSettingsController.getTrigger(MPSettingID.Main_LocaleID);

        return MaterialApp(
          navigatorKey: mpLocator.mpGeneralController.mainWindow.navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Color.fromARGB(255, 0xe2, 0x5b, 0x30),
              dynamicSchemeVariant: DynamicSchemeVariant.content,
            ),
            iconButtonTheme: IconButtonThemeData(
              style: ButtonStyle(
                padding: WidgetStateProperty.all<EdgeInsets>(
                  EdgeInsets.symmetric(horizontal: 0),
                ),
              ),
            ),
          ),
          // darkTheme: ThemeData(
          //   useMaterial3: true,
          //   colorScheme: MaterialTheme.darkScheme().toColorScheme(),
          // ),
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          locale: mpLocator.mpSettingsController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (BuildContext context, Widget? child) {
            // markdown_widget still imports package:flutter/material.dart.
            // ignore: deprecated_member_use
            return MaterialUiCompatibilityBridge(child: child!);
          },
          home: TH2FileTabsPage(
            positionalFilePaths: positionalFilePaths,
            th2FilePaths: th2FilePaths,
            thConfigFilePath: thConfigFilePath,
          ),
        );
      },
    );
  }
}
