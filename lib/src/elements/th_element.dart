// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
library;

import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart' as svg;
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_element_edit_aux.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_svg_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/auxiliary/mp_line_segment_mark_info.dart';
import 'package:mapiah/src/elements/auxiliary/mp_line_segment_size_orientation_info.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/interfaces/th_point_interface.dart';
import 'package:mapiah/src/elements/mixins/mp_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/mp_thfile_reference_mixin.dart';
import 'package:mapiah/src/elements/mixins/th_calculate_children_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/parts/th_double_part.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_has_id.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_grid.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';
import 'package:mapiah/src/exceptions/th_custom_exception.dart';
import 'package:mapiah/src/mp_file_read_write/xvi_file_parser.dart';
import 'package:material_ui/material_ui.dart';

part 'mixins/th_has_options_mixin.dart';
part 'mixins/th_has_platype_mixin.dart';
part 'mixins/mp_runtime_image_insert_config_mixin.dart';
part 'mp_image_insert_config.dart';
part 'th_area_border_thid.dart';
part 'th_area.dart';
part 'th_bezier_curve_line_segment.dart';
part 'th2_join.dart';
part 'th_comment.dart';
part 'th_empty_line.dart';
part 'th_encoding.dart';
part 'th_endarea.dart';
part 'th_endcomment.dart';
part 'th_endline.dart';
part 'th_endscrap.dart';
part 'th_line_segment.dart';
part 'th_line.dart';
part 'th_multiline_comment_content.dart';
part 'th_multilinecomment.dart';
part 'th_point.dart';
part 'th_scrap.dart';
part 'th_straight_line_segment.dart';
part 'th_unrecognized_command.dart';
part 'th_xtherion_config.dart';
part 'th_xtherion_image_insert_config.dart';

enum THElementType {
  area,
  areaBorderTHID,
  bezierCurveLineSegment,
  comment,
  emptyLine,
  encoding,
  endarea,
  endcomment,
  endline,
  endscrap,
  join,
  line,
  lineSegment,
  mapiahImageInsertConfig,
  multilineComment,
  multilineCommentContent,
  point,
  scrap,
  straightLineSegment,
  unrecognizedCommand,
  xTherionConfig,
  xTherionImageInsertConfig,
}

/// Base class for all elements that form a TH2File, including TH2File itself.
abstract class THElement with MPTH2FileReferenceMixin {
  // Internal ID used by Mapiah to identify each element during this run. This
  // value is never saved anywhere.
  final int _mpID;
  final int parentMPID;
  String? sameLineComment;
  final String originalLineInTH2File;

  /// Runtime flag to enable/disable hash debug logging. Toggle at runtime in
  /// debug builds to control output from `logHashComparison` and related
  /// helpers.
  static bool enableElementHashDebug = false;

  THElement.forCWJM({
    required int mpID,
    required this.parentMPID,
    this.sameLineComment,
    required this.originalLineInTH2File,
  }) : _mpID = mpID == mpCreateNewMPIDForElement
           ? mpLocator.mpGeneralController.nextMPIDForElements()
           : mpID;

  /// Main constructor.
  ///
  /// Main constructor that sets all essential properties. Any change made here
  /// should eventually be reproduced in the special descendants that don´t use
  /// this constructor but the [Generic private constructor].
  THElement.getMPID({
    required this.parentMPID,
    this.sameLineComment,
    this.originalLineInTH2File = '',
  }) : _mpID = mpLocator.mpGeneralController.nextMPIDForElements();

  THIsParentMixin parent({TH2File? th2File}) {
    if ((th2File == null) && (this.th2File == null)) {
      throw ArgumentError('No th2File provided at THElement.parent()');
    }

    th2File ??= this.th2File!;

    return (parentMPID < 0)
        ? th2File
        : th2File.elementByMPID(parentMPID) as THIsParentMixin;
  }

  THElementType get elementType;

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, dynamic> toMap() {
    return {
      'elementType': elementType.name,
      'mpID': mpID,
      'parentMPID': parentMPID,
      'sameLineComment': sameLineComment,
      'originalLineInTH2File': originalLineInTH2File,
    };
  }

  @protected
  bool equalsBase(Object other) {
    return other is THElement &&
        other.elementType == elementType &&
        other.mpID == mpID &&
        other.parentMPID == parentMPID &&
        other.sameLineComment == sameLineComment &&
        other.originalLineInTH2File == originalLineInTH2File;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return equalsBase(other);
  }

  @override
  int get hashCode {
    final int h = Object.hash(
      mpID,
      elementType,
      parentMPID,
      sameLineComment,
      originalLineInTH2File,
    );

    if (kDebugMode && THElement.enableElementHashDebug) {
      debugPrint('[THElement HASH] actual=$h details=${debugHashString()}');
    }

    return h;
  }

  /// Return a map of the fields used to compute `hashCode` so tests and
  /// debugging helpers can inspect and compare them.
  @visibleForTesting
  Map<String, dynamic> debugHashDetails() {
    return {
      'elementType': elementType.name,
      'mpID': mpID,
      'parentMPID': parentMPID,
      'sameLineComment': sameLineComment,
      'originalLineInTH2File': originalLineInTH2File,
    };
  }

  /// Human-friendly debug string describing the hash inputs.
  @visibleForTesting
  String debugHashString() =>
      debugHashDetails().entries.map((e) => '${e.key}=${e.value}').join(', ');

  THElement copyWith({
    int? mpID,
    int? parentMPID,
    String? sameLineComment,
    bool makeSameLineCommentNull = false,
    String? originalLineInTH2File,
  });

  static THElement fromMap(Map<String, dynamic> map) {
    final THElementType type = THElementType.values.byName(map['elementType']);

    switch (type) {
      case THElementType.area:
        return THArea.fromMap(map);
      case THElementType.areaBorderTHID:
        return THAreaBorderTHID.fromMap(map);
      case THElementType.bezierCurveLineSegment:
        return THBezierCurveLineSegment.fromMap(map);
      case THElementType.comment:
        return THComment.fromMap(map);
      case THElementType.emptyLine:
        return THEmptyLine.fromMap(map);
      case THElementType.encoding:
        return THEncoding.fromMap(map);
      case THElementType.endarea:
        return THEndarea.fromMap(map);
      case THElementType.endcomment:
        return THEndcomment.fromMap(map);
      case THElementType.endline:
        return THEndline.fromMap(map);
      case THElementType.endscrap:
        return THEndscrap.fromMap(map);
      case THElementType.join:
        return TH2Join.fromMap(map);
      case THElementType.line:
        return THLine.fromMap(map);
      case THElementType.lineSegment:
        throw THCustomException(
          'THElementType.lineSegment should not by instantiated by THElementfromMap().',
        );
      case THElementType.mapiahImageInsertConfig:
        return MPImageInsertConfig.fromMap(map);
      case THElementType.multilineCommentContent:
        return THMultilineCommentContent.fromMap(map);
      case THElementType.multilineComment:
        return THMultiLineComment.fromMap(map);
      case THElementType.point:
        return THPoint.fromMap(map);
      case THElementType.scrap:
        return THScrap.fromMap(map);
      case THElementType.straightLineSegment:
        return THStraightLineSegment.fromMap(map);
      case THElementType.unrecognizedCommand:
        return THUnrecognizedCommand.fromMap(map);
      case THElementType.xTherionConfig:
        return THXTherionConfig.fromMap(map);
      case THElementType.xTherionImageInsertConfig:
        return THXTherionImageInsertConfig.fromMap(map);
    }
  }

  int get mpID => _mpID;

  bool isSameClass(Object object);
}
