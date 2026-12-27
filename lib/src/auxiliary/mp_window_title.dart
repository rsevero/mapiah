// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:path/path.dart' as p;

const MethodChannel _windowSizeMethodChannel = MethodChannel(
  'flutter/windowsize',
);

const String _setWindowTitleMethod = 'setWindowTitle';

/// Updates the desktop window title when the plugin is available.
Future<void> mpSetWindowTitleIfAvailable(String title) async {
  try {
    await _windowSizeMethodChannel.invokeMethod<void>(
      _setWindowTitleMethod,
      title,
    );
  } on MissingPluginException {
    // Widget tests do not register desktop plugins, so ignore missing handlers.
  } on PlatformException {
    // Ignore unsupported platform/plugin failures outside desktop runtime.
  }
}

/// What a window's title tells: its active file, null with no tab, and
/// whether any of its files has unsaved changes.
typedef MPWindowTitleState = ({String? activeFilename, bool hasUnsavedFiles});

/// The titles of the workspace windows, of the regular build and of the
/// Multiwindow one. The unsaved mark starts the title on Linux and Windows;
/// on macOS it is the dot on the close button instead: see
/// `MPDesktopAux.setDocumentEdited`.
class MPWindowTitleAux {
  MPWindowTitleAux._();

  /// Tracked by MobX: a reaction on it runs when the title must change.
  static MPWindowTitleState stateOf(MPWorkspaceWindowController window) => (
    activeFilename: window.activeFilename,
    hasUnsavedFiles: MPLocator().mpGeneralController.hasUnsavedFilesIn(window),
  );

  /// The title of the regular build's window: "`<file name>` - Mapiah", or
  /// only the file's name on macOS, whose windows don't show the program's.
  static String titleFor(MPWorkspaceWindowController window) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final MPWindowTitleState state = stateOf(window);
    final String? filename = state.activeFilename;

    if (filename == null) {
      return _withUnsavedMark(appLocalizations.appTitle, state);
    }

    final String basename = p.basename(filename);

    return _withUnsavedMark(
      (defaultTargetPlatform == TargetPlatform.macOS)
          ? basename
          : appLocalizations.appTitleWithFile(basename),
      state,
    );
  }

  /// "`<file name>` — Mapiah Multiwindow (experimental)", or the build's name
  /// with no tab. The main window's title also says it is the main one.
  static String multiWindowTitleFor(MPWorkspaceWindowController window) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final MPWindowTitleState state = stateOf(window);
    final String? filename = state.activeFilename;

    if (filename == null) {
      return _withUnsavedMark(
        window.isMainWindow
            ? appLocalizations.appTitleMultiWindowMain
            : appLocalizations.appTitleMultiWindow,
        state,
      );
    }

    final String basename = p.basename(filename);

    return _withUnsavedMark(
      window.isMainWindow
          ? appLocalizations.appTitleMultiWindowMainWithFile(basename)
          : appLocalizations.appTitleMultiWindowWithFile(basename),
      state,
    );
  }

  static String _withUnsavedMark(String title, MPWindowTitleState state) =>
      (state.hasUnsavedFiles && (defaultTargetPlatform != TargetPlatform.macOS))
      ? '$mpUnsavedTitleMark$title'
      : title;
}
