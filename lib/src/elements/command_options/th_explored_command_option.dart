// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_command_option.dart';

// explored <length> . if the point type is continuation, you can specify length
// of passages explored but not surveyed yet. This value is afterwards displayed
// in survey/cave statistics. As in Therion, the length can be '-', '.', 'nan',
// 'NAN' or 'NaN', which means no length, as if the option weren't set.
class THExploredCommandOption extends THCommandOption with THHasLengthMixin {
  THExploredCommandOption.forCWJM({
    required super.parentMPID,
    required super.originalLineInTH2File,
    required THDoublePart length,
    required THLengthUnitPart unit,
    required bool unitSet,
    this.isNan = false,
  }) : super.forCWJM() {
    this.length = length;
    this.unit = unit;
    this.unitSet = unitSet;
  }

  THExploredCommandOption.fromString({
    required super.parentMPID,
    required String distance,
    String? unit,
    super.originalLineInTH2File = '',
  }) : isNan = false,
       super() {
    length = THDoublePart.fromString(valueString: distance);
    unitFromString(unit);
  }

  THExploredCommandOption.fromNan({
    required super.parentMPID,
    super.originalLineInTH2File = '',
  }) : isNan = true,
       super() {
    length = THDoublePart.fromString(valueString: '0');
    unitFromString('');
  }

  THExploredCommandOption.fromStringWithParentMPID({
    required super.parentMPID,
    required String distance,
    String? unit,
    super.originalLineInTH2File = '',
  }) : isNan = false,
       super.forCWJM() {
    length = THDoublePart.fromString(valueString: distance);
    unitFromString(unit);
  }

  /// Whether the length is one of Therion's NaN values ('-', '.', 'nan'...).
  final bool isNan;

  @override
  THCommandOptionType get type => THCommandOptionType.explored;

  @override
  String specToFile() => isNan ? 'NaN' : super.specToFile();

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({
      'length': length.toMap(),
      'unit': unit.toMap(),
      'unitSet': unitSet,
      'isNan': isNan,
    });

    return map;
  }

  factory THExploredCommandOption.fromMap(Map<String, dynamic> map) {
    return THExploredCommandOption.forCWJM(
      parentMPID: map['parentMPID'],
      originalLineInTH2File: map['originalLineInTH2File'],
      length: THDoublePart.fromMap(map['length']),
      unit: THLengthUnitPart.fromMap(map['unit']),
      unitSet: map['unitSet'],
      isNan: map['isNan'] ?? false,
    );
  }

  factory THExploredCommandOption.fromJson(String jsonString) {
    return THExploredCommandOption.fromMap(jsonDecode(jsonString));
  }

  @override
  THExploredCommandOption copyWith({
    int? parentMPID,
    String? originalLineInTH2File,
    THDoublePart? length,
    THLengthUnitPart? unit,
    bool makeUnitNull = false,
    bool? unitSet,
    bool? isNan,
  }) {
    return THExploredCommandOption.forCWJM(
      parentMPID: parentMPID ?? this.parentMPID,
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
      length: length ?? this.length,
      unit: makeUnitNull
          ? THLengthUnitPart.fromString(unitString: '')
          : unit ?? this.unit,
      unitSet: unitSet ?? this.unitSet,
      isNan: isNan ?? this.isNan,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! THExploredCommandOption) return false;
    if (!super.equalsBase(other)) return false;

    return other.length == length &&
        other.unit == unit &&
        other.unitSet == unitSet &&
        other.isNan == isNan;
  }

  @override
  int get hashCode =>
      super.hashCode ^ Object.hash(length, unit, unitSet, isNan);
}
