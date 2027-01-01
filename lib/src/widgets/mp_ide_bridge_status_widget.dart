// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The status bar's IDE link indicator: "Linked to `IDE name`" while linked,
/// "IDE link: off" when Mapiah was started with `--ide_bridge` but isn't
/// linked. Nothing at all without `--ide_bridge`.
class MPIDEBridgeStatusWidget extends StatelessWidget {
  final TextStyle textStyle;

  const MPIDEBridgeStatusWidget({super.key, required this.textStyle});

  /// Whether the indicator takes any room now.
  static bool get isShown =>
      MPLocator().mpIDEBridgeControllerIfCreated?.isEnabled ?? false;

  @override
  Widget build(BuildContext context) {
    final MPIDEBridgeController? bridge =
        MPLocator().mpIDEBridgeControllerIfCreated;

    if (bridge == null) {
      return const SizedBox.shrink();
    }

    return Observer(
      builder: (_) {
        if (!bridge.isEnabled) {
          return const SizedBox.shrink();
        }

        final String? peerName = bridge.peerName;
        final bool isLinked = bridge.isConnected && (peerName != null);
        final String text = isLinked
            ? MPLocator().appLocalizations.ideBridgeStatusLinked(peerName)
            : MPLocator().appLocalizations.ideBridgeStatusOff;

        return Padding(
          padding: const EdgeInsets.only(left: mpButtonMargin),
          child: Row(
            key: const ValueKey<String>('MPIDEBridgeStatusWidget'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLinked ? Icons.link : Icons.link_off,
                size: mpIDEBridgeStatusIconSize,
                color: textStyle.color,
              ),
              const SizedBox(width: mpButtonMargin / 2),
              Flexible(
                child: Text(
                  text,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
