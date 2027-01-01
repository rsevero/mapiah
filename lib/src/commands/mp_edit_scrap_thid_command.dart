// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_command.dart';

/// Changes the ID of a scrap: the one of its `scrap` line and, in the same
/// undo step, the one its `endscrap` repeats. The references to the scrap
/// are left to other commands.
class MPEditScrapTHIDCommand extends MPCommand {
  final int scrapMPID;
  final String newTHID;

  /// The ID on the `endscrap`: empty for none, null to leave the line as it
  /// is.
  final String? newEndscrapTHID;

  final String originalLineInTH2File;
  final String endscrapOriginalLineInTH2File;

  static const MPCommandDescriptionType defaultDescriptionType =
      MPCommandDescriptionType.renameScrap;

  MPEditScrapTHIDCommand.forCWJM({
    required this.scrapMPID,
    required this.newTHID,
    required this.newEndscrapTHID,
    required this.originalLineInTH2File,
    required this.endscrapOriginalLineInTH2File,
    super.descriptionType = defaultDescriptionType,
  }) : super.forCWJM();

  MPEditScrapTHIDCommand({
    required this.scrapMPID,
    required this.newTHID,
    required this.newEndscrapTHID,
    this.originalLineInTH2File = '',
    this.endscrapOriginalLineInTH2File = '',
    super.descriptionType = defaultDescriptionType,
  }) : super();

  @override
  MPCommandType get type => MPCommandType.editScrapTHID;

  /// The `endscrap` this command changes; null when it leaves it as it is.
  THEndscrap? _changedEndscrap(TH2File th2File) => (newEndscrapTHID == null)
      ? null
      : th2File
            .scrapByMPID(scrapMPID)
            .childrenMPIDs
            .map(th2File.elementByMPID)
            .whereType<THEndscrap>()
            .firstOrNull;

  @override
  void _prepareUndoRedoInfo(TH2FileEditController th2FileEditController) {
    final TH2File th2File = th2FileEditController.th2File;
    final THScrap originalScrap = th2File.scrapByMPID(scrapMPID);
    final THEndscrap? originalEndscrap = _changedEndscrap(th2File);

    _undoRedoInfo = {
      'originalTHID': originalScrap.thID,
      'originalLineInTH2File': originalScrap.originalLineInTH2File,
      'originalEndscrapTHID': originalEndscrap?.scrapTHID,
      'endscrapOriginalLineInTH2File':
          originalEndscrap?.originalLineInTH2File ?? '',
    };
  }

  @override
  void _actualExecute(TH2FileEditController th2FileEditController) {
    final TH2File th2File = th2FileEditController.th2File;
    final THEndscrap? endscrap = _changedEndscrap(th2File);

    th2FileEditController.elementEditController.executeEditScrapTHID(
      newScrap: th2File
          .scrapByMPID(scrapMPID)
          .copyWith(
            thID: newTHID,
            originalLineInTH2File: originalLineInTH2File,
          ),
      newEndscrap: endscrap?.copyWith(
        scrapTHID: newEndscrapTHID,
        originalLineInTH2File: endscrapOriginalLineInTH2File,
      ),
    );
  }

  @override
  MPUndoRedoCommand _createUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  ) {
    final MPCommand oppositeCommand = MPEditScrapTHIDCommand.forCWJM(
      scrapMPID: scrapMPID,
      newTHID: _undoRedoInfo!['originalTHID'] as String,
      newEndscrapTHID: _undoRedoInfo!['originalEndscrapTHID'] as String?,
      originalLineInTH2File: _undoRedoInfo!['originalLineInTH2File'] as String,
      endscrapOriginalLineInTH2File:
          _undoRedoInfo!['endscrapOriginalLineInTH2File'] as String,
      descriptionType: descriptionType,
    );

    return MPUndoRedoCommand(
      mapRedo: toMap(),
      mapUndo: oppositeCommand.toMap(),
    );
  }

  @override
  MPEditScrapTHIDCommand copyWith({
    int? scrapMPID,
    String? newTHID,
    String? newEndscrapTHID,
    bool makeNewEndscrapTHIDNull = false,
    String? originalLineInTH2File,
    String? endscrapOriginalLineInTH2File,
    MPCommandDescriptionType? descriptionType,
  }) {
    return MPEditScrapTHIDCommand.forCWJM(
      scrapMPID: scrapMPID ?? this.scrapMPID,
      newTHID: newTHID ?? this.newTHID,
      newEndscrapTHID: makeNewEndscrapTHIDNull
          ? null
          : (newEndscrapTHID ?? this.newEndscrapTHID),
      originalLineInTH2File:
          originalLineInTH2File ?? this.originalLineInTH2File,
      endscrapOriginalLineInTH2File:
          endscrapOriginalLineInTH2File ?? this.endscrapOriginalLineInTH2File,
      descriptionType: descriptionType ?? this.descriptionType,
    );
  }

  factory MPEditScrapTHIDCommand.fromMap(Map<String, dynamic> map) {
    return MPEditScrapTHIDCommand.forCWJM(
      scrapMPID: map['scrapMPID'] as int,
      newTHID: map['newTHID'] as String,
      newEndscrapTHID: map['newEndscrapTHID'] as String?,
      originalLineInTH2File: map['originalLineInTH2File'] as String,
      endscrapOriginalLineInTH2File:
          map['endscrapOriginalLineInTH2File'] as String,
      descriptionType: MPCommandDescriptionType.values.byName(
        map['descriptionType'],
      ),
    );
  }

  factory MPEditScrapTHIDCommand.fromJson(String source) {
    return MPEditScrapTHIDCommand.fromMap(jsonDecode(source));
  }

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = super.toMap();

    map.addAll({
      'scrapMPID': scrapMPID,
      'newTHID': newTHID,
      'newEndscrapTHID': newEndscrapTHID,
      'originalLineInTH2File': originalLineInTH2File,
      'endscrapOriginalLineInTH2File': endscrapOriginalLineInTH2File,
    });

    return map;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (!super.equalsBase(other)) return false;

    return other is MPEditScrapTHIDCommand &&
        other.scrapMPID == scrapMPID &&
        other.newTHID == newTHID &&
        other.newEndscrapTHID == newEndscrapTHID &&
        other.originalLineInTH2File == originalLineInTH2File &&
        other.endscrapOriginalLineInTH2File == endscrapOriginalLineInTH2File;
  }

  @override
  int get hashCode => Object.hash(
    super.hashCode,
    scrapMPID,
    newTHID,
    newEndscrapTHID,
    originalLineInTH2File,
    endscrapOriginalLineInTH2File,
  );
}
