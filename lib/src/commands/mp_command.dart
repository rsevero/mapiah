// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
library;

import 'dart:collection';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/th2_file_contents_patch_aux.dart';
import 'package:mapiah/src/auxiliary/th2_packed_contents.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_undo_redo_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/parts/th_double_part.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:material_ui/material_ui.dart';

part 'mixins/mp_pos_command_mixin.dart';
part 'mixins/mp_pre_command_mixin.dart';
part 'mp_add_area_border_thid_command.dart';
part 'mp_add_area_command.dart';
part 'mp_add_element_command.dart';
part 'mp_add_empty_line_command.dart';
part 'mp_add_image_insert_config_command.dart';
part 'mp_add_line_command.dart';
part 'mp_add_line_segment_command.dart';
part 'mp_add_point_command.dart';
part 'mp_add_scrap_command.dart';
part 'mp_edit_area_type_command.dart';
part 'mp_edit_line_segment_command.dart';
part 'mp_edit_line_type_command.dart';
part 'mp_edit_point_type_command.dart';
part 'mp_edit_scrap_thid_command.dart';
part 'mp_move_area_command.dart';
part 'mp_move_bezier_line_segment_command.dart';
part 'mp_move_image_insert_config_command.dart';
part 'mp_move_line_command.dart';
part 'mp_move_point_command.dart';
part 'mp_move_straight_line_segment_command.dart';
part 'mp_multiple_elements_command.dart';
part 'mp_remove_area_border_thid_command.dart';
part 'mp_remove_area_command.dart';
part 'mp_remove_attr_option_from_element_command.dart';
part 'mp_remove_element_command.dart';
part 'mp_remove_empty_line_command.dart';
part 'mp_remove_image_insert_config_command.dart';
part 'mp_remove_line_command.dart';
part 'mp_remove_line_segment_command.dart';
part 'mp_remove_option_from_element_command.dart';
part 'mp_remove_point_command.dart';
part 'mp_remove_scrap_command.dart';
part 'mp_reorder_images_command.dart';
part 'mp_reorder_scraps_command.dart';
part 'mp_move_elements_command.dart';
part 'mp_replace_line_segments_command.dart';
part 'mp_replace_th2_file_contents_command.dart';
part 'mp_rotate_image_insert_config_command.dart';
part 'mp_scale_image_insert_config_command.dart';
part 'mp_set_attr_option_to_element_command.dart';
part 'mp_set_file_encoding_command.dart';
part 'mp_set_option_to_element_command.dart';
part 'types/mp_command_type.dart';

/// Abstract class that defines the structure of a command.
///
/// It is responsible both for executing and undoing the command, therefore, all
/// actions that should support undo must be implemented as a command.
abstract class MPCommand {
  final MPCommandDescriptionType descriptionType;

  Map<String, dynamic>? _undoRedoInfo;
  MPUndoRedoCommand? _undoRedoCommand;
  bool _needsUndoRedoInfo = true;

  MPCommand.forCWJM({required this.descriptionType});

  MPCommand({required this.descriptionType});

  MPCommandType get type;

  MPUndoRedoCommand getUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  ) {
    if (_undoRedoCommand == null) {
      if (_needsUndoRedoInfo && (_undoRedoInfo == null)) {
        throw Exception(
          'Command of type ${type.name} needs to prepare undo/redo info but did not.',
        );
      }
      _undoRedoCommand = _createUndoRedoCommand(th2FileEditController);
    }

    return _undoRedoCommand!;
  }

  void execute(TH2FileEditController th2FileEditController) {
    if (!th2FileEditController.isModelMutationAllowed) {
      final String message =
          'MPCommand.execute: ${type.name} rejected: model '
          'mutations are not allowed in text mode.';

      mpLocator.mpLog.e(message);
      assert(false, message);

      return;
    }

    _execPrePrepareUndoRedoInfo(th2FileEditController);
    _prepareUndoRedoInfo(th2FileEditController);
    _actualExecute(th2FileEditController);
    th2FileEditController.bumpModelRevision();

    if ((_undoRedoCommand == null) &&
        _needsUndoRedoInfo &&
        (_undoRedoInfo == null)) {
      throw Exception(
        'Command of type ${type.name} needs to prepare undo/redo info but did not.',
      );
    }
    _execPreCreateUndoRedoCommand(th2FileEditController);
    _undoRedoCommand ??= _createUndoRedoCommand(th2FileEditController);
  }

  void _execPrePrepareUndoRedoInfo(
    TH2FileEditController th2FileEditController,
  ) {
    // Default implementation does nothing.
  }

  void _prepareUndoRedoInfo(TH2FileEditController th2FileEditController) {
    _needsUndoRedoInfo = false;
  }

  void _actualExecute(TH2FileEditController th2FileEditController);

  /// The description for the undo/redo command should be the description of
  /// the original command so the message on undo and redo are the same even
  /// if the actual original and opposite commands are different.
  MPUndoRedoCommand _createUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  );

  void _execPreCreateUndoRedoCommand(
    TH2FileEditController th2FileEditController,
  ) {
    /// Default implementation does nothing.
  }

  MPCommand copyWith({MPCommandDescriptionType? descriptionType});

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, dynamic> toMap() {
    return {'commandType': type.name, 'descriptionType': descriptionType.name};
  }

  static MPCommand fromJson(String jsonString) {
    return fromMap(jsonDecode(jsonString));
  }

  bool equalsBase(Object other) {
    return other is MPCommand && other.descriptionType == descriptionType;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return equalsBase(other);
  }

  @override
  int get hashCode => descriptionType.hashCode;

  static MPCommand fromMap(Map<String, dynamic> map) {
    switch (MPCommandType.values.byName(map['commandType'])) {
      case MPCommandType.addArea:
        return MPAddAreaCommand.fromMap(map);
      case MPCommandType.addAreaBorderTHID:
        return MPAddAreaBorderTHIDCommand.fromMap(map);
      case MPCommandType.addElement:
        return MPAddElementCommand.fromMap(map);
      case MPCommandType.addEmptyLine:
        return MPAddEmptyLineCommand.fromMap(map);
      case MPCommandType.addImageInsertConfig:
        return MPAddImageInsertConfigCommand.fromMap(map);
      case MPCommandType.addLine:
        return MPAddLineCommand.fromMap(map);
      case MPCommandType.addLineSegment:
        return MPAddLineSegmentCommand.fromMap(map);
      case MPCommandType.addPoint:
        return MPAddPointCommand.fromMap(map);
      case MPCommandType.addScrap:
        return MPAddScrapCommand.fromMap(map);
      case MPCommandType.editAreaType:
        return MPEditAreaTypeCommand.fromMap(map);
      case MPCommandType.editLineSegment:
        return MPEditLineSegmentCommand.fromMap(map);
      case MPCommandType.editLineType:
        return MPEditLineTypeCommand.fromMap(map);
      case MPCommandType.editPointType:
        return MPEditPointTypeCommand.fromMap(map);
      case MPCommandType.editScrapTHID:
        return MPEditScrapTHIDCommand.fromMap(map);
      case MPCommandType.moveArea:
        return MPMoveAreaCommand.fromMap(map);
      case MPCommandType.moveBezierLineSegment:
        return MPMoveBezierLineSegmentCommand.fromMap(map);
      case MPCommandType.moveImageInsertConfig:
        return MPMoveImageInsertConfigCommand.fromMap(map);
      case MPCommandType.moveLine:
        return MPMoveLineCommand.fromMap(map);
      case MPCommandType.movePoint:
        return MPMovePointCommand.fromMap(map);
      case MPCommandType.moveStraightLineSegment:
        return MPMoveStraightLineSegmentCommand.fromMap(map);
      case MPCommandType.multipleElements:
        return MPMultipleElementsCommand.fromMap(map);
      case MPCommandType.reorderImages:
        return MPReorderImagesCommand.fromMap(map);
      case MPCommandType.reorderScraps:
        return MPReorderScrapsCommand.fromMap(map);
      case MPCommandType.moveElements:
        return MPMoveElementsCommand.fromMap(map);
      case MPCommandType.removeAttrOptionFromElement:
        return MPRemoveAttrOptionFromElementCommand.fromMap(map);
      case MPCommandType.removeArea:
        return MPRemoveAreaCommand.fromMap(map);
      case MPCommandType.removeAreaBorderTHID:
        return MPRemoveAreaBorderTHIDCommand.fromMap(map);
      case MPCommandType.removeElement:
        return MPRemoveElementCommand.fromMap(map);
      case MPCommandType.removeEmptyLine:
        return MPRemoveEmptyLineCommand.fromMap(map);
      case MPCommandType.removeImageInsertConfig:
        return MPRemoveImageInsertConfigCommand.fromMap(map);
      case MPCommandType.removeLine:
        return MPRemoveLineCommand.fromMap(map);
      case MPCommandType.removeLineSegment:
        return MPRemoveLineSegmentCommand.fromMap(map);
      case MPCommandType.removeOptionFromElement:
        return MPRemoveOptionFromElementCommand.fromMap(map);
      case MPCommandType.removePoint:
        return MPRemovePointCommand.fromMap(map);
      case MPCommandType.removeScrap:
        return MPRemoveScrapCommand.fromMap(map);
      case MPCommandType.replaceLineSegments:
        return MPReplaceLineSegmentsCommand.fromMap(map);
      case MPCommandType.replaceTH2FileContents:
        return MPReplaceTH2FileContentsCommand.fromMap(map);
      case MPCommandType.rotateImageInsertConfig:
        return MPRotateImageInsertConfigCommand.fromMap(map);
      case MPCommandType.scaleImageInsertConfig:
        return MPScaleImageInsertConfigCommand.fromMap(map);
      case MPCommandType.setAttrOptionToElement:
        return MPSetAttrOptionToElementCommand.fromMap(map);
      case MPCommandType.setFileEncoding:
        return MPSetFileEncodingCommand.fromMap(map);
      case MPCommandType.setOptionToElement:
        return MPSetOptionToElementCommand.fromMap(map);
    }
  }
}
