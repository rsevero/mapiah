#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda

"""Compares Mapiah's Therion symbol goldens with MetaPost's own rendering.

Has MetaPost (`mpost`) draw every UIS, SKBB and AUT point symbol, line and
area pattern with Therion's real macros, through `therion.mp` at Therion's
default 1:200 scale (`u` = 12bp), laid out cell by cell like the goldens of
`t3788_therion_skbb_aut_goldens_test.dart` and
`t3789_therion_uis_goldens_test.dart`, and overlays each figure on its
golden: black where both draw, red where only MetaPost draws, blue where only
Mapiah draws.

Run it from the repository root:

  scripts/compare_therion_symbols_with_metapost.py render
      Draws the 10 figures (points-uis, points-skbb, points-aut, lines-uis,
      lines-skbb, lines-aut, areas-uis, areas-skbb, areas-aut, and
      symbols-bcra, laid out like t3784_therion_bcra_phase4e_test.dart's
      golden) as EPS.
  scripts/compare_therion_symbols_with_metapost.py compare [--side] FIGURE|all
      Writes FIGURE-overlay.png, and with --side FIGURE-side.png, MetaPost's
      cells above Mapiah's, for figures where marks fall at random.
  scripts/compare_therion_symbols_with_metapost.py dump MACRO...
      Prints the paths point macros draw at u = 1, in MetaPost's Y-up
      coordinates, with their exact control points.
  scripts/compare_therion_symbols_with_metapost.py curve 'PATH'
      Prints the knots and control points MetaPost computes for a path
      expression, such as '(0,0){dir 50}..{dir -70}(1,0)'.

Options, before the command:
  --therion-mpost DIR  Therion's MetaPost sources (therion.mp, thPoint.mp,
                       ...); defaults to ~/devel/therion-rsevero/src/therion-mpost.
  --out DIR            Where the figures and images go; defaults to
                       build/therion-mpost-compare.

Needs `mpost`, Ghostscript (`gs`) and Python's Pillow.

Notes:
- The EPS is rendered with Ghostscript, not MetaPost's SVG output, which
  drops dash offsets.
- Area patterns are composed from the `-patt.N` figures MetaPost writes and
  the patterns.dat file `therion.mp` writes, as Therion does.
- Symbols Therion draws at random (water-flow meanders, scatter area
  patterns, ...) can't match pixel for pixel: compare those with --side.
- The point, line and area lists come from MPTherionPointSymbol and the
  golden tests: when a new symbol's MetaPost macro isn't found, add its name
  to POINT_MACROS, LINE_ARGUMENTS or the area lookup below.
"""

import argparse
import glob
import os
import re
import shutil
import subprocess
import sys

U = 12  # bp per u at Therion's default 1:200 scale
COLUMNS = 8
SETS = ('UIS', 'SKBB', 'AUT')

# Golden layout, from test/auxiliary/mp_therion_set_golden_aux.dart.
POINT_CELL_PX, POINT_U_PX = 100, 60
LINE_CELL_PX, LINE_U_PX = 160, 24
LINE_VERTICES_PX = ((-65, -40), (-20, 25), (20, -25), (65, 40))
AREA_CELL_PX, AREA_U_PX, AREA_SQUARE_PX = 180, 40, 150

GOLDENS = {
    'points-uis': 'therion_uis_all_point_symbols.png',
    'lines-uis': 'therion_uis_all_line_symbols.png',
    'areas-uis': 'therion_uis_all_area_patterns.png',
    'points-skbb': 'therion_skbb_phase4b_point_symbols.png',
    'lines-skbb': 'therion_skbb_phase4b_line_symbols.png',
    'areas-skbb': 'therion_skbb_phase4b_area_patterns.png',
    'points-aut': 'therion_aut_phase4c_point_symbols.png',
    'lines-aut': 'therion_aut_phase4c_line_symbols.png',
    'areas-aut': 'therion_aut_phase4c_area_patterns.png',
    'symbols-bcra': 'therion_bcra_phase4e_symbols.png',
}

# t3784_therion_bcra_phase4e_test.dart's golden: one row of 160px cells,
# p_gradient_BCRA at 2.5 times the 24px line u, then l_gradient_BCRA and
# l_slope_BCRA along this line, whose first and last points have the
# l-sizes given, in pixels.
BCRA_VERTICES_PX = ((-65, -40), (0, 10), (65, -20))
BCRA_L_SIZES_PX = {0: 30, 2: 15}

# Point symbols whose macro name isn't the lowercased Mapiah name.
POINT_MACROS = {
    'airDraughtSummer': 'airdraught_summer',
    'airDraughtWinter': 'airdraught_winter',
    'waterFlowIntermittent': 'waterflow_intermittent',
    'waterFlowPaleo': 'waterflow_paleo',
    'waterFlowPermanent': 'waterflow_permanent',
    'stationPainted': 'station_painted',
    'stationTemporary': 'station_temporary',
}

# Line macros that take more than the path: the text after the path.
LINE_ARGUMENTS = {
    'l_arrow_SKBB': ', 2)',
    'l_rope_SKBB': ', false, false)',
    'l_slope_SKBB': ', 0)()',
    'l_contour_UIS': ')(-1)',
}

POINT_ENUM = 'lib/src/painters/types/mp_therion_point_symbol.dart'
SKBB_AUT_TEST = 'test/t3788_therion_skbb_aut_goldens_test.dart'
UIS_TEST = 'test/t3789_therion_uis_goldens_test.dart'


def fail(message):
    sys.exit(f'error: {message}')


def run_mpost(directory, source):
    result = subprocess.run(
        ['mpost', '-interaction=nonstopmode', source],
        cwd=directory, capture_output=True, text=True)
    # therion.mp itself raises a few harmless errors, so only report them;
    # the callers check the files mpost should have written.
    errors = [line for line in result.stdout.splitlines()
              if line.startswith('!')]
    if errors:
        print(f'mpost {source}: {len(errors)} errors, see '
              f'{os.path.join(directory, os.path.splitext(source)[0])}.log',
              file=sys.stderr)


def prepare(args):
    """Copies Therion's MetaPost sources into the output folder."""
    sources = os.path.expanduser(args.therion_mpost)
    if not os.path.isfile(os.path.join(sources, 'therion.mp')):
        fail(f'no therion.mp in {sources}; pass --therion-mpost')
    os.makedirs(args.out, exist_ok=True)
    for path in glob.glob(os.path.join(sources, '*.mp')):
        shutil.copy(path, args.out)
    return ''.join(open(p).read() for p in glob.glob(os.path.join(args.out, '*.mp'))
                   if not os.path.basename(p).startswith('compare-'))


def defined(macros_text, name):
    return re.search(rf'^\s*(def|vardef|let)\s+{name}\b', macros_text, re.M)


def point_names(suffix):
    names = re.findall(rf'^\s+([a-zA-Z]+){suffix},', open(POINT_ENUM).read(), re.M)
    if not names:
        fail(f'no {suffix} points in {POINT_ENUM}')
    return names


def golden_blocks(path, variable, pattern):
    """The entries of each `const List<...> variable = <...>[...]` in path."""
    text = open(path).read()
    blocks = re.findall(rf'{variable} = <[^>]+>\[(.*?)\];', text, re.S)
    return [re.findall(pattern, block) for block in blocks]


def lines_of(set_name):
    pattern = r"\(THLineType\.(\w+), (?:'([\w-]+)'|null)\)"
    uis = golden_blocks(UIS_TEST, 'lines', pattern)
    skbb_aut = golden_blocks(SKBB_AUT_TEST, 'lines', pattern)
    return {'UIS': uis[0], 'SKBB': skbb_aut[0], 'AUT': skbb_aut[1]}[set_name]


def areas_of(set_name):
    pattern = r'THAreaType\.(\w+)'
    uis = golden_blocks(UIS_TEST, 'areaTypes', pattern)
    skbb_aut = golden_blocks(SKBB_AUT_TEST, 'areaTypes', pattern)
    return {'UIS': uis[0], 'SKBB': skbb_aut[0], 'AUT': skbb_aut[1]}[set_name]


def area_macro(macros_text, area, set_name):
    """The set's own macro, or the one thTrans.mp gives the area."""
    name = f'a_{area.lower()}_{set_name}'
    if defined(macros_text, name):
        return name
    match = re.search(rf'^\s*let\s+a_{area.lower()}\s*=\s*(\w+)\s*;', macros_text, re.M)
    if match:
        return match.group(1)
    fail(f'no MetaPost macro for area {area} under {set_name}')


def cell_centre(index, cell):
    return ((index % COLUMNS) * cell + cell / 2,
            -(index // COLUMNS) * cell - cell / 2)


def bounds(count, cell):
    rows = (count + COLUMNS - 1) // COLUMNS
    width, height = COLUMNS * cell, rows * cell
    # Keeps symbols that reach past the cells from moving the picture.
    return (f'setbounds currentpicture to (0,0)--({width},0)--'
            f'({width},{-height})--(0,{-height})--cycle;\n')


def render(args):
    macros_text = prepare(args)
    figures = []

    for set_name in SETS:
        cell = POINT_CELL_PX * U / POINT_U_PX
        body = ''
        names = point_names(set_name)
        for index, name in enumerate(names):
            macro = 'p_' + POINT_MACROS.get(name, name.lower()) + '_' + set_name
            if not defined(macros_text, macro):
                fail(f'no macro {macro}: add {name} to POINT_MACROS')
            x, y = cell_centre(index, cell)
            if name.startswith('station'):
                body += f'{macro}(({x},{y}));\n'
            else:
                body += f'{macro}(({x},{y}),0,1,(0,0));\n'
        figures.append((f'points-{set_name.lower()}', body + bounds(len(names), cell)))

    for set_name in SETS:
        cell = LINE_CELL_PX * U / LINE_U_PX
        scale = U / LINE_U_PX
        body = ''
        lines = lines_of(set_name)
        for index, (line, subtype) in enumerate(lines):
            macro = f'l_{line.lower()}_' + (f'{subtype}_' if subtype else '') + set_name
            if not defined(macros_text, macro):
                fail(f'no macro {macro}')
            x, y = cell_centre(index, cell)
            path = line_path(LINE_VERTICES_PX, x, y, scale)
            body += f'{macro}({path}{LINE_ARGUMENTS.get(macro, ")")};\n'
        figures.append((f'lines-{set_name.lower()}', body + bounds(len(lines), cell)))

    for set_name in SETS:
        cell = AREA_CELL_PX * U / AREA_U_PX
        half = AREA_SQUARE_PX / 2 * U / AREA_U_PX
        body = ''
        areas = areas_of(set_name)
        for index, area in enumerate(areas):
            x, y = cell_centre(index, cell)
            body += (f'{area_macro(macros_text, area, set_name)}'
                     f'(({x - half},{y - half})--({x + half},{y - half})--'
                     f'({x + half},{y + half})--({x - half},{y + half})--cycle);\n')
        figures.append((f'areas-{set_name.lower()}', body + bounds(len(areas), cell)))

    figures.append(('symbols-bcra', bcra_figure()))

    source = ['string OutputColormodel; OutputColormodel:="rgb"; Scale:=2;\n',
              'input therion.mp;\n',
              'outputtemplate:="compare-%c.eps";\n']
    for number, (name, body) in enumerate(figures, start=1):
        source.append(f'beginfig({number}); % {name}\n{body}endfig;\n')
    source.append('end\n')
    open(os.path.join(args.out, 'compare-all.mp'), 'w').write(''.join(source))
    for path in glob.glob(os.path.join(args.out, 'compare-*.eps')):
        os.remove(path)
    run_mpost(args.out, 'compare-all.mp')

    for number, (name, _) in enumerate(figures, start=1):
        if not os.path.exists(os.path.join(args.out, f'compare-{number}.eps')):
            fail(f'mpost drew no {name}: see {args.out}/compare-all.log')
        os.replace(os.path.join(args.out, f'compare-{number}.eps'),
                   os.path.join(args.out, f'{name}.eps'))
        print(os.path.join(args.out, f'{name}.eps'))


def bcra_figure():
    cell = LINE_CELL_PX * U / LINE_U_PX
    scale = U / LINE_U_PX
    x, y = cell_centre(0, cell)
    body = f'p_gradient_BCRA(({x},{y}),0,2.5,(0,0));\n'
    x, y = cell_centre(1, cell)
    body += f'l_gradient_BCRA({line_path(BCRA_VERTICES_PX, x, y, scale)});\n'
    x, y = cell_centre(2, cell)
    # l_slope_BCRA's text argument: (point, orientation or -1, l-size).
    sizes = ','.join(f'({i},-1,{size * scale})' for i, size in BCRA_L_SIZES_PX.items())
    body += f'l_slope_BCRA({line_path(BCRA_VERTICES_PX, x, y, scale)}, 0)({sizes});\n'
    return body + bounds(3, cell)


def line_path(vertices, x, y, scale):
    return '--'.join(f'({x + vx * scale},{y + vy * scale})' for vx, vy in vertices)


def eps_to_png(args, eps, zoom, png):
    """Renders a figure's EPS with its patterns, as Therion composes them."""
    source = open(eps).read()
    box = [float(v) for v in
           re.search(r'%%BoundingBox: (\S+) (\S+) (\S+) (\S+)', source).groups()]

    def page_body(path):
        text = open(os.path.join(args.out, path)).read()
        return text[text.index('%%Page: 1 1') + 11:text.rindex('showpage')]

    patterns = {}
    patterns_file = os.path.join(args.out, 'patterns.dat')
    if os.path.exists(patterns_file):
        for line in open(patterns_file):
            name, figure, box_text, x_step, y_step, matrix = line.strip().split(':')
            # therion.mp writes the pattern figures under the name of the
            # MetaPost run.
            figure = re.sub(r'^.*-patt', 'compare-all-patt', figure)
            if os.path.exists(os.path.join(args.out, figure)):
                patterns[name] = (
                    f'<< /PatternType 1 /PaintType 1 /TilingType 1 /BBox {box_text} '
                    f'/XStep {x_step} /YStep {y_step} '
                    f'/PaintProc {{ pop {page_body(figure)} }} >> {matrix} makepattern')
    used = set(re.findall(r'(\w+) THsetpattern\b', source))
    prologue = (
        '/THsetpatterncolor { pop pop pop } def /THsetpattern { setpattern } def '
        f'<< /PageSize [{box[2] - box[0]} {box[3] - box[1]}] >> setpagedevice '
        f'{-box[0]} {-box[1]} translate '
        + ''.join(f'/{name} {patterns.get(name, "0")} def ' for name in used))
    wrapper = os.path.join(args.out, '_wrapper.ps')
    open(wrapper, 'w').write(prologue + f'({os.path.abspath(eps)}) run\n')
    subprocess.run(['gs', '-q', '-dNOSAFER', '-dBATCH', '-dNOPAUSE', '-sDEVICE=pnggray',
                    '-dTextAlphaBits=4', '-dGraphicsAlphaBits=4', f'-r{72 * zoom}',
                    '-o', png, wrapper], check=True)


def compare_one(args, name):
    from PIL import Image, ImageChops

    kind = name.split('-')[0]
    eps = os.path.join(args.out, f'{name}.eps')
    if not os.path.exists(eps):
        fail(f'no {eps}: run render first')
    golden_path = os.path.join('test', 'goldens', GOLDENS[name])
    u_px, cell_px = {'points': (POINT_U_PX, POINT_CELL_PX),
                     'lines': (LINE_U_PX, LINE_CELL_PX),
                     'symbols': (LINE_U_PX, LINE_CELL_PX),
                     'areas': (AREA_U_PX, AREA_CELL_PX)}[kind]
    metapost_png = os.path.join(args.out, f'{name}-metapost.png')
    eps_to_png(args, eps, u_px / U, metapost_png)

    golden = Image.open(golden_path).convert('RGBA')
    white = Image.new('RGBA', golden.size, 'white')
    white.alpha_composite(golden)
    mapiah = white.convert('L')
    metapost = Image.new('L', mapiah.size, 255)
    metapost.paste(Image.open(metapost_png).convert('L'), (0, 0))

    overlay = os.path.join(args.out, f'{name}-overlay.png')
    Image.merge('RGB', (mapiah, ImageChops.multiply(metapost, mapiah), metapost)).save(overlay)
    print(overlay)

    if args.side:
        count = (mapiah.width // cell_px) * (mapiah.height // cell_px)
        # The cells either image draws in.
        cells = [i for i in range(count)
                 if min(mapiah.crop(cell_box(i, cell_px)).getextrema()[0],
                        metapost.crop(cell_box(i, cell_px)).getextrema()[0]) < 255]
        side = Image.new('L', (cell_px * len(cells), cell_px * 2), 255)
        for column, index in enumerate(cells):
            side.paste(metapost.crop(cell_box(index, cell_px)), (column * cell_px, 0))
            side.paste(mapiah.crop(cell_box(index, cell_px)), (column * cell_px, cell_px))
        side_path = os.path.join(args.out, f'{name}-side.png')
        side.save(side_path)
        print(side_path)


def cell_box(index, cell):
    x, y = (index % COLUMNS) * cell, (index // COLUMNS) * cell
    return (x, y, x + cell, y + cell)


def compare(args):
    names = list(GOLDENS) if args.figure == 'all' else [args.figure]
    for name in names:
        if name not in GOLDENS:
            fail(f'unknown figure {name}; one of: all, ' + ', '.join(GOLDENS))
        compare_one(args, name)


METAPOST_NUMBERS = (
    'vardef f(expr x) = decimal x enddef;\n'
    'vardef pstr(expr p) = save s; string s;\n'
    '  s := "(" & f(xpart point 0 of p) & "," & f(ypart point 0 of p) & ")";\n'
    '  for i=1 upto length p:\n'
    '    s := s & " C(" & f(xpart postcontrol (i-1) of p) & "," & f(ypart postcontrol (i-1) of p)\n'
    '      & "; " & f(xpart precontrol i of p) & "," & f(ypart precontrol i of p)\n'
    '      & "; " & f(xpart point i of p) & "," & f(ypart point i of p) & ")";\n'
    '  endfor;\n'
    '  if cycle p: s := s & " Z"; fi; s enddef;\n')


def dump(args):
    prepare(args)
    source = ['string OutputColormodel; OutputColormodel:="rgb"; Scale:=1;\n',
              'input therion.mp;\n', 'u:=1; v:=1;\n', METAPOST_NUMBERS,
              'def thdraw expr p = if path p: write "DRAW " & pstr(p transformed T)'
              ' to "compare-paths.txt"; fi; enddef;\n',
              'def thfill expr p = write "FILL " & pstr(p transformed T)'
              ' to "compare-paths.txt"; enddef;\n',
              'beginfig(1);\n']
    for macro in args.macros:
        source.append(f'write "== {macro}" to "compare-paths.txt"; {macro}((0,0),0,1,(0,0));\n')
    source.append('endfig; write EOF to "compare-paths.txt"; end\n')
    _write_and_print(args, source)


def curve(args):
    prepare(args)
    source = [METAPOST_NUMBERS, f'path p; p = {args.path};\n',
              'write pstr(p) to "compare-paths.txt"; write EOF to "compare-paths.txt"; end\n']
    _write_and_print(args, source)


def _write_and_print(args, source):
    paths = os.path.join(args.out, 'compare-paths.txt')
    if os.path.exists(paths):
        os.remove(paths)
    open(os.path.join(args.out, 'compare-paths.mp'), 'w').write(''.join(source))
    run_mpost(args.out, 'compare-paths.mp')
    if not os.path.exists(paths):
        fail(f'mpost wrote no paths: see {args.out}/compare-paths.log')
    print(open(paths).read(), end='')


def main():
    parser = argparse.ArgumentParser(
        description=__doc__.split('\n\n')[0],
        formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--therion-mpost',
                        default='~/devel/therion-rsevero/src/therion-mpost')
    parser.add_argument('--out', default='build/therion-mpost-compare')
    commands = parser.add_subparsers(dest='command', required=True)
    commands.add_parser('render').set_defaults(run=render)
    compare_parser = commands.add_parser('compare')
    compare_parser.add_argument('--side', action='store_true')
    compare_parser.add_argument('figure')
    compare_parser.set_defaults(run=compare)
    dump_parser = commands.add_parser('dump')
    dump_parser.add_argument('macros', nargs='+')
    dump_parser.set_defaults(run=dump)
    curve_parser = commands.add_parser('curve')
    curve_parser.add_argument('path')
    curve_parser.set_defaults(run=curve)
    args = parser.parse_args()

    if not os.path.isfile('pubspec.yaml'):
        fail('run it from the repository root')
    args.run(args)


if __name__ == '__main__':
    main()
