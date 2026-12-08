// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// THROWAWAY SPIKE CODE: phase 2 of docs/plans/2026-12-07-detachable-tabs.md.
// Never merged.

// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:ui' show AppExitType, Size;

import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/widgets/th2_file_edit_body_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

/// Files currently shown in a spike secondary window. The main window shows a
/// placeholder for them instead of their canvas, so no widget (and no
/// GlobalKey) is built twice.
final ObservableSet<String> spikeDetachedFiles = ObservableSet<String>();

void _spikeLog(String message) {
  // ignore: avoid_print
  print('[SPIKE] $message');
}

class SpikeMainWindowDelegate with WindowControllerDelegate {
  @override
  void onWindowCloseRequested(WindowController controller) {
    _spikeLog('main window: close requested');
    super.onWindowCloseRequested(controller);
  }

  @override
  void onWindowDestroyed() {
    _spikeLog('main window: destroyed, exiting');
    super.onWindowDestroyed();
    ServicesBinding.instance.exitApplication(AppExitType.required);
  }
}

class _SpikeSecondaryWindowDelegate with WindowControllerDelegate {
  final VoidCallback onDestroyed;

  _SpikeSecondaryWindowDelegate({required this.onDestroyed});

  @override
  void onWindowCloseRequested(WindowController controller) {
    _spikeLog('secondary window: close requested');
    super.onWindowCloseRequested(controller);
  }

  @override
  void onWindowDestroyed() {
    _spikeLog('secondary window: destroyed');
    onDestroyed();
    super.onWindowDestroyed();
  }
}

/// Opens [filename]'s canvas in a new native window.
void spikeDetachTab({
  required BuildContext context,
  required String filename,
  required TH2FileEditController controller,
}) {
  if (spikeDetachedFiles.contains(filename)) {
    _spikeLog('$filename is already detached');
    return;
  }

  final WindowRegistry registry = WindowRegistry.of(context);
  late final WindowEntry entry;

  final WindowController windowController = WindowController(
    size: const Size(1000, 700),
    title: '${filename.split('/').last} (spike window)',
    delegate: _SpikeSecondaryWindowDelegate(
      onDestroyed: () {
        registry.unregister(entry);
        runInAction(() => spikeDetachedFiles.remove(filename));
      },
    ),
  );

  entry = WindowEntry(
    controller: windowController,
    builder: (BuildContext context) => buildMapiahMaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Spike: ${filename.split('/').last}')),
        body: TH2FileEditBodyWidget(
          key: ObjectKey(controller),
          th2FileEditController: controller,
          loadFuture: Future<TH2FileEditControllerCreateResult>.value(
            TH2FileEditControllerCreateResult(true, <String>[]),
          ),
          onLoadFailed: () {},
        ),
      ),
    ),
  );

  runInAction(() => spikeDetachedFiles.add(filename));
  registry.register(entry);
  _spikeLog('detached $filename');
}

/// What the main window shows instead of a detached file's canvas.
class SpikeDetachedPlaceholder extends StatelessWidget {
  final String filename;

  const SpikeDetachedPlaceholder({required this.filename, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('$filename is shown in a spike window.'));
  }
}

/// Builds the main window's widget, rebuilding when the detached set changes.
Widget spikeTabBody({
  required String filename,
  required Widget Function() buildBody,
}) {
  return Observer(
    key: ValueKey<String>('spike-$filename'),
    builder: (_) => spikeDetachedFiles.contains(filename)
        ? SpikeDetachedPlaceholder(filename: filename)
        : buildBody(),
  );
}
