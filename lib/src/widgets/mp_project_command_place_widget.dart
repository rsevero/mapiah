// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The dropdown choosing where a command line that names objects of the
/// project goes, in the dialogs that write one, such as _Equate stations_
/// and _Join_.
class MPProjectCommandPlaceWidget extends StatelessWidget {
  final Key dropdownKey;

  final List<THProjectCommandPlace> places;

  final THProjectCommandPlace? place;

  /// Null disables the dropdown.
  final ValueChanged<THProjectCommandPlace?>? onChanged;

  const MPProjectCommandPlaceWidget({
    super.key,
    required this.dropdownKey,
    required this.places,
    required this.place,
    required this.onChanged,
  });

  /// How [place] is shown: `Inside survey first.main (first.th)`.
  static String label(
    AppLocalizations appLocalizations,
    THProjectCommandPlace place,
  ) {
    final String file = p.basename(place.filePath);

    return (place.kind == THProjectCommandPlaceKind.insideSurvey)
        ? appLocalizations.equateStationsPlaceInsideSurvey(
            place.surveyPath,
            file,
          )
        : appLocalizations.equateStationsPlaceTopLevel(file);
  }

  /// A plain dropdown, not a form field, so its value follows the places,
  /// which change with the objects named.
  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: appLocalizations.equateStationsPlaceLabel,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<THProjectCommandPlace>(
          key: dropdownKey,
          value: place,
          isExpanded: true,
          isDense: true,
          items: <DropdownMenuItem<THProjectCommandPlace>>[
            for (final THProjectCommandPlace item in places)
              DropdownMenuItem<THProjectCommandPlace>(
                value: item,
                child: Text(
                  label(appLocalizations, item),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
