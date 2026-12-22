// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';

/// A station of the _Equate stations_ dialog: one of the project's, or text
/// that names none of them, written as typed.
class THEquateStation {
  final THStationIndexEntry? entry;

  final String text;

  THEquateStation.known(THStationIndexEntry this.entry) : text = entry.fullName;

  const THEquateStation.typed(this.text) : entry = null;

  /// What tells two stations apart: the full name of a known one, the text
  /// of a typed one.
  String get identity => entry?.fullName ?? text;
}
