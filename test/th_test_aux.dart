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

  /// Deletes [directory] and everything in it, if it exists.
  ///
  /// On Windows a folder can't be deleted while it or a file in it is still
  /// open. A widget test leaves a file open when it starts a real read, such
  /// as loading a `.th2` file, inside its fake clock and ends before letting
  /// it finish: the read stalls with its file open. Linux deletes the
  /// folder anyway, so there the files of [directory] this process still has open are
  /// looked up first and reported as the failure Windows would give. Let
  /// such reads finish before the test ends, as `settleTH2Loads` and
  /// `settleTH2Load` (`th2_element_tree_test_aux.dart`) do.
  static void deleteTempDirectory(Directory directory) {
    if (!directory.existsSync()) {
      return;
    }

    final List<String> openPaths = openPathsInside(directory);

    if (openPaths.isNotEmpty) {
      throw StateError(
        'Files or folders still open in ${directory.path}, which Windows '
        'would refuse to delete; let the reads that opened them finish before the test '
        'ends: ${openPaths.join(', ')}',
      );
    }

    directory.deleteSync(recursive: true);
  }

  /// The paths in [directory] this process has open, as `/proc/self/fd`
  /// lists them on Linux; none elsewhere.
  static List<String> openPathsInside(Directory directory) {
    final Directory descriptors = Directory('/proc/self/fd');

    if (!Platform.isLinux || !descriptors.existsSync()) {
      return const <String>[];
    }

    final String folder = directory.resolveSymbolicLinksSync();
    final List<String> openPaths = <String>[];

    /// Not following links: each entry is a link to an open file, and one
    /// may close while the folder is listed, as the listing's own does.
    final List<FileSystemEntity> entries;

    try {
      entries = descriptors.listSync(followLinks: false);
    } on FileSystemException {
      return const <String>[];
    }

    for (final FileSystemEntity descriptor in entries) {
      final String target;

      try {
        target = Link(descriptor.path).targetSync();
      } on FileSystemException {
        continue;
      }

      if ((target == folder) || target.startsWith('$folder/')) {
        openPaths.add(target);
      }
    }

    return openPaths;
  }

  static String testPath(String filename) {
    return "./test/auxiliary/$filename";
  }

  static bool areCommandOptionsMapsEquivalent({
    required LinkedHashMap<THCommandOptionType, THCommandOption>
    firstOptionsMap,
    required LinkedHashMap<THCommandOptionType, THCommandOption>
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
    required LinkedHashMap<String, THAttrCommandOption> firstAttrOptionsMap,
    required LinkedHashMap<String, THAttrCommandOption> secondAttrOptionsMap,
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
