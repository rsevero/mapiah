// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_copy_element_result.dart';
import 'package:mapiah/src/auxiliary/mp_copy_template.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_thelement_paste_aux.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/mixins/mp_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

part 'th2_file_edit_copy_paste_controller.g.dart';

class TH2FileEditCopyPasteController = TH2FileEditCopyPasteControllerBase
    with _$TH2FileEditCopyPasteController;

abstract class TH2FileEditCopyPasteControllerBase with Store {
  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  TH2FileEditCopyPasteControllerBase(this._th2FileEditController)
    : _th2File = _th2FileEditController.th2File;

  /// A copied scrap leaves out its `join` lines, which name the original's
  /// elements, and the text of its [THUnrecognizedCommand]s, unless
  /// [keepsJoins], as when it is cut.
  @action
  void copySelectedElements({bool keepsJoins = false}) {
    final TH2FileEditSelectionController selectionController =
        _th2FileEditController.selectionController;
    final Iterable<MPSelectedElement> selectedElements =
        selectionController.mpSelectedElementsLogical.values;

    if (selectedElements.isEmpty) {
      return;
    }

    /// Filter selection to only top elements (THScrap, THPoint, THLine, THArea).
    final List<THElement> topElements = [];
    for (final MPSelectedElement selectedElement in selectedElements) {
      final THElement element = selectedElement.originalElementClone;

      if ((element is THScrap) ||
          (element is THPoint) ||
          (element is THLine) ||
          (element is THArea)) {
        topElements.add(element);
      }
    }

    if (topElements.isEmpty) {
      return;
    }

    /// Initialize tracking set for copied MPIDs (for deduplication).
    final Set<int> trackedMPIDs = {};

    /// Build clipboard with new structure.
    final List<MPCopyElementWithChildren> result = [];

    for (final THElement element in topElements) {
      final List<MPCopyElementWithChildren> entries = _buildCopyResult(
        element,
        mpAddChildAtEndMinusOneOfParentChildrenList,
        trackedMPIDs,
        keepsJoins: keepsJoins,
      );

      result.addAll(entries);
    }

    /// Store as `List<MPCopyElementWithChildren>` in clipboard.
    mpLocator.mpGeneralController.setClipboard(result);
  }

  /// The MPIDs of the existing border lines of [area], in its border order:
  /// the lines a copy of the area adds before it.
  List<int> borderLineMPIDsOfArea(THArea area) {
    final List<int> borderLineMPIDs = <int>[];

    for (final int childMPID in area.childrenMPIDs) {
      final THElement child = _th2File.elementByMPID(childMPID);

      if (child is THAreaBorderTHID) {
        final String borderTHID = child.thID;

        if (_th2File.hasElementByTHID(borderTHID)) {
          borderLineMPIDs.add(_th2File.elementByTHID(borderTHID).mpID);
        }
      }
    }

    return borderLineMPIDs;
  }

  /// Build copy result recursively for one element with its children.
  ///
  /// Returns a `List<MPCopyElementWithChildren>` which may include pre-sibling
  /// entries (e.g., border lines for areas, already duplicated lines).
  List<MPCopyElementWithChildren> _buildCopyResult(
    THElement element,
    int positionAtParent,
    Set<int> trackedMPIDs, {
    required bool keepsJoins,
  }) {
    final List<MPCopyElementWithChildren> result = [];

    /// Handle THArea special case: extract border lines first.
    if (element is THArea) {
      for (final int borderLineMPID in borderLineMPIDsOfArea(element)) {
        if (!trackedMPIDs.contains(borderLineMPID)) {
          /// Call _buildCopyResult recursively with SAME position as area.
          final List<MPCopyElementWithChildren> borderLineEntries =
              _buildCopyResult(
                _th2File.elementByMPID(borderLineMPID),
                positionAtParent,
                trackedMPIDs,
                keepsJoins: keepsJoins,
              );

          result.addAll(borderLineEntries);
        }
      }
    }

    /// Handle THLine special case: check if already copied.
    if (element is THLine) {
      if (trackedMPIDs.contains(element.mpID)) {
        return [];
      }
      trackedMPIDs.add(element.mpID);
    }

    /// Create entry for this element.
    final List<MPCopyElementWithChildren> childrenList = [];

    if (element is THIsParentMixin) {
      final THIsParentMixin parent = element as THIsParentMixin;

      for (final int childMPID in parent.childrenMPIDs) {
        final THElement child = _th2File.elementByMPID(childMPID);

        /// The text of a [THUnrecognizedCommand] can hold `-id`s, which a copy
        /// would double.
        final bool isKeptOnlyByCut =
            (child is TH2Join) || (child is THUnrecognizedCommand);

        if (isKeptOnlyByCut && !keepsJoins) {
          continue;
        }

        final List<MPCopyElementWithChildren> childEntries = _buildCopyResult(
          child,
          mpAddChildAtEndOfParentChildrenList,
          trackedMPIDs,
          keepsJoins: keepsJoins,
        );

        childrenList.addAll(childEntries);
      }
    }

    final MPCopyTemplate template = MPCopyTemplate.fromElement(element);
    final MPCopyElementWithChildren entry = MPCopyElementWithChildren(
      template: template,
      positionAtParent: positionAtParent,
      childrenResult: childrenList,
    );

    result.add(entry);

    return result;
  }

  @action
  List<int> pasteElements() {
    final List<MPCopyElementWithChildren>? clipboard = mpLocator
        .mpGeneralController
        .getClipboard();

    if ((clipboard == null) || clipboard.isEmpty) {
      return const [];
    }

    final int activeScrapMPID = _th2FileEditController.activeScrapID;

    /// Pasted scraps go straight into the file, but any other element needs a
    /// parent scrap: in a file without one, ask for a scrap first and only
    /// then paste.
    if ((activeScrapMPID <= 0) &&
        clipboard.any(
          (MPCopyElementWithChildren entry) =>
              THElement.fromMap(entry.template.elementMap) is! THScrap,
        )) {
      _th2FileEditController.elementEditController.addScrap(
        onScrapCreated: pasteElements,
      );

      return const [];
    }

    /// Materialize and build commands from clipboard.
    final MPTHElementPasteAux pasteAux = MPTHElementPasteAux(
      copyResult: clipboard,
      th2File: _th2File,
      activeScrapMPID: activeScrapMPID,
      elementStartPosition: _th2FileEditController.elementEditController
          .newElementPositionInActiveScrap(),
    );
    final List<MPCommand> topLevelCommands = pasteAux
        .materializeAndBuildCommands();

    if (topLevelCommands.isEmpty) {
      return const [];
    }

    /// Capture pasted MPIDs before execute (they are allocated during
    /// materializeAndBuildCommands, so the list is already populated).
    final List<int> pastedMPIDs = pasteAux.topLevelPastedMPIDs;

    /// Execute as single undo action.
    final MPCommand pasteCommand;

    if (topLevelCommands.length == 1) {
      pasteCommand = topLevelCommands.first;
    } else {
      pasteCommand = MPCommandFactory.multipleCommandsFromList(
        commandsList: topLevelCommands,
        descriptionType: MPCommandDescriptionType.pasteElements,
        completionType:
            MPMultipleElementsCommandCompletionType.elementsListChanged,
      );
    }

    _th2FileEditController.execute(pasteCommand);

    /// After paste: if a scrap was pasted, clear selection; otherwise select
    /// the pasted top-level elements.
    final List<THElement> pastedElements = pastedMPIDs
        .map((mpID) => _th2File.elementByMPID(mpID))
        .toList();
    final bool pastedAScrap = pastedElements.any((e) => e is THScrap);

    if (pastedAScrap) {
      _th2FileEditController.selectionController.clearSelectedElements();
    } else {
      _th2FileEditController.selectionController.setSelectedElements(
        pastedElements,
        setState: true,
      );
    }

    _adjustZoomIfPastedElementsArePartiallyOffScreen(pastedElements);

    _th2FileEditController.triggerSelectedElementsRedraw(setState: true);
    _th2FileEditController.triggerNonSelectedElementsRedraw();

    return pastedMPIDs;
  }

  void _adjustZoomIfPastedElementsArePartiallyOffScreen(
    List<THElement> pastedElements,
  ) {
    final Rect pastedBoundingBox = _getPastedElementsBoundingBoxOnCanvas(
      pastedElements,
    );

    if (pastedBoundingBox == Rect.zero) {
      return;
    }

    final Offset topLeftOnScreen = _th2FileEditController.offsetCanvasToScreen(
      pastedBoundingBox.topLeft,
    );
    final Offset bottomRightOnScreen = _th2FileEditController
        .offsetCanvasToScreen(pastedBoundingBox.bottomRight);
    final Rect pastedBoundingBoxOnScreen = MPNumericAux.orderedRectFromPoints(
      point1: topLeftOnScreen,
      point2: bottomRightOnScreen,
    );
    final Rect screenBoundingBox = _th2FileEditController.screenBoundingBox;
    final bool pastedElementsFullyVisible =
        screenBoundingBox.contains(pastedBoundingBoxOnScreen.topLeft) &&
        screenBoundingBox.contains(pastedBoundingBoxOnScreen.bottomRight);

    if (!pastedElementsFullyVisible) {
      _th2FileEditController.zoomToSelectionWindow(pastedBoundingBox);
    }
  }

  Rect _getPastedElementsBoundingBoxOnCanvas(List<THElement> pastedElements) {
    Rect? boundingBox;

    for (final THElement element in pastedElements) {
      switch (element) {
        case THPoint _:
        case THLine _:
        case THArea _:
        case THScrap _:
          final Rect elementBoundingBox = (element as MPBoundingBoxMixin)
              .getBoundingBox(_th2FileEditController)!;

          boundingBox =
              boundingBox?.expandToInclude(elementBoundingBox) ??
              elementBoundingBox;
        default:
          continue;
      }
    }

    return boundingBox ?? Rect.zero;
  }

  @action
  List<int> duplicateSelectedElements() {
    final List<MPCopyElementWithChildren>? savedClipboard = mpLocator
        .mpGeneralController
        .getClipboard();

    copySelectedElements();

    final List<int> pastedMPIDs = pasteElements();

    mpLocator.mpGeneralController.setClipboard(savedClipboard);

    return pastedMPIDs;
  }

  @action
  void cutSelectedElements() {
    copySelectedElements(keepsJoins: true);
    _th2FileEditController.selectionController.removeSelected(
      descriptionType: MPCommandDescriptionType.cutElements,
    );
  }

  void duplicateScrap(int scrapMPID) {
    duplicateScraps(<int>[scrapMPID]);
  }

  void duplicateScraps(List<int> scrapMPIDs) {
    final TH2FileEditSelectionController selectionController =
        _th2FileEditController.selectionController;
    selectionController.setSelectedElements(
      scrapMPIDs.map(_th2File.scrapByMPID).toList(),
    );

    final List<int> pastedMPIDs = duplicateSelectedElements();

    selectionController.clearSelectedElements();

    if (pastedMPIDs.isNotEmpty) {
      _th2FileEditController.setActiveScrap(pastedMPIDs.first);
    }

    _th2FileEditController.triggerSelectedListChanged();
    _th2FileEditController.triggerSelectedElementsRedraw(setState: true);
    _th2FileEditController.triggerNonSelectedElementsRedraw();
  }

  void copyScrap(int scrapMPID) {
    copyScraps(<int>[scrapMPID]);
  }

  void copyScraps(List<int> scrapMPIDs) {
    final TH2FileEditSelectionController selectionController =
        _th2FileEditController.selectionController;
    selectionController.setSelectedElements(
      scrapMPIDs.map(_th2File.scrapByMPID).toList(),
    );
    copySelectedElements();
    selectionController.clearSelectedElements();
    _th2FileEditController.triggerSelectedListChanged();
    _th2FileEditController.triggerSelectedElementsRedraw(setState: true);
    _th2FileEditController.triggerNonSelectedElementsRedraw();
  }

  void cutScrap(int scrapMPID) {
    cutScraps(<int>[scrapMPID]);
  }

  void cutScraps(List<int> scrapMPIDs) {
    final TH2FileEditSelectionController selectionController =
        _th2FileEditController.selectionController;
    selectionController.setSelectedElements(
      scrapMPIDs.map(_th2File.scrapByMPID).toList(),
    );
    cutSelectedElements();
    selectionController.clearSelectedElements();
    _th2FileEditController.triggerSelectedListChanged();
    _th2FileEditController.triggerSelectedElementsRedraw(setState: true);
    _th2FileEditController.triggerNonSelectedElementsRedraw();
  }
}
