// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of the dialogs of the project commands, such as _Equate
/// stations…_: the title and the content, which scroll, over _Cancel_ and the
/// button that runs the command, which stay visible.
class MPProjectCommandDialogWidget extends StatelessWidget {
  final double width;

  final String title;

  /// What goes under the title.
  final List<Widget> children;

  final Key cancelKey;

  /// The main button.
  final MPDialogButton actionButton;

  const MPProjectCommandDialogWidget({
    super.key,
    required this.width,
    required this.title,
    required this.children,
    required this.cancelKey,
    required this.actionButton,
  });

  @override
  Widget build(BuildContext context) {
    return MPDialogKeysWidget(
      child: AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ...children,
                    ],
                  ),
                ),
              ),
              MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      key: cancelKey,
                      label: MPLocator().appLocalizations.mpButtonCancel,
                      onPressed: () => Navigator.of(context).pop(),
                      role: MPDialogButtonRole.cancel,
                      style: MPDialogButtonStyle.outlined,
                    ),
                    actionButton,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
