// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_error_dialog.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th2_file_edit_action_buttons_widget.dart';
import 'package:mapiah/src/widgets/th2_file_edit_bottom_status_bar_widget.dart';
import 'package:mapiah/src/widgets/th2_file_edit_last_used_pla_buttons_widget.dart';
import 'package:mapiah/src/widgets/th2_file_edit_state_action_buttons_widget.dart';
import 'package:mapiah/src/widgets/th2_file_edit_state_context_fabs_widget.dart';
import 'package:mapiah/src/widgets/mp_loupe_widget.dart';
import 'package:mapiah/src/widgets/th2_file_widget.dart';
import 'package:mapiah/src/widgets/th2_broken_file_body_widget.dart';
import 'package:mapiah/src/widgets/th2_text_edit_body_widget.dart';
import 'package:material_ui/material_ui.dart';

class TH2FileEditBodyWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;
  final Future<TH2FileEditControllerCreateResult> loadFuture;
  final VoidCallback onLoadFailed;
  final VoidCallback? onReload;

  const TH2FileEditBodyWidget({
    required this.th2FileEditController,
    required this.loadFuture,
    required this.onLoadFailed,
    this.onReload,
    super.key,
  });

  @override
  State<TH2FileEditBodyWidget> createState() => _TH2FileEditBodyWidgetState();
}

class _TH2FileEditBodyWidgetState extends State<TH2FileEditBodyWidget> {
  late final TH2FileEditController th2FileEditController;
  late AppLocalizations appLocalizations;
  late ColorScheme colorScheme;
  bool _loadFailureHandled = false;

  @override
  void initState() {
    super.initState();

    th2FileEditController = widget.th2FileEditController;
    appLocalizations = mpLocator.appLocalizations;
    widget.loadFuture.then<void>(
      (_) => th2FileEditController.enterTextModeIfOpenedWithWarnings(),
      onError: (Object error, StackTrace stackTrace) {
        // The failed load is handled by the FutureBuilder.
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String heroPrefix = th2FileEditController.th2FileMPID.toString();

    appLocalizations = mpLocator.appLocalizations;
    colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: FutureBuilder<TH2FileEditControllerCreateResult>(
            future: widget.loadFuture,
            builder:
                (
                  BuildContext context,
                  AsyncSnapshot<TH2FileEditControllerCreateResult> snapshot,
                ) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Text(
                        appLocalizations.th2FileEditPageLoadingFile(
                          th2FileEditController.currentScrapName,
                        ),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    _handleLoadFailure(
                      errorMessages: <String>[snapshot.error.toString()],
                      error: snapshot.error,
                      stackTrace: snapshot.stackTrace,
                    );

                    return Container();
                  } else if (snapshot.hasData) {
                    return Observer(
                      builder: (_) {
                        if (th2FileEditController.editMode ==
                            TH2EditMode.text) {
                          return TH2TextEditBodyWidget(
                            th2FileEditController: th2FileEditController,
                          );
                        }

                        if (th2FileEditController.isBroken) {
                          return TH2BrokenFileBodyWidget(
                            controller: th2FileEditController,
                            onReload: widget.onReload,
                          );
                        }

                        return _buildEditor(heroPrefix);
                      },
                    );
                  } else {
                    throw Exception(
                      'Unexpected snapshot state: ${snapshot.connectionState}',
                    );
                  }
                },
          ),
        ),
        Observer(
          builder: (_) {
            if (th2FileEditController.isBroken ||
                (th2FileEditController.editMode != TH2EditMode.canvas)) {
              return const SizedBox.shrink();
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TH2FileEditLastUsedPLAButtonsWidget(
                  th2FileEditController: th2FileEditController,
                ),
                TH2FileEditBottomStatusBarWidget(
                  th2FileEditController: th2FileEditController,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildEditor(String heroPrefix) {
    final Widget editorStack = Stack(
      children: [
        // Canvas painters draw pan/zoom-transformed content without
        // bounds; clip so it never spills over neighboring areas like the
        // project sidebar.
        ClipRect(
          child: TH2FileWidget(
            key: th2FileEditController.getTH2FileWidgetGlobalKey(),
            th2FileEditController: th2FileEditController,
          ),
        ),
        // Above the canvas, so the loupe's grip takes the pointer instead of
        // the canvas, and below the buttons, which stay on top of it.
        MPLoupeWidget(
          key: ValueKey('MPLoupeWidget|${th2FileEditController.th2FileMPID}'),
          th2FileEditController: th2FileEditController,
        ),
        TH2FileEditStateActionButtonsWidget(
          heroPrefix: heroPrefix,
          th2FileEditController: th2FileEditController,
        ),
        TH2FileEditActionButtonsWidget(
          heroPrefix: heroPrefix,
          th2FileEditController: th2FileEditController,
        ),
        TH2FileEditStateContextFABsWidget(
          heroPrefix: heroPrefix,
          th2FileEditController: th2FileEditController,
        ),
      ],
    );

    if (!mpDebugMousePosition) {
      return editorStack;
    }

    return MouseRegion(
      onHover: (event) =>
          th2FileEditController.performSetMousePosition(event.localPosition),
      child: editorStack,
    );
  }

  /// Evicts a failed load and presents its diagnostic exactly once.
  void _handleLoadFailure({
    required List<String> errorMessages,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (_loadFailureHandled) {
      return;
    }

    _loadFailureHandled = true;

    if (error != null) {
      mpLocator.mpLog.e(
        'Failed to load TH2 file',
        error: error,
        stackTrace: stackTrace,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      /// Registry changes must not happen during a build, and the failed
      /// load's cleanup must run even when this body is already unmounted.
      widget.onLoadFailed();

      if (!mounted) {
        return;
      }

      showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return MPErrorDialog(
            errorMessages: errorMessages,
            filename: th2FileEditController.th2File.filename,
          );
        },
      ).then((_) {
        th2FileEditController.close();
      });
    });
  }
}
