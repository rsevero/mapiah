// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class THTestAux {
  static bool _isInitialized = false;

  static bool ensureTestEnvironment() {
    if (_isInitialized) {
      return true;
    }

    _isInitialized = true;
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    // Running fc-list inside a widget test's fake clock leaves a timer
    // pending, and its fonts aren't loaded in tests anyway.
    MPFontAux.platformMonospacedFamiliesLoader = () async => const <String>[];
    // A timer between font checks would still be pending in tests that
    // pump the settings page without settling.
    MPFontAux.waitBeforeEachCheck = () async {};
    return true;
  }

  /// Deletes [directory] and everything in it, if it exists. On Windows a
  /// folder can't be deleted while anything still has it open, such as the
  /// project folder scan for unincluded files, which runs in an isolate of
  /// its own and may still be listing the folder when a test ends: there the
  /// deletion is tried again for a while before its error is rethrown.
  static void deleteTempDirectory(Directory directory) {
    const int maxAttempts = 50;
    const Duration waitBetweenAttempts = Duration(milliseconds: 100);

    for (int attempt = 1; ; attempt++) {
      if (!directory.existsSync()) {
        return;
      }

      try {
        directory.deleteSync(recursive: true);

        return;
      } on FileSystemException {
        if (!Platform.isWindows || (attempt >= maxAttempts)) {
          rethrow;
        }

        sleep(waitBetweenAttempts);
      }
    }
  }

  static String testPath(String filename) {
    return "./test/auxiliary/$filename";
  }

  static bool areCommandOptionsMapsEquivalent({
    required SplayTreeMap<THCommandOptionType, THCommandOption> firstOptionsMap,
    required SplayTreeMap<THCommandOptionType, THCommandOption>
    secondOptionsMap,
    int parentMPID = 1,
    String originalLineInTH2File = '',
  }) {
    final int firstLength = firstOptionsMap.length;
    final int secondLength = secondOptionsMap.length;

    if (firstLength != secondLength) {
      return false;
    }

    for (final MapEntry<THCommandOptionType, THCommandOption> firstEntry
        in firstOptionsMap.entries) {
      final THCommandOptionType optionType = firstEntry.key;

      if (!secondOptionsMap.containsKey(optionType)) {
        return false;
      }

      final THCommandOption firstOption = firstEntry.value;
      final THCommandOption secondOption = secondOptionsMap[optionType]!;

      final THCommandOption normalizedFirstOption = firstOption.copyWith(
        parentMPID: parentMPID,
        originalLineInTH2File: originalLineInTH2File,
      );
      final THCommandOption normalizedSecondOption = secondOption.copyWith(
        parentMPID: parentMPID,
        originalLineInTH2File: originalLineInTH2File,
      );

      if (normalizedFirstOption != normalizedSecondOption) {
        return false;
      }
    }

    return true;
  }

  static bool areAttrCommandOptionsMapsEquivalent({
    required SplayTreeMap<String, THAttrCommandOption> firstAttrOptionsMap,
    required SplayTreeMap<String, THAttrCommandOption> secondAttrOptionsMap,
    int parentMPID = 1,
    String originalLineInTH2File = '',
  }) {
    final int firstLength = firstAttrOptionsMap.length;
    final int secondLength = secondAttrOptionsMap.length;

    if (firstLength != secondLength) {
      return false;
    }

    for (final MapEntry<String, THAttrCommandOption> firstEntry
        in firstAttrOptionsMap.entries) {
      final String attrName = firstEntry.key;

      if (!secondAttrOptionsMap.containsKey(attrName)) {
        return false;
      }

      final THAttrCommandOption firstAttrOption = firstEntry.value;
      final THAttrCommandOption secondAttrOption =
          secondAttrOptionsMap[attrName]!;

      final THAttrCommandOption normalizedFirstAttrOption = firstAttrOption
          .copyWith(
            parentMPID: parentMPID,
            originalLineInTH2File: originalLineInTH2File,
          );
      final THAttrCommandOption normalizedSecondAttrOption = secondAttrOption
          .copyWith(
            parentMPID: parentMPID,
            originalLineInTH2File: originalLineInTH2File,
          );

      if (normalizedFirstAttrOption != normalizedSecondAttrOption) {
        return false;
      }
    }

    return true;
  }
}

// Initialize shared prefs for tests on import to avoid per-test boilerplate.
// ignore: unused_element
final bool _thTestAuxInit = THTestAux.ensureTestEnvironment();
