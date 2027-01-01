// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_command.dart';

class MPSetOptionToElementCommand extends MPCommand {
  final THCommandOption toOption;
  final String toPLAOriginalLineInTH2File;

  /// Where the option goes among the ones of its element, as when undoing its
  /// removal. When `null`, an option already set stays in its place and a new
  /// one goes to the end.
  final int? toPosition;

  static const MPCommandDescriptionType defaultDescriptionType =
      MPCommandDescriptionType.setOptionToElement;

  MPSetOptionToElementCommand.forCWJM({
    required this.toOption,
    required this.toPLAOriginalLineInTH2File,
    this.toPosition,
    super.descriptionType = defaultDescriptionType,
  }) : super.forCWJM();

  MPSetOptionToElementCommand({
    required this.toOption,
    super.descriptionType = defaultDescriptionType,
    this.toPLAOriginalLineInTH2File = '',
    this.toPosition,
  }) : super();

  @override
  MPCommandType get type => MPCommandType.setOptionToElement;

  @override
  void _prepareUndoRedoInfo(TH2FileEditController th2FileEditController) {
    final int parentMPID = toOption.parentMPID;
    final THHasOptionsMixin parentElement =
        th2FileEditController.th2File.elementByMPID(parentMPID)
            as THHasOptionsMixin;
    final THCommandOptionType optionType = toOption.type;
    final THCommandOption? fromOption = parentElement.getOption(optionType);

    if (fromOption == null) {
      _undoRedoInfo = {
        'alreadyHasOption': false,
        'parentMPID': parentMPID,
        'optionType': optionType,
        'fromPLAOriginalLineInTH2File': parentElement.originalLineInTH2File,
      };
    } else {
      _undoRedoInfo = {
        'alreadyHasOption': true,
        'fromOption': fromOption,
        'fromPLAOriginalLineInTH2File': parentElement.originalLineInTH2File,
      };
    }
  }

  @override
  void _actualExecute(TH2FileEditController th2FileEditController) {
    th2FileEditController.elementEditController.executeSetOptionToElement(
      option: toOption,
      plaOriginalLineInTH2File: toPLAOriginalLineInTH2File,
      position: toPosition,
    );
  }

  @override
  MPUndoRedoCommand _createUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  ) {
    final MPCommand oppositeCommand = _undoRedoInfo!['alreadyHasOption']
        ? MPSetOptionToElementCommand.forCWJM(
            toOption: _undoRedoInfo!['fromOption'],
            toPLAOriginalLineInTH2File:
                _undoRedoInfo!['fromPLAOriginalLineInTH2File'],
            descriptionType: descriptionType,
          )
        : MPRemoveOptionFromElementCommand(
            optionType: toOption.type,
            parentMPID: toOption.parentMPID,
            plaOriginalLineInTH2File:
                _undoRedoInfo!['fromPLAOriginalLineInTH2File'],
            descriptionType: descriptionType,
          );

    return MPUndoRedoCommand(
      mapRedo: toMap(),
      mapUndo: oppositeCommand.toMap(),
    );
  }

  @override
  MPSetOptionToElementCommand copyWith({
    THCommandOption? toOption,
    String? toPLAOriginalLineInTH2File,
    int? toPosition,
    MPCommandDescriptionType? descriptionType,
  }) {
    return MPSetOptionToElementCommand.forCWJM(
      toOption: toOption ?? this.toOption,
      toPLAOriginalLineInTH2File:
          toPLAOriginalLineInTH2File ?? this.toPLAOriginalLineInTH2File,
      toPosition: toPosition ?? this.toPosition,
      descriptionType: descriptionType ?? this.descriptionType,
    );
  }

  factory MPSetOptionToElementCommand.fromMap(Map<String, dynamic> map) {
    return MPSetOptionToElementCommand.forCWJM(
      toOption: THCommandOption.fromMap(map['toOption']),
      toPLAOriginalLineInTH2File: map['toPLAOriginalLineInTH2File'],
      toPosition: map['toPosition'],
      descriptionType: MPCommandDescriptionType.values.byName(
        map['descriptionType'],
      ),
    );
  }

  factory MPSetOptionToElementCommand.fromJson(String jsonString) {
    return MPSetOptionToElementCommand.fromMap(jsonDecode(jsonString));
  }

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = super.toMap();

    map.addAll({
      'toOption': toOption.toMap(),
      'toPLAOriginalLineInTH2File': toPLAOriginalLineInTH2File,
      'toPosition': ?toPosition,
    });

    return map;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (!super.equalsBase(other)) return false;

    return other is MPSetOptionToElementCommand &&
        other.toOption == toOption &&
        other.toPLAOriginalLineInTH2File == toPLAOriginalLineInTH2File &&
        other.toPosition == toPosition;
  }

  @override
  int get hashCode => Object.hash(
    super.hashCode,
    toOption,
    toPLAOriginalLineInTH2File,
    toPosition,
  );
}
