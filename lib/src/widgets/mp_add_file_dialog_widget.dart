// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_add_scrap_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_encoding_widget.dart';
import 'package:material_ui/material_ui.dart';

class MPAddFileDialogWidget extends StatefulWidget {
  final VoidCallback onPressedClose;

  const MPAddFileDialogWidget({super.key, required this.onPressedClose});

  @override
  State<MPAddFileDialogWidget> createState() => _MPAddFileDialogWidgetState();
}

class _MPAddFileDialogWidgetState extends State<MPAddFileDialogWidget> {
  String _selectedEncoding = mpDefaultEncoding;
  String _validScrapTHID = '';
  THProjectionCommandOption? _projectionOption;
  THScrapScaleCommandOption? _scaleOption;
  bool _scrapConfigValid = false;

  final GlobalKey<MPEncodingWidgetState> _encodingKey = GlobalKey();
  final GlobalKey _scrapKernelKey = GlobalKey();

  bool get _isOkEnabled => _scrapConfigValid;

  final AppLocalizations appLocalizations = mpLocator.appLocalizations;

  void _onOkPressed() {
    if (!_isOkEnabled) return;
    final String scrapTHID = _validScrapTHID;
    final String encoding = _selectedEncoding;
    final List<THCommandOption> scrapOptions = [];

    if (_projectionOption != null) {
      scrapOptions.add(_projectionOption!);
    }
    if (_scaleOption != null) {
      scrapOptions.add(_scaleOption!);
    }

    final TH2FileEditController th2FileEditController = mpLocator
        .mpGeneralController
        .getTH2FileEditControllerForNewFile(
          scrapTHID: scrapTHID,
          scrapOptions: scrapOptions,
          encoding: encoding,
        );
    final String fileName = th2FileEditController.th2File.filename;

    th2FileEditController.setCanvasScale(mpDefaultTH2FileScale);

    /// TH2FileTabsPage is always the app's root route, so no navigation is
    /// needed after adding the tab.
    mpLocator.mpGeneralController.addFileTab(fileName);

    widget.onPressedClose();
  }

  void _onCancelPressed() {
    widget.onPressedClose();
  }

  // Generic helper to defer a state update until after the current frame,
  // avoiding setState() during build and reducing repeated boilerplate.
  void _deferUpdate<T>(
    T newValue,
    T Function() currentGetter,
    void Function(T) assign,
  ) {
    if ((!mounted) || (currentGetter() == newValue)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (currentGetter() != newValue) {
        setState(() => assign(newValue));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SizedBox(
      width: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    appLocalizations.mpNewScrapDialogCreateNewScrap,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: mpButtonSpace),

                  Text(
                    appLocalizations.mpEncodingLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  MPEncodingWidget(
                    key: _encodingKey,
                    currentEncoding: null,
                    showActionButtons: false,
                    onValidOptionChanged: (enc) {
                      if (enc != null) {
                        _selectedEncoding = enc;
                      }
                    },
                  ),
                  const SizedBox(height: mpButtonSpace * 2),
                  MPAddScrapDialogWidget(
                    key: _scrapKernelKey,
                    initialScrapTHID: '${mpScrapTHIDPrefix}1',
                    showActionButtons: false,
                    onValidScrapTHIDChanged: (id) => _deferUpdate<String>(
                      id,
                      () => _validScrapTHID,
                      (v) => _validScrapTHID = v,
                    ),
                    onProjectionChanged: (opt) => _projectionOption = opt,
                    onScaleChanged: (opt) => _scaleOption = opt,
                    onValidityChanged: (isValid) => _deferUpdate<bool>(
                      isValid,
                      () => _scrapConfigValid,
                      (v) => _scrapConfigValid = v,
                    ),
                  ),
                ],
              ),
            ),
          ),
          MPDialogBottomWidget(
            child: MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  label: appLocalizations.mpButtonCancel,
                  onPressed: _onCancelPressed,
                  role: MPDialogButtonRole.cancel,
                ),
                MPDialogButton(
                  label: appLocalizations.mpButtonOK,
                  onPressed: _isOkEnabled ? _onOkPressed : null,
                  role: MPDialogButtonRole.main,
                  style: MPDialogButtonStyle.elevated,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
