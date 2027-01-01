// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/widgets/mp_unsaved_changes_dialog.dart';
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
  /// Asks about one file. When null, the unsaved-changes dialog asks
  /// ([MPUnsavedChangesDialog.prompt]); tests set a fake.
  MPUnsavedChangesPrompt? prompt;

  /// Waits until a newly activated tab is on screen. Tests replace it.
  Future<void> Function() waitForFrame;

  /// Shows a message to the user. Tests replace it.
  void Function(String message) showMessage;

  bool _isRunning = false;

  MPUnsavedChangesGuard({
    this.prompt,
    Future<void> Function()? waitForFrame,
    void Function(String message)? showMessage,
  }) : waitForFrame = waitForFrame ?? waitForNextFrame,
       showMessage = showMessage ?? showSnackBar;

  /// The default [waitForFrame].
  static Future<void> waitForNextFrame() => WidgetsBinding.instance.endOfFrame;

  /// The default [showMessage]: a snack bar in the active window.
  static void showSnackBar(String message) {
    final BuildContext? context = MPLocator()
        .mpGeneralController
        .activeWindow
        .navigatorKey
        .currentContext;

    if (context == null) {
      return;
    }

    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Whether a guarded action is asking now.
  bool get isRunning => _isRunning;

  /// Asks, one file at a time, about the unsaved files among [filenames],
  /// saving those the user chooses to save. Returns whether the caller may
  /// go on with the action that would drop them.
  Future<bool> confirmDiscard(Iterable<String> filenames) =>
      _confirm(among: filenames.toList(growable: false));

  /// The same for every file with unsaved changes, with or without a tab.
  Future<bool> confirmDiscardAll() => _confirm();

  /// _Save all_: saves every file with unsaved changes, with or without a
  /// tab, without asking. Only a new file, which needs Save As, has its tab
  /// shown first. Stops at the first file that isn't saved, after telling
  /// the user which; returns whether all were saved.
  Future<bool> saveAll() async {
    if (_isRunning) {
      return false;
    }

    _isRunning = true;

    try {
      for (final MPUnsavedFile file in _generalController.unsavedFiles()) {
        if (!_hasUnsavedChanges(file)) {
          continue;
        }

        if (_isNewFile(file)) {
          await _show(file);
        }

        if (!await _save(file)) {
          return false;
        }
      }

      return true;
    } finally {
      _isRunning = false;
    }
  }

  bool _isNewFile(MPUnsavedFile file) =>
      file.isTH2 &&
      (_generalController
              .getTH2FileEditControllerIfExists(file.filename)
              ?.th2File
              .isNewFile ??
          false);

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

    final MPUnsavedChangesPrompt currentPrompt =
        prompt ?? MPUnsavedChangesDialog.prompt;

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

  /// Closes the tab of [filename], asking first if it has unsaved changes.
  /// Returns whether the tab was closed.
  ///
  /// The controller is taken before asking: a new file saved with Save As
  /// is renamed meanwhile, and its tab must still close.
  Future<bool> closeFileTab(String filename) async {
    final MPGeneralController general = _generalController;
    final TH2FileEditController? th2Controller = isTH2Tab(filename)
        ? general.getTH2FileEditControllerIfExists(filename)
        : null;
    final THTextEditorController? textController = (th2Controller == null)
        ? general.getTextEditorControllerIfExists(filename)
        : null;

    if (!await confirmDiscard(<String>[filename])) {
      return false;
    }

    if (th2Controller != null) {
      th2Controller.close();
    } else {
      textController?.close();
    }

    return true;
  }

  /// Reloads the `.th2` file [filename] from disk, asking first if it has
  /// unsaved changes. Returns the new controller, or null when the user
  /// cancelled or the save failed.
  Future<TH2FileEditController?> reloadTH2File(String filename) async {
    if (!await confirmDiscard(<String>[filename])) {
      return null;
    }

    return _generalController.reloadTH2File(filename);
  }

  /// Asks about the open project's unsaved files, the ones opening another
  /// project, closing it or reloading it would drop. Files outside the
  /// project are not asked about: those actions leave their tabs open.
  Future<bool> confirmDiscardProject() => confirmDiscard(
    MPLocator().thProjectController.projectOwnedCanonicalPaths,
  );

  /// Closes the open project, asking first about its unsaved files. Returns
  /// whether it was closed.
  Future<bool> closeProject() async {
    if (!await confirmDiscardProject()) {
      return false;
    }

    MPLocator().thProjectController.closeProject();

    return true;
  }

  /// Reloads the open project from disk, asking first about its unsaved
  /// files. Returns whether it was reloaded.
  Future<bool> reloadProject() async {
    if (!await confirmDiscardProject()) {
      return false;
    }

    await MPLocator().thProjectController.reloadProject();

    return true;
  }

  MPGeneralController get _generalController => MPLocator().mpGeneralController;

  bool _hasUnsavedChanges(MPUnsavedFile file) {
    if (file.isTH2) {
      return _generalController
              .getTH2FileEditControllerIfExists(file.filename)
              ?.hasUnsavedChanges ??
          false;
    }

    return (_generalController
                .getTextEditorControllerIfExists(file.filename)
                ?.isDirty ??
            false) ||
        MPLocator().thProjectController.dirtyFilePaths.contains(file.filename);
  }

  /// Activates the file's tab, opening one if it has none, and waits until
  /// it is on screen.
  Future<void> _show(MPUnsavedFile file) async {
    _generalController.addFileTab(file.filename);

    /// Even when it already is Mapiah's active window, as another window in
    /// front of it would hide the question.
    MPLocator().mpWindowHost.activate(
      _generalController.windowForFile(file.filename) ??
          _generalController.activeWindow,
    );
    await waitForFrame();
  }

  /// Saves [file], with Save As for a new file. Returns whether it was
  /// saved. A failure, a save that throws included, tells the user which
  /// file couldn't be saved; a cancelled Save As is the user's own choice and
  /// `textHasProblems` already shows the text problem report, so neither
  /// shows a message.
  Future<bool> _save(MPUnsavedFile file) async {
    final bool showsFailure;

    try {
      if (file.isTH2) {
        final TH2FileEditController? controller = _generalController
            .getTH2FileEditControllerIfExists(file.filename);
        final TH2FileSaveStatus status = (controller == null)
            ? TH2FileSaveStatus.noOpenEditor
            : controller.th2File.isNewFile
            ? await controller.saveAsTH2File()
            : await controller.saveTH2File();

        switch (status) {
          case TH2FileSaveStatus.saved:
          case TH2FileSaveStatus.alreadySaved:
            return true;
          case TH2FileSaveStatus.cancelled:
          case TH2FileSaveStatus.textHasProblems:
            showsFailure = false;
          case TH2FileSaveStatus.projectChanged:
          case TH2FileSaveStatus.noOpenEditor:
          case TH2FileSaveStatus.saveFailed:
            showsFailure = true;
        }
      } else {
        final THTextEditorController? controller = _generalController
            .getTextEditorControllerIfExists(file.filename);

        /// A project file changed without a tab, as by _Equate stations…_,
        /// is saved from the project's own copy of its text.
        final bool isSaved = (controller == null)
            ? await MPLocator().thProjectController.saveProjectTextFile(
                file.filename,
              )
            : (await controller.save()).isCurrentRevisionSaved;

        if (isSaved) {
          return true;
        }

        showsFailure = true;
      }
    } on Object catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'The unsaved-changes guard could not save ${file.filename}',
        error: error,
        stackTrace: stackTrace,
      );
      _showFailure(file);

      return false;
    }

    if (showsFailure) {
      _showFailure(file);
    }

    return false;
  }

  void _showFailure(MPUnsavedFile file) {
    showMessage(
      MPLocator().appLocalizations.unsavedChangesSaveFailedMessage(
        file.displayName,
      ),
    );
  }
}
