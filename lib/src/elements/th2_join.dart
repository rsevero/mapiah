// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_element.dart';

/// A `join` line of a `.th2` file, inside a scrap or outside them all. Kept
/// as written: Mapiah lists it, but only edits its survey names, when one of
/// them is renamed. See `docs/plans/2026-12-22-join-command.md`, phase 6.
class TH2Join extends THElement {
  /// The items and options after `join`, as written.
  final String arguments;

  TH2Join.forCWJM({
    required super.mpID,
    required super.parentMPID,
    super.sameLineComment,
    required this.arguments,
    required super.originalLineInTH2File,
  }) : super.forCWJM();

  TH2Join({
    required super.parentMPID,
    required this.arguments,
    super.originalLineInTH2File = '',
  }) : super.getMPID();

  /// The words of [arguments], each as written, with its quotes.
  List<String> get words => GrammarUtils.splitArguments(arguments);

  /// The line rewritten with [newWords], by their index in [words].
  TH2Join withWords(Map<int, String> newWords) {
    final StringBuffer newArguments = StringBuffer();
    final List<String> currentWords = words;
    int position = 0;

    for (int index = 0; index < currentWords.length; index++) {
      final String word = currentWords[index];
      final int start = arguments.indexOf(word, position);

      newArguments
        ..write(arguments.substring(position, start))
        ..write(newWords[index] ?? word);
      position = start + word.length;
    }

    newArguments.write(arguments.substring(position));

    return copyWith(
      arguments: newArguments.toString(),
      originalLineInTH2File: '',
    );
  }

  @override
  THElementType get elementType => THElementType.join;

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({'arguments': arguments});

    return map;
  }

  factory TH2Join.fromMap(Map<String, dynamic> map) {
    return TH2Join.forCWJM(
      mpID: map['mpID'],
      parentMPID: map['parentMPID'],
      sameLineComment: map['sameLineComment'],
      originalLineInTH2File: map['originalLineInTH2File'],
      arguments: map['arguments'],
    );
  }

  factory TH2Join.fromJson(String jsonString) {
    return TH2Join.fromMap(jsonDecode(jsonString));
  }

  @override
  TH2Join copyWith({
    int? mpID,
    int? parentMPID,
    String? sameLineComment,
    bool makeSameLineCommentNull = false,
    String? originalLineInTH2File,
    String? arguments,
  }) {
    return TH2Join.forCWJM(
      mpID: mpID ?? this.mpID,
      parentMPID: parentMPID ?? this.parentMPID,
      sameLineComment: makeSameLineCommentNull
          ? null
          : (sameLineComment ?? this.sameLineComment),
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
      arguments: arguments ?? this.arguments,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TH2Join) return false;
    if (!super.equalsBase(other)) return false;

    return other.arguments == arguments;
  }

  @override
  int get hashCode => super.hashCode ^ arguments.hashCode;

  @override
  bool isSameClass(Object object) {
    return object is TH2Join;
  }
}
