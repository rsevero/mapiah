// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_selected_element.dart';

class MPSelectedLine extends MPSelectedElement {
  late THLine originalLineClone;
  final LinkedHashMap<int, THLineSegment> originalLineSegmentsMapClone =
      LinkedHashMap<int, THLineSegment>();

  MPSelectedLine({
    required THLine originalLine,
    required TH2FileEditController th2FileEditController,
  }) {
    _createClone(originalLine, th2FileEditController);
  }

  void _createClone(
    THLine currentLine,
    TH2FileEditController th2FileEditController,
  ) {
    final TH2File th2File = th2FileEditController.th2File;

    /// We need to use the childrenMPIDs directly from the line, because
    /// using originalLine.getLineSegments(th2File) or
    /// originalLine.getLineSegmentMPIDs(th2File,) here messes with the updating
    /// of the control points during interactive editing.
    final Iterable<int> lineSegmentMPIDs = currentLine.childrenMPIDs;

    originalLineSegmentsMapClone.clear();

    for (final int mpID in lineSegmentMPIDs) {
      final THElement lineSegment = th2File.elementByMPID(mpID);

      if (lineSegment is! THLineSegment) {
        continue;
      }

      final LinkedHashMap<THCommandOptionType, THCommandOption> optionsMap =
          LinkedHashMap<THCommandOptionType, THCommandOption>();
      final LinkedHashMap<String, THAttrCommandOption> attrOptionsMap =
          LinkedHashMap<String, THAttrCommandOption>();

      lineSegment.optionsMap.forEach((key, value) {
        optionsMap[key] = value.copyWith();
      });
      lineSegment.attrOptionsMap.forEach((key, value) {
        attrOptionsMap[key] = value.copyWith();
      });

      originalLineSegmentsMapClone[mpID] = lineSegment.copyWith(
        optionsMap: optionsMap,
        attrOptionsMap: attrOptionsMap,
      );
    }

    final List<int> childrenMPIDsClone = currentLine.childrenMPIDs.toList();
    final LinkedHashMap<THCommandOptionType, THCommandOption> optionsMapClone =
        LinkedHashMap<THCommandOptionType, THCommandOption>();
    final LinkedHashMap<String, THAttrCommandOption> attrOptionsMapClone =
        LinkedHashMap<String, THAttrCommandOption>();

    currentLine.optionsMap.forEach((key, value) {
      optionsMapClone[key] = value.copyWith();
    });
    currentLine.attrOptionsMap.forEach((key, value) {
      attrOptionsMapClone[key] = value.copyWith();
    });

    originalLineClone = currentLine.copyWith(
      childrenMPIDs: childrenMPIDsClone,
      optionsMap: optionsMapClone,
      attrOptionsMap: attrOptionsMapClone,
    );
  }

  @override
  void updateClone(TH2FileEditController th2FileEditController) {
    final THLine updatedOriginalLine = th2FileEditController.th2File.lineByMPID(
      mpID,
    );

    _createClone(updatedOriginalLine, th2FileEditController);
  }

  @override
  THElement get originalElementClone => originalLineClone;
}
