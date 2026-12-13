// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
class MPTherionCache {
  static String? _cachedSearchedTherionExecutablePath;

  /// Changes on every clear. A check of the Therion executable takes it when
  /// it starts and caches its result only if it is still the same when the
  /// check ends: a clear in between, as when the executable path setting
  /// changes, makes the check's result out of date.
  static int _generation = 0;

  static String? get cachedSearchedTherionExecutablePath =>
      _cachedSearchedTherionExecutablePath;

  static int get generation => _generation;

  static void clearSearchedTherionExecutablePathCache() {
    _cachedSearchedTherionExecutablePath = null;
    _generation++;
  }

  /// Caches [executablePath], unless [generation] is given and a clear
  /// happened since it was taken.
  static void cacheSearchedTherionExecutablePath(
    String executablePath, {
    int? generation,
  }) {
    if ((generation != null) && (generation != _generation)) {
      return;
    }

    final String trimmed = executablePath.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _cachedSearchedTherionExecutablePath = trimmed;
  }
}
