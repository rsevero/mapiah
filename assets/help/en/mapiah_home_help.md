<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
This is Mapiah's main page. The project tree is on the left, and the open files are in tabs beside it.

New to Mapiah? Start with [Open a project or a file](#open-a-project-or-a-file) or [New project](#new-project).

<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below. A few shortcuts have other keys there: the help inside Mapiah shows them._

<!-- /keys-note -->

On macOS, Control+click does what a right click does, everywhere in Mapiah. To select several rows, use Command+click.

The complete printable documentation, including installation instructions, help pages, and keyboard shortcuts, is in `Mapiah-User-Guide-en.pdf` at the root of the [Mapiah repository](https://github.com/rsevero/mapiah). A copy is attached to every release.

## Index
- [Index](#index)
- [Opening files](#opening-files)
  - [Open a project or a file](#open-a-project-or-a-file)
  - [Recent projects and files](#recent-projects-and-files)
- [New project](#new-project)
- [Project tree](#project-tree)
  - [Opening files from the tree](#opening-files-from-the-tree)
  - [Show the tree by folder](#show-the-tree-by-folder)
  - [Finding a row](#finding-a-row)
  - [Errors and warnings](#errors-and-warnings)
  - [Where files are looked for](#where-files-are-looked-for)
- [Files of the project](#files-of-the-project)
  - [Add a new file](#add-a-new-file)
  - [Create a missing file](#create-a-missing-file)
  - [Files not included in the project](#files-not-included-in-the-project)
  - [Include several files at once](#include-several-files-at-once)
  - [Remove a file from the project](#remove-a-file-from-the-project)
- [Project commands](#project-commands)
  - [Equate stations](#equate-stations)
  - [Fix a station](#fix-a-station)
  - [Coordinate systems](#coordinate-systems)
  - [Join](#join)
  - [List and edit joins](#list-and-edit-joins)
  - [Rename a station](#rename-a-station)
  - [Rename a scrap](#rename-a-scrap)
  - [Rename a survey](#rename-a-survey)
  - [Rename a file](#rename-a-file)
  - [Undo a project command](#undo-a-project-command)
- [Run Therion](#run-therion)
- [Saving, refreshing and closing](#saving-refreshing-and-closing)
  - [Save all](#save-all)
  - [Refresh project](#refresh-project)
  - [Unsaved changes](#unsaved-changes)
- [Top bar](#top-bar)
  - [Find in a help page](#find-in-a-help-page)
- [Window size and position](#window-size-and-position)
- [Crash recovery](#crash-recovery)
  - [How the work comes back](#how-the-work-comes-back)
  - [Several projects](#several-projects)
  - [Where the backups are](#where-the-backups-are)
- [Opening files from the file manager](#opening-files-from-the-file-manager)
- [Command-line arguments](#command-line-arguments)
  - [Positional arguments](#positional-arguments)
  - [Named arguments](#named-arguments)

## Opening files

### Open a project or a file

To open a Therion project, press Ctrl+O and choose its configuration file. With no project open, you can also click _Open project/file_ in the project tree. Mapiah loads that file and every file it reads, and shows them in the project tree.

What opens depends on the file:

* **A `.th2` file** opens in a tab for drawing. The open project stays open. A file that isn't part of it is listed under _Open files outside the project_.
* **A `.th` file** opens as a project without a configuration file. The project tree shows its surveys, centrelines and the files it reads with `input`.
* **Any other file** opens as the configuration file of a project, whatever its name or extension.

The file a project is opened from is its **root file**. It is the first row of the project tree.

Only one project can be open. Opening another one replaces it.

Therion needs a configuration file, so _Run Therion_ is disabled in a project opened from a `.th` file. It is also disabled while the active tab is a `.th2` file outside the project.

### Recent projects and files

Mapiah remembers the projects and files you open, the most recent first. On macOS, they are also in _File → Open recent_, in the menu bar.

* **With no project open**, they are listed in the project tree, below its buttons.
* **With a project open**, click _Open recent project/file_ (clock icon), at the top of the project tree.

The icon says what each one is: a clock for a project, a sheet of text for a `.th` file and a pen for a `.th2` file.

The open project is marked and can't be chosen. An open `.th2` file can, and its tab is then shown.

Opening a recent project or `.th` file asks first about the unsaved changes of the open project. Opening a `.th2` file doesn't, as the open project stays open.

A file that isn't found, for instance on a drive that isn't connected, stays in the list. It is disabled, with "Not found" under its name.

Some things aren't remembered:

* a `.th2` file opened from the project tree, as its project is remembered instead;
* a project that fails to load;
* a file that doesn't exist.

The _Recent projects/files_ setting says how many are kept (5 by default). To empty the list, choose _Clear list_ at the end of the button's menu.

On Linux and macOS, Mapiah also adds them to the recent files of the system. _Clear list_ doesn't empty that list.

## New project

Creates a small Therion project and opens it. The button is in the project tree when no project is open.

Ctrl+N also works with a project open. The new project then takes its place, and Mapiah asks first about unsaved changes.

1. Click _New project_, or press Ctrl+N.
2. Click _Browse…_ to choose an existing folder, or _Create folder_ to make a new one.
3. Check the project's name and the files listed.
4. Click _Create_.

_Create folder_ makes the new folder inside the chosen one. If none is chosen yet, it uses the last folder you used.

The folder's name is the project's name. It is also the ID of the survey, so it must follow Therion's rules:

* only unaccented letters, digits, `_` and `-`;
* it can't start with `-`;
* at most 64 characters.

Two files are created, both starting with `encoding UTF-8`:

* `<name>.thconfig`, with `source <name>.th` and `export map -output <name>.pdf`;
* `<name>.th`, with the empty survey `<name>`.

The folder can already have other files, which are kept. Mapiah never overwrites a file. If the folder has something named like one of the two files, the dialog says so and you must choose another folder.

To start drawing, add a `.th2` file: right-click the survey in the project tree and choose _Include new file inside_ › _.th2 file…_ (see [Add a new file](#add-a-new-file)). Therion can run on the project once it has a drawing with content.

## Project tree

The project tree shows the files of the project (configuration, `.th` and `.th2` files). Inside them, it shows their surveys, centrelines, maps and scraps.

Click the arrow of a row to expand or collapse it. You can change the width of the tree, and Mapiah remembers it. The tree is always shown when Mapiah starts, even if you had collapsed it.

Dots at the end of a file's row tell its state:

* A dark yellow dot means that the file has unsaved changes.
* A red dot means that the file has problems (see [Errors and warnings](#errors-and-warnings)).

Rest the pointer on a dot to see what it means.

Many files of a project can have the same name. To know which one a row is, rest the pointer on its name: Mapiah shows its full path. To copy the path, right-click the row and choose _Copy path_.

To find a file on disk, right-click its row and choose _Open containing folder_. Your file manager opens the folder, usually with the file selected.

### Opening files from the tree

* Click a `.th2` file to open its drawing.
* Click a configuration or `.th` file to open its text.
* Click a survey, centreline, map or scrap to go to it in its file.

A `.th2` file's row lists its scraps and elements, in drawing order. Expanding the row loads the list without opening a tab. Only the files you expand or open are loaded.

Opening a `.th2` file also expands its row. Scraps you expanded before stay expanded.

For more, see _Drawing order and element tree_ and _Broken files_ in the help of the `.th2` file edit page.

### Show the tree by folder

The project tree can show the files in two ways:

* **By project structure**: each file is under the one that reads it. This is the usual way.
* **By folder**: each file is in its folder on disk, once.

To change from one to the other, click the button with a folder or a tree, at the top of the project tree, or press Ctrl+Shift+B. The shortcut also expands the project tree when it is collapsed.

By folder, a file's row still shows its surveys, centrelines, maps and scraps. The files it reads are in their own folders instead.

A folder that holds only another folder shares its row with it, as in `data/2024`. Right-click a folder to copy its path or to open it in your file manager.

Mapiah remembers the way you choose for each project. To choose the one for the other projects, use _Show project tree_ in the settings.

### Finding a row

Type in _Filter tree_ to show only the rows whose name contains the text. The field is shown while a project or a `.th2` file is open.

With the tree by folder, typing the name of a folder shows all the files in it, except for the folder at the top.

The filter doesn't look inside the files. For that, use _Search in files_ (Ctrl+Shift+F).

### Errors and warnings

A red dot on a file means that it has problems, found by Mapiah when it read the file or by Therion when it ran.

* Rest the pointer on the dot to see the first problems, with their lines.
* Click the dot to open the file at the first problem. If Therion reported any, it opens at Therion's first one.

To see all of them, click the red line above the tree. Each one starts with the path of its file, from the project's folder.

Problems found by Therion stay until the next run, even if you edit the file.

Missing files and circular references are errors of the project. The error of a missing file is on the file whose `source` or `input` line names it. Click the missing file to see, on the canvas, which line names it.

Mapiah also warns about lines Therion would refuse or misread:

* a `source`, `input` or `import` line that doesn't have exactly one file name, such as `input a b` or `input` alone. Therion stops there, and the file isn't in the tree;
* a `survey`, `map` or `scrap` line without its ID;
* a `survey`, `map` or `scrap` line with a word after its ID that isn't an option;
* a `surface` or `centreline` line with a word that isn't an option;
* an `equate` or `join` line with fewer than two stations or items;
* an `endsurvey` line with more than an ID. Mapiah doesn't read it as closing the survey;
* a command that isn't in lowercase, such as `INPUT cave.th`.

### Where files are looked for

This matters only when a file exists but the tree shows it as missing. Mapiah follows Therion's rules.

A `source` line names its file from the folder of the configuration file Therion is run with.

When a file isn't where its line says, it is looked for in these places, in this order:

1. The `.therion` folder of your home folder (`~/.therion` on Linux and macOS).
2. Therion's system folders.
3. The folder of each configuration file that has a `source` line and is included by an `input` with a folder in its path.

This applies to every `source` line, and to the `input` lines of `.th` files. The `source-path` of `therion.ini` isn't followed.

An absolute path in an `input` line works as written only if no file on the way from the configuration file was named with a folder, as in `source cave.th`. Otherwise, it is looked for under the folder of the including file.

## Files of the project

Therion reads a file only when a `source` or `input` line names it. Mapiah writes these lines for you.

Each one is an **unsaved change of the including file**, the file that has the line. Save that file for Therion to see the change.

### Add a new file

Creates a `.th` or `.th2` file and adds the line that makes Therion read it.

1. In the project tree, right-click the row where the new file should go.
2. Choose _Include new file before_, _Include new file inside_ or _Include new file after_.
3. Choose _.th file…_ or _.th2 file…_.
4. Type the file name, without extension.
5. To use another folder, click _Browse…_.
6. Check the file and the line that will be added.
7. Click _Create_.
8. Save the including file.

The new file is written at once and opened. An existing file is never overwritten.

**Before, inside or after**

* _Inside_ makes the new file part of the row's element. It is offered on configuration files, `.th` files and surveys.
* _Before_ and _after_ put the new file next to the row's element, at the same level. They are offered on every row that stands for a line of a configuration or `.th` file.

Some choices may be missing from the menu:

* A `.th2` file can't be read by a configuration file, so _.th2 file…_ isn't offered where the line would go in one.
* A block without its closing line, such as a survey without `endsurvey`, offers only _before_.

**The name and the content**

The name is also an ID, so it follows the same rules as in [New project](#new-project). The folder starts as the one of the including file.

* A new `.th` file has the survey `<name>`.
* A new `.th2` file has one empty scrap, `<name>-s1`. If the survey already has a scrap with that ID, the next free one is used, such as `<name>-s2`.

Both start with `encoding UTF-8`.

**Where the line goes**

The line is `source <path>` in a configuration file and `input <path>` in a `.th` file. The path is relative to the folder Therion reads it from.

With _inside_, the line goes right after the last `source` or `input` line of the element. If there is none, it goes at the top:

* in a survey, right after the `survey` line;
* in a file, after its `encoding` line, which Therion requires to be the first;
* in a `.th` file that is a single survey, inside that survey.

### Create a missing file

A missing file is one that a `source` or `input` line names but that doesn't exist. To create it, right-click its row and choose _Create file_.

The file gets the same starting content as a new file. Missing folders on its path are created too. No other file is changed.

### Files not included in the project

The `.th` and `.th2` files that are in the project's folder but that the project doesn't read are listed at the end of the tree, under _Not included in the project_. Therion ignores them.

Click a `.th2` file there to open its drawing. A `.th` file opens only after you include it.

**To include a file at its default place**, rest the pointer on its row and click the _+_ button. _Include in <file>_, in its right-click menu, does the same and shows the name of the including file first. The default place is:

* the `.th` file of the project in the same folder, for a `.th2` file;
* otherwise, the `.th` file in the nearest folder above;
* without one, the configuration file. This is only for `.th` files: a `.th2` file then has no default place.

**To choose the place**, right-click the file and choose _Include in…_. It lists every other file and survey it can go in.

**To start from the place**, right-click a row of the project and choose _Include existing file before_, _Include existing file inside_ or _Include existing file after_. Then choose the file. For more than one, use _Choose several…_ (or _More…_, when the list is cut short), tick the files and click _Include_. You can filter that list, and tick all the files shown at once.

Only the line is added: the file itself isn't changed.

If a `.th2` file has a scrap ID already used where it would go, Mapiah asks first. Therion reports an error until one of the scraps is renamed.

**What the list shows**

Files are shown by their path from the project's folder, dimmed and in italics. Click the heading to collapse or expand the list.

These aren't searched:

* folders whose name starts with `.`, such as `.git`;
* links to folders;
* folders outside the project's folder.

Files made by other programs show up after the next change of the project. To see them at once, right-click the heading and choose _Refresh_.

In a very big folder, Mapiah stops after 10,000 entries and shows _Not every folder was searched_.

### Include several files at once

1. Under _Not included in the project_, Ctrl+click each file to select it.
2. Click the _+_ button of a selected row, or right-click it and choose where to include the files.

Ctrl+click a selected file to take it out of the selection. Shift+click selects every row from the last one clicked. Neither opens a file.

The right-click menu then offers:

* _Include 2 files in <file>_, when all the files have the same default place;
* _Include 2 files, each at its default place_, when they don't. It names the files that have none;
* _Include in…_, with the places every selected file can go in.

_Copy 2 paths_ copies the paths of the selected files, one per line.

The files that go to one place are included in a single change, so one undo takes them all back. The menu of a row outside the selection acts on that row only.

### Remove a file from the project

1. Right-click the file in the project tree.
2. Choose _Remove from project_.
3. Save the including file.

This also works on a missing file.

The file stays on disk and moves to _Not included in the project_. Mapiah only comments out the line that reads it, by putting `#` at its start.

To undo, press Ctrl+Z in the tab of the including file. You can also use _Toggle comment_ (Ctrl+/) on the line.

Removing a `.th` file also drops the files that only it reads. Mapiah asks first and says how many. If any of them has unsaved changes, _Save and remove_ saves them first.

If another line still reads the file, Mapiah says where it is.

## Project commands

These commands write Therion commands in your files, or change them. They are in the right-click menus of the project tree. Each dialog shows what will be written before anything changes.

The changes are unsaved until you save the files. Therion sees them only after that.

### Equate stations

Tells Therion that two or more stations are the same point, usually where different surveys meet. Mapiah writes the `equate` line for you.

1. In the project tree, right-click a survey, a centreline, a `.th` file or the root file.
2. Choose _Equate stations…_.
3. Type or choose a station in each field.
4. Check the line and the place it goes to, shown below the fields.
5. Click _Equate_.
6. Save the changed file.

To equate more than two stations, click _Add station_ for each extra field. The same station can't be used twice in the same `equate` command.

The line is an unsaved change of its file until you save it. Therion reads it only after that.

#### Choosing stations

Each field suggests the project's stations, with their file and line. They are shown by full name, such as `2@first.main`.

* **Empty field**: lists the stations that can go in it. Those of surveys not named yet come first.
* **While you type**: stations named exactly as typed come first, then those of the survey you right-clicked. For a `.th` file, that is its first survey.
* **Part of a name**: is enough when only one station matches.
* **Keyboard**: _Up_ and _Down_ move through the suggestions, and _Enter_ chooses the highlighted one. _Esc_ closes the list, and a second _Esc_ closes the dialog.

After you choose a station, the cursor moves to the next field. After the last field, it moves to _Equate_, if the button is enabled.

A name that matches no station of the project is written as you typed it, with a warning. Mapiah reads it as a full name, so the line goes at the top level of a `.th` file.

#### Where the line goes

Mapiah chooses the place:

* If the survey you right-clicked holds all the stations, the line goes in it.
* Otherwise, it goes in the deepest survey that holds them all.
* If the stations are in different top-level surveys, it goes at the top level of the `.th` file that reads them all.

In a survey, the line goes right before its `endsurvey`. The stations are named from that survey, as in `equate 2@first 1@second` inside `main`. At the top level, they have their full names.

To use another place, choose it in _Place_. It lists the other surveys that hold the stations, and the top level of other `.th` files.

### Fix a station

Gives a station its coordinates, with a `fix` line. Mapiah also writes the coordinate system (`cs`) on the line before it.

1. Right-click a survey, a centreline, a `.th` file or the root file.
2. Choose _Fix station…_.
3. Type or choose the station.
4. Fill in _X (easting)_, _Y (northing)_ and _Z (altitude)_.
5. Check the _Coordinate system_.
6. Click _Fix_.
7. Save the changed file.

The station must exist in the project. The suggestions work as in [Equate stations](#equate-stations). After you choose one, the cursor moves to _X (easting)_.

The coordinates are in the centreline's length unit: meters, unless its `units` command says otherwise.

**The coordinate system** can't be left empty. The field starts with the first of these that exists:

1. the `cs` already in effect where the line goes;
2. the one shared by all the `fix` lines of the project;
3. `local`.

**If the station is already fixed**, the dialog says where, and fills the fields with its values. _Update_ then changes that `fix` line and the `cs` before it. The standard deviations and the comment of the line are kept. A `fix` after it keeps its own coordinate system. If the station has several `fix` lines, the first one is changed.

**Otherwise**, the lines go right after the last `fix` of the centreline that has the station. Without one, they go before its first data line. The `cs` is always written, even if it repeats the one in effect.

The dialog warns you when other `fix` lines have no `cs`, or when local and geographic systems are mixed.

### Coordinate systems

Shows and sets the coordinate systems (`cs`) of the whole project in one place.

1. Right-click the project's root file.
2. Choose _Coordinate systems…_.
3. Set the _Output coordinate system_ and the one of each centreline.
4. Click _Apply_.
5. Save the changed files.

* _Output coordinate system_ is the one Therion writes its maps in. If it is empty, Therion uses the first input one it finds. It is shown only when the root file is a configuration file.
* **Each centreline with `fix` lines** has a row. It shows the fixed stations, where the first `fix` is and the coordinate system they use. Empty means _local_: no coordinate system.
* _Set all to_ fills every centreline at once.

The fields suggest the systems Therion knows, such as `UTM33S`, `EPSG:32733`, `lat-long` or `OSGB:SK`. Others are refused. The output also refuses the ones Therion can't write in: `lat-long`, `long-lat`, `ETRS`, `JTSK` and `JTSK03`.

The `cs` of layouts, surfaces and imports are listed, but can't be changed here.

The dialog warns you when:

* some location data have a `cs` and others don't, which Therion refuses;
* the configuration file has several top-level `cs` lines.

**What changes in the files**

* A `cs` line already in effect is changed where it is.
* A centreline without one gets a `cs` before its first `fix`.
* For _local_, the `cs` line is removed.
* If you empty the output field, its `cs` line is commented out.

### Join

Tells Therion that two scraps, or two or more lines or points, connect on the map. They are usually in different scraps. Mapiah writes the `join` line for you.

1. Right-click a survey, a `.th` file, the root file, or a scrap, point or line.
2. Choose _Join…_.
3. Type or choose an item in each field.
4. Check the line and the place it goes to.
5. Click _Join_.
6. Save the changed files.

On the canvas, select the points or lines and click the _Join…_ button. Started from scraps, points or lines, the dialog already has them filled in.

This isn't _Join lines at coinciding ends_ (Ctrl+J<!-- macos: ⇧⌘J -->), which turns several lines of a scrap into one.

**Choosing the items**

Mapiah first reads the `.th2` files of the project, and names those it can't read. The suggestions then work as in [Equate stations](#equate-stations). An empty field lists what can be joined to the other items, those of other scraps first.

* Click _Add item_ for each extra line or point.
* A scrap can only be joined to one other scrap.
* All the items must have the same projection.
* An item that isn't found is written as you typed it, with a warning.

An item without an ID gets one when you join. To take back the IDs and the `join` line together, see [Undo a project command](#undo-a-project-command).

**Options**

* _Line point_ says which point of a line is joined: the nearest end (Therion finds it), the first point, the last point or a mark. First and last are in the order of the file.
* _Join the lines smoothly_ makes the lines meet without a corner.
* _Number of connections_ says in how many places two scraps connect. It is only for scraps. Leave it empty for one.

**Warnings**

The dialog says why a join can't be written. It also warns you when:

* Therion 6.3.4 or earlier would use the wrong line point, which happens in reversed lines and flipped scraps;
* Therion already joins the lines by itself.

The line goes where an `equate` line would, and _Place_ works in the same way (see [Equate stations](#equate-stations)).

### List and edit joins

Lists the `join` lines of the project, with their survey, file and line.

To open the list, right-click the root file and choose _Joins…_. From a survey, it lists only the `join` lines written in that survey.

* **Click a line** to open its file there.
* _Edit_ changes the items and options, in the same dialog as [Join](#join). Click _Apply_ to finish. The comment and other options of the line are kept, and so is an item that Mapiah can't find.
* _Remove_ takes the line out of the file.

A survey can't name an item that is outside it. If you add one, the line moves to where _Join…_ would write it, which may be another file. The dialog tells you first.

To take back a change, use _Undo_ in the tab of the file. If the line moved to another file, see [Undo a project command](#undo-a-project-command).

The `join` lines of `.th2` files are at the end of the list. They can't be edited or removed there: click one to change it in the text of its file. The project tree also shows them, under their file or scrap.

### Rename a station

Renames a station in the whole project, including the drawings.

1. Right-click a survey, a centreline, a `.th` or `.th2` file, the root file, or a station point.
2. Choose _Rename station…_.
3. Type or choose the station.
4. Type the new name, without the survey.
5. Check the list of changes.
6. Click _Rename_, or press Enter in the new name.
7. Save the changed files.

On the canvas, the command is in the options window of a selected station point (right-click it, or press O). From a point, the dialog starts with its station.

In a big project, finding the changes takes a while. A moving bar shows that Mapiah is still looking for them.

The station stays in its survey, and each reference keeps its form: `2@cave` becomes `20@cave`.

**What changes**

* data lines, and the `fix`, `equate`, `station`, `extend` and `mark` lines;
* the `-entrance` of surveys;
* `revise` commands of centrelines;
* the scraps written in `.th` files, as in the drawings;
* in the drawings, the `-name` and `-from` of points and the `-stations` of scraps.

**Names that are refused**

The dialog gives the reason when Therion doesn't accept a name. A name is also refused without the prefix or suffix that a centreline or scrap adds with `station-names`.

If another station already has the new name, renaming makes the two **one station**. To do that, tick _Rename anyway_ first.

**Undo and open files**

* `.th` files get unsaved changes, even if they aren't open in a tab.
* Each `.th2` file gets one change. Drawings that aren't open are loaded, and their changes also stay unsaved.
* A `.th2` file in text mode is renamed too, and stays in text mode. If its text has problems, nothing is renamed until you fix them.

To undo the rename in all the files at once, see [Undo a project command](#undo-a-project-command).

### Rename a scrap

Renames a scrap in the whole project, including the drawings.

1. Right-click a scrap, a `.th` or `.th2` file, or the root file.
2. Choose _Rename scrap…_.
3. Type or choose the scrap.
4. Type the new ID.
5. Check the list of changes.
6. Click _Rename_, or press Enter in the new ID.
7. Save the changed files.

From a scrap, the dialog starts with it. The options window of a scrap also has a _Rename scrap…_ button.

You can type the scrap's full name, such as `xs@main.cave`, or just its ID when no other scrap has it. An empty field lists all the scraps. From a file, its scraps come first.

Only the scrap's own ID changes. The scrap stays where it is, and each reference keeps its form: `xs@main` becomes `entrance@main`.

An ID is refused, with the reason, when Therion doesn't accept it or when another object of the same survey already has it. The object may also be a map, a point, a line, an area, a station or another survey.

**What changes**

* the `scrap` line, and its `endscrap` line, which gets the new ID even if it had none, unless the _Write the scrap ID on endscrap_ setting is off;
* `map` items;
* `join` lines;
* the objects of `revise` commands;
* the `select` and `unselect` lines, and the rows of `lookup` tables, of configuration files;
* in the drawings, the `-scrap` of `section` points.

Therion doesn't accept some IDs on `endscrap`, such as `x.s`. The dialog then warns you, and the ID is removed from that line. This changes nothing else, as the ID there is only informative.

Commands inside a `source` block of a configuration file aren't changed. Check them yourself.

Undo and open files work as in [Rename a station](#rename-a-station). Configuration files get unsaved changes, as `.th` files do.

### Rename a survey

Renames a survey in the whole project, including the drawings.

1. Right-click a survey, a `.th` file or the root file.
2. Choose _Rename survey…_.
3. Type or choose the survey.
4. Type the new name.
5. Check the list of changes.
6. Click _Rename_, or press Enter in the new name.
7. Save the changed files.

From a survey, the dialog starts with it. You can type its full name, such as `main.cave`, or just its own name when no other survey has it. An empty field lists all the surveys.

Only the survey's own name changes. The survey stays where it is, and each reference keeps its form: `1@main.cave` becomes `1@gallery.cave`. File names don't change either.

A name is refused, with the reason, when Therion doesn't accept it or when another survey in the same place already has it.

**What changes**

* the `survey` line, and the `endsurvey` line when it repeats the name;
* stations named with `@`, such as `1@main`, in centrelines, `equate` lines and the `-entrance` of surveys;
* `station-names` suffixes, such as `@main`;
* `map` items, and their `-survey` and `-preview` options;
* `join` lines;
* the objects of `revise` commands;
* the `select` and `unselect` lines, and the rows of `lookup` tables, of configuration files;
* in the drawings, the `-scrap` of `section` points, the `-name` and `-from` of points, and the `-stations` and `-station-names` of scraps.

A reference inside the survey itself doesn't name it, so it stays as it is.

Undo and open files work as in [Rename a station](#rename-a-station). Configuration files get unsaved changes, as `.th` files do.

### Rename a file

Renames a configuration, `.th` or `.th2` file on disk, and changes every line of the project that reads it.

1. Right-click the file and choose _Rename file…_.
2. Type the new name.
3. Check the list of changes.
4. Click _Rename_, or press Enter.
5. Save the changed files.

To rename the file of the active tab, press Ctrl+Shift+N. With the focus in the row of a file in the project tree, it renames that file instead. On macOS, _Rename file…_ is also in the _Project_ menu of the menu bar, for that same file.

**Save the changed files**

The file gets its new name on disk at once. The lines that read it change too, but they stay unsaved, even if their files aren't open in a tab.

Until you save them, the project on disk still reads the old name, and Therion doesn't find the file. If you discard them, the project tree shows the file as missing.

**What stays the same**

* The file stays in its folder.
* A `.th` or `.th2` file keeps its extension, which is shown beside the name. The name of a configuration file is edited whole.
* The file keeps its tab, its undo history and its unsaved changes.
* The names of surveys and the IDs of scraps don't change.

**Names that are refused**

The dialog gives the reason when a name can't be used. For example:

* another file, or a missing file of the project, already has the name;
* Therion would read another file with that name, from one of the folders it searches;
* the name of a configuration file ends in `.th` or `.th2`.

A file can't be renamed while Therion is running. _Rename file…_ isn't available for missing files, nor for files not included in the project.

To give the file its old name back, see [Undo a project command](#undo-a-project-command).

### Undo a project command

These commands can change several files, and can be undone in all of them at once:

* _Rename station…_, _Rename scrap…_ and _Rename survey…_;
* _Rename file…_, which also renames the file back on disk;
* _Join…_, when it also creates IDs, and _Edit join_, when the line moves to another file;
* _Coordinate systems…_;
* _Replace all_ in _Search in files_, which saves the files it changes.

To undo one:

1. Open one of the files it changed.
2. Press Ctrl+Z, or click _Undo_, until you reach the command. Mapiah asks what to do and lists the files.
3. Choose _Undo in all … files_.

* _Only in this file_ leaves the change in the other files. From then on, each file is undone separately, without a question.
* _Cancel_ changes nothing.

Files that aren't open in a tab are undone too. Nothing is saved: save the files afterwards. Saving the files after the command doesn't prevent the undo.

Redo (Ctrl+Shift+Z) asks the same question.

**From the project tree**

You can also undo the last of these commands without opening a file: right-click the root file and choose, for example, _Undo 'Rename station'_. It undoes it in all the files, without a question. After that, the menu also has _Redo 'Rename station'_.

With the focus in the project tree, or with no file open, Ctrl+Z and Ctrl+Shift+Z do the same, but ask first. Press F6 to move the focus to the tree: clicking a file there opens it and moves the focus to its tab.

The entry is gray when one of the files changed since the command, or when a renamed file can't be renamed back.

**Undo the rename of a file**

The file gets its old name back on disk at once. The lines that read it are restored, and stay unsaved.

You can undo it in a file that reads the renamed one, or in the renamed file itself. Mapiah asks first. The rename can't be undone in only one file.

In the renamed file, Ctrl+Z reaches the rename in the order you did things: first it undoes what you changed after it. If you had changed the file before renaming it, the question also has _Undo the previous change_. It keeps the new name and undoes that change. After that, only the project tree can undo the rename.

If the file can't be renamed back, for example because another file has the old name, only the change to the current file is undone. A message then says that the file keeps its name.

**When only one file is undone**

The command can be undone in all the files only while it is the last change in each of them. If another file changed since, Mapiah undoes the command only in this file, and a message names the files that changed. If you undo those changes first, the command can be undone everywhere.

The same happens if a drawing lost its undo history, as when it was reloaded.

## Run Therion

Click _Run Therion_ in the top bar, or press T, to run Therion on the open project.

With no project open, click _Run Therion_ in the project tree, or press Ctrl+T. You choose a project, and Mapiah opens it and runs Therion on it. If you choose a `.th` or `.th2` file, it only opens, and a message says why Therion didn't run.

The button of the top bar is disabled when:

* no project is open;
* the project has no configuration file;
* the active tab is a `.th2` file outside the project.

The problems Therion reports are shown in the project tree and in the files (see [Errors and warnings](#errors-and-warnings)). Each run replaces those of the run before.

## Saving, refreshing and closing

### Save all

Click _Save all_ (Ctrl+Shift+E) to save every file with unsaved changes, without being asked about each one. The button is in the toolbar, and in its _More actions_ menu, while there is something to save.

It includes files without a tab, such as those changed by a project command. A new file is shown first, so that you can choose its name.

If a file can't be saved, Mapiah says which one and stops.

### Refresh project

Click _Refresh project_ (circular arrow), at the top of the project tree, to read the project from disk again. Use it when another program has changed the files.

The tabs of the project's files are closed. Files outside the project keep their tabs.

### Unsaved changes

Mapiah asks about unsaved changes before you open another project, refresh the project, close it (_Close project_) or quit Mapiah. It asks about one file at a time and shows its tab:

* _Save_ saves the file and goes on to the next.
* _Don't save_ drops its changes and goes on.
* _Save all_ saves this file and all the others left.
* _Cancel_ stops. The project and its tabs stay open.

If a file can't be saved, Mapiah stops as with _Cancel_.

The files are asked about in the order of the project tree. When you quit, Mapiah then asks about the files outside the project, in the order of their tabs. In the other cases those files stay open, so it doesn't ask about them.

Quitting with Ctrl+Q also asks and, on macOS, so does quitting from the Dock.

The title of the window shows the name of the active file. While any file of the window has unsaved changes, a `•` comes before it. On macOS, the close button has a dot instead.

## Top bar

* _Save_ (Ctrl+S) and _Save as_ (Ctrl+Shift+S): save the file of the active tab. They are shown when a file is open.
* _Save all_ (Ctrl+Shift+E): saves every file with unsaved changes (see [Save all](#save-all)).
* _Run Therion_ (T): runs Therion on the open project (see [Run Therion](#run-therion)).
* _Settings_ (Ctrl+,): opens Mapiah's settings.
* _Keyboard shortcuts_ (Ctrl+K): shows the shortcuts of this page or, when a file is open, those of the drawing editor.
* _Help_ (F1): shows this page or, when a file is open, the help of the drawing editor.
* _About Mapiah_: shows Mapiah's version and other information.

In a narrow window, all of these are in the _More actions_ menu.

On macOS, they are also in the menu bar, at the top of the screen, with the commands for projects, files, tabs and windows. The menus act on the window in use, and are disabled while a dialog or the settings are open.

In the menu bar, _Edit_ acts where you are working: in a text, on the text, and otherwise on the drawing.

_Draw_ adds points, lines and other things to the drawing, and _Element_ changes the selected elements. Each command shows its keys there. Most keys without ⌘, ⌃ or ⌥, such as A for _Add area_, work only on the canvas.

### Find in a help page

You can look for a word in the help page you are reading. In a long page, it is quicker than scrolling.

1. Press Ctrl+F, or click the magnifying glass at the top of the page.
2. Type what you are looking for. The page goes to the first match.
3. Press Enter to go to the next match.

All the matches are highlighted, the current one in another color. The numbers beside the field say which match it is and how many there are.

F3<!-- macos: ⌘G --> and Shift+F3<!-- macos: ⇧⌘G -->, or the arrow buttons, go to the next and to the previous match. _Match case_ tells capital letters from small ones.

Esc closes the find bar. Press it again to close the help.

## Window size and position

Mapiah reopens its window the way it was when you closed it: maximized, or at the same size and position.

**On Linux under Wayland**, Mapiah can only restore the size of the window. The desktop chooses where it goes, since applications can't set the position of their own windows.

To have it reopen in the same place, ask the desktop to remember the position. On KDE Plasma:

1. Open _System Settings → Window Management → Window Rules_.
2. Add a rule for Mapiah's window.
3. Set _Position_ to _Remember_.

## Crash recovery

While you work, Mapiah regularly backs up every file with unsaved changes. If Mapiah doesn't close normally, after a crash or a power cut, the next start shows the _Recover unsaved work_ dialog.

* _Recover_ brings all the files back.
* _Discard_ deletes all the backups, after asking.

The choice is for all the files listed. Each one is shown with its folder (or _New file_) and the time of its backup. A warning says when the file on disk changed after the backup, or no longer exists.

The _Auto save backup interval (minutes)_ setting says how often backups are made.

### How the work comes back

Recovered work comes back as **unsaved changes**. Nothing is written to your files until you save.

* **`.th2` files** open in text mode, so that you can check the text. Leaving text mode applies it to the drawing. _Discard text changes_ goes back to the file on disk.
* **Configuration and `.th` files** open in their text tabs, after Mapiah reopens the project.
* **A `.th2` file deleted from disk** comes back as a new file. When you save it, Mapiah suggests its old name, and its old folder if it still exists.

If the root file of the project no longer exists, the project can't be reopened. In that case:

* Its configuration and `.th` files are saved as copies next to the originals, with `.recovered-` and the date and time of the backup in the name, such as `cave.th.recovered-20261209-103000`. A message lists them. No existing file is overwritten.
* Its `.th2` files still open, outside any project.

A copy keeps the encoding of its file. If that encoding doesn't have a character of the text, the copy is in UTF-8 and its `encoding` line says so.

A `.th2` file is backed up even when it can't be saved because of a character that its encoding doesn't have. Its text comes back with that character. To save the file, replace that character first.

### Several projects

Only one project is recovered at each start, the one with the most recent backup. The others are offered at the next starts.

If you start Mapiah with another project on the command line, that project isn't opened, so that the recovered work isn't lost. A message tells you. Open it later from the recent projects.

### Where the backups are

The backups are in an `Autosave` folder of Mapiah's own, never next to your files:

| System | Folder |
|---|---|
| Linux (native and AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` when `XDG_STATE_HOME` is set) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Each running Mapiah has its own folder in there, so two of them never mix their backups.

On Linux, the Flatpak uses a different folder from the native and AppImage versions. A crash of one is recovered only by the same one.

## Opening files from the file manager

Double-click a `.th`, `.th2` or `.thconfig` file to open it in Mapiah. This works in the file manager (Linux), Explorer (Windows) and Finder (macOS).

* **Linux, with the AppImage**: you need an AppImage integrator, such as Gear Lever or AppImageLauncher.
* **Windows**: if another application already opens these files, Windows asks once which one to use.

If Mapiah is already running, the file opens in it, and its window comes to the front:

* **A `.th2` file** opens in a tab for drawing.
* **A `.th` or configuration file of the open project** opens in a text tab. The project's root file changes nothing.
* **A `.th` or configuration file, with no project open**, opens as the project.
* **A `.th` or configuration file of another project** shows the _Open another project?_ dialog:
  * _Replace the open project_ closes it and opens the new one. It asks first about unsaved changes.
  * _Open in a new Mapiah window_ starts a second Mapiah with the new project. It isn't available on macOS.
  * _Cancel_ (or Esc) opens nothing.

If the file no longer exists, a message says so.

Starting Mapiah without a file, from the applications menu or the Start menu, starts a second Mapiah when one is running. Files you open later go to the first one.

Development builds (`flutter run`) always start on their own.

## Command-line arguments

You can open files directly when you start Mapiah from a terminal.

### Positional arguments

```bash
mapiah /path/to/file.th2          # Opens a drawing
mapiah /path/to/therion.cfg       # Opens the project, without running Therion
mapiah a.th2 b.th2 cave.thconfig  # Opens both drawings and the project
```

Files open by their extension, as with [Open a project or a file](#open-a-project-or-a-file). If you give several projects, only the first one opens.

These files are ignored when you also use `--th2`.

### Named arguments

#### --th2: Open drawings

Opens a `.th2` file. Repeat the option for more files: each one opens in its own tab.

```bash
mapiah --th2 file1.th2 --th2 file2.th2
```

#### --thconfig: Open and run a project

Opens a project and runs Therion on it. The file name doesn't need to end in `.thconfig`. Use this option only once.

```bash
mapiah --thconfig /path/to/therion.cfg
```

#### --therion_run_parameters: Set Therion's options

Sets extra options for Therion, such as `-d` for debug mode. Mapiah keeps them for the next runs, in the _Therion run parameters_ setting.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig project.cfg --therion_run_parameters "-d"
```

#### --new_instance: Start another Mapiah

Starts a new Mapiah, even when one is already running. Without it, the files open in the running one.

```bash
mapiah --new_instance /path/to/other.thconfig
```

#### --ide_bridge: Link with an IDE

Links Mapiah with an IDE (a Therion editor) while both run. You don't type this option: the IDE adds it when it starts Mapiah.

While they are linked, the status bar of a drawing shows _Linked to_ and the name of the IDE:

* When you select elements on the canvas, the IDE can show their lines.
* The IDE can open a `.th2` file in Mapiah, and bring Mapiah's window to the front.
* The IDE can select elements in Mapiah and show them.
* The IDE can highlight elements with colored halos, and explain them when the pointer is over them. It can mark, for example, the changes since the last commit, stations it couldn't find, errors and warnings.
* When the IDE changes a file, Mapiah reloads it and keeps the zoom and position. If the file has unsaved changes, Mapiah asks first: _Keep my changes_ or _Load from disk_.

If the link fails or closes, Mapiah keeps working as usual. The status bar shows _IDE link: off_.

**For IDE developers**

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<key> mapiah --ide_bridge=127.0.0.1:41234 cave.th2
```

* Mapiah connects to the IDE listening on that port of the same computer. Only `127.0.0.1`, `::1` and `localhost` are accepted.
* The one-time key goes in the `MAPIAH_IDE_BRIDGE_TOKEN` environment variable.
* `--ide_bridge 127.0.0.1:<port>`, with a space, also works.
* A Mapiah started this way always runs on its own, as with `--new_instance`.

#### --help and --version

Write the list of options, or the version of Mapiah, in the terminal. Mapiah doesn't open. `-h` is the same as `--help`.

```bash
mapiah --help
mapiah --version
```

#### Errors

An option that Mapiah doesn't know is ignored, and the files still open. A message in the terminal names it, unless the files open in a Mapiah already running.

Mapiah exits with an error when an option misses its value, or when `--thconfig` is used more than once.
