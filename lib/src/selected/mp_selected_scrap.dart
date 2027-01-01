// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_selected_element.dart';

class MPSelectedScrap extends MPSelectedElement {
  late THScrap originalScrapClone;

  MPSelectedScrap({required THScrap originalScrap}) {
    _createClone(originalScrap);
  }

  void _createClone(THScrap originalScrap) {
    final LinkedHashMap<THCommandOptionType, THCommandOption> optionsMapClone =
        LinkedHashMap<THCommandOptionType, THCommandOption>();
    final LinkedHashMap<String, THAttrCommandOption> attrOptionsMapClone =
        LinkedHashMap<String, THAttrCommandOption>();

    originalScrap.optionsMap.forEach((key, value) {
      optionsMapClone[key] = value.copyWith();
    });
    originalScrap.attrOptionsMap.forEach((key, value) {
      attrOptionsMapClone[key] = value.copyWith();
    });

    originalScrapClone = originalScrap.copyWith(
      optionsMap: optionsMapClone,
      attrOptionsMap: attrOptionsMapClone,
    );
  }

  @override
  void updateClone(TH2FileEditController th2FileEditController) {
    final THScrap updatedOriginalScrap = th2FileEditController.th2File
        .scrapByMPID(mpID);

    _createClone(updatedOriginalScrap);
  }

  @override
  THScrap get originalElementClone => originalScrapClone;
}
