// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class MPDirectoryAux {
  static Directory _rootDirectory = Directory('');
  static bool _rootDirectorySet = false;

  static Future<Directory> get rootDirectory async {
    if (!_rootDirectorySet) {
      _rootDirectory = await getApplicationDocumentsDirectory();
      _rootDirectorySet = true;
    }
    return _rootDirectory;
  }

  static Future<Directory> config() async {
    final Directory rootDir = await rootDirectory;
    final Directory configDirectory = Directory(
      p.join(rootDir.path, mpMainDirectory, mpConfigDirectory),
    );

    await configDirectory.create(recursive: true);

    return configDirectory;
  }

  static Future<Directory> main() async {
    final Directory rootDir = await rootDirectory;
    final Directory mainDirectory = Directory(
      p.join(rootDir.path, mpMainDirectory),
    );

    await mainDirectory.create(recursive: true);

    return mainDirectory;
  }

  static Future<Directory> projects() async {
    final Directory rootDir = await rootDirectory;
    final Directory projectsDirectory = Directory(
      p.join(rootDir.path, mpMainDirectory, mpProjectsDirectory),
    );

    await projectsDirectory.create(recursive: true);

    return projectsDirectory;
  }

  static Directory? _autosaveDirectory;

  /// Replaces the auto save folder, so tests never write to the real one.
  /// Null goes back to the platform's folder.
  @visibleForTesting
  static set autosaveDirectoryForTesting(Directory? directory) {
    _autosaveDirectory = directory;
  }

  /// The folder for the auto save backups, created if needed: [mpAutosaveDirectory]
  /// inside the folder [autosaveBaseFor] gives for this platform.
  static Future<Directory> autosave() async {
    final Directory? cached = _autosaveDirectory;

    if (cached != null) {
      await cached.create(recursive: true);

      return cached;
    }

    final String applicationSupportPath =
        (await getApplicationSupportDirectory()).path;
    final Map<String, String> environment = MPPlatform.environment;
    final String base = autosaveBaseFor(
      platform: MPPlatform.operatingSystem,
      environment: environment,
      applicationSupportPath: applicationSupportPath,
      home: environment['HOME'] ?? environment['USERPROFILE'] ?? '',
    );

    if (MPPlatform.isWindows && (base == applicationSupportPath)) {
      MPLog.instance.w(
        'Auto save backups in $applicationSupportPath: Local AppData not found',
      );
    }

    final Directory directory = Directory(p.join(base, mpAutosaveDirectory));

    await directory.create(recursive: true);
    _autosaveDirectory = directory;

    return directory;
  }

  /// `$XDG_CONFIG_HOME`, by default `<home>/.config`, for what the user
  /// chooses. As the XDG Base Directory spec says, an empty or relative value
  /// is ignored.
  static String xdgConfigHome(
    Map<String, String> environment, {
    required String home,
  }) => _absoluteOr(
    environment['XDG_CONFIG_HOME'],
    p.posix.join(home, '.config'),
  );

  /// `$XDG_STATE_HOME`, by default `<home>/.local/state`, for what Mapiah
  /// remembers by itself. An empty or relative value is ignored.
  static String xdgStateHome(
    Map<String, String> environment, {
    required String home,
  }) => _absoluteOr(
    environment['XDG_STATE_HOME'],
    p.posix.join(home, '.local', 'state'),
  );

  static String _absoluteOr(String? path, String fallback) =>
      ((path != null) && p.posix.isAbsolute(path)) ? path : fallback;

  /// The folder that holds [mpAutosaveDirectory] on [platform] (as
  /// `Platform.operatingSystem` names it), following each platform's rules
  /// for application files (auto save plan, decision 3):
  /// * Linux: `$XDG_STATE_HOME/<mpApplicationID>`, by default
  ///   `<home>/.local/state/<mpApplicationID>`. As the XDG Base Directory
  ///   spec says, an empty or relative `XDG_STATE_HOME` is ignored.
  /// * Windows: [applicationSupportPath], which `path_provider` puts in
  ///   Roaming AppData, moved to Local AppData with the same subfolders.
  ///   Falls back to [applicationSupportPath] when `APPDATA` or
  ///   `LOCALAPPDATA` is missing or the path isn't under `APPDATA`.
  /// * macOS and anything else: [applicationSupportPath].
  ///
  /// Pure, so tests cover every platform on any machine.
  static String autosaveBaseFor({
    required String platform,
    required Map<String, String> environment,
    required String applicationSupportPath,
    required String home,
  }) {
    switch (platform) {
      case 'linux':
        return p.posix.join(
          xdgStateHome(environment, home: home),
          mpApplicationID,
        );
      case 'windows':
        final String appData = environment['APPDATA'] ?? '';
        final String localAppData = environment['LOCALAPPDATA'] ?? '';

        if (appData.isEmpty ||
            localAppData.isEmpty ||
            !p.windows.isWithin(appData, applicationSupportPath)) {
          return applicationSupportPath;
        }

        return p.windows.join(
          localAppData,
          p.windows.relative(applicationSupportPath, from: appData),
        );
      default:
        return applicationSupportPath;
    }
  }

  /// Returns [candidate] as an absolute, normalized path to an existing
  /// directory, fit to be a file picker's `initialDirectory`, or null.
  ///
  /// On Windows the native picker hands `initialDirectory` to
  /// `SHCreateItemFromParsingName`, which only accepts absolute paths with
  /// backslash separators to existing items: anything else (a relative path
  /// like `./`, a directory since removed) throws before the dialog shows.
  /// Null lets the picker open in the operating system's default directory.
  ///
  /// The existence check runs asynchronously, so a directory on an
  /// unreachable network share doesn't freeze the UI. If it takes longer
  /// than [timeout], the result is null: the check itself may keep running
  /// in the background, but nothing waits for it.
  static Future<String?> pickerInitialDirectory(
    String? candidate, {
    Duration timeout = mpPickerInitialDirectoryCheckTimeout,
  }) async {
    if ((candidate == null) || candidate.trim().isEmpty) {
      return null;
    }

    final String normalized = p.normalize(p.absolute(candidate.trim()));

    try {
      final bool exists = await Directory(normalized)
          .exists()
          .timeout(timeout, onTimeout: () => false);

      return exists ? normalized : null;
    } on FileSystemException {
      return null;
    }
  }

  static String getDefaultLineEnding() {
    if (MPPlatform.isWindows) {
      return '\r\n';
    } else {
      return '\n'; // Linux and macOS
    }
  }

  /// Resolves [filename] against the directory of [referencePath] into an
  /// absolute, normalized path.
  ///
  /// Deliberately avoids [p.canonicalize], which lowercases paths on Windows:
  /// resolved paths are opened and rebased into paths written back to TH2
  /// files, so the user's letter case must be kept.
  ///
  /// [pathContext] defaults to the current platform's context; tests pass a
  /// Windows or POSIX context to exercise both styles on any host.
  static String getResolvedPath(
    String referencePath,
    String filename, {
    p.Context? pathContext,
  }) {
    final p.Context context = pathContext ?? p.context;
    final String resolvedPath = context.normalize(
      context.absolute(
        context.isAbsolute(filename)
            ? filename
            : context.join(context.dirname(referencePath), filename),
      ),
    );

    return resolvedPath;
  }

  /// Rewrites a relative asset path so it still points to the same target
  /// after the referencing TH2 file is saved elsewhere.
  ///
  /// An absolute [filename] is returned verbatim when [oldReferencePath] is
  /// absolute, because moving the TH2 file does not change what it points at.
  static String rebaseRelativePath({
    required String oldReferencePath,
    required String newReferencePath,
    required String filename,
    p.Context? pathContext,
  }) {
    final p.Context context = pathContext ?? p.context;

    if (context.isAbsolute(filename)) {
      if (!context.isAbsolute(oldReferencePath)) {
        return relativePathFromReferencePath(
          targetPath: filename,
          referencePath: newReferencePath,
          pathContext: context,
        );
      }

      return filename;
    }

    final String resolvedPath = getResolvedPath(
      oldReferencePath,
      filename,
      pathContext: context,
    );

    return relativePathFromReferencePath(
      targetPath: resolvedPath,
      referencePath: newReferencePath,
      pathContext: context,
    );
  }

  /// [path] with `/` separators where the path context, by default the
  /// platform's, is Windows, which accepts both `\` and `/`. Elsewhere `\`
  /// is an ordinary file name character and [path] is returned unchanged.
  ///
  /// Therion takes the directory of an included file, against which the
  /// file's own relative paths resolve, only up to its last `/`, so paths
  /// written into Therion files use `/` on every platform.
  static String forwardSlashPath(String path, {p.Context? pathContext}) {
    final p.Context context = pathContext ?? p.context;

    if (context.style != p.Style.windows) {
      return path;
    }

    return path.replaceAll('\\', '/');
  }

  /// Returns [targetPath] relative to the directory of [referencePath], with
  /// `/` separators and a leading `./` or `../`.
  ///
  /// Uses the platform context's [p.Context.relative], which compares paths
  /// case-insensitively on Windows and understands drive letters. When the
  /// target is on a different drive than the reference, no relative path
  /// exists and the absolute target is returned unchanged.
  static String relativePathFromReferencePath({
    required String targetPath,
    required String referencePath,
    p.Context? pathContext,
  }) {
    final p.Context context = pathContext ?? p.context;
    final String normalizedTargetPath = context.normalize(
      context.absolute(targetPath),
    );
    final String normalizedReferenceDirectory = context.dirname(
      context.normalize(context.absolute(referencePath)),
    );
    final String rawRelativePath = context.relative(
      normalizedTargetPath,
      from: normalizedReferenceDirectory,
    );

    if (context.isAbsolute(rawRelativePath)) {
      return rawRelativePath;
    }

    final String relativePath = rawRelativePath.replaceAll('\\', '/');

    if (relativePath.startsWith('./') || relativePath.startsWith('../')) {
      return relativePath;
    }

    return './$relativePath';
  }
}
