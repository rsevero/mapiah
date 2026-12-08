// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports
import 'package:flutter/src/foundation/_features.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/spike/mp_multi_window_spike.dart';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';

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

  /// App exit requests (Cmd+Q and the Dock's Quit on macOS, and on some
  /// platforms the last window closing) don't reach the window's close
  /// handler. The listener registers itself with the binding, which keeps
  /// it for the app's lifetime.
  AppLifecycleListener(onExitRequested: controller.handleExitRequest);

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

void main(List<String> arguments) {
  String? fileToRead;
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
    } else if (!arg.startsWith('-')) {
      // Backward compatibility: first non-flag argument
      fileToRead ??= arg;
    }
  }

  // Merge th2Files into fileToRead for backward compatibility handling
  if (th2Files.isNotEmpty) {
    fileToRead = null; // Ignore positional arg if named args are used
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
      isWindowingEnabled = true;
      WidgetsFlutterBinding.ensureInitialized();
      // Wait for settings initialization (reads config file and SharedPreferences)
      await mpLocator.mpSettingsController.initialized;
      if (Platform.environment['SPIKE_NO_WINDOW_MANAGER'] == null) {
        await _initializeDesktopWindow();
      }

      final bool isTherionDebugLog1Enabled =
          mpLocator.mpSettingsController.isTherionDebugLog1Enabled;

      if (isTherionDebugLog1Enabled) {
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix rawArguments=${arguments.join(' | ')}',
        );
        mpLocator.mpLog.i(
          '$mpTherionStartupDebugPrefix parsed mainFilePath=$fileToRead '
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

      final WindowController spikeMainWindow = WindowController(
        size: const Size(1200, 800),
        title: 'Mapiah (spike)',
        delegate: SpikeMainWindowDelegate(),
      );

      runWidget(
        WindowManager(
          initialWindows: <WindowEntry>[
            WindowEntry(
              controller: spikeMainWindow,
              builder: (BuildContext context) => MapiahApp(
                mainFilePath: fileToRead,
                th2FilePaths: th2Files,
                thConfigFilePath: thConfigFile,
              ),
            ),
          ],
        ),
      );
    },
    (Object error, StackTrace stack) {
      MPDialogAux.showUnhandledErrorDialog(error, stack);
    },
  );
}

class MapiahApp extends StatelessWidget {
  final String? mainFilePath;
  final List<String> th2FilePaths;
  final String? thConfigFilePath;

  const MapiahApp({
    super.key,
    this.mainFilePath,
    this.th2FilePaths = const <String>[],
    this.thConfigFilePath,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        mpLocator.mpSettingsController.getTrigger(MPSettingID.Main_LocaleID);

        return buildMapiahMaterialApp(
          navigatorKey: mpLocator.mpNavigatorKey,
          home: TH2FileTabsPage(
            mainFilePath: mainFilePath,
            th2FilePaths: th2FilePaths,
            thConfigFilePath: thConfigFilePath,
          ),
        );
      },
    );
  }
}

/// SPIKE: the MaterialApp configuration, shared by every window.
Widget buildMapiahMaterialApp({
  GlobalKey<NavigatorState>? navigatorKey,
  required Widget home,
}) {
  return Observer(
    builder: (BuildContext context) {
      mpLocator.mpSettingsController.getTrigger(MPSettingID.Main_LocaleID);

      return MaterialApp(
        navigatorKey: navigatorKey,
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
        home: home,
      );
    },
  );
}
