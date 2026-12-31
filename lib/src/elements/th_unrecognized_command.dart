// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_element.dart';

/// Source text Mapiah keeps and writes back as it was, without drawing it nor
/// letting it be selected.
class THUnrecognizedCommand extends THElement {
  final List<dynamic> value;

  /// The Therion IDs the kept text defines. No element has them, but the file
  /// does, so [TH2File.isTHIDTaken] counts them as taken.
  final List<String> thIDs;

  /// The type of the element the text describes; null when Mapiah doesn't know
  /// it.
  final THElementType? keptElementType;

  THUnrecognizedCommand.forCWJM({
    required super.mpID,
    required super.parentMPID,
    super.sameLineComment,
    required this.value,
    this.thIDs = const <String>[],
    this.keptElementType,
    required super.originalLineInTH2File,
  }) : super.forCWJM();

  THUnrecognizedCommand({
    required super.parentMPID,
    required this.value,
    this.thIDs = const <String>[],
    this.keptElementType,
    super.originalLineInTH2File = '',
  }) : super.getMPID();

  @override
  THElementType get elementType => THElementType.unrecognizedCommand;

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({
      'value': value,
      'thIDs': thIDs,
      'keptElementType': keptElementType?.name,
    });

    return map;
  }

  factory THUnrecognizedCommand.fromMap(Map<String, dynamic> map) {
    return THUnrecognizedCommand.forCWJM(
      mpID: map['mpID'],
      parentMPID: map['parentMPID'],
      sameLineComment: map['sameLineComment'],
      originalLineInTH2File: map['originalLineInTH2File'],
      value: List<dynamic>.from(map['value']),
      thIDs: List<String>.from(map['thIDs'] ?? const <String>[]),
      keptElementType: (map['keptElementType'] == null)
          ? null
          : THElementType.values.byName(map['keptElementType']),
    );
  }

  factory THUnrecognizedCommand.fromJson(String jsonString) {
    return THUnrecognizedCommand.fromMap(jsonDecode(jsonString));
  }

  @override
  THUnrecognizedCommand copyWith({
    int? mpID,
    int? parentMPID,
    String? sameLineComment,
    bool makeSameLineCommentNull = false,
    String? originalLineInTH2File,
    List<dynamic>? value,
    List<String>? thIDs,
    THElementType? keptElementType,
  }) {
    return THUnrecognizedCommand.forCWJM(
      mpID: mpID ?? this.mpID,
      parentMPID: parentMPID ?? this.parentMPID,
      sameLineComment: makeSameLineCommentNull
          ? null
          : (sameLineComment ?? this.sameLineComment),
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
      value: value ?? this.value,
      thIDs: thIDs ?? this.thIDs,
      keptElementType: keptElementType ?? this.keptElementType,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! THUnrecognizedCommand) return false;
    if (!super.equalsBase(other)) return false;

    const DeepCollectionEquality equality = DeepCollectionEquality();

    return equality.equals(other.value, value) &&
        equality.equals(other.thIDs, thIDs) &&
        (other.keptElementType == keptElementType);
  }

  @override
  int get hashCode => Object.hash(
    super.hashCode,
    const DeepCollectionEquality().hash(value),
    const DeepCollectionEquality().hash(thIDs),
    keptElementType,
  );

  @override
  bool isSameClass(Object object) {
    return object is THUnrecognizedCommand;
  }
}
