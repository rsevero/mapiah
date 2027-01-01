// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

typedef MPModalChildBuilder = Widget Function(VoidCallback onPressedClose);

class MPModalOverlayWidget {
  static OverlayEntry show({
    required BuildContext context,
    bool dismissOnBarrierTap = true,
    bool scrollChild = true,
    VoidCallback? onDismissed,
    required MPModalChildBuilder childBuilder,
  }) {
    late OverlayEntry entry;

    void remove() {
      entry.remove();
      onDismissed?.call();
    }

    entry = OverlayEntry(
      opaque: false,
      maintainState: true,
      builder: (ctx) {
        final Size screenSize = MediaQuery.of(ctx).size;
        final double maxDialogHeight =
            screenSize.height - mpOverlayWindowOutsidePadding * 2;

        return Stack(
          children: [
            // Barrier
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: dismissOnBarrierTap ? remove : null,
                child: Semantics(
                  label: AppLocalizations.of(ctx).mpModalBarrierSemanticsLabel,
                  container: true,
                  child: AbsorbPointer(
                    absorbing: true,
                    child: const ColoredBox(color: Colors.black54),
                  ),
                ),
              ),
            ),
            // Dialog
            Padding(
              padding: const EdgeInsets.all(mpOverlayWindowOutsidePadding),
              child: Center(
                child: Material(
                  elevation: 12,
                  color: Theme.of(ctx).colorScheme.surface,
                  borderRadius: BorderRadius.circular(
                    mpOverlayWindowCornerRadius,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 280),
                    child: IntrinsicWidth(
                      child: IntrinsicHeight(
                        child: Shortcuts(
                          shortcuts: <LogicalKeySet, Intent>{
                            LogicalKeySet(LogicalKeyboardKey.escape):
                                const DismissIntent(),
                          },
                          child: Actions(
                            actions: <Type, Action<Intent>>{
                              DismissIntent: CallbackAction<DismissIntent>(
                                onInvoke: (_) {
                                  remove();
                                  return null;
                                },
                              ),
                            },
                            child: MPDialogKeysWidget(
                              child: FocusScope(
                                autofocus: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    mpOverlayWindowPadding,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          maxDialogHeight -
                                          (mpOverlayWindowPadding * 2),
                                    ),
                                    child: scrollChild
                                        ? SingleChildScrollView(
                                            child: childBuilder(remove),
                                          )
                                        : childBuilder(remove),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(entry);

    return entry;
  }
}
