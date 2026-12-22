// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// Helpers for showing the recent projects list.
class MPRecentProjectsAux {
  /// The home folder abbreviated as `~` in [displayFolder]: `HOME` on Linux
  /// and macOS, none on Windows.
  static String? get platformHome {
    if (MPPlatform.isWindows) {
      return null;
    }

    return MPPlatform.environment['HOME'];
  }

  /// The folder of the project file [path], with [home] written as
  /// [mpRecentProjectsHomeFolderAbbreviation]. Without a [home] the folder
  /// is shown as it is.
  static String displayFolder(
    String path, {
    required String? home,
    p.Context? pathContext,
  }) {
    final p.Context context = pathContext ?? p.context;
    final String folder = context.dirname(path);

    if ((home == null) || home.isEmpty) {
      return folder;
    }

    final String normalizedHome = context.normalize(home);

    if (context.equals(folder, normalizedHome)) {
      return mpRecentProjectsHomeFolderAbbreviation;
    }

    if (context.isWithin(normalizedHome, folder)) {
      return context.join(
        mpRecentProjectsHomeFolderAbbreviation,
        context.relative(folder, from: normalizedHome),
      );
    }

    return folder;
  }
}
