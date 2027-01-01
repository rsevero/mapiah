// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/widgets/mp_overlay_window_block_widget.dart';
import 'package:mapiah/src/widgets/mp_overlay_window_widget.dart';
import 'package:mapiah/src/widgets/options/mp_option_type_being_edited_tracking_mixin.dart';
import 'package:mapiah/src/widgets/types/mp_option_state_type.dart';
import 'package:mapiah/src/widgets/types/mp_overlay_window_block_type.dart';
import 'package:mapiah/src/widgets/types/mp_overlay_window_type.dart';
import 'package:mapiah/src/widgets/types/mp_widget_position_type.dart';
import 'package:material_ui/material_ui.dart';

class MPMultipleChoicesWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;
  final MPOptionInfo optionInfo;
  final Map<String, String> choices;
  final Offset outerAnchorPosition;
  final MPWidgetPositionType innerAnchorType;

  MPMultipleChoicesWidget({
    super.key,
    required this.th2FileEditController,
    required this.optionInfo,
    required this.choices,
    required this.outerAnchorPosition,
    required this.innerAnchorType,
  });

  @override
  State<MPMultipleChoicesWidget> createState() =>
      _MPMultipleChoicesWidgetState();
}

class _MPMultipleChoicesWidgetState extends State<MPMultipleChoicesWidget>
    with MPOptionTypeBeingEditedTrackingMixin<MPMultipleChoicesWidget> {
  @override
  Widget build(BuildContext context) {
    final String selectedChoice =
        widget.optionInfo.state == MPOptionStateType.unset
        ? mpUnsetOptionID
        : (widget.optionInfo.currentChoice ?? '');
    final THCommandOptionType optionInfoType = widget.optionInfo.type;

    return MPOverlayWindowWidget(
      title: MPTextToUser.getCommandOptionType(optionInfoType),
      overlayWindowType: MPOverlayWindowType.secondary,
      outerAnchorPosition: widget.outerAnchorPosition,
      innerAnchorType: widget.innerAnchorType,
      th2FileEditController: widget.th2FileEditController,
      children: [
        const SizedBox(height: mpButtonSpace),
        MPOverlayWindowBlockWidget(
          overlayWindowBlockType: MPOverlayWindowBlockType.secondary,
          padding: mpOverlayWindowBlockEdgeInsets,
          children: [
            RadioGroup<String>(
              groupValue: selectedChoice,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  _onChoiceSelected(context, newValue);
                }
              },
              child: Column(
                children: widget.choices.entries.map((entry) {
                  final String value = entry.key;
                  final String label = entry.value;

                  return RadioListTile<String>(
                    key: ValueKey(
                      "MPMultipleChoicesWidget|${optionInfoType.name}|RadioListTile|$value",
                    ),
                    value: value,
                    contentPadding: EdgeInsets.zero,
                    title: Row(
                      children: [
                        Flexible(child: Text(label)),
                        if (value == widget.optionInfo.defaultChoice)
                          Padding(
                            padding: const EdgeInsets.only(left: mpButtonSpace),
                            child: Text(
                              '*',
                              style: TextStyle(
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onChoiceSelected(BuildContext context, String newValue) {
    widget.th2FileEditController.userInteractionController
        .prepareSetMultipleOptionChoice(
          optionType: widget.optionInfo.type,
          choice: newValue,
        );
  }
}
