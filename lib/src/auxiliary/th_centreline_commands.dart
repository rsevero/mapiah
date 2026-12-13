// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The commands of a `centreline` block, as Therion reads them: the
/// `thdata.h` commands and the data object options `thdataobject.h` lets a
/// centreline line set. Every other first word of a centreline line starts
/// a data line.
///
/// Used to tell commands from data (`THCentrelineAux`) and to suggest them
/// (`THTextCompletionVocabulary`), so both read centrelines alike.
const Set<String> thCentrelineCommands = <String>{
  'attr',
  'author',
  'break',
  'calibrate',
  'copyright',
  'cs',
  'data',
  'date',
  'declination',
  'endgroup',
  'equate',
  'explo-date',
  'explo-team',
  'extend',
  'fix',
  'flags',
  'grade',
  'grid-angle',
  'group',
  'id',
  'infer',
  'instrument',
  'mark',
  'sd',
  'shape',
  'station',
  'station-names',
  'team',
  'title',
  'units',
  'vthreshold',
  'walls',
};
