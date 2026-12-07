// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Finds and checks the fonts the text editor can use. Flutter can't list
/// installed fonts, but it draws an installed family by its name, so a
/// family is checked by measuring text drawn with it.
class MPFontAux {
  static final Map<String, bool> _isAvailableByFamily = <String, bool>{};
  static final Map<String, bool> _isMonospacedByFamily = <String, bool>{};
  static Future<List<String>>? _availableMonospacedFamilies;

  /// Lists the monospaced families the platform reports; tests replace it
  /// so they don't run `fc-list`.
  @visibleForTesting
  static Future<List<String>> Function() platformMonospacedFamiliesLoader =
      linuxMonospacedFamilies;

  /// Forgets what was found, for tests that load fonts.
  @visibleForTesting
  static void clearCaches() {
    _isAvailableByFamily.clear();
    _isMonospacedByFamily.clear();
    _availableMonospacedFamilies = null;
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
  /// work with [installedCommonMonospacedFamilies] until this completes.
  static Future<List<String>> linuxMonospacedFamilies() async {
    if (!Platform.isLinux) {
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

  /// The common monospaced families of [mpCommonMonospaceFontFamilies]
  /// that are installed.
  static List<String> installedCommonMonospacedFamilies() {
    return mpCommonMonospaceFontFamilies.where(isFontFamilyAvailable).toList();
  }

  /// The bundled family first, then the installed monospaced families
  /// found, sorted. Computed once per run.
  static Future<List<String>> availableMonospacedFamilies() {
    return _availableMonospacedFamilies ??= _findAvailableMonospacedFamilies();
  }

  /// The bundled family first, then [families] without it and without
  /// duplicates, sorted.
  static List<String> withBundledFamilyFirst(Iterable<String> families) {
    final Set<String> others = families
        .where((String family) => family != mpMonospaceFontFamily)
        .toSet();

    return <String>[mpMonospaceFontFamily, ..._sortedCaseInsensitive(others)];
  }

  static Future<List<String>> _findAvailableMonospacedFamilies() async {
    final List<String> platformFamilies =
        await platformMonospacedFamiliesLoader();

    return withBundledFamilyFirst(<String>[
      ...platformFamilies,
      ...installedCommonMonospacedFamilies(),
    ]);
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
