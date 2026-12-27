// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// Tells which elements a command changes, before it is executed.
class MPCommandChangedElementsAux {
  /// Whether [command] changes something, and only elements of
  /// [selectedMPIDs]. The border lines of a selected area count as selected.
  static bool changesOnlySelected(
    MPCommand command, {
    required TH2File th2File,
    required Set<int> selectedMPIDs,
  }) {
    final Set<int>? changedMPIDs = changedElementMPIDs(
      command,
      th2File: th2File,
    );

    if ((changedMPIDs == null) || changedMPIDs.isEmpty) {
      return false;
    }

    return changedMPIDs.every(
      (int mpID) =>
          selectedMPIDs.contains(mpID) ||
          selectedMPIDs.contains(th2File.getAreaMPIDByLineMPID(mpID)),
    );
  }

  /// The MPIDs of the elements [command] changes, adds, moves or removes, with
  /// the line or area in place of its children. Null when [command] changes
  /// the whole file. Empty lines don't count.
  static Set<int>? changedElementMPIDs(
    MPCommand command, {
    required TH2File th2File,
  }) {
    final Set<int> mpIDs = <int>{};

    void addExisting(int mpID) {
      final THElement? element = th2File.tryElementByMPID(mpID);

      mpIDs.add(
        (element == null) ? mpID : _lineOrAreaOf(element, th2File: th2File),
      );
    }

    void addNew(THElement element) =>
        mpIDs.add(_lineOrAreaOf(element, th2File: th2File));

    switch (command) {
      case MPMultipleElementsCommand():
        for (final MPCommand subCommand in command.commandsList) {
          final Set<int>? subCommandMPIDs = changedElementMPIDs(
            subCommand,
            th2File: th2File,
          );

          if (subCommandMPIDs == null) {
            return null;
          }

          mpIDs.addAll(subCommandMPIDs);
        }
      case MPAddAreaCommand():
        addNew(command.newArea);
      case MPAddAreaBorderTHIDCommand():
        addNew(command.newAreaBorderTHID);
      case MPAddElementCommand():
        addNew(command.newElement);
      case MPAddImageInsertConfigCommand():
        addNew(command.newImageInsertConfig);
      case MPAddLineCommand():
        addNew(command.newLine);
      case MPAddLineSegmentCommand():
        addNew(command.newLineSegment);
      case MPAddPointCommand():
        addNew(command.newPoint);
      case MPAddScrapCommand():
        addNew(command.newScrap);
      case MPEditAreaTypeCommand():
        addExisting(command.areaMPID);
      case MPEditLineSegmentCommand():
        addNew(command.newLineSegment);
      case MPEditLineTypeCommand():
        addExisting(command.lineMPID);
      case MPEditPointTypeCommand():
        addExisting(command.pointMPID);
      case MPEditScrapTHIDCommand():
        addExisting(command.scrapMPID);
      case MPMoveAreaCommand():
        addExisting(command.areaMPID);
      case MPMoveBezierLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPMoveElementsCommand():
        for (final MPElementMove move in command.moves) {
          addExisting(move.elementMPID);
        }
      case MPMoveImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPMoveLineCommand():
        addExisting(command.lineMPID);
      case MPMovePointCommand():
        addExisting(command.pointMPID);
      case MPMoveStraightLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPRemoveAreaCommand():
        addExisting(command.areaMPID);
      case MPRemoveAreaBorderTHIDCommand():
        addExisting(command.areaBorderTHIDMPID);
      case MPRemoveAttrOptionFromElementCommand():
        addExisting(command.parentMPID);
      case MPRemoveElementCommand():
        addExisting(command.elementMPID);
      case MPRemoveImageInsertConfigCommand():
        addExisting(command.imageInsertConfigMPID);
      case MPRemoveLineCommand():
        addExisting(command.lineMPID);
      case MPRemoveLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPRemoveOptionFromElementCommand():
        addExisting(command.parentMPID);
      case MPRemovePointCommand():
        addExisting(command.pointMPID);
      case MPRemoveScrapCommand():
        addExisting(command.scrapMPID);
      case MPReplaceLineSegmentsCommand():
        addExisting(command.lineMPID);
      case MPRotateImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPScaleImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPSetAttrOptionToElementCommand():
        addExisting(command.toOption.parentMPID);
      case MPSetOptionToElementCommand():
        addExisting(command.toOption.parentMPID);
      case MPAddEmptyLineCommand():
      case MPRemoveEmptyLineCommand():
        break;

      /// The order of images or scraps, the encoding or all the contents.
      default:
        return null;
    }

    return mpIDs;
  }

  static int _lineOrAreaOf(THElement element, {required TH2File th2File}) {
    final THElement? parent = th2File.tryElementByMPID(element.parentMPID);

    return ((parent is THLine) || (parent is THArea))
        ? parent!.mpID
        : element.mpID;
  }
}
