// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:path/path.dart' as p;

/// The user's answer about one file with unsaved changes.
enum MPUnsavedChangesDecision {
  /// Save this file, then go on to the next one.
  save,

  /// Save this file and every remaining one without asking, then go on.
  saveAll,

  /// Drop this file's changes, then go on to the next one.
  discard,

  /// Stop the whole action: nothing else is asked and the action doesn't
  /// happen.
  cancel,
}

/// A file with unsaved changes, as the unsaved-changes guard asks about it.
@immutable
class MPUnsavedFile {
  /// The canonical filename, as the controller registries key it. A new
  /// file's in-memory name for new files.
  final String filename;

  /// Whether it is a `.th2` file, as opposed to a `thconfig`/`.th` file.
  final bool isTH2;

  const MPUnsavedFile({required this.filename, required this.isTH2});

  /// The name its tab shows.
  String get displayName => p.basenameWithoutExtension(filename);

  @override
  bool operator ==(Object other) =>
      (other is MPUnsavedFile) &&
      (other.filename == filename) &&
      (other.isTH2 == isTH2);

  @override
  int get hashCode => Object.hash(filename, isTH2);
}

/// Asks the user about one file. [offerSaveAll] is true when other files are
/// still to be asked about after this one.
typedef MPUnsavedChangesPrompt = Future<MPUnsavedChangesDecision> Function(
  MPUnsavedFile file, {
  required bool offerSaveAll,
});

/// Asks before unsaved changes are dropped. See
/// `docs/plans/2026-12-07-unsaved-changes-guard.md`.
///
/// The files are asked about one at a time, in the order of
/// [MPGeneralController.unsavedFiles]. Before each question the file's tab
/// is activated, or opened if the file has none, so the user sees the file
/// the question is about.
class MPUnsavedChangesGuard {
  /// Asks about one file. The app sets it to the unsaved-changes dialog;
  /// tests set a fake.
  MPUnsavedChangesPrompt? prompt;

  final Future<void> Function() _waitForFrame;

  bool _isRunning = false;

  MPUnsavedChangesGuard({this.prompt, Future<void> Function()? waitForFrame})
    : _waitForFrame = waitForFrame ?? _waitForNextFrame;

  static Future<void> _waitForNextFrame() => WidgetsBinding.instance.endOfFrame;

  /// Whether a guarded action is asking now.
  bool get isRunning => _isRunning;

  /// Asks, one file at a time, about the unsaved files among [filenames],
  /// saving those the user chooses to save. Returns whether the caller may
  /// go on with the action that would drop them.
  Future<bool> confirmDiscard(Iterable<String> filenames) =>
      _confirm(among: filenames.toList(growable: false));

  /// The same for every file with unsaved changes, with or without a tab.
  Future<bool> confirmDiscardAll() => _confirm();

  Future<bool> _confirm({List<String>? among}) async {
    /// Two dialogs never stack: a second guarded action is refused.
    if (_isRunning) {
      return false;
    }

    final List<MPUnsavedFile> files = _generalController.unsavedFiles(
      among: among,
    );

    if (files.isEmpty) {
      return true;
    }

    final MPUnsavedChangesPrompt? currentPrompt = prompt;

    if (currentPrompt == null) {
      throw StateError('The unsaved-changes guard has no prompt.');
    }

    _isRunning = true;

    try {
      for (int index = 0; index < files.length; index++) {
        final MPUnsavedFile file = files[index];

        /// Something may have saved or closed it meanwhile.
        if (!_hasUnsavedChanges(file)) {
          continue;
        }

        await _show(file);

        final Iterable<MPUnsavedFile> remaining = files.skip(index + 1);
        final MPUnsavedChangesDecision decision = await currentPrompt(
          file,
          offerSaveAll: remaining.any(_hasUnsavedChanges),
        );

        switch (decision) {
          case MPUnsavedChangesDecision.cancel:
            return false;
          case MPUnsavedChangesDecision.discard:
            continue;
          case MPUnsavedChangesDecision.save:
            if (!await _save(file)) {
              return false;
            }
          case MPUnsavedChangesDecision.saveAll:
            if (!await _save(file)) {
              return false;
            }

            for (final MPUnsavedFile next in remaining) {
              if (!_hasUnsavedChanges(next)) {
                continue;
              }

              /// Shown while it is saved, so a new file's Save As dialog, or
              /// a failure, shows the file it is about.
              await _show(next);

              if (!await _save(next)) {
                return false;
              }
            }

            return true;
        }
      }

      return true;
    } finally {
      _isRunning = false;
    }
  }

  MPGeneralController get _generalController => MPLocator().mpGeneralController;

  bool _hasUnsavedChanges(MPUnsavedFile file) {
    if (file.isTH2) {
      return _generalController
              .getTH2FileEditControllerIfExists(file.filename)
              ?.hasUnsavedChanges ??
          false;
    }

    return _generalController
            .getTextEditorControllerIfExists(file.filename)
            ?.isDirty ??
        false;
  }

  /// Activates the file's tab, opening one if it has none, and waits until
  /// it is on screen.
  Future<void> _show(MPUnsavedFile file) async {
    _generalController.addFileTab(file.filename);
    await _waitForFrame();
  }

  /// Saves [file], with Save As for a new file. Returns whether it was
  /// saved.
  Future<bool> _save(MPUnsavedFile file) async {
    if (file.isTH2) {
      final TH2FileEditController? controller = _generalController
          .getTH2FileEditControllerIfExists(file.filename);

      if (controller == null) {
        return false;
      }

      final TH2FileSaveStatus status = controller.th2File.isNewFile
          ? await controller.saveAsTH2File()
          : await controller.saveTH2File();

      return (status == TH2FileSaveStatus.saved) ||
          (status == TH2FileSaveStatus.alreadySaved);
    }

    final THTextEditorController? controller = _generalController
        .getTextEditorControllerIfExists(file.filename);

    if (controller == null) {
      return false;
    }

    final THTextFileSaveResult result = await controller.save();

    return result.isCurrentRevisionSaved;
  }
}
