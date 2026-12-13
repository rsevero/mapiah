// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What may follow one command the text editor completes: its options, the
/// values of its options and the values of its positional arguments.
class THTextCompletionCommand {
  /// The options, with their leading `-`.
  final List<String> options;

  /// The fixed values of options that have them, keyed by option.
  final Map<String, List<String>> optionValues;

  /// The fixed values of each positional argument, by position. An empty
  /// list is a free argument, such as a name.
  final List<List<String>> arguments;

  /// Whether the last list of [arguments] also applies to every later
  /// argument.
  final bool repeatsLastArgument;

  /// Whether inserting the command adds a space after it.
  final bool takesArguments;

  const THTextCompletionCommand({
    this.options = const <String>[],
    this.optionValues = const <String, List<String>>{},
    this.arguments = const <List<String>>[],
    this.repeatsLastArgument = false,
    this.takesArguments = true,
  });

  /// A command that takes nothing, such as an `end…`.
  static const THTextCompletionCommand bare = THTextCompletionCommand(
    takesArguments: false,
  );

  /// A command that takes free arguments and no options.
  static const THTextCompletionCommand free = THTextCompletionCommand();

  /// The fixed values of the positional argument at [index], or an empty
  /// list.
  List<String> argumentValuesAt(int index) {
    if (arguments.isEmpty) {
      return const <String>[];
    }

    if (index < arguments.length) {
      return arguments[index];
    }

    return repeatsLastArgument ? arguments.last : const <String>[];
  }
}

/// The Therion words the text editor suggests in `.th` and `thconfig` files.
///
/// Taken from the keyword tables of the Therion sources (`thdata.h`,
/// `thdataleg.h`, `thdataobject.h`, `thsurvey.h`, `thmap.h`, `thscrap.h`,
/// `thsurface.h`, `thimport.h`, `thjoin.h`, `thinput.cxx`, `thconfig.cxx`,
/// `thlayout.h`, `thexporter.h`, `thexp*.h`, `thselector.cxx`,
/// `thtflength.h`, `thtfangle.h`) and of Mapiah's own grammars
/// (`THGrammar`, `THConfigGrammar`), whose keywords must all be here (a test
/// checks it). Where Therion accepts several spellings of one word, only the
/// usual ones are offered.
abstract final class THTextCompletionVocabulary {
  /// The block a line's first word opens, with the word that closes it.
  /// `source` opens a block only when nothing follows it on its line.
  static const Map<String, String> blockEnds = <String, String>{
    'survey': 'endsurvey',
    'centreline': 'endcentreline',
    'centerline': 'endcenterline',
    'map': 'endmap',
    'scrap': 'endscrap',
    'surface': 'endsurface',
    'line': 'endline',
    'area': 'endarea',
    'layout': 'endlayout',
    'code': 'endcode',
    'source': 'endsource',
  };

  /// The blocks each block can open, by the block it is in (`''` for the
  /// top level). Block words elsewhere aren't blocks, for example `line` as
  /// the first word of a `.th` line outside a scrap.
  static const Map<String, Set<String>> thDataNestedBlocks =
      <String, Set<String>>{
        '': <String>{
          'survey',
          'centreline',
          'centerline',
          'map',
          'scrap',
          'surface',
        },
        'survey': <String>{
          'survey',
          'centreline',
          'centerline',
          'map',
          'scrap',
          'surface',
        },
        'scrap': <String>{'line', 'area'},
      };

  static const Map<String, Set<String>> thConfigNestedBlocks =
      <String, Set<String>>{
        '': <String>{'layout', 'source'},
        'layout': <String>{'code'},
        'source': <String>{
          'survey',
          'centreline',
          'centerline',
          'map',
          'scrap',
          'surface',
        },
      };

  static const List<String> projections = <String>[
    'plan',
    'elevation',
    'extended',
    'none',
  ];

  static const List<String> onOff = <String>['on', 'off'];

  static const List<String> encodings = <String>[
    'utf-8',
    'iso8859-1',
    'iso8859-2',
    'iso8859-5',
    'cp1250',
    'cp1251',
    'cp1252',
  ];

  static const List<String> dataStyles = <String>[
    'normal',
    'diving',
    'cartesian',
    'cylpolar',
    'dimensions',
    'nosurvey',
    'topofil',
  ];

  static const List<String> readings = <String>[
    'station',
    'from',
    'to',
    'length',
    'tape',
    'compass',
    'bearing',
    'clino',
    'gradient',
    'backlength',
    'backtape',
    'backcompass',
    'backbearing',
    'backclino',
    'backgradient',
    'counter',
    'fromcount',
    'tocount',
    'depth',
    'fromdepth',
    'todepth',
    'depthchange',
    'easting',
    'northing',
    'altitude',
    'dx',
    'dy',
    'dz',
    'x',
    'y',
    'z',
    'position',
    'up',
    'down',
    'left',
    'right',
    'ceiling',
    'floor',
    'dimensions',
    'direction',
    'newline',
    'ignore',
    'ignoreall',
    'instruments',
    'notes',
    'pictures',
    'assistant',
  ];

  /// The quantities of `units`, `calibrate`, `sd` and `instrument`.
  static const List<String> quantities = <String>[
    'length',
    'tape',
    'compass',
    'bearing',
    'clino',
    'gradient',
    'backlength',
    'backtape',
    'backcompass',
    'backbearing',
    'backclino',
    'backgradient',
    'counter',
    'depth',
    'easting',
    'northing',
    'altitude',
    'dx',
    'dy',
    'dz',
    'x',
    'y',
    'z',
    'position',
    'up',
    'down',
    'left',
    'right',
    'ceiling',
    'floor',
    'dimensions',
  ];

  static const List<String> lengthUnits = <String>[
    'meter',
    'meters',
    'metre',
    'metres',
    'centimeter',
    'centimeters',
    'millimeter',
    'millimeters',
    'inch',
    'inches',
    'feet',
    'yard',
    'yards',
  ];

  static const List<String> angleUnits = <String>[
    'degree',
    'degrees',
    'minute',
    'minutes',
    'grad',
    'grads',
    'mil',
    'mils',
    'percent',
    'percentage',
  ];

  static const List<String> legFlags = <String>[
    'surface',
    'duplicate',
    'splay',
    'approximate',
    'artificial',
    'not',
  ];

  static const List<String> stationFlags = <String>[
    'entrance',
    'continuation',
    'air-draught',
    'air-draught:summer',
    'air-draught:winter',
    'sink',
    'spring',
    'doline',
    'dig',
    'arch',
    'overhang',
    'explored',
    'fixed',
    'attr',
    'not',
  ];

  static const List<String> extendValues = <String>[
    'normal',
    'reverse',
    'left',
    'right',
    'vertical',
    'start',
    'ignore',
    'hide',
    'break',
  ];

  static const List<String> markTypes = <String>[
    'fixed',
    'painted',
    'temporary',
    'natural',
  ];

  static const List<String> shapes = <String>[
    'tunnel',
    'diamond',
    'triangle',
    'rectangle',
    'octagon',
  ];

  /// The options every Therion data object takes.
  static const List<String> dataObjectOptions = <String>[
    '-id',
    '-title',
    '-author',
    '-copyright',
    '-cs',
    '-station-names',
    '-attr',
  ];

  /// Options a line may hold more than once.
  static const Set<String> repeatableOptions = <String>{
    '-author',
    '-copyright',
    '-attr',
  };

  static const Map<String, THTextCompletionCommand>
  thDataCommands = <String, THTextCompletionCommand>{
    'survey': THTextCompletionCommand(
      options: <String>[
        ...dataObjectOptions,
        '-declination',
        '-entrance',
        '-namespace',
        '-person-rename',
      ],
      optionValues: <String, List<String>>{'-namespace': onOff},
    ),
    'centreline': THTextCompletionCommand(
      options: dataObjectOptions,
      takesArguments: false,
    ),
    'centerline': THTextCompletionCommand(
      options: dataObjectOptions,
      takesArguments: false,
    ),
    'map': THTextCompletionCommand(
      options: <String>[
        ...dataObjectOptions,
        '-projection',
        '-survey',
        '-colour',
      ],
      optionValues: <String, List<String>>{'-projection': projections},
    ),
    'scrap': THTextCompletionCommand(
      options: <String>[
        ...dataObjectOptions,
        '-projection',
        '-scale',
        '-flip',
        '-sketch',
        '-stations',
        '-walls',
      ],
      optionValues: <String, List<String>>{
        '-projection': projections,
        '-flip': <String>['none', 'horizontal', 'vertical'],
        '-walls': <String>['on', 'off', 'auto'],
      },
    ),
    'surface': THTextCompletionCommand(
      options: dataObjectOptions,
      takesArguments: false,
    ),
    'import': THTextCompletionCommand(
      options: <String>[
        ...dataObjectOptions,
        '-format',
        '-surveys',
        '-filter',
        '-calibrate',
      ],
      optionValues: <String, List<String>>{
        '-format': <String>['3d', 'plt', 'xyz'],
        '-surveys': <String>['create', 'use', 'ignore'],
      },
    ),
    'join': THTextCompletionCommand(
      options: <String>['-smooth', '-count'],
      optionValues: <String, List<String>>{'-smooth': onOff},
    ),
    'encoding': THTextCompletionCommand(arguments: <List<String>>[encodings]),
    'data': THTextCompletionCommand(
      arguments: <List<String>>[dataStyles, readings],
      repeatsLastArgument: true,
    ),
    'units': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[...quantities, ...lengthUnits, ...angleUnits],
      ],
      repeatsLastArgument: true,
    ),
    'calibrate': THTextCompletionCommand(
      arguments: <List<String>>[quantities],
      repeatsLastArgument: true,
    ),
    'sd': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[...quantities, ...lengthUnits, ...angleUnits],
      ],
      repeatsLastArgument: true,
    ),
    'instrument': THTextCompletionCommand(
      arguments: <List<String>>[quantities],
    ),
    'flags': THTextCompletionCommand(
      arguments: <List<String>>[legFlags],
      repeatsLastArgument: true,
    ),
    'extend': THTextCompletionCommand(arguments: <List<String>>[extendValues]),
    'infer': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['plumbs', 'equates'],
        onOff,
      ],
    ),
    'walls': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['on', 'off', 'auto'],
      ],
    ),
    'mark': THTextCompletionCommand(
      arguments: <List<String>>[markTypes],
      repeatsLastArgument: true,
    ),
    'station': THTextCompletionCommand(
      arguments: <List<String>>[<String>[], <String>[], stationFlags],
      repeatsLastArgument: true,
    ),
    'shape': THTextCompletionCommand(arguments: <List<String>>[shapes]),
    'break': THTextCompletionCommand.bare,
    'group': THTextCompletionCommand.bare,
    'endgroup': THTextCompletionCommand.bare,
  };

  static const List<String> _thDataBlockStarts = <String>[
    'survey',
    'centreline',
    'centerline',
    'map',
    'scrap',
    'surface',
    'equate',
    'join',
    'import',
    'input',
    'revise',
    'grade',
    'lookup',
  ];

  /// The first words of `.th` lines, by the block they are in (`''` for the
  /// top level). The `end…` of the block is added to them.
  static const Map<String, List<String>> thDataFirstWords =
      <String, List<String>>{
        '': <String>[..._thDataBlockStarts, 'encoding', 'require'],
        'survey': _thDataBlockStarts,
        'centreline': <String>[
          'data',
          'units',
          'calibrate',
          'sd',
          'instrument',
          'date',
          'explo-date',
          'team',
          'explo-team',
          'author',
          'copyright',
          'title',
          'station',
          'fix',
          'equate',
          'flags',
          'extend',
          'declination',
          'grade',
          'grid-angle',
          'cs',
          'infer',
          'mark',
          'station-names',
          'walls',
          'vthreshold',
          'shape',
          'group',
          'endgroup',
          'break',
        ],
        'map': <String>['break', 'preview'],
        'scrap': <String>['point', 'line', 'area'],
        'surface': <String>['cs', 'bitmap', 'grid', 'grid-units', 'grid-flip'],
        'line': <String>[],
        'area': <String>[],
      };

  static const List<String> exportTypes = <String>[
    'model',
    'map',
    'atlas',
    'database',
    'continuation-list',
    'survey-list',
    'cave-list',
  ];

  static const List<String> _tableFormats = <String>[
    'html',
    'txt',
    'kml',
    'dbf',
  ];

  /// The `-format` values of each export type.
  static const Map<String, List<String>> exportFormats = <String, List<String>>{
    'model': <String>[
      'loch',
      'survex',
      'compass',
      'dxf',
      'esri',
      'kml',
      'vrml',
      'xtherion',
    ],
    'map': <String>['pdf', 'svg', 'xhtml', 'dxf', 'esri', 'kml', 'xvi', 'bbox'],
    'atlas': <String>['pdf'],
    'database': <String>['sql', 'csv'],
    'continuation-list': _tableFormats,
    'survey-list': _tableFormats,
    'cave-list': _tableFormats,
  };

  static const List<String> _mapExportOptions = <String>[
    '-format',
    '-fmt',
    '-projection',
    '-proj',
    '-layout',
    '-encoding',
    '-enable',
    '-disable',
  ];

  /// The options of each export type, besides `-output`, `-o` and `-cs`.
  static const Map<String, List<String>> exportOptions = <String, List<String>>{
    'model': <String>[
      '-format',
      '-fmt',
      '-encoding',
      '-enable',
      '-disable',
      '-wall-source',
    ],
    'map': _mapExportOptions,
    'atlas': _mapExportOptions,
    'database': <String>['-format', '-fmt', '-encoding'],
    'continuation-list': <String>[
      '-format',
      '-fmt',
      '-encoding',
      '-attributes',
      '-filter',
      '-location',
      '-surveys',
    ],
    'survey-list': <String>[
      '-format',
      '-fmt',
      '-encoding',
      '-attributes',
      '-filter',
      '-location',
      '-surveys',
    ],
    'cave-list': <String>[
      '-format',
      '-fmt',
      '-encoding',
      '-attributes',
      '-filter',
      '-location',
      '-surveys',
    ],
  };

  static const List<String> exportCommonOptions = <String>[
    '-output',
    '-o',
    '-cs',
  ];

  /// The fixed values of export options, except `-format`, which depends on
  /// the export type ([exportFormats]).
  static const Map<String, List<String>> exportOptionValues =
      <String, List<String>>{
        '-projection': projections,
        '-proj': projections,
        '-encoding': encodings,
        '-enable': <String>[
          'all',
          'entrances',
          'centreline',
          'cave-centreline',
          'surface-centreline',
          'splay-shots',
          'surface',
          'walls',
        ],
        '-disable': <String>[
          'all',
          'entrances',
          'centreline',
          'cave-centreline',
          'surface-centreline',
          'splay-shots',
          'surface',
          'walls',
        ],
        '-wall-source': <String>[
          'all',
          'centreline',
          'maps',
          'scans',
          'splays',
        ],
        '-attributes': onOff,
        '-filter': onOff,
        '-location': onOff,
        '-surveys': onOff,
      };

  static const THTextCompletionCommand _selectCommand = THTextCompletionCommand(
    options: <String>['-recursive', '-map-level', '-chapter-level', '-colour'],
    optionValues: <String, List<String>>{'-recursive': onOff},
  );

  static const Map<String, THTextCompletionCommand>
  thConfigCommands = <String, THTextCompletionCommand>{
    'encoding': THTextCompletionCommand(arguments: <List<String>>[encodings]),
    'select': _selectCommand,
    'unselect': _selectCommand,
    'maps': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'log': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['extend', 'all', 'none'],
      ],
    ),
    'sketch-warp': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['line', 'linear', 'plaquette', 'point'],
      ],
    ),
    'auto-join': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'sketch-colors': THTextCompletionCommand(arguments: <List<String>>[onOff]),
  };

  /// The first words of `thconfig` lines outside any block.
  static const List<String> thConfigTopLevel = <String>[
    'source',
    'input',
    'layout',
    'export',
    'select',
    'unselect',
    'cs',
    'encoding',
    'language',
    'system',
    'text',
    'maps',
    'maps-offset',
    'scrap-sort',
    'sketch-warp',
    'sketch-colors',
    'auto-join',
    'log',
    'setup3d',
    'lookup',
  ];

  /// The first words of lines in a `layout` block.
  static const List<String> thConfigInLayout = <String>[
    'base-scale',
    'code',
    'color',
    'colour',
    'color-legend',
    'color-model',
    'color-profile',
    'copy',
    'debug',
    'doc-author',
    'doc-keywords',
    'doc-subject',
    'doc-title',
    'exclude-pages',
    'fonts-setup',
    'geospatial',
    'grid',
    'grid-coords',
    'grid-origin',
    'grid-size',
    'language',
    'layers',
    'legend',
    'legend-columns',
    'legend-width',
    'map-comment',
    'map-header',
    'map-header-bg',
    'map-image',
    'min-symbol-scale',
    'nav-factor',
    'nav-size',
    'north',
    'opacity',
    'origin',
    'origin-label',
    'overlap',
    'own-pages',
    'page-grid',
    'page-numbers',
    'page-setup',
    'rotate',
    'scale',
    'scale-bar',
    'size',
    'sketches',
    'smooth-shading',
    'statistics',
    'surface',
    'surface-opacity',
    'survey-level',
    'symbol-assign',
    'symbol-color',
    'symbol-hide',
    'symbol-set',
    'symbol-show',
    'title-pages',
    'transparency',
    'units',
  ];

  static const List<String> _symbolTypes = <String>[
    'point',
    'line',
    'area',
    'group',
    'special',
  ];

  static const Map<String, THTextCompletionCommand>
  layoutCommands = <String, THTextCompletionCommand>{
    'code': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['metapost', 'tex-map', 'tex-atlas'],
      ],
    ),
    'color': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[
          'map-fg',
          'map-bg',
          'preview-above',
          'preview-below',
          'labels',
        ],
      ],
    ),
    'colour': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[
          'map-fg',
          'map-bg',
          'preview-above',
          'preview-below',
          'labels',
        ],
      ],
    ),
    'color-legend': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['on', 'off', 'smooth', 'discrete'],
      ],
    ),
    'color-model': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['cmyk', 'rgb', 'grayscale'],
      ],
    ),
    'debug': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[
          'on',
          'off',
          'all',
          'first',
          'second',
          'scrap-names',
          'station-names',
        ],
      ],
    ),
    'grid': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['off', 'bottom', 'top'],
      ],
    ),
    'grid-coords': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['off', 'border', 'all'],
      ],
    ),
    'legend': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['on', 'off', 'all'],
      ],
    ),
    'map-header': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>[],
        <String>[],
        <String>['off', 'n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw', 'center'],
      ],
    ),
    'north': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['true', 'grid'],
      ],
    ),
    'smooth-shading': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['off', 'quick'],
      ],
    ),
    'surface': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['off', 'bottom', 'top'],
      ],
    ),
    'symbol-hide': THTextCompletionCommand(
      arguments: <List<String>>[_symbolTypes],
    ),
    'symbol-show': THTextCompletionCommand(
      arguments: <List<String>>[_symbolTypes],
    ),
    'symbol-color': THTextCompletionCommand(
      arguments: <List<String>>[_symbolTypes],
    ),
    'symbol-assign': THTextCompletionCommand(
      arguments: <List<String>>[_symbolTypes],
    ),
    'layers': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'own-pages': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'page-grid': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'page-numbers': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'sketches': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'title-pages': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'transparency': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'geospatial': THTextCompletionCommand(arguments: <List<String>>[onOff]),
    'units': THTextCompletionCommand(
      arguments: <List<String>>[
        <String>['metric', 'imperial'],
      ],
    ),
  };

  /// Every word offered as the first word of a `.th` line, `end…` words
  /// included.
  static Set<String> get allTHDataKeywords => <String>{
    for (final List<String> words in thDataFirstWords.values) ...words,
    for (final String opener in thDataNestedBlocks.values.expand(
      (Set<String> blocks) => blocks,
    ))
      blockEnds[opener]!,
  };
}
