// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_selected_element.dart';

class MPSelectedArea extends MPSelectedElement {
  late THArea originalAreaClone;
  final List<MPSelectedLine> originalLines = [];

  MPSelectedArea({
    required THArea originalArea,
    required TH2FileEditController th2FileEditController,
  }) {
    _createClone(originalArea, th2FileEditController);
  }

  void _createClone(
    THArea originalArea,
    TH2FileEditController th2FileEditController,
  ) {
    final LinkedHashMap<THCommandOptionType, THCommandOption> optionsMapClone =
        LinkedHashMap<THCommandOptionType, THCommandOption>();
    final LinkedHashMap<String, THAttrCommandOption> attrOptionsMapClone =
        LinkedHashMap<String, THAttrCommandOption>();

    originalArea.optionsMap.forEach((key, value) {
      optionsMapClone[key] = value.copyWith();
    });
    originalArea.attrOptionsMap.forEach((key, value) {
      attrOptionsMapClone[key] = value.copyWith();
    });

    originalAreaClone = originalArea.copyWith(
      optionsMap: optionsMapClone,
      attrOptionsMap: attrOptionsMapClone,
    );

    final List<int> lineMPIDs = originalArea.getLineMPIDs(
      th2FileEditController.th2File,
    );
    final Map<int, MPSelectable> mpSelectableElements = th2FileEditController
        .selectionController
        .getMPSelectableElements();

    for (final int lineMPID in lineMPIDs) {
      originalLines.add(
        MPSelectedLine(
          originalLine:
              (mpSelectableElements[lineMPID] as MPSelectableLine).element
                  as THLine,
          th2FileEditController: th2FileEditController,
        ),
      );
    }
  }

  @override
  void updateClone(TH2FileEditController th2FileEditController) {
    final THArea updatedOriginalArea = th2FileEditController.th2File.areaByMPID(
      mpID,
    );

    _createClone(updatedOriginalArea, th2FileEditController);
  }

  @override
  THArea get originalElementClone => originalAreaClone;
}
