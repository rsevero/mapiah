// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_error_dialog.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

const String _pickerErrorMessage = 'picker refused the initial directory';

/// A platform file picker that fails the way the Windows one did in #48:
/// it throws before showing any dialog.
class _ThrowingFilePicker extends FilePickerPlatform {
  int pickFileCalls = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    pickFileCalls++;

    throw PlatformException(code: 'error', message: _pickerErrorMessage);
  }
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  Future<BuildContext> pumpAndGetContext(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: mpLocator.mpGeneralController.mainWindow.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    return tester.element(find.byType(Scaffold));
  }

  _ThrowingFilePicker installThrowingPicker() {
    final FilePickerPlatform previous = FilePickerPlatform.instance;
    final _ThrowingFilePicker picker = _ThrowingFilePicker();

    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = previous);

    return picker;
  }

  void expectFilePickerErrorDialog() {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    expect(find.byType(MPErrorDialog), findsOneWidget);

    /// MPErrorDialog renders its title and messages as one rich text.
    expect(
      find.textContaining(
        appLocalizations.filePickerErrorTitle,
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(_pickerErrorMessage, findRichText: true),
      findsOneWidget,
    );
  }

  setUpAll(() async {
    await mpLocator.mpSettingsController.initialized;
  });

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  group('file picker errors are shown to the user (#48)', () {
    testWidgets('Open project shows an error dialog', (
      WidgetTester tester,
    ) async {
      final BuildContext context = await pumpAndGetContext(tester);
      final _ThrowingFilePicker picker = installThrowingPicker();

      /// The picker checks its initial directory with real file system I/O.
      await tester.runAsync(() => MPDialogAux.pickProjectFile(context));
      await tester.pumpAndSettle();

      expect(picker.pickFileCalls, 1);
      expectFilePickerErrorDialog();
    });

    testWidgets('the executable picker shows an error dialog', (
      WidgetTester tester,
    ) async {
      final BuildContext context = await pumpAndGetContext(tester);
      final _ThrowingFilePicker picker = installThrowingPicker();
      String? pickedPath = 'not called';

      await tester.runAsync(() async {
        pickedPath = await MPDialogAux.pickExecutableFilePath(
          context,
          dialogTitle: 'Therion executable',
        );
      });
      await tester.pumpAndSettle();

      expect(picker.pickFileCalls, 1);
      expect(pickedPath, isNull);
      expectFilePickerErrorDialog();
    });

    testWidgets('the image/XVI picker shows an error dialog', (
      WidgetTester tester,
    ) async {
      final BuildContext context = await pumpAndGetContext(tester);
      final _ThrowingFilePicker picker = installThrowingPicker();
      PickImageFileReturn? result;

      await tester.runAsync(() async {
        result = await MPDialogAux.pickImageFile(context);
      });
      await tester.pumpAndSettle();

      expect(picker.pickFileCalls, 1);
      expect(result?.type, PickImageFileReturnType.empty);
      expectFilePickerErrorDialog();
    });
  });
}
