// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;

// markdown_widget still builds links with package:flutter/material.dart's
// InkWell, which needs a Material ancestor from that same library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Material, MaterialType;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:http/http.dart' as http;
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_help_find_aux.dart';
import 'package:mapiah/src/auxiliary/mp_help_shortcuts.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_typing_pause.dart';
import 'package:mapiah/src/auxiliary/mp_url_launcher.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_help_find_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_find_bar_widget.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' show ReactionDisposer, reaction;

enum MPHelpPageSource { asset, githubRaw }

class MPHelpDialogWidget extends StatelessWidget {
  final String helpPage;
  final String title;
  final VoidCallback onPressedClose;
  final MPHelpPageSource source;

  /// A compact dialog fits the height of its page, up to the screen height,
  /// for short messages such as `no_therion_found`. It leaves out the page's
  /// leading `#` heading, which repeats [title], and has no anchor links and
  /// no find bar.
  final bool compact;

  const MPHelpDialogWidget({
    super.key,
    required this.helpPage,
    required this.title,
    required this.onPressedClose,
    this.source = MPHelpPageSource.asset,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return _MPHelpDialogBody(
      helpPage: helpPage,
      title: title,
      onPressedClose: onPressedClose,
      source: source,
      compact: compact,
    );
  }
}

class _MPHelpDialogLoadResult {
  final String markdown;
  final Map<String, int> headingAnchorToIndex;

  const _MPHelpDialogLoadResult({
    required this.markdown,
    required this.headingAnchorToIndex,
  });
}

class _MPHelpFindIntent extends Intent {
  const _MPHelpFindIntent();
}

class _MPHelpFindNextIntent extends Intent {
  const _MPHelpFindNextIntent();
}

class _MPHelpFindPreviousIntent extends Intent {
  const _MPHelpFindPreviousIntent();
}

class _MPHelpDialogBody extends StatefulWidget {
  final String helpPage;
  final String title;
  final VoidCallback onPressedClose;
  final MPHelpPageSource source;
  final bool compact;

  const _MPHelpDialogBody({
    required this.helpPage,
    required this.title,
    required this.onPressedClose,
    required this.source,
    required this.compact,
  });

  @override
  State<_MPHelpDialogBody> createState() => _MPHelpDialogBodyState();
}

class _MPHelpDialogBodyState extends State<_MPHelpDialogBody> {
  final TocController _tocController = TocController();
  final GlobalKey<MarkdownWidgetState> _markdownKey =
      GlobalKey<MarkdownWidgetState>();
  final FocusNode _pageFocusNode = FocusNode();
  final FocusNode _findFieldFocusNode = FocusNode();
  final TextEditingController _findTextController = TextEditingController();

  /// Waits for a pause in typing in the find field before searching.
  final MPTypingPause _findTypingPause = MPTypingPause();

  Future<_MPHelpDialogLoadResult>? _loading;

  /// Null until the page is loaded, and in a compact dialog.
  MPHelpFindController? _find;
  ReactionDisposer? _disposeFindReaction;

  /// Counts the scrolls to a match, so a newer one replaces an unfinished one.
  int _scrollCount = 0;

  @override
  void initState() {
    super.initState();
    _findTextController.addListener(_onFindTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading ??= _loadMarkdown(context);
  }

  String _getLocaleID(BuildContext context) {
    final String localIDSetting = mpLocator.mpSettingsController
        .getStringWithDefault(MPSettingID.Main_LocaleID);

    return (localIDSetting == mpDefaultLocaleID)
        ? View.of(context).platformDispatcher.locale.languageCode
        : localIDSetting;
  }

  List<String> _getPreferredLocaleIDs(String localeID) {
    final Set<String> preferredLocaleIDs = <String>{
      localeID,
      mpEnglishLocaleID,
    };

    return preferredLocaleIDs.toList();
  }

  Future<String> _loadMarkdownFromAssets(String localeID) async {
    final List<String> preferredLocaleIDs = _getPreferredLocaleIDs(localeID);
    Object? lastError;

    for (final String preferredLocaleID in preferredLocaleIDs) {
      final String helpPageAssetPath =
          '$mpHelpPagePath/$preferredLocaleID/${widget.helpPage}.md';

      try {
        return await rootBundle.loadString(helpPageAssetPath);
      } catch (error) {
        lastError = error;
      }
    }

    throw lastError ??
        StateError('Unable to load help page ${widget.helpPage}.');
  }

  Future<String?> _loadMarkdownFromWeb(String localeID) async {
    final List<String> preferredLocaleIDs = _getPreferredLocaleIDs(localeID);

    for (final String preferredLocaleID in preferredLocaleIDs) {
      final Uri helpPageUri = Uri.parse(
        '$mpMapiahGithubHelpPagesURLPrefix/$preferredLocaleID/${widget.helpPage}.md',
      );

      try {
        final http.Response response = await http.get(helpPageUri);

        if (response.statusCode == mpHttpStatusOk) {
          return response.body;
        }
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  MPHelpSystem get _helpSystem => switch (defaultTargetPlatform) {
    TargetPlatform.macOS => MPHelpSystem.macos,
    TargetPlatform.windows => MPHelpSystem.windows,
    _ => MPHelpSystem.linux,
  };

  Future<_MPHelpDialogLoadResult> _loadMarkdown(BuildContext context) async {
    final String localeID = _getLocaleID(context);
    final String raw;

    if (widget.source == MPHelpPageSource.githubRaw) {
      final String? remoteMarkdown = await _loadMarkdownFromWeb(localeID);

      raw = remoteMarkdown ?? await _loadMarkdownFromAssets(localeID);
    } else {
      raw = await _loadMarkdownFromAssets(localeID);
    }

    final String withoutComments = mpHelpForSystem(
      raw,
      _helpSystem,
    ).replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '').trim();
    final String markdown = widget.compact
        ? mpRemoveLeadingHelpTitle(withoutComments)
        : withoutComments;

    if (!widget.compact && mounted) {
      _startFind(MPHelpFindController(MPHelpPageText.fromMarkdown(markdown)));
    }

    return _MPHelpDialogLoadResult(
      markdown: markdown,
      headingAnchorToIndex: mpBuildHelpHeadingAnchorToIndexMap(markdown),
    );
  }

  @override
  void dispose() {
    _disposeFindReaction?.call();
    _findTypingPause.dispose();
    _findTextController.dispose();
    _findFieldFocusNode.dispose();
    _pageFocusNode.dispose();
    _tocController.dispose();
    super.dispose();
  }

  void _startFind(MPHelpFindController find) {
    _find = find;
    _disposeFindReaction = reaction(
      (_) => (find.findQueryRevision, find.activeMatchIndex),
      (_) => unawaited(_scrollToActiveMatch()),
    );
  }

  void _onFindTextChanged() {
    final MPHelpFindController? find = _find;
    final String text = _findTextController.text;

    if ((find == null) || (text == find.findQuery)) {
      _findTypingPause.cancel();

      return;
    }

    _findTypingPause.schedule(() => find.setFindQuery(text));

    /// An emptied field clears the search at once: there is nothing to scan.
    if (text.isEmpty) {
      _findTypingPause.flush();
    }
  }

  void _openFindBar() {
    final MPHelpFindController? find = _find;

    if (find == null) {
      return;
    }

    find.openFindBar();
    _findTextController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _findTextController.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _findFieldFocusNode.requestFocus();
      }
    });
  }

  void _closeFindBar() {
    _find?.closeFindBar();
    _findTextController.clear();
    _pageFocusNode.requestFocus();
  }

  /// Goes to a match with [step] or, with nothing to find yet, opens the find
  /// bar.
  void _findStep(void Function(MPHelpFindController find) step) {
    final MPHelpFindController? find = _find;

    if (find == null) {
      return;
    }

    if (!find.isFindBarVisible || _findTextController.text.isEmpty) {
      _openFindBar();

      return;
    }

    _findTypingPause.flush();
    step(find);
  }

  void _findNext() => _findStep((MPHelpFindController find) => find.findNext());

  void _findPrevious() =>
      _findStep((MPHelpFindController find) => find.findPrevious());

  /// Esc closes the find bar first, and then the dialog.
  void _closeFindBarOrDialog() {
    if (_find?.isFindBarVisible ?? false) {
      _closeFindBar();
    } else {
      widget.onPressedClose();
    }
  }

  /// Brings the block of the active match near, as the page only lays out the
  /// blocks around the ones shown, and then scrolls to the match in it.
  Future<void> _scrollToActiveMatch() async {
    final int scroll = ++_scrollCount;
    final int? block = _find?.activeMatchBlock;

    if (block == null) {
      return;
    }

    /// The match gets its color in this frame.
    await WidgetsBinding.instance.endOfFrame;

    MarkdownWidgetState? page = _markdownKey.currentState;

    if ((scroll != _scrollCount) || (page == null)) {
      return;
    }

    if (!page.controller.isIndexStateInLayoutRange(block)) {
      await page.controller.scrollToIndex(
        block,
        duration: mpHelpFindScrollDuration,
      );
      page = _markdownKey.currentState;
    }

    if ((scroll != _scrollCount) || (page == null)) {
      return;
    }

    final RenderObject? blockRenderObject = page
        .controller
        .tagMap[block]
        ?.context
        .findRenderObject();

    if (blockRenderObject != null) {
      MPHelpFindAux.showActiveMatch(blockRenderObject);
    }
  }

  Future<void> _handleLinkTap(
    String url,
    Map<String, int> headingAnchorToIndex,
  ) async {
    final String trimmedUrl = url.trim();

    if (trimmedUrl.isEmpty) {
      return;
    }

    final Uri? uri = Uri.tryParse(trimmedUrl);
    final String fragment = (uri?.fragment ?? '').trim();
    final bool isInternalFragment = trimmedUrl.startsWith('#');

    if (isInternalFragment && fragment.isNotEmpty) {
      final String normalizedFragment = mpSlugifyHelpHeading(
        Uri.decodeComponent(fragment),
      );
      final int? headingIndex = headingAnchorToIndex[normalizedFragment];

      if ((headingIndex != null) &&
          (_tocController.tocList.length > headingIndex)) {
        _tocController.jumpToIndex(
          _tocController.tocList[headingIndex].widgetIndex,
        );
      }

      return;
    }

    if (uri != null) {
      await MPUrlLauncher.openUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final double maxDialogWidth =
        screenSize.width -
        (mpOverlayWindowOutsidePadding * 2) -
        (mpOverlayWindowPadding * 2);
    final double maxDialogHeight =
        screenSize.height -
        (mpOverlayWindowOutsidePadding * 2) -
        (mpOverlayWindowPadding * 2);
    final double dialogWidth = math.max(
      280,
      math.min(
        maxDialogWidth,
        widget.compact ? mpCompactHelpDialogMaxWidth : 900,
      ),
    );

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        ...MPShortcut.close.intentsTo(const DismissIntent()),
        if (!widget.compact) ...<ShortcutActivator, Intent>{
          ...MPShortcut.find.intentsTo(const _MPHelpFindIntent()),
          ...MPShortcut.findNext.intentsTo(const _MPHelpFindNextIntent()),
          ...MPShortcut.findPrevious.intentsTo(
            const _MPHelpFindPreviousIntent(),
          ),
        },
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _closeFindBarOrDialog();

              return null;
            },
          ),
          _MPHelpFindIntent: CallbackAction<_MPHelpFindIntent>(
            onInvoke: (_) {
              _openFindBar();

              return null;
            },
          ),
          _MPHelpFindNextIntent: CallbackAction<_MPHelpFindNextIntent>(
            onInvoke: (_) {
              _findNext();

              return null;
            },
          ),
          _MPHelpFindPreviousIntent: CallbackAction<_MPHelpFindPreviousIntent>(
            onInvoke: (_) {
              _findPrevious();

              return null;
            },
          ),
        },
        child: Focus(
          focusNode: _pageFocusNode,
          autofocus: true,
          child: FutureBuilder<_MPHelpDialogLoadResult>(
            future: _loading,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return AlertDialog(
                  title: Text(widget.title),
                  content: Text(
                    mpLocator.appLocalizations.helpDialogFailureToLoad,
                  ),
                  actions: <Widget>[
                    MPDialogButtonsWidget(
                      autofocusDefault: false,
                      buttons: <MPDialogButton>[
                        MPDialogButton(
                          label: mpLocator.appLocalizations.buttonClose,
                          onPressed: widget.onPressedClose,
                          role: MPDialogButtonRole.main,
                        ),
                      ],
                    ),
                  ],
                );
              }

              final _MPHelpDialogLoadResult loadResult = snapshot.data!;
              final MarkdownConfig markdownConfig = MarkdownConfig(
                configs: <WidgetConfig>[
                  LinkConfig(
                    onTap: (String url) {
                      _handleLinkTap(url, loadResult.headingAnchorToIndex);
                    },
                  ),
                ],
              );
              final Widget titleWidget = Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              );
              final Widget bottomWidget = MPDialogBottomWidget(
                child: MPDialogButtonsWidget(
                  autofocusDefault: false,
                  buttons: <MPDialogButton>[
                    MPDialogButton(
                      label: mpLocator.appLocalizations.buttonClose,
                      onPressed: widget.onPressedClose,
                      role: MPDialogButtonRole.main,
                    ),
                  ],
                ),
              );

              if (widget.compact) {
                // Shown with scrollChild: false, so the overlay's
                // IntrinsicHeight and maxHeight size this column to its
                // content, and only the text scrolls when it doesn't fit.
                return SizedBox(
                  width: dialogWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      titleWidget,
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: legacy.Material(
                            type: legacy.MaterialType.transparency,
                            child: MarkdownBlock(
                              data: loadResult.markdown,
                              selectable: false,
                              config: markdownConfig,
                            ),
                          ),
                        ),
                      ),
                      bottomWidget,
                    ],
                  ),
                );
              }

              final MPHelpFindController find = _find!;

              return SizedBox(
                width: dialogWidth,
                height: maxDialogHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(child: titleWidget),
                        IconButton(
                          key: const ValueKey<String>(
                            'MPHelpDialogWidget|FindButton',
                          ),
                          icon: const Icon(Icons.search),
                          tooltip: MPShortcut.find.tooltip(
                            mpLocator.appLocalizations.textEditorFindTooltip,
                          ),
                          onPressed: _openFindBar,
                        ),
                      ],
                    ),
                    Observer(
                      builder: (_) => find.isFindBarVisible
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: MPFindBarWidget(
                                keyPrefix: 'MPHelpDialogWidget',
                                find: find,
                                textController: _findTextController,
                                focusNode: _findFieldFocusNode,

                                /// Keeps the focus in the field, so the keys
                                /// of the dialog go on working.
                                onTapOutside: (_) {},
                                onEditingComplete: () {},
                                onNext: _findNext,
                                onPrevious: _findPrevious,
                                onClose: _closeFindBar,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        // markdown_widget builds links with the legacy
                        // package:flutter/material.dart InkWell, which needs a
                        // legacy Material ancestor; the material_ui Material
                        // of the dialog does not satisfy it.
                        child: legacy.Material(
                          type: legacy.MaterialType.transparency,
                          child: Observer(
                            builder: (_) => MarkdownWidget(
                              key: _markdownKey,
                              data: loadResult.markdown,
                              selectable: false,
                              tocController: _tocController,
                              config: markdownConfig,
                              markdownGenerator: MPHelpFindAux.generator(
                                matches: find.findMatches,
                                activeMatchIndex: find.activeMatchIndex,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomWidget,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Removes the `#` heading a help page starts with, if any: a compact help
/// dialog already shows its title above the page.
@visibleForTesting
String mpRemoveLeadingHelpTitle(String markdown) {
  return markdown.replaceFirst(RegExp(r'^#\s+[^\n]*\n*'), '').trim();
}

@visibleForTesting
Map<String, int> mpBuildHelpHeadingAnchorToIndexMap(String markdown) {
  final Map<String, int> headingAnchorToIndex = <String, int>{};
  final Map<String, int> slugCounts = <String, int>{};
  final List<String> lines = markdown.split('\n');
  int headingIndex = 0;

  for (final String line in lines) {
    final RegExpMatch? match = RegExp(r'^\s{0,3}#{1,6}\s+(.+?)\s*$')
        .firstMatch(line);

    if (match == null) {
      continue;
    }

    final String headingText = mpStripMarkdownFormattingFromHeading(
      match.group(1)!,
    );
    final String baseSlug = mpSlugifyHelpHeading(headingText);

    if (baseSlug.isEmpty) {
      continue;
    }

    final int duplicateCount = slugCounts[baseSlug] ?? 0;
    slugCounts[baseSlug] = duplicateCount + 1;

    final String fullSlug = (duplicateCount == 0)
        ? baseSlug
        : '$baseSlug-$duplicateCount';

    headingAnchorToIndex[fullSlug] = headingIndex;
    headingIndex++;
  }

  return headingAnchorToIndex;
}

@visibleForTesting
String mpStripMarkdownFormattingFromHeading(String text) {
  String stripped = text.trim();

  stripped = stripped.replaceAll(RegExp(r'\s+#+\s*$'), '');
  stripped = stripped.replaceAllMapped(
    RegExp(r'!\[([^\]]*)\]\([^)]+\)'),
    (Match match) => match.group(1) ?? '',
  );
  stripped = stripped.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\([^)]+\)'),
    (Match match) => match.group(1) ?? '',
  );
  stripped = stripped.replaceAll(RegExp(r'[`*_~]'), '');

  return stripped.trim();
}

@visibleForTesting
String mpSlugifyHelpHeading(String text) {
  final String lowerCased = text.toLowerCase();
  final String withoutPunctuation = lowerCased.replaceAll(
    RegExp(r'[^\p{L}\p{N}\s-]', unicode: true),
    '',
  );
  final String normalizedWhitespace = withoutPunctuation.replaceAll(
    RegExp(r'\s+'),
    '-',
  );

  return normalizedWhitespace
      .replaceAll(RegExp(r'-+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}
