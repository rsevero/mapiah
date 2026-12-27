// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

class MPTH2FileEditStateAddPoint extends MPTH2FileEditState
    with
        MPTH2FileEditPageAltClickMixin,
        MPTH2FileEditStateMoveCanvasMixin,
        MPTH2FileEditStateKeyDownMixin {
  MPTH2FileEditStateAddPoint({required super.th2FileEditController});

  @override
  void setCursor() {
    th2FileEditController.setCanvasCursor(MPCustomMouseCursorAux.addPoint);
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    final MPPLATypeSubtype pointTypeSubtype = elementEditController
        .getPointTypeAndSubtypeForNewPoint();

    th2FileEditController.setStatusBarMessage(
      mpLocator.appLocalizations.th2FileEditPageAddPointStatusBarMessage(
        pointTypeSubtype.typeSubtypeID,
      ),
    );
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    th2FileEditController.setStatusBarMessage('');
  }

  @override
  Future<void> onPrimaryButtonClick(PointerUpEvent event) async {
    if (onAltPrimaryButtonClick(event)) {
      return Future.value();
    }

    final MPPLATypeSubtype typeSubtype = elementEditController
        .getPointTypeAndSubtypeForNewPoint();
    final Offset snapedScreenOffset = snapController
        .getScreenSnapedOffsetFromScreenOffset(event.localPosition);

    elementEditController.addPoint(
      newPointScreenPosition: snapedScreenOffset,
      pointTypeString: typeSubtype.type,
      pointSubtypeString: typeSubtype.subtype,
    );

    return Future.value();
  }

  @override
  void onSelectAll() {
    selectionController.selectAllElements();
  }

  @override
  MPTH2FileEditStateType get type => MPTH2FileEditStateType.addPoint;
}
