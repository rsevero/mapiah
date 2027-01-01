// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mapiah/src/widgets/th2_file_edit_state_context_fabs/shared_widgets.dart';
import 'package:material_ui/material_ui.dart';

class TH2FileEditEmptySelectionContextFABsPanel extends StatelessWidget {
  final String heroPrefix;
  final TH2FileEditController th2FileEditController;

  const TH2FileEditEmptySelectionContextFABsPanel({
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
        final bool hasSelectableElements =
            th2FileEditController.enableSelectButton;
        final bool allElementsVisible =
            th2FileEditController.hideElementController.allElementsVisible;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
                TH2FileEditStateContextFABButton(
                  context: context,
                  heroTag: '${heroPrefix}_ctx_select_all_elements',
                  onPressed: hasSelectableElements
                      ? () => _onButtonPressed(MPButtonType.selectAllElements)
                      : null,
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
                  heroTag: '${heroPrefix}_ctx_show_all_hidden_elements',
                  onPressed: allElementsVisible
                      ? null
                      : th2FileEditController
                            .hideElementController
                            .performHideSelectedOrClearHidden,
                  category: TH2FileEditStateContextFABCategory.selection,
                  icon: Icons.visibility,
                  tooltip: MPShortcut.toggleHidden.tooltip(
                    appLocalizations.th2FileEditPageShowAllHiddenElements,
                  ),
                ),
              ],
            ),
            TH2FileEditStateContextFABCategoryRow(
              buttons: <Widget>[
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
              ],
            ),
          ],
        );
      },
    );
  }

  void _onButtonPressed(MPButtonType buttonType) {
    th2FileEditController.stateController.onButtonPressed(buttonType);
  }
}
