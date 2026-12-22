// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Finds and checks the fonts the text editor can use. Flutter can't list
/// installed fonts, but it draws an installed family by its name, so a
/// family is checked by measuring text drawn with it.
class MPFontAux {
  static final Map<String, bool> _isAvailableByFamily = <String, bool>{};
  static final Map<String, bool> _isMonospacedByFamily = <String, bool>{};
  static Future<void>? _findingMonospacedFamilies;

  /// Changes when [clearCaches] runs, so a search started before it stops
  /// instead of adding to the new list.
  static int _searchGeneration = 0;

  static final ValueNotifier<List<String>> _monospacedFamilies =
      ValueNotifier<List<String>>(const <String>[mpMonospaceFontFamily]);

  /// Lists the monospaced families the platform reports; tests replace it
  /// so they don't run `fc-list`.
  @visibleForTesting
  static Future<List<String>> Function() platformMonospacedFamiliesLoader =
      linuxMonospacedFamilies;

  /// Waits before each common family is checked, so the frames due are
  /// drawn between checks. Tests replace it so a page they pump without
  /// settling leaves no timer behind.
  @visibleForTesting
  static Future<void> Function() waitBeforeEachCheck = nextEventLoopTurn;

  /// Completes in a later turn of the event loop.
  static Future<void> nextEventLoopTurn() =>
      Future<void>.delayed(Duration.zero);

  /// How many texts were laid out to check fonts since [clearCaches], so
  /// tests can tell when fonts were checked.
  @visibleForTesting
  static int probeLayoutCount = 0;

  /// Forgets what was found, for tests that load fonts.
  @visibleForTesting
  static void clearCaches() {
    probeLayoutCount = 0;
    _isAvailableByFamily.clear();
    _isMonospacedByFamily.clear();
    _findingMonospacedFamilies = null;
    _searchGeneration++;
    _monospacedFamilies.value = const <String>[mpMonospaceFontFamily];
  }

  /// The fallback list to draw [family] with: the bundled font first, so a
  /// family that isn't installed, or lacks a glyph, draws in the bundled
  /// font instead of the platform's default, often proportional, one.
  static List<String> fallbackFor(String family) {
    if (family == mpMonospaceFontFamily) {
      return mpMonospaceFontFamilyFallback;
    }

    return <String>[mpMonospaceFontFamily, ...mpMonospaceFontFamilyFallback];
  }

  /// Whether [family] would draw text differently from the bundled font,
  /// that is, whether it is installed. A family is compared with one that
  /// can't exist, both falling back to the bundled font: if they measure
  /// the same, [family] wasn't found. The bundled family is always
  /// available.
  static bool isFontFamilyAvailable(String family) {
    if (family == mpMonospaceFontFamily) {
      return true;
    }

    return _isAvailableByFamily.putIfAbsent(
      family,
      () => !listEquals(
        _probeMetrics(family),
        _probeMetrics(mpFontProbeMissingFamily),
      ),
    );
  }

  /// Whether narrow and wide letters are equally wide in [family].
  static bool isMonospaced(String family) {
    return _isMonospacedByFamily.putIfAbsent(family, () {
      final double narrow = _width(family, mpFontMonospaceNarrowProbe);
      final double wide = _width(family, mpFontMonospaceWideProbe);

      return (narrow - wide).abs() <= mpFontMonospaceTolerance;
    });
  }

  /// The families of `fc-list` output, one font per line, each line listing
  /// the font's names separated by commas. Fontconfig escapes commas and
  /// other special characters in a name with a backslash.
  static List<String> parseFontconfigFamilies(String output) {
    final Set<String> families = <String>{};

    for (final String line in output.split('\n')) {
      final StringBuffer name = StringBuffer();
      bool isEscaped = false;

      void addName() {
        final String trimmed = name.toString().trim();

        if (trimmed.isNotEmpty) {
          families.add(trimmed);
        }
        name.clear();
      }

      for (final int rune in line.runes) {
        final String character = String.fromCharCode(rune);

        if (isEscaped) {
          name.write(character);
          isEscaped = false;
        } else if (character == r'\') {
          isEscaped = true;
        } else if (character == ',') {
          addName();
        } else {
          name.write(character);
        }
      }
      addName();
    }

    return _sortedCaseInsensitive(families);
  }

  /// The monospaced families fontconfig reports on Linux; empty elsewhere,
  /// or when `fc-list` is missing or fails. There is no timeout: callers
  /// work with the families found so far until this completes.
  static Future<List<String>> linuxMonospacedFamilies() async {
    if (!MPPlatform.isLinux) {
      return const <String>[];
    }

    try {
      final ProcessResult result = await Process.run(
        mpFontconfigListExecutable,
        mpFontconfigListMonospacedArguments,
      );

      if (result.exitCode != 0) {
        return const <String>[];
      }

      return parseFontconfigFamilies(result.stdout.toString());
    } catch (_) {
      return const <String>[];
    }
  }

  /// The bundled family first, then the installed monospaced families
  /// found so far, sorted. It starts with the bundled family alone and
  /// grows while [findMonospacedFamilies] runs.
  static ValueListenable<List<String>> get monospacedFamilies =>
      _monospacedFamilies;

  /// Starts finding the installed monospaced families, once per run, adding
  /// each to [monospacedFamilies] as soon as it is found; completes when
  /// the search ends.
  ///
  /// The platform's list comes from another process, so it doesn't hold up
  /// the app. The common families can only be checked by laying out text on
  /// the UI thread, tens of milliseconds each, so they are checked one at a
  /// time, each in its own turn of the event loop, never in one long
  /// freeze.
  static Future<void> findMonospacedFamilies() {
    return _findingMonospacedFamilies ??= _findMonospacedFamilies();
  }

  /// [monospacedFamilies] once [findMonospacedFamilies] ends.
  static Future<List<String>> availableMonospacedFamilies() async {
    await findMonospacedFamilies();

    return _monospacedFamilies.value;
  }

  /// The bundled family first, then [families] without it and without
  /// duplicates, sorted.
  static List<String> withBundledFamilyFirst(Iterable<String> families) {
    final Set<String> others = families
        .where((String family) => family != mpMonospaceFontFamily)
        .toSet();

    return <String>[mpMonospaceFontFamily, ..._sortedCaseInsensitive(others)];
  }

  static Future<void> _findMonospacedFamilies() async {
    final int generation = _searchGeneration;
    final Future<void> platformSearch = platformMonospacedFamiliesLoader().then(
      (List<String> families) => _addFamilies(generation, families),
    );

    for (final String family in mpCommonMonospaceFontFamilies) {
      await waitBeforeEachCheck();

      if (generation != _searchGeneration) {
        return;
      }
      if (isFontFamilyAvailable(family)) {
        _addFamilies(generation, <String>[family]);
      }
    }

    await platformSearch;
  }

  static void _addFamilies(int generation, List<String> families) {
    if ((generation != _searchGeneration) || families.isEmpty) {
      return;
    }

    final List<String> current = _monospacedFamilies.value;
    final List<String> updated = withBundledFamilyFirst(<String>[
      ...current,
      ...families,
    ]);

    if (!listEquals(current, updated)) {
      _monospacedFamilies.value = updated;
    }
  }

  static List<String> _sortedCaseInsensitive(Iterable<String> values) {
    return values.toList()..sort(
      (String a, String b) => a.toLowerCase().compareTo(b.toLowerCase()),
    );
  }

  static List<double> _probeMetrics(String family) {
    final List<double> metrics = <double>[];

    for (final String text in mpFontProbeTexts) {
      final TextPainter painter = _layout(family, text);

      metrics
        ..add(painter.width)
        ..add(painter.height);
      painter.dispose();
    }

    return metrics;
  }

  static double _width(String family, String text) {
    final TextPainter painter = _layout(family, text);
    final double width = painter.width;

    painter.dispose();

    return width;
  }

  static TextPainter _layout(String family, String text) {
    probeLayoutCount++;

    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallbackFor(family),
          fontSize: mpFontProbeFontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }
}
