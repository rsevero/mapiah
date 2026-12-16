// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// A station a centreline names: in a data reading, a `station` line or a
/// `fix` line, with its `station-names` prefix and suffix. Stations of
/// other surveys (`1@side`) and splay ends (`.`, `-`) aren't included.
class THCentrelineStation {
  final String name;

  /// The 1-based line where the centreline first names it: the first line
  /// of a line continued with a backslash.
  final int lineNumber;

  const THCentrelineStation({required this.name, required this.lineNumber});
}

/// A `fix` line of a centreline, with the `cs` in effect for it.
class THCentrelineFix {
  /// The fixed station as Therion reads it, with its `station-names` prefix
  /// and suffix; it may name a station of another survey (`1@side`).
  final String station;

  final int lineNumber;

  /// The coordinate system of the `cs` line or `-cs` option in effect for
  /// this `fix`, as written; null when there is none.
  final String? cs;

  /// The line of that `cs`, which is the `centreline` line for a `-cs`
  /// option; null when there is none.
  final int? csLineNumber;

  const THCentrelineFix({
    required this.station,
    required this.lineNumber,
    this.cs,
    this.csLineNumber,
  });
}

/// A `cs` line, or `-cs` option, of a centreline.
class THCentrelineCs {
  final String system;

  final int lineNumber;

  const THCentrelineCs({required this.system, required this.lineNumber});
}

/// An `equate` line of a centreline.
class THCentrelineEquate {
  /// The equated stations as Therion reads them, with the `station-names`
  /// prefix and suffix.
  final List<String> stations;

  final int lineNumber;

  const THCentrelineEquate({required this.stations, required this.lineNumber});
}

/// A `station-names` setting, from the `centreline` line's option or a
/// `station-names` line at [lineNumber]: the prefix and suffix Therion adds
/// to every station name after it.
class THCentrelineStationNames {
  final String prefix;
  final String suffix;
  final int lineNumber;

  const THCentrelineStationNames({
    required this.prefix,
    required this.suffix,
    required this.lineNumber,
  });
}

/// Where a word of a centreline names a station, for _Rename station…_
/// (`docs/plans/2026-12-16-rename-station.md`).
enum THStationNameKind { data, fix, station, equate, extend, mark }

/// A word of a centreline that names a station: [word] as written, the
/// [wordIndex]-th word of the line (continued lines joined) that starts at
/// [lineNumber].
class THCentrelineNameOccurrence {
  /// The station as Therion reads it: [word]'s value with [prefix] and
  /// [suffix]; it may name a station of another survey (`1@side`).
  final String name;

  final String word;

  final int lineNumber;

  final int wordIndex;

  /// The `station-names` prefix and suffix in effect for [word].
  final String prefix;

  final String suffix;

  final THStationNameKind kind;

  const THCentrelineNameOccurrence({
    required this.name,
    required this.word,
    required this.lineNumber,
    required this.wordIndex,
    required this.prefix,
    required this.suffix,
    required this.kind,
  });
}

/// What a centreline says about stations and location data, as
/// `THCentrelineAux.read` finds it, in the order of its lines.
class THCentrelineContent {
  final List<THCentrelineStation> stations;

  final List<THCentrelineFix> fixes;

  final List<THCentrelineCs> csLines;

  final List<THCentrelineEquate> equates;

  /// Every word that names a station, splay ends left out, in the order of
  /// the lines.
  final List<THCentrelineNameOccurrence> nameOccurrences;

  /// The `station-names` settings, in the order of their lines.
  final List<THCentrelineStationNames> stationNames;

  /// The line of the first `data` command or data line, or null without
  /// either: where a centreline's location data usually end.
  final int? firstDataLineNumber;

  const THCentrelineContent({
    required this.stations,
    required this.fixes,
    required this.csLines,
    required this.equates,
    this.stationNames = const <THCentrelineStationNames>[],
    this.nameOccurrences = const <THCentrelineNameOccurrence>[],
    this.firstDataLineNumber,
  });
}
