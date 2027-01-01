// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_global_key_widget_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_fake_platform_file.dart';
import 'th_test_aux.dart';

const String _drawing = '''encoding utf-8
scrap s1
endscrap
''';

/// An image chosen on the computer.
final class _PickedImage extends MPFakePlatformFile {
  final Uint8List bytes;

  _PickedImage(super.path, this.bytes);

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;
}

class _FakeFilePicker extends FilePickerPlatform {
  PlatformFile? file;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => file;
}

/// A PNG of [width] by [width] points.
Future<Uint8List> _pngOf(int width) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();

  Canvas(recorder).drawColor(const Color(0xFFE6E0D4), BlendMode.src);

  final ui.Image image = await recorder.endRecording().toImage(width, width);
  final ByteData data = (await image.toByteData(
    format: ui.ImageByteFormat.png,
  ))!;

  return data.buffer.asUint8List();
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  late Directory folder;
  late _FakeFilePicker picker;
  late FilePickerPlatform originalPicker;
  late TH2FileEditController drawing;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    folder = Directory.systemTemp.createTempSync('mapiah_t4178_');
    originalPicker = FilePickerPlatform.instance;
    picker = _FakeFilePicker();
    FilePickerPlatform.instance = picker;
  });

  tearDown(() {
    FilePickerPlatform.instance = originalPicker;
    mpLocator.mpGeneralController.reset();
    folder.deleteSync(recursive: true);
  });

  /// Opens an empty drawing, on a screen of 800 by 600 at 100%.
  Future<void> start(WidgetTester tester) async {
    final String path = p.join(folder.path, 'plan.th2');

    File(path).writeAsStringSync(_drawing);
    drawing = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: path,
    );
    await tester.runAsync(drawing.load);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            key:
                drawing
                    .overlayWindowController
                    .globalKeyWidgetKeyByType[MPGlobalKeyWidgetType
                    .changeImageButton],
          ),
        ),
      ),
    );
    drawing
      ..updateScreenSize(const Size(800, 600))
      ..setCanvasScale(1);
  }

  /// Adds an image of [width] by [width] points.
  Future<void> addImage(WidgetTester tester, int width) async {
    await tester.runAsync(() async {
      final String path = p.join(folder.path, 'image_$width.png');
      final Uint8List bytes = await _pngOf(width);

      File(path).writeAsBytesSync(bytes);
      picker.file = _PickedImage(path, bytes);
      await drawing.elementEditController.addImage();
    });
    await tester.pump();
  }

  testWidgets('an added image bigger than the screen is wholly shown', (
    WidgetTester tester,
  ) async {
    await start(tester);
    await addImage(tester, 3000);

    final Rect bounds = drawing.th2File.getImages().single.getBoundingBox(
      drawing,
    )!;

    expect(bounds.width, 3000);
    expect(
      drawing.visibleCanvasArea.expandToInclude(bounds),
      drawing.visibleCanvasArea,
    );
    expect(drawing.canvasScale, lessThan(1));
  });

  testWidgets('adding an image that fits also zooms to the whole file', (
    WidgetTester tester,
  ) async {
    await start(tester);

    await addImage(tester, 100);

    final Rect bounds = drawing.th2File.getImages().single.getBoundingBox(
      drawing,
    )!;

    expect(bounds.width, 100);
    expect(
      drawing.visibleCanvasArea.expandToInclude(bounds),
      drawing.visibleCanvasArea,
    );
    expect(drawing.canvasScale, greaterThan(1));
  });

  testWidgets('an image can be removed while it is moved', (
    WidgetTester tester,
  ) async {
    await start(tester);
    await addImage(tester, 10);

    final int mpID = drawing.th2File.getImages().single.mpID;

    drawing.moveScaleRotateElementController.prepareImageMoveState(mpID);
    drawing.performSetMousePosition(const Offset(10, 10));
    drawing.elementEditController.removeImage(mpID);
    drawing.performSetMousePosition(const Offset(20, 20));

    expect(drawing.th2File.getImages(), isEmpty);
    expect(
      drawing.stateController.isImageOperationActiveForImage(mpID),
      isFalse,
    );
  });
}
