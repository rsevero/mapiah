<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# English glossary

The English texts of Mapiah (`lib/l10n/intl_en.arb` and the English help pages in `assets/help/en/`) use one term for each concept. Add a term here before using it, and change it everywhere at once.

The translations start from the English texts, so each term here is one concept to translate. The translations have glossaries of their own: [French](french_translation_glossary.md) and [Portuguese](portuguese_translation_glossary.md).

## Rules

* Prefer the terms of the [Therion Book](https://therion.speleo.sk/downloads/thbook.pdf) for everything Therion also has. When Mapiah uses another term, its row here says why.
* Address the user as _you_. Prefer short sentences and everyday words: many users are cavers who know surveying, not computing.
* Buttons, menu entries and undo descriptions start with a verb: _Add point_. Instructions to the user use the imperative: _Click a tab_.
* Use sentence case: _Save as_, not _Save As_. This includes symbol names: _Water flow_.
* Use American spelling: _color_, _center_. The exception is _centreline_, the usual spelling of the Therion command.
* Therion keywords, file names, file extensions and option values stay as they are in the files: `survey`, `scrap`, `centreline`, `equate`, `fix`, `cs`, `thconfig`, `l-size`.
* A label quoted in a help page is the label of the interface, character by character, even when the label breaks a rule of this glossary.
* Keys are named _Ctrl_, _Shift_, _Alt_, _Enter_, _Esc_, _Delete_, _Backspace_ and _Space_. Combinations are joined by `+`, with no spaces: _Ctrl+Shift+F_. A help page says once, at its start, that Ctrl and Cmd are interchangeable, and then uses only _Ctrl_.
* Say _click_, not _click on_, and _press_ for keys.

## Surveying and Therion

| Term | Meaning | Don't use |
|---|---|---|
| area | a surface of a scrap, limited by border lines | |
| area border | the reference, by its ID, that an area has to one of its border lines | |
| attribute | a custom attribute, `-attr`, with a name and a value the user chooses; for the rest, _option_ | |
| border line | a line that limits an area | |
| centreline | the survey data; `centreline` when it means the Therion command | centerline |
| configuration file | the file Therion is run with, whatever its name; `thconfig` only for a file with that name | THConfig, THConfig file |
| control point | a point that shapes a Bézier curve segment and isn't on the line | handle |
| coordinate system | the system the coordinates of a station are in; `cs` when it means the Therion command | |
| element | a point, a line or an area; a scrap is named apart. The Therion Book has no word for only these three: it says _object_, which also covers surveys, scraps and others | object, for only these three |
| end (of a line) | the first or the last point of a whole line; _start_ and _end_ where the two are told apart | extremity, end point, endpoint |
| end point | a line point, only where it is told apart from the control points of its segment | endpoint |
| equate (stations) | to say that stations are the same point; `equate` when it means the Therion command | |
| fix (a station) | to give a station its coordinates; `fix` when it means the Therion command | |
| ID | the name that identifies an element, scrap, survey or map in Therion; plural _IDs_. `-id` when it means the option | id, THID, identifier |
| item (of a join) | a scrap, a point or a line that a `join` connects | |
| join | to connect scraps, points or lines with a `join` line; `join` when it means the Therion command | |
| join lines | to turn several lines into one (Ctrl+J); never for the `join` command | |
| line | a line of a scrap; _line of the file_ or _line of text_ where it could be taken for one | |
| line point | a point a line goes through | node, vertex |
| line segment | the part of a line between two consecutive line points | |
| object | anything Therion identifies by an ID or a name, as in the Therion Book: a survey, centreline, scrap, map, station, point, line or area | |
| option | a setting of an element, such as `-clip`; a _setting_ is Mapiah's | |
| scrap | a piece of the drawing; `scrap` when it means the Therion command | |
| shot | a measured leg between two stations | |
| sketch | the image a scrap's `-sketch` option names | |
| station | a survey station | |
| survey | a named part of the cave data; `survey` when it means the Therion command | |

## Mapiah

| Term | Meaning | Don't use |
|---|---|---|
| broken file | a file with errors that keep Mapiah from showing it on the canvas | corrupt file |
| by folder, by project structure | the two ways of showing the project tree: each file in its folder on disk, or under the file that reads it | |
| canvas | the part of the window where the drawing is shown and edited. The Therion Book calls it _drawing area_ in XTherion, too close to _area_, the element | drawing area |
| cursor | the text cursor; for the mouse, _pointer_ | |
| delete | to take an element, or a file, out of existence | erase |
| default button | the button of a dialog that Enter presses | primary button |
| dialog | a window that asks or shows something | dialog box, pop-up |
| disabled | shown but not usable | grayed out |
| drawing | what a `.th2` file holds | |
| file manager | the program of the system that shows folders and files; its own name, such as _Finder_, only in texts for one system | file explorer, file browser |
| file name | the name of a file, in two words | filename |
| folder | a folder on disk | directory |
| image | a picture shown under the drawing, including `.xvi` files; the Therion Book's _background image_, shortened | background |
| junk lines | the parts of a `.th2` file that add nothing to the drawing: lines with fewer than two points, areas without a border and repeated line points | |
| loupe | the magnified view of the canvas around the pointer | magnifier |
| menu bar | on macOS, the menus at the top of the screen | |
| pan | to move the view of the canvas | scroll, for the canvas |
| pointer | the mouse pointer | mouse cursor |
| project tree | the tree of files, surveys, scraps and elements at the side of the window | sidebar, element tree |
| remove | to take something out of a list, a selection or a project, without deleting it | |
| right-click menu | the menu a right-click opens | context menu |
| root file | the file a project is opened from: a configuration file or a `.th` file | root configuration |
| row | an entry of the project tree | node |
| run (Therion) | to start Therion on the project, the usual term of the Therion Book, which also says _compile_, mostly for XTherion | compile |
| setting | a choice of Mapiah's settings page | preference |
| tab | an open file at the top of the window | |
| text mode | editing a `.th2` file as text | |
| `.th2` file | a Therion drawing file; likewise `.th` file | TH2 file |
| unsaved changes | changes not yet written to the file | dirty |
| zoom rectangle | the rectangle drawn on the canvas to zoom to what is inside it; the _selection window_ is the one that selects | selection window, zoom area |
