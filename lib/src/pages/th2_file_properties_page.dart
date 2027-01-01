// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_properties_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:material_ui/material_ui.dart';

class TH2FilePropertiesPage extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  const TH2FilePropertiesPage({required this.th2FileEditController, super.key});

  @override
  State<TH2FilePropertiesPage> createState() => _TH2FilePropertiesPageState();
}

class _TH2FilePropertiesPageState extends State<TH2FilePropertiesPage> {
  late final TH2FilePropertiesController _propertiesController;
  late String _selectedEncoding;

  @override
  void initState() {
    super.initState();
    _propertiesController = widget.th2FileEditController.propertiesController;
    _selectedEncoding = _propertiesController.encoding;
  }

  void _save() {
    _propertiesController.prepareSetEncoding(_selectedEncoding);
    Navigator.of(context).pop();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final List<String> availableEncodings = mpLocator.mpGeneralController
        .getAvailableEncodings();

    if (!availableEncodings.contains(_selectedEncoding)) {
      availableEncodings.add(_selectedEncoding);
    }

    return MPDialogKeysWidget(
      handlesEscape: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(appLocalizations.th2FilePropertiesPageTitle),
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appLocalizations.th2FilePropertiesPageEncodingLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8.0),

              /// Wider with a large text, as the end of an encoding's name tells
              /// it from the others.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: mpFilePropertiesEncodingDropdownMinWidth,
                ),
                child: IntrinsicWidth(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedEncoding,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: availableEncodings
                        .map(
                          (String enc) => DropdownMenuItem<String>(
                            value: enc,
                            child: Text(enc),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _selectedEncoding = value;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                appLocalizations.th2FilePropertiesPageEncodingDescription,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24.0),
              MPDialogButtonsWidget(
                buttons: <MPDialogButton>[
                  MPDialogButton(
                    label: appLocalizations.mpButtonSaveAndClose,
                    onPressed: _save,
                    role: MPDialogButtonRole.main,
                    style: MPDialogButtonStyle.elevated,
                  ),
                  MPDialogButton(
                    label: appLocalizations.th2FilePropertiesPageClose,
                    onPressed: _cancel,
                    role: MPDialogButtonRole.cancel,
                    style: MPDialogButtonStyle.elevated,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
