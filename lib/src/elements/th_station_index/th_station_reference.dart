// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';

/// A `.th` file to look for station references in: its current [content]
/// and the surveys around it that make a namespace, nearest first.
class THStationReferenceFile {
  final String filePath;

  final String content;

  final List<String> namespace;

  const THStationReferenceFile({
    required this.filePath,
    required this.content,
    required this.namespace,
  });
}

/// A word of a `.th` file that names a station: [word] as written, from
/// [start] to [end] (columns of the line, end excluded) on the 1-based line
/// [lineNumber].
class THStationReference {
  final String filePath;

  final int lineNumber;

  final int start;

  final int end;

  final String word;

  final THStationNameKind kind;

  /// The `station-names` prefix and suffix Therion adds to [word]; empty
  /// outside centrelines.
  final String prefix;

  final String suffix;

  const THStationReference({
    required this.filePath,
    required this.lineNumber,
    required this.start,
    required this.end,
    required this.word,
    required this.kind,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  String toString() =>
      'THStationReference($filePath:$lineNumber:$start-$end, "$word", $kind)';
}

/// Where a `.th2` file names a station: a `station` point's `-name`
/// ([THCommandOptionType.station]), an `extra` point's `-from`
/// ([THCommandOptionType.from]), or the [index]-th station of a scrap's
/// `-stations` ([THCommandOptionType.stations]).
class TH2StationReference {
  final String filePath;

  /// The point or scrap with the option.
  final int elementMPID;

  final THCommandOptionType optionType;

  /// The station's place in a `-stations` list; 0 for the other options.
  final int index;

  /// The station as written in the option.
  final String word;

  /// The `-station-names` prefix and suffix of the element's scrap, which
  /// Therion adds to [word].
  final String prefix;

  final String suffix;

  const TH2StationReference({
    required this.filePath,
    required this.elementMPID,
    required this.optionType,
    required this.word,
    this.index = 0,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  String toString() =>
      'TH2StationReference($filePath, $elementMPID, ${optionType.name}'
      '[$index], "$word")';
}

/// A `.th2` file to look for station references in: its elements and the
/// surveys around its `input`, nearest first.
class TH2StationReferenceFile {
  final String filePath;

  final TH2File th2File;

  final List<String> namespace;

  const TH2StationReferenceFile({
    required this.filePath,
    required this.th2File,
    required this.namespace,
  });
}

/// Every place of the project that names a station: the words of `.th`
/// files and the options of `.th2` files.
class THStationReferences {
  final List<THStationReference> th;

  final List<TH2StationReference> th2;

  const THStationReferences({required this.th, required this.th2});

  bool get isEmpty => th.isEmpty && th2.isEmpty;

  int get count => th.length + th2.length;
}
