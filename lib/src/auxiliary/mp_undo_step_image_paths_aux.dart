// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_image_paths_aux.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/mp_undo_step.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// Rewrites the image paths undo steps keep, for a _Save as_ to another
/// folder. See `docs/plans/2026-12-26-drawing-undo-history.md`.
class MPUndoStepImagePathsAux {
  static final Set<String> _imageElementTypes = <String>{
    THElementType.mapiahImageInsertConfig.name,
    THElementType.xTherionImageInsertConfig.name,
  };

  static final Set<String> _imageChangeCommandTypes = <String>{
    MPCommandType.moveImageInsertConfig.name,
    MPCommandType.rotateImageInsertConfig.name,
    MPCommandType.scaleImageInsertConfig.name,
  };

  final String Function(String filename) _newPathOf;

  /// The images whose path changes.
  final Set<int> _changedImageMPIDs;

  /// Each map already rewritten and its new one, by identity: the snapshots
  /// of a text edit are shared among the maps of its step and must stay so.
  final Map<Object, Object> _rewritten = Map<Object, Object>.identity();

  /// The text of a whole drawing's map.
  final String Function(Map<String, dynamic> snapshot) _textOf;

  /// The text the last rebuilt text edit led to, with the old paths, and the
  /// state it is the text of.
  ({int state, String text})? _lastText;

  MPUndoStepImagePathsAux._(
    this._newPathOf,
    this._changedImageMPIDs,
    this._textOf,
  );

  /// [stacks] with every image path replaced by the one [newPathOf] gives.
  /// [changedImageMPIDs] are the images of the drawing whose path changes.
  /// The given steps and their maps are not changed.
  static List<List<MPUndoStep>> rewrite(
    List<List<MPUndoStep>> stacks, {
    required String Function(String filename) newPathOf,
    required Iterable<int> changedImageMPIDs,
    required String Function(Map<String, dynamic> snapshot) textOf,
  }) {
    final MPUndoStepImagePathsAux aux = MPUndoStepImagePathsAux._(
      newPathOf,
      changedImageMPIDs.toSet(),
      textOf,
    );

    /// The images first: the steps that move, scale or rotate an image name
    /// it only by its MPID, and it may be in another step, removed.
    final List<List<MPUndoStep>> withNewPaths = aux._rewriteStacks(
      stacks,
      aux._withNewPath,
    );

    aux._rewritten.clear();

    return aux._rewriteStacks(withNewPaths, aux._withoutOldLines);
  }

  List<List<MPUndoStep>> _rewriteStacks(
    List<List<MPUndoStep>> stacks,
    Map<String, dynamic>? Function(Map<String, dynamic> map) rewriteMap,
  ) => <List<MPUndoStep>>[
    for (final List<MPUndoStep> steps in stacks)
      <MPUndoStep>[
        for (final MPUndoStep step in steps) _rewriteStep(step, rewriteMap),
      ],
  ];

  MPUndoStep _rewriteStep(
    MPUndoStep step,
    Map<String, dynamic>? Function(Map<String, dynamic> map) rewriteMap,
  ) {
    final Map<String, dynamic> mapUndo =
        _rewrite(step.command.mapUndo, rewriteMap) as Map<String, dynamic>;
    final Map<String, dynamic> mapRedo =
        _rewrite(step.command.mapRedo, rewriteMap) as Map<String, dynamic>;

    if (identical(mapUndo, step.command.mapUndo) &&
        identical(mapRedo, step.command.mapRedo)) {
      return step;
    }

    return step.withCommand(
      step.command.copyWith(mapUndo: mapUndo, mapRedo: mapRedo),
      textSteps: step.textSteps.isEmpty
          ? step.textSteps
          : _rebuiltTextSteps(step, newMapUndo: mapUndo),
    );
  }

  /// The small steps of the text edit [step], for its texts with the new
  /// image lines.
  List<MPTextUndoStep> _rebuiltTextSteps(
    MPUndoStep step, {
    required Map<String, dynamic> newMapUndo,
  }) {
    final Map<String, dynamic> mapUndo = step.command.mapUndo;
    final Map<String, String> newLines = <String, String>{};

    for (final String end in const <String>['before', 'after']) {
      final List<String> oldImageLines = _imageLinesOf(
        mapUndo[end] as Map<String, dynamic>,
      );
      final List<String> newImageLines = _imageLinesOf(
        newMapUndo[end] as Map<String, dynamic>,
      );

      if (oldImageLines.length != newImageLines.length) {
        return const <MPTextUndoStep>[];
      }

      newLines.addAll(
        Map<String, String>.fromIterables(oldImageLines, newImageLines),
      );
    }

    /// Most text edits start where the one before them ended: writing the
    /// text of a large drawing again would take a while for each.
    final ({int state, String text})? lastText = _lastText;
    final String firstText =
        ((lastText != null) && (lastText.state == step.toState))
        ? lastText.text
        : _textOf(mapUndo['after'] as Map<String, dynamic>);
    final ({List<MPTextUndoStep> steps, String lastText})? rebuilt =
        MPTextUndoStepsImagePathsAux(
          newLines: newLines,
          newPathOf: _newPathOf,
        ).rebuild(firstText, step.textSteps);

    /// The steps don't fit their text: the edit is undone whole.
    if (rebuilt == null) {
      _lastText = null;

      return const <MPTextUndoStep>[];
    }

    _lastText = (state: step.fromState, text: rebuilt.lastText);

    return rebuilt.steps;
  }

  /// The lines the images of a whole drawing's map [snapshot] are written as.
  List<String> _imageLinesOf(Map<String, dynamic> snapshot) {
    final Map<dynamic, dynamic> images = <int, dynamic>{
      for (final MapEntry<dynamic, dynamic> entry
          in (snapshot['elementByMPID'] as Map<dynamic, dynamic>).entries)
        if (_imageElementTypes.contains((entry.value as Map)['elementType']))
          entry.key as int: entry.value,
    };
    final String text = _textOf(
      Map<String, dynamic>.of(snapshot)
        ..['elementByMPID'] = images
        ..['childrenMPIDs'] = <int>[
          for (final dynamic mpID in snapshot['childrenMPIDs'] as List<dynamic>)
            if (images.containsKey(mpID)) mpID as int,
        ],
    );

    return const LineSplitter().convert(text);
  }

  /// [value], or a copy when something in it changes.
  Object? _rewrite(
    Object? value,
    Map<String, dynamic>? Function(Map<String, dynamic> map) rewriteMap,
  ) {
    if ((value is! Map) && (value is! List)) {
      return value;
    }

    return _rewritten[value!] ??= _rewriteNew(value, rewriteMap);
  }

  Object _rewriteNew(
    Object value,
    Map<String, dynamic>? Function(Map<String, dynamic> map) rewriteMap,
  ) {
    if (value is Map<String, dynamic>) {
      final Map<String, dynamic>? rewritten = rewriteMap(value);

      if (rewritten != null) {
        return rewritten;
      }

      /// No element holds the map of another one.
      if (value.containsKey('elementType')) {
        return value;
      }
    }

    if (value is List) {
      final List<dynamic> items = <dynamic>[
        for (final dynamic item in value) _rewrite(item, rewriteMap),
      ];

      for (int i = 0; i < items.length; i++) {
        if (!identical(items[i], value[i])) {
          return items;
        }
      }

      return value;
    }

    final Map<dynamic, dynamic> map = value as Map<dynamic, dynamic>;
    Map<dynamic, dynamic>? copy;

    for (final MapEntry<dynamic, dynamic> entry in map.entries) {
      final Object? rewritten = _rewrite(entry.value, rewriteMap);

      if (!identical(rewritten, entry.value)) {
        copy ??= (map is Map<String, dynamic>)
            ? Map<String, dynamic>.of(map)
            : Map<dynamic, dynamic>.of(map);
        copy[entry.key] = rewritten;
      }
    }

    return copy ?? map;
  }

  /// The image [map] with its new path, to be written anew; null when it
  /// isn't an image or its path stays.
  Map<String, dynamic>? _withNewPath(Map<String, dynamic> map) {
    if (!_imageElementTypes.contains(map['elementType'])) {
      return null;
    }

    final String filename = map['filename'] as String;
    final String newFilename = _newPathOf(filename);

    if (newFilename == filename) {
      return null;
    }

    _changedImageMPIDs.add(map['mpID'] as int);

    return Map<String, dynamic>.of(map)
      ..['filename'] = newFilename
      ..['originalLineInTH2File'] = '';
  }

  /// The [map] of a command that moves, scales or rotates an image whose
  /// path changes, without the image's lines, which have the old path; null
  /// for any other.
  Map<String, dynamic>? _withoutOldLines(Map<String, dynamic> map) {
    if (!_imageChangeCommandTypes.contains(map['commandType']) ||
        !_changedImageMPIDs.contains(map['imageMPID'])) {
      return null;
    }

    return Map<String, dynamic>.of(map)
      ..['fromOriginalLineInTH2File'] = ''
      ..['toOriginalLineInTH2File'] = '';
  }
}
