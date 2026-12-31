// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_element.dart';

/// Source text Mapiah keeps and writes back as it was, without drawing it nor
/// letting it be selected.
class THUnrecognizedCommand extends THElement {
  final List<dynamic> value;

  THUnrecognizedCommand.forCWJM({
    required super.mpID,
    required super.parentMPID,
    super.sameLineComment,
    required this.value,
    required super.originalLineInTH2File,
  }) : super.forCWJM();

  THUnrecognizedCommand({
    required super.parentMPID,
    required this.value,
    super.originalLineInTH2File = '',
  }) : super.getMPID();

  @override
  THElementType get elementType => THElementType.unrecognizedCommand;

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({'value': value});

    return map;
  }

  factory THUnrecognizedCommand.fromMap(Map<String, dynamic> map) {
    return THUnrecognizedCommand.forCWJM(
      mpID: map['mpID'],
      parentMPID: map['parentMPID'],
      sameLineComment: map['sameLineComment'],
      originalLineInTH2File: map['originalLineInTH2File'],
      value: List<dynamic>.from(map['value']),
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
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! THUnrecognizedCommand) return false;
    if (!super.equalsBase(other)) return false;

    return const DeepCollectionEquality().equals(other.value, value);
  }

  @override
  int get hashCode =>
      super.hashCode ^ const DeepCollectionEquality().hash(value);

  @override
  bool isSameClass(Object object) {
    return object is THUnrecognizedCommand;
  }
}
