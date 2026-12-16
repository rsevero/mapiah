// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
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
