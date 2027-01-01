// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_widgets_binding.dart';
import 'package:mapiah/src/auxiliary/mp_win32_console.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// What Mapiah writes in the terminal it was started from, in the language of
/// the system: the settings, which can name another one, aren't read yet.
class MPCommandLineOutputAux {
  MPCommandLineOutputAux._();

  static AppLocalizations get _appLocalizations => lookupAppLocalizations(
    basicLocaleListResolution(
      ui.PlatformDispatcher.instance.locales,
      AppLocalizations.supportedLocales,
    ),
  );

  /// Writes the version or the help [commandLine] asks for and quits, without
  /// showing a window.
  static Future<void> writeInformationAndExit(MPCommandLine commandLine) async {
    String text;

    if (commandLine.asksForHelp) {
      text = _appLocalizations.commandLineHelp;
    } else {
      MPWidgetsBinding.ensureInitialized();

      final PackageInfo info = await PackageInfo.fromPlatform();

      text = versionText(info.version, isMultiWindowBuild: mpMultiWindowBuild);
    }

    await _write(stdout, text);
    exit(0);
  }

  static String versionText(
    String version, {
    required bool isMultiWindowBuild,
  }) =>
      '${isMultiWindowBuild ? mpMultiWindowApplicationName : mpApplicationName}'
      ' $version';

  /// Says which options Mapiah doesn't know. It ignores them.
  static Future<void> writeUnknownOptions(List<String> options) async {
    final AppLocalizations appLocalizations = _appLocalizations;

    await _write(
      stderr,
      options.map(appLocalizations.commandLineUnknownOption).join('\n'),
    );
  }

  static Future<void> writeError(String message) => _write(stderr, message);

  /// Without a terminal, as when started from a menu on Windows, there may be
  /// nowhere to write to.
  static Future<void> _write(IOSink sink, String text) async {
    try {
      sink.writeln(text);
      await sink.flush();
    } on Object catch (_) {
      /// On Windows, [sink] only works when the launch sends it to a file, a
      /// pipe or another device. Otherwise writing to it fails before anything
      /// is written. Its [StdioType] doesn't tell: it is then a pipe too.
      if (Platform.isWindows) {
        MPWin32Console.write(text);
      }
    }
  }
}
