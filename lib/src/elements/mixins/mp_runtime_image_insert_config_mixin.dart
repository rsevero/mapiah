// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../th_element.dart';

mixin MPRuntimeImageInsertConfigMixin on THElement, MPBoundingBoxMixin {
  String get filename;

  String get format;

  THDoublePart get xx;

  THDoublePart get yy;

  bool get isVisible;

  set isVisible(bool isVisible);

  @override
  Rect? getBoundingBox(TH2FileEditController th2FileEditController);

  Rect? getLocalBounds(TH2FileEditController th2FileEditController);

  MPRuntimeImageInsertConfigMixin copyWithImageInsertConfigBase({
    String? filename,
    THDoublePart? xx,
    THDoublePart? yy,
    bool? isVisible,
    String? originalLineInTH2File,
  });

  Offset transformWorldPointFromBaseWorldPoint(Offset worldPoint) {
    return worldPoint;
  }

  bool get isXVI => format == mpImageInsertFormatXVI;

  MPRuntimeXVIImageInsertConfigMixin? get asXVIImage => null;

  MPRuntimeRasterImageInsertConfigMixin? get asRasterImage => null;

  MPRuntimeSVGImageInsertConfigMixin? get asSVGImage => null;

  void copyRuntimeImageCacheTo({
    required MPRuntimeImageInsertConfigMixin targetImage,
    required TH2FileEditController th2FileEditController,
  }) {
    final MPRuntimeXVIImageInsertConfigMixin? sourceXVIImage = asXVIImage;
    final MPRuntimeXVIImageInsertConfigMixin? targetXVIImage =
        targetImage.asXVIImage;

    if ((sourceXVIImage != null) && (targetXVIImage != null)) {
      targetXVIImage.adoptXVIFileFrom(
        sourceXVIImage: sourceXVIImage,
        th2FileEditController: th2FileEditController,
      );
    }

    final MPRuntimeRasterImageInsertConfigMixin? sourceRasterImage =
        asRasterImage;
    final MPRuntimeRasterImageInsertConfigMixin? targetRasterImage =
        targetImage.asRasterImage;

    if ((sourceRasterImage != null) && (targetRasterImage != null)) {
      targetRasterImage.setRasterImage(sourceRasterImage.decodedRasterImage);
    }

    final MPRuntimeSVGImageInsertConfigMixin? sourceSVGImage = asSVGImage;
    final MPRuntimeSVGImageInsertConfigMixin? targetSVGImage =
        targetImage.asSVGImage;

    if ((sourceSVGImage != null) && (targetSVGImage != null)) {
      targetSVGImage.setSVGPictureInfo(sourceSVGImage.decodedSVGPictureInfo);
    }
  }
}

mixin MPRuntimeXVIImageInsertConfigMixin on MPRuntimeImageInsertConfigMixin {
  /// The background parse of the XVI file, shared with the copies of this
  /// image made while it runs, so the file is parsed once.
  Future<(XVIFile?, bool, List<String>)>? _xviFileParse;

  /// This image's load of the XVI file: [_xviFileParse] and, when it
  /// succeeds, setting its file on this image.
  Future<XVIFile?>? _xviFileLoad;

  /// The XVI file, if it is already loaded. Never starts loading it.
  XVIFile? get loadedXVIFile;

  void setXVIFile(XVIFile? xviFile);

  /// The XVI file, or null while it is being loaded or if it couldn't be.
  ///
  /// The first call starts loading the file in a background isolate, so a
  /// big file doesn't freeze the UI. When the load ends,
  /// [TH2FileEditController.onXVIFileLoaded] redraws the images and updates
  /// what was computed without the file.
  XVIFile? getXVIFile(TH2FileEditController th2FileEditController) {
    final XVIFile? xviFile = loadedXVIFile;

    if (xviFile != null) {
      return xviFile;
    }

    loadXVIFile(th2FileEditController);

    return null;
  }

  /// The XVI file once it is loaded, or null if it can't be. It is loaded,
  /// in a background isolate, at most once: a file that failed to load isn't
  /// loaded again.
  Future<XVIFile?> loadXVIFile(TH2FileEditController th2FileEditController) {
    final Future<XVIFile?>? xviFileLoad = _xviFileLoad;

    if (xviFileLoad != null) {
      return xviFileLoad;
    }

    final XVIFile? xviFile = loadedXVIFile;

    if (xviFile != null) {
      return _xviFileLoad = Future<XVIFile?>.value(xviFile);
    }

    final Future<(XVIFile?, bool, List<String>)> xviFileParse =
        _xviFileParse ??= _startXVIFileParse(th2FileEditController);

    return _xviFileLoad = _applyXVIFileParse(
      xviFileParse,
      th2FileEditController,
    );
  }

  /// Gives this image the XVI file of [sourceXVIImage], or, while it is still
  /// being loaded, the same load, instead of loading the file again.
  void adoptXVIFileFrom({
    required MPRuntimeXVIImageInsertConfigMixin sourceXVIImage,
    required TH2FileEditController th2FileEditController,
  }) {
    final XVIFile? sourceXVIFile = sourceXVIImage.loadedXVIFile;

    if (sourceXVIFile != null) {
      setXVIFile(sourceXVIFile);

      return;
    }

    final Future<(XVIFile?, bool, List<String>)>? sourceXVIFileParse =
        sourceXVIImage._xviFileParse;

    if ((sourceXVIFileParse == null) || (loadedXVIFile != null)) {
      return;
    }

    _xviFileParse = sourceXVIFileParse;
    _xviFileLoad = _applyXVIFileParse(
      sourceXVIFileParse,
      th2FileEditController,
    );
  }

  Future<(XVIFile?, bool, List<String>)> _startXVIFileParse(
    TH2FileEditController th2FileEditController,
  ) async {
    final String th2Filename = th2FileEditController.filename;
    final String resolvedPath = MPDirectoryAux.getResolvedPath(
      th2FileEditController.th2File.filename,
      filename,
    );
    final (
      XVIFile? xviFile,
      bool isSuccessful,
      List<String> errors,
    ) = await XVIFileParser.parseInBackground(
      resolvedPath,
      fileSystem: th2FileEditController.fileSystem,
    );

    if ((!isSuccessful || (xviFile == null)) && !loadFailureDialogShown) {
      final BuildContext? context = mpLocator.mpGeneralController
          .navigatorKeyForFile(th2Filename)
          .currentContext;

      if (context != null) {
        loadFailureDialogShown = true;
        MPDialogAux.showXVIParsingErrorsDialog(context, errors);
      }
    }

    return (xviFile, isSuccessful, errors);
  }

  Future<XVIFile?> _applyXVIFileParse(
    Future<(XVIFile?, bool, List<String>)> xviFileParse,
    TH2FileEditController th2FileEditController,
  ) async {
    final (XVIFile? xviFile, bool isSuccessful, List<String> _) =
        await xviFileParse;

    if (!isSuccessful || (xviFile == null)) {
      return null;
    }

    if (loadedXVIFile == null) {
      setXVIFile(xviFile);
      clearBoundingBox();

      if (!th2FileEditController.isDisposed) {
        th2FileEditController.onXVIFileLoaded();
      }
    }

    return loadedXVIFile;
  }

  String get xviRoot;

  double get xviRootedXX;

  double get xviRootedYY;

  bool get isGridVisible;

  set isGridVisible(bool isGridVisible);

  /// Whether the XVI load failure dialog was already shown for this image,
  /// so an unreadable XVI file shows it once per load.
  bool get loadFailureDialogShown;

  set loadFailureDialogShown(bool loadFailureDialogShown);
}

mixin MPRuntimeRasterImageInsertConfigMixin on MPRuntimeImageInsertConfigMixin {
  Future<ui.Image>? getRasterImageFrameInfo(
    TH2FileEditController th2FileEditController,
  );

  ui.Image? get decodedRasterImage;

  void setRasterImage(ui.Image? image);
}

mixin MPRuntimeSVGImageInsertConfigMixin on MPRuntimeImageInsertConfigMixin {
  Future<svg.PictureInfo>? getSVGPictureInfo(
    TH2FileEditController th2FileEditController,
  );

  svg.PictureInfo? get decodedSVGPictureInfo;

  void setSVGPictureInfo(svg.PictureInfo? pictureInfo);
}
