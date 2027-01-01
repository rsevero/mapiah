// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_status_widget.dart';
import 'package:mapiah/src/widgets/mp_zoom_percentage_widget.dart';
import 'package:material_ui/material_ui.dart';

class TH2FileEditBottomStatusBarWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;

  const TH2FileEditBottomStatusBarWidget({
    required this.th2FileEditController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BottomAppBar(
      height: mpStatusBarHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: mpStatusBarHorizontalPadding,
        vertical: mpStatusBarVerticalPadding,
      ),
      color: colorScheme.secondary,
      child: Observer(
        builder: (_) {
          final TextStyle statusBarTextStyle = TextStyle(
            color: colorScheme.onSecondary,
            fontStyle: FontStyle.italic,
          );
          final TextStyle statusBarInfoStyle = TextStyle(
            color: colorScheme.onSecondary,
          );
          final String currentScrapName =
              th2FileEditController.currentScrapName;
          final String statusBarMessage =
              th2FileEditController.statusBarMessage;
          final String canvasScaleAsPercentageText =
              th2FileEditController.canvasScaleAsPercentageText;
          final Offset? movingMousePosition =
              th2FileEditController.movingMousePosition;
          final String movingMousePositionText = _movingMousePositionText(
            movingMousePosition: movingMousePosition,
          );
          final double ideBridgeMinWidth = MPIDEBridgeStatusWidget.isShown
              ? mpIDEBridgeStatusMinWidth
              : 0;

          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double maxScrapNameWidth = constraints.maxWidth / 5;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxScrapNameWidth),
                    child: Text(
                      currentScrapName,
                      style: statusBarInfoStyle,
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: mpButtonMargin),
                  Expanded(
                    child: _buildMessageAndInfo(
                      statusBarMessage: statusBarMessage,
                      statusBarTextStyle: statusBarTextStyle,
                      movingMousePositionText: movingMousePositionText,
                      statusBarInfoStyle: statusBarInfoStyle,
                      ideBridgeMinWidth: ideBridgeMinWidth,
                    ),
                  ),
                  const SizedBox(width: mpButtonMargin),
                  Align(
                    alignment: Alignment.centerRight,
                    child: MPZoomPercentageWidget(
                      th2FileEditController: th2FileEditController,
                      canvasScaleAsPercentageText: canvasScaleAsPercentageText,
                      textStyle: statusBarInfoStyle,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Where they don't all fit, the message gives way first, then the IDE link
  /// and last the mouse position.
  Widget _buildMessageAndInfo({
    required String statusBarMessage,
    required TextStyle statusBarTextStyle,
    required String movingMousePositionText,
    required TextStyle statusBarInfoStyle,
    required double ideBridgeMinWidth,
  }) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Row(
          children: [
            Expanded(
              child: Text(
                statusBarMessage,
                style: statusBarTextStyle,
                textAlign: TextAlign.left,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (movingMousePositionText.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                          0,
                          constraints.maxWidth - ideBridgeMinWidth,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: mpButtonMargin),
                        child: Text(
                          movingMousePositionText,
                          style: statusBarInfoStyle,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  Flexible(
                    child: MPIDEBridgeStatusWidget(
                      textStyle: statusBarInfoStyle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _movingMousePositionText({required Offset? movingMousePosition}) {
    if (movingMousePosition == null) {
      return '';
    }

    return mpLocator.appLocalizations.mpTH2FileEditPageMousePosition(
      movingMousePosition.dx.toStringAsFixed(1),
      movingMousePosition.dy.toStringAsFixed(1),
    );
  }
}
