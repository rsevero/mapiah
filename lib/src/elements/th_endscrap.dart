// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'th_element.dart';

class THEndscrap extends THElement {
  /// The scrap's ID as the `endscrap` line repeats it, without quotes; empty
  /// when it doesn't. Therion only compares it with the scrap's ID, and stops
  /// when they differ.
  final String scrapTHID;

  THEndscrap.forCWJM({
    required super.mpID,
    required super.parentMPID,
    super.sameLineComment,
    this.scrapTHID = '',
    required super.originalLineInTH2File,
  }) : super.forCWJM();

  THEndscrap({
    required super.parentMPID,
    this.scrapTHID = '',
    super.originalLineInTH2File = '',
  }) : super.getMPID();

  @override
  THElementType get elementType => THElementType.endscrap;

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = super.toMap();

    map.addAll({'scrapTHID': scrapTHID});

    return map;
  }

  factory THEndscrap.fromMap(Map<String, dynamic> map) {
    return THEndscrap.forCWJM(
      mpID: map['mpID'],
      parentMPID: map['parentMPID'],
      sameLineComment: map['sameLineComment'],
      scrapTHID: map['scrapTHID'],
      originalLineInTH2File: map['originalLineInTH2File'],
    );
  }

  factory THEndscrap.fromJson(String jsonString) {
    return THEndscrap.fromMap(jsonDecode(jsonString));
  }

  @override
  THEndscrap copyWith({
    int? mpID,
    int? parentMPID,
    String? sameLineComment,
    bool makeSameLineCommentNull = false,
    String? scrapTHID,
    String? originalLineInTH2File,
  }) {
    return THEndscrap.forCWJM(
      mpID: mpID ?? this.mpID,
      parentMPID: parentMPID ?? this.parentMPID,
      sameLineComment: makeSameLineCommentNull
          ? null
          : (sameLineComment ?? this.sameLineComment),
      scrapTHID: scrapTHID ?? this.scrapTHID,
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
    );
  }

  @override
  // ignore: hash_and_equals
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! THEndscrap) return false;

    return super.equalsBase(other) && (other.scrapTHID == scrapTHID);
  }

  @override
  bool isSameClass(Object object) {
    return object is THEndscrap;
  }
}
