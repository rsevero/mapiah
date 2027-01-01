// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_command.dart';

/// Changes the contents of the file as a text edit did, as one canvas undo
/// step.
///
/// [before] and [after] are the two ends of a [TH2FileContentsPatch]: a whole
/// copy of a large drawing takes tens of megabytes. They are shared, never
/// copied, by the command, its inverse and their maps in the undo stack:
/// [toMap] puts the objects themselves under `before` and `after`, [fromMap]
/// keeps the ones it receives and [copyWith] passes them on.
class MPReplaceTH2FileContentsCommand extends MPCommand {
  final TH2PackedContents before;
  final TH2PackedContents after;

  static const MPCommandDescriptionType defaultDescriptionType =
      MPCommandDescriptionType.replaceTH2FileContents;

  MPReplaceTH2FileContentsCommand.forCWJM({
    required this.before,
    required this.after,
    super.descriptionType = defaultDescriptionType,
  }) : super.forCWJM();

  MPReplaceTH2FileContentsCommand({
    required this.before,
    required this.after,
    super.descriptionType = defaultDescriptionType,
  }) : super() {
    /// A text edit is added to the history without executing this command,
    /// which knows both ends already.
    _needsUndoRedoInfo = false;
  }

  @override
  MPCommandType get type => MPCommandType.replaceTH2FileContents;

  @override
  void _prepareUndoRedoInfo(TH2FileEditController th2FileEditController) {
    _undoRedoInfo = {};
  }

  @override
  void _actualExecute(TH2FileEditController th2FileEditController) {
    th2FileEditController.elementEditController.executeReplaceTH2FileContents(
      TH2FileContentsPatchAux.apply(
        th2FileEditController.th2File.toMap(),
        from: before.unpack(),
        to: after.unpack(),
      ),
    );
  }

  @override
  MPUndoRedoCommand _createUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  ) {
    final MPReplaceTH2FileContentsCommand undoCommand =
        MPReplaceTH2FileContentsCommand.forCWJM(
          before: after,
          after: before,
          descriptionType: descriptionType,
        );

    return MPUndoRedoCommand(mapRedo: toMap(), mapUndo: undoCommand.toMap());
  }

  @override
  MPReplaceTH2FileContentsCommand copyWith({
    TH2PackedContents? before,
    TH2PackedContents? after,
    MPCommandDescriptionType? descriptionType,
  }) {
    return MPReplaceTH2FileContentsCommand.forCWJM(
      before: before ?? this.before,
      after: after ?? this.after,
      descriptionType: descriptionType ?? this.descriptionType,
    );
  }

  factory MPReplaceTH2FileContentsCommand.fromMap(Map<String, dynamic> map) {
    return MPReplaceTH2FileContentsCommand.forCWJM(
      before: map['before'] as TH2PackedContents,
      after: map['after'] as TH2PackedContents,
      descriptionType: MPCommandDescriptionType.values.byName(
        map['descriptionType'],
      ),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = super.toMap();

    map.addAll({'before': before, 'after': after});

    return map;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (!super.equalsBase(other)) return false;

    return other is MPReplaceTH2FileContentsCommand &&
        identical(other.before, before) &&
        identical(other.after, after);
  }

  @override
  int get hashCode => Object.hash(
    super.hashCode,
    identityHashCode(before),
    identityHashCode(after),
  );
}
