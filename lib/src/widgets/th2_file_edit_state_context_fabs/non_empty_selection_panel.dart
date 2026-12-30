// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mapiah/src/widgets/th2_file_edit_state_context_fabs/shared_widgets.dart';
import 'package:material_ui/material_ui.dart';

class TH2FileEditNonEmptySelectionContextFABsPanel extends StatelessWidget {
  final String heroPrefix;
  final TH2FileEditController th2FileEditController;

  const TH2FileEditNonEmptySelectionContextFABsPanel({
    required this.heroPrefix,
    required this.th2FileEditController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final AppLocalizations appLocalizations = mpLocator.appLocalizations;
        final bool allElementsSelected =
            th2FileEditController.areAllElementsSelected;
        final bool hasSelectedLines = th2FileEditController.hasSelectedLines;
        final bool isInteractiveLineSimplificationDialogOpen =
            th2FileEditController
                .isInteractiveLineSimplificationDialogOpen
                .value;
        final bool isElementTransformsEnabled = th2FileEditController
            .moveScaleRotateElementController
            .isElementTransformsEnabled;
        final TH2FileNode? joinNode = _joinNode;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_select_all_elements',
                  onPressed: () =>
                      _onButtonPressed(MPButtonType.selectAllElements),
                  category: TH2FileEditStateContextFABCategory.selection,
                  icon: allElementsSelected ? Icons.deselect : Icons.select_all,
                  tooltip: allElementsSelected
                      ? MPShortcut.close.tooltip(
                          appLocalizations.th2FileEditPageDeselectAllElements,
                        )
                      : MPShortcut.selectAll.tooltip(
                          appLocalizations.th2FileEditPageSelectAllElements,
                        ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_hide_selected_elements',
                  onPressed: th2FileEditController
                      .hideElementController
                      .performHideSelectedOrClearHidden,
                  category: TH2FileEditStateContextFABCategory.selection,
                  icon: Icons.visibility_off,
                  tooltip: MPShortcut.toggleHidden.tooltip(
                    appLocalizations.th2FileEditPageHideSelectedElements,
                  ),
                ),
              ],
            ),
            TH2FileEditSimplificationFABRow(
              heroPrefix: heroPrefix,
              isEnabled: hasSelectedLines,
              isInteractiveButtonActive:
                  isInteractiveLineSimplificationDialogOpen,
              onButtonPressed: _onButtonPressed,
              onPressedInteractiveSimplification: hasSelectedLines
                  ? () {
                      th2FileEditController
                          .openInteractiveLineSimplificationDialog();
                    }
                  : null,
            ),
            TH2FileEditLineSegmentConversionFABRow(
              heroPrefix: heroPrefix,
              isEnabled: hasSelectedLines,
              onButtonPressed: _onButtonPressed,
            ),
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_open_option_window',
                  onPressed: () =>
                      _onButtonPressed(MPButtonType.openOptionWindow),
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.tune,
                  tooltip: MPShortcut.openOptions.tooltip(
                    appLocalizations.th2FileEditPageOpenOptionWindow,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_reverse_line',
                  onPressed: hasSelectedLines
                      ? () => _onButtonPressed(MPButtonType.reverseLine)
                      : null,
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.compare_arrows,
                  tooltip: MPShortcut.toggleReverse.tooltip(
                    appLocalizations.th2FileEditPageReverseLine,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_toggle_close',
                  onPressed: hasSelectedLines
                      ? () => _onButtonPressed(MPButtonType.toggleClose)
                      : null,
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.pentagon_outlined,
                  tooltip: MPShortcut.toggleClose.tooltip(
                    appLocalizations.th2FileEditPageToggleCloseOption,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_smooth_line_segments',
                  onPressed: hasSelectedLines
                      ? () => _onButtonPressed(MPButtonType.smoothLineSegments)
                      : null,
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.blur_on,
                  tooltip: MPShortcut.toggleSmooth.tooltip(
                    appLocalizations.th2FileEditPageSmoothLineSegments,
                  ),
                ),
                TH2FileEditSlopeBorderOptionFABButton(
                  heroPrefix: heroPrefix,
                  th2FileEditController: th2FileEditController,
                  isEnabled: hasSelectedLines,
                ),
                TH2FileEditVisibilityOptionFABButton(
                  heroPrefix: heroPrefix,
                  th2FileEditController: th2FileEditController,
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_mirror_elements_horizontally',
                  onPressed: isElementTransformsEnabled
                      ? () => th2FileEditController
                            .moveScaleRotateElementController
                            .mirrorSelectedElementsHorizontally()
                      : null,
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.flip,
                  tooltip: MPShortcut.mirrorHorizontally.tooltip(
                    appLocalizations.th2FileEditPageMirrorElementsHorizontally,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_mirror_elements_vertically',
                  onPressed: isElementTransformsEnabled
                      ? () => th2FileEditController
                            .moveScaleRotateElementController
                            .mirrorSelectedElementsVertically()
                      : null,
                  category: TH2FileEditStateContextFABCategory.editTools,
                  icon: Icons.flip_camera_android,
                  child: const TH2FileEditVerticalMirrorFABIcon(),
                  tooltip: MPShortcut.mirrorVertically.tooltip(
                    appLocalizations.th2FileEditPageMirrorElementsVertically,
                  ),
                ),
              ],
            ),
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_split_lines_at_crossings',
                  onPressed: th2FileEditController.hasAtLeastTwoSelectedLines
                      ? () =>
                            _onButtonPressed(MPButtonType.splitLinesAtCrossings)
                      : null,
                  category: TH2FileEditStateContextFABCategory.splitJoinMerge,
                  icon: Icons.call_split,
                  tooltip: MPShortcut.splitLinesAtCrossings.tooltip(
                    appLocalizations.th2FileEditPageSplitLinesAtCrossings,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag:
                      '${heroPrefix}_ctx_join_lines_at_coinciding_extremities',
                  onPressed: th2FileEditController.hasAtLeastTwoSelectedLines
                      ? () => _onButtonPressed(
                          MPButtonType.joinLinesAtCoincidingExtremities,
                        )
                      : null,
                  category: TH2FileEditStateContextFABCategory.splitJoinMerge,
                  icon: Icons.merge,
                  tooltip: MPShortcut.joinLines.tooltip(
                    appLocalizations
                        .th2FileEditPageJoinLinesAtCoincidingExtremities,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_merge_areas',
                  onPressed: th2FileEditController.canMergeAreas
                      ? () => _onButtonPressed(MPButtonType.mergeAreas)
                      : null,
                  category: TH2FileEditStateContextFABCategory.splitJoinMerge,
                  icon: Icons.join_inner,
                  tooltip: MPShortcut.mergeAreas.tooltip(
                    appLocalizations.th2FileEditPageMergeAreas,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_therion_join',
                  onPressed: (joinNode == null)
                      ? null
                      : () => unawaited(
                          MPDialogAux.join(
                            context,
                            node: joinNode,
                            mpIDs: th2FileEditController
                                .selectionController
                                .mpSelectedElementsLogical
                                .keys,
                          ),
                        ),
                  category: TH2FileEditStateContextFABCategory.splitJoinMerge,
                  icon: Icons.link,
                  tooltip: MPShortcut.join.tooltip(
                    appLocalizations.projectTreeJoin,
                  ),
                ),
              ],
            ),
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_copy_elements',
                  onPressed: () => _onButtonPressed(MPButtonType.copyElements),
                  category: TH2FileEditStateContextFABCategory.clipboard,
                  icon: Icons.content_copy,
                  tooltip: MPShortcut.copy.tooltip(
                    appLocalizations.th2FileEditPageCopyElements,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_cut_elements',
                  onPressed: () => _onButtonPressed(MPButtonType.cutElements),
                  category: TH2FileEditStateContextFABCategory.clipboard,
                  icon: Icons.content_cut,
                  tooltip: MPShortcut.cut.tooltip(
                    appLocalizations.th2FileEditPageCutElements,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_paste_elements',
                  onPressed: th2FileEditController.hasClipboardContent
                      ? () => _onButtonPressed(MPButtonType.pasteElements)
                      : null,
                  category: TH2FileEditStateContextFABCategory.clipboard,
                  icon: Icons.content_paste,
                  tooltip: MPShortcut.paste.tooltip(
                    appLocalizations.th2FileEditPagePasteElements,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_duplicate_elements',
                  onPressed: () =>
                      _onButtonPressed(MPButtonType.duplicateElements),
                  category: TH2FileEditStateContextFABCategory.clipboard,
                  icon: Icons.copy_all,
                  tooltip: MPShortcut.duplicate.tooltip(
                    appLocalizations.th2FileEditPageDuplicateElements,
                  ),
                ),
              ],
            ),
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_create_map_connection_lines',
                  onPressed:
                      th2FileEditController.stateController.canPerformCommand(
                        MPShortcut.createMapConnectionLines,
                      )
                      ? () => th2FileEditController.stateController
                            .performCommand(MPShortcut.createMapConnectionLines)
                      : null,
                  category: TH2FileEditStateContextFABCategory.other,
                  icon: Icons.add_link,
                  tooltip: MPShortcut.createMapConnectionLines.tooltip(
                    appLocalizations.th2FileEditPageCreateMapConnectionLines,
                  ),
                ),
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_pan_to_other_line_end',
                  onPressed: th2FileEditController.isSingleLineSelected
                      ? () => _onButtonPressed(MPButtonType.panToOtherLineEnd)
                      : null,
                  category: TH2FileEditStateContextFABCategory.other,
                  icon: Icons.swap_horiz,
                  tooltip: MPShortcut.panToOtherLineEnd.tooltip(
                    appLocalizations.th2FileEditPagePanToOtherLineEnd,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// The project tree node of the file, to write a Therion `join` of the
  /// selected elements; null when the file isn't in the project or something
  /// other than points and lines is selected. The selection is always in one
  /// scrap, so one element is enough: the dialog asks for the others.
  TH2FileNode? get _joinNode {
    final THProjectController projectController = mpLocator.thProjectController;
    final Iterable<MPSelectedElement> selected = th2FileEditController
        .selectionController
        .mpSelectedElementsLogical
        .values;

    if ((projectController.projectRootNode == null) ||
        projectController.isParsing ||
        selected.isEmpty ||
        !selected.every(
          (MPSelectedElement element) =>
              (element is MPSelectedPoint) || (element is MPSelectedLine),
        )) {
      return null;
    }

    return projectController.th2FileNodeAt(
      th2FileEditController.th2File.filename,
    );
  }

  void _onButtonPressed(MPButtonType buttonType) {
    th2FileEditController.stateController.onButtonPressed(buttonType);
  }
}
