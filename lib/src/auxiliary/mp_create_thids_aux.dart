// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// An element and the Therion id the create IDs commands give it.
typedef MPPlannedTHID = ({THElement element, String thID});

/// Picks the Therion ids the create IDs commands give to points, lines and
/// areas that have none.
///
/// Ids are `<scrap id>-point<n>`, `<scrap id>-line<n>` or
/// `<scrap id>-area<n>`. Therion resolves ids per survey, across files, and
/// scrap ids are already unique there, so the scrap prefix keeps generated ids
/// unique too. `<n>` is the smallest counter from 1 for which the id is free
/// in the file and not picked earlier in the same run.
class MPCreateTHIDsAux {
  /// The ids to create, in file order: scrap by scrap, then each scrap's
  /// children in order.
  ///
  /// [mpIDs] is the scope: a scrap stands for all its points, lines and areas,
  /// and a point, line or area stands for itself. `null` means every scrap of
  /// [th2File]. Elements that already have an id, and elements that aren't
  /// points, lines or areas directly inside a scrap, are left out.
  static List<MPPlannedTHID> plan({
    required TH2File th2File,
    Iterable<int>? mpIDs,
  }) {
    final Set<int> scope = _scopeElementMPIDs(
      th2File: th2File,
      mpIDs: mpIDs ?? th2File.scrapMPIDs,
    );
    final List<MPPlannedTHID> planned = <MPPlannedTHID>[];

    if (scope.isEmpty) {
      return planned;
    }

    final Set<String> reservedTHIDs = <String>{};
    final Map<String, int> nextCounterByPrefix = <String, int>{};

    for (final int scrapMPID in th2File.scrapMPIDs) {
      final THScrap scrap = th2File.scrapByMPID(scrapMPID);

      for (final int childMPID in scrap.childrenMPIDs) {
        if (!scope.contains(childMPID)) {
          continue;
        }

        final THElement element = th2File.elementByMPID(childMPID);
        final String prefix = '${scrap.thID}-${_kindPrefix(element)}';
        int counter = nextCounterByPrefix[prefix] ?? 1;
        String thID = '$prefix$counter';

        while (th2File.hasElementByTHID(thID) || reservedTHIDs.contains(thID)) {
          counter++;
          thID = '$prefix$counter';
        }

        reservedTHIDs.add(thID);
        nextCounterByPrefix[prefix] = counter + 1;
        planned.add((element: element, thID: thID));
      }
    }

    return planned;
  }

  /// The mpIDs of the points, lines and areas without an id that [mpIDs]
  /// stands for.
  static Set<int> _scopeElementMPIDs({
    required TH2File th2File,
    required Iterable<int> mpIDs,
  }) {
    final Set<int> scope = <int>{};

    for (final int mpID in mpIDs) {
      final THElement? element = th2File.tryElementByMPID(mpID);

      if (element is THScrap) {
        for (final int childMPID in element.childrenMPIDs) {
          if (_needsTHID(th2File.elementByMPID(childMPID))) {
            scope.add(childMPID);
          }
        }
      } else if ((element != null) &&
          _needsTHID(element) &&
          (th2File.tryElementByMPID(element.parentMPID) is THScrap)) {
        scope.add(mpID);
      }
    }

    return scope;
  }

  /// Whether [element] is a point, line or area without an id.
  static bool _needsTHID(THElement element) {
    return ((element is THPoint) ||
            (element is THLine) ||
            (element is THArea)) &&
        (MPCommandOptionAux.getID(element) == null);
  }

  static String _kindPrefix(THElement element) {
    return switch (element) {
      THPoint() => mpPointTHIDPrefix,
      THLine() => mpLineTHIDPrefix,
      _ => mpAreaTHIDPrefix,
    };
  }
}
