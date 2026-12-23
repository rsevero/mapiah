// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_local_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_search_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_as_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_preflight.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_scope.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _thconfig =
    'encoding UTF-8\n'
    '# a comment   with spaces \n'
    'source main.th\n';

/// Written with CRLF line endings.
const String _mainTh =
    'encoding UTF-8\r\n'
    'survey main -title "Entrée"\r\n'
    '\tinput side.th   # kept as it is\r\n'
    '\r\n'
    'endsurvey\r\n';

/// Written in ISO 8859-1.
const String _sideTh =
    'encoding iso8859-1\n'
    'survey side -title "Galerie élargie"\n'
    '  input drawing.th2\n'
    'endsurvey\n';

/// Written with CRLF line endings, then in ISO 8859-1.
const String _drawing =
    'encoding iso8859-1\r\n'
    '# tracé à la main   \r\n'
    '\r\n'
    'scrap s1  -projection plan\r\n'
    '  point 1.0   2 station -name A1\r\n'
    '  point 3 4 station -name A2 # à garder\r\n'
    'endscrap\r\n';

const String _drawingPointLine = '  point 1.0   2 station -name A1\r\n';

/// A file dialog that answers [result] without showing anything and without
/// writing to the disk.
class _FakeFilePicker extends FilePickerPlatform {
  Uri? result;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    return result;
  }
}

/// The controllers read and write through the file system they are given,
/// and a saved file has the bytes expected of it: the same tests run in
/// memory and on the disk.
void _defineTests({
  required String name,
  required (MPFileSystem fileSystem, String root) Function() create,
  required void Function(String root) delete,
}) {
  group('$name:', () {
    late MPFileSystem fileSystem;
    late String root;
    late THProjectController projectController;
    late _FakeFilePicker picker;
    late FilePickerPlatform previousPicker;

    String inRoot(String name) => p.join(root, name);

    Future<THTextEditorController> openText(String name) async {
      final THTextEditorController editor = THTextEditorController(
        projectController: projectController,
        fileSystem: fileSystem,
      );

      addTearDown(editor.dispose);
      await editor.loadFile(inRoot(name));

      return editor;
    }

    Future<TH2FileEditController> openDrawing(String name) async {
      final TH2FileEditController controller = TH2FileEditControllerBase.create(
        inRoot(name),
        fileSystem: fileSystem,
      );

      addTearDown(controller.dispose);

      final TH2FileEditControllerCreateResult result = await controller.load();

      expect(result.isSuccessful, isTrue, reason: '${result.errors}');

      return controller;
    }

    setUp(() async {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      (fileSystem, root) = create();
      fileSystem.writeAsStringSync(inRoot('thconfig'), _thconfig);
      fileSystem.writeAsStringSync(inRoot('main.th'), _mainTh);
      fileSystem.writeAsStringSync(
        inRoot('side.th'),
        _sideTh,
        encoding: latin1,
      );
      fileSystem.writeAsStringSync(
        inRoot('drawing.th2'),
        _drawing,
        encoding: latin1,
      );
      picker = _FakeFilePicker();
      previousPicker = FilePickerPlatform.instance;
      FilePickerPlatform.instance = picker;
      projectController = THProjectController(fileSystem: fileSystem);
      await projectController.openProject(inRoot('thconfig'));
    });

    tearDown(() {
      projectController.closeProject();
      mpLocator.mpGeneralController.reset();
      FilePickerPlatform.instance = previousPicker;
      delete(root);
    });

    test('opens a project and reads all its files', () {
      expect(projectController.projectErrors, isEmpty);
      for (final String file in <String>[
        'thconfig',
        'main.th',
        'side.th',
        'drawing.th2',
      ]) {
        expect(projectController.isProjectFile(inRoot(file)), isTrue);
      }
    });

    test('saves an edited .th file with CRLF, only the edit changed', () async {
      final THTextEditorController editor = await openText('main.th');

      editor.setContent(editor.content.replaceFirst('Entrée', 'Entrée nord'));

      final THTextFileSaveResult result = await editor.save();

      expect(result.status, THTextFileSaveStatus.saved);
      expect(
        fileSystem.readAsBytesSync(inRoot('main.th')),
        utf8.encode(_mainTh.replaceFirst('Entrée', 'Entrée nord')),
      );
    });

    test('saves an edited .th file in ISO 8859-1', () async {
      final THTextEditorController editor = await openText('side.th');

      editor.setContent(editor.content.replaceFirst('élargie', 'étroite'));

      final THTextFileSaveResult result = await editor.save();

      expect(result.status, THTextFileSaveStatus.saved);
      expect(
        fileSystem.readAsBytesSync(inRoot('side.th')),
        latin1.encode(_sideTh.replaceFirst('élargie', 'étroite')),
      );
    });

    test('an unchanged .th file keeps its bytes when saved', () async {
      for (final (String file, List<int> bytes) in <(String, List<int>)>[
        ('main.th', utf8.encode(_mainTh)),
        ('side.th', latin1.encode(_sideTh)),
      ]) {
        final THTextEditorController editor = await openText(file);
        final String original = editor.content;

        /// Edited and put back, so the save writes the file.
        editor.setContent('$original# more\n');
        await editor.save();
        expect(fileSystem.readAsBytesSync(inRoot(file)), isNot(bytes));
        editor.setContent(original);
        await editor.save();

        expect(fileSystem.readAsBytesSync(inRoot(file)), bytes);
      }
    });

    test('saves a project .th file under another name', () async {
      final THTextEditorController editor = await openText('side.th');

      picker.result = Uri.file(inRoot('renamed.th'));

      final THTextFileSaveAsResult result = await editor.saveAs();

      expect(result.isComplete, isTrue, reason: '${result.status}');
      expect(
        fileSystem.readAsBytesSync(inRoot('renamed.th')),

        /// Save As writes the paths of a project file anew.
        latin1.encode(
          _sideTh.replaceFirst('input drawing.th2', 'input ./drawing.th2'),
        ),
      );
      expect(
        fileSystem.readAsBytesSync(inRoot('side.th')),
        latin1.encode(_sideTh),
      );
    });

    test('saves a .th file outside the project under another name', () async {
      fileSystem.writeAsStringSync(inRoot('loose.th'), 'survey loose\n');

      final THTextEditorController editor = await openText('loose.th');

      expect(editor.isProjectBound, isFalse);
      editor.setContent('survey loose -title "é"\n');
      picker.result = Uri.file(inRoot('loose_copy.th'));

      final THTextFileSaveAsResult result = await editor.saveAs();

      expect(result.status, THTextFileSaveAsStatus.saved);
      expect(
        fileSystem.readAsBytesSync(inRoot('loose_copy.th')),
        utf8.encode('survey loose -title "é"\n'),
      );
      expect(fileSystem.readAsStringSync(inRoot('loose.th')), 'survey loose\n');
    });

    test('an unchanged .th2 file keeps its bytes when saved', () async {
      final TH2FileEditController controller = await openDrawing('drawing.th2');

      /// Removed first, so only the save can bring it back.
      fileSystem.deleteFileSync(inRoot('drawing.th2'));

      expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
      expect(
        fileSystem.readAsBytesSync(inRoot('drawing.th2')),
        latin1.encode(_drawing),
      );
    });

    test('saves an edited .th2 file, only the edit changed', () async {
      final TH2FileEditController controller = await openDrawing('drawing.th2');
      final THPoint point = controller.th2File.getPoints().first;

      controller.execute(
        MPCommandFactory.removeElementFromExisting(
          existingElementMPID: point.mpID,
          th2File: controller.th2File,
        ),
      );

      expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
      expect(
        fileSystem.readAsBytesSync(inRoot('drawing.th2')),
        latin1.encode(_drawing.replaceFirst(_drawingPointLine, '')),
      );
    });

    test('saves a .th2 file under another name', () async {
      final TH2FileEditController controller = await openDrawing('drawing.th2');

      picker.result = Uri.file(inRoot('copy.th2'));

      expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
      expect(controller.th2File.filename, inRoot('copy.th2'));
      expect(
        fileSystem.readAsBytesSync(inRoot('copy.th2')),
        latin1.encode(_drawing),
      );
    });

    test('renames the file of the dialog when it adds .th2', () async {
      final TH2FileEditController controller = await openDrawing('drawing.th2');

      /// The dialog creates the file it returns, empty.
      fileSystem.writeAsBytesSync(inRoot('copy'), <int>[]);
      picker.result = Uri.file(inRoot('copy'));

      expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
      expect(fileSystem.fileExistsSync(inRoot('copy')), isFalse);
      expect(
        fileSystem.readAsBytesSync(inRoot('copy.th2')),
        latin1.encode(_drawing),
      );
    });

    test('replaces text in the project files', () async {
      final MPGeneralController generalController = MPGeneralController();
      final THProjectSearchController search = THProjectSearchController(
        projectController: projectController,
        generalController: generalController,
        fileSystem: fileSystem,
      );

      addTearDown(search.dispose);
      search.setScope(THProjectSearchScope.projectFiles);
      search.setQuery('Galerie');
      await search.submitQuery();
      search.setReplacement('Salle');

      final THProjectSearchReplacePreflight? preflight = await search
          .prepareReplaceAll();

      expect(preflight, isNotNull);
      expect(preflight!.preflightFailures, isEmpty);
      await search.executeReplaceAll(preflight);

      expect(
        fileSystem.readAsBytesSync(inRoot('side.th')),
        latin1.encode(_sideTh.replaceFirst('Galerie', 'Salle')),
      );
    });

    test('sees a missing file that appears', () async {
      fileSystem.deleteFileSync(inRoot('side.th'));
      await projectController.reloadProject();

      expect(projectController.projectErrors, isNotEmpty);

      fileSystem.writeAsStringSync(
        inRoot('side.th'),
        _sideTh,
        encoding: latin1,
      );
      await projectController.recheckMissingFiles();

      expect(projectController.projectErrors, isEmpty);
    });
  });
}

void main() {
  THTestAux.ensureTestEnvironment();

  _defineTests(
    name: 'In memory',
    create: () {
      final MPMemoryFileSystem fileSystem = MPMemoryFileSystem();
      final String root = p.absolute('t4158_project_only_in_memory');

      fileSystem.createDirectorySync(root, recursive: true);

      return (fileSystem, root);
    },
    delete: (String root) => expect(
      Directory(root).existsSync(),
      isFalse,
      reason: 'A controller wrote to the disk.',
    ),
  );

  _defineTests(
    name: 'On the disk',
    create: () => (
      const MPLocalFileSystem(),
      Directory.systemTemp
          .createTempSync('mapiah_t4158_')
          .resolveSymbolicLinksSync(),
    ),
    delete: (String root) => THTestAux.deleteTempDirectory(Directory(root)),
  );
}
