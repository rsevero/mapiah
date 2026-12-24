<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
Initial workspace page where the project tree, file tabs, and main actions are presented.

The complete printable documentation, including installation instructions, help pages, and keyboard shortcuts, is in `Mapiah-User-Guide-en.pdf` at the root of the [Mapiah repository](https://github.com/rsevero/mapiah). A copy is attached to every release.

_Note: Mapiah treats the Ctrl and Meta (Command on macOS) keys as interchangeable. Shortcut mentions below use "Ctrl" for brevity._

## Project workflow

**Open project/file** is the normal entry point for a Therion project. Select any root configuration filename, including a configuration without the `.thconfig` extension. Mapiah loads that file and recursively follows its `source`, `input`, and related references into the project tree. Opening another project replaces the loaded tree; the usual file-tab lifecycle is preserved.

**Open project/file** also opens Therion files on their own, by their extension:
* a `.th` file opens as a project without a configuration file: the project tree shows its surveys, centrelines and the files it `input`s, and opening it replaces the loaded project, as for a configuration;
* a `.th2` file opens in a tab for drawing, listed under _Open files outside the project_, and the loaded project stays open. A `.th2` of the loaded project opens its tab, as when you click it in the project tree.

Every other file is read as a configuration file, whatever its name or extension. Therion needs a configuration file to run, so **Run Therion** is disabled while the active tab is a `.th2` outside the loaded project, or any file of a project opened from a `.th`.

**Recent projects/files**: Mapiah remembers the projects you open, however you open them, and the `.th` and `.th2` files you open on their own (with **Open project/file**, from this list or from the command line), each once, from the most recently opened to the oldest, as many as the _Recent projects/files_ setting says (5 by default). A `.th2` opened by clicking it in the project tree isn't remembered: its project is. A project whose root file is missing, or that fails to load, isn't remembered, nor is a missing `.th2`. Each entry's icon says what it is: a clock for a project, a sheet of text for a `.th` and a pen for a `.th2`. When no project is open, the project tree lists them under its buttons; click one to open it. While a project is open, the _Open recent project/file_ button (clock icon) in the project tree's top row lists them too; the open project is marked and can't be chosen, while an open `.th2` can, to show its tab. Opening a recent project or `.th` asks about the open project's unsaved files first, as **Open project/file** does; opening a `.th2` doesn't, since the open project stays open. A project whose file isn't found any more, for instance on a drive that isn't connected, stays in the list but is shown disabled, with "Not found" under its name. _Clear list_, at the end of the button's menu, empties the list.

**New project**, in the project tree when no project is open, creates a small Therion project and opens it. Choose the _Project folder_: _Browse..._ picks an existing folder, and _Create folder_ asks for a name and creates a new folder inside the chosen one (or, before any is chosen, inside the last folder you used), and chooses it. No folder is chosen when the dialog opens. Mapiah never creates the project's folder by itself: the project goes in the chosen folder, and the folder's name is the project's name. It names the files and is their survey id, so it must be a valid Therion id: only unaccented letters, digits, `_` and `-`, not starting with `-`, at most 64 characters. The dialog shows the project's name and lists the files before they are created:

* `<name>.thconfig`: `source <name>.th` and `export map -output <name>.pdf`;
* `<name>.th`: the empty survey `<name>`.

Each file starts with `encoding UTF-8`. No `.th2` file is created: to start drawing, right-click the survey `<name>` in the project tree and choose _Include new file inside_ › _.th2 file…_ (see **Adding files to the project** below). The folder can already hold other files and subfolders, which are kept; it can't be used only when it already has something named like one of these two files, and the dialog says which. Nothing that already exists is overwritten. Run Therion works on the project once it has a drawing with content.

**Adding files to the project**: right-click a row of the project tree to create a new `.th` or `.th2` file and add the line that makes Therion read it. The menu has up to three submenus, each with _.th file…_ and _.th2 file…_:
* _Include new file before_ and _Include new file after_ put the line right before or right after the row's element (a survey, centreline, map or scrap block, or the `source` or `input` line of an included file), at the same level: after a survey, the new file is next to it, not part of it. They are offered on every row that stands for a line of a configuration or `.th` file.
* _Include new file inside_ puts the line inside the row's element, so the new file belongs to it. It is offered on the configuration file, on `.th` files and on surveys. The line goes right after the element's last `source` or `input` line, so the included files stay together; without one, it goes at the top: right after the `survey` line in a survey, and at the top of the file in a configuration or `.th` file, after its `encoding` line, since Therion requires that one first. In a `.th` file that is a single survey, the line goes inside that survey.

In a configuration file the line is `source <path>`, in a `.th` file `input <path>`, with the path relative to the folder Therion reads it from. A `.th2` file never goes into a configuration file: it is read through a `.th` file, so where its line would land in a configuration file the submenu offers only _.th file…_. A block without its closing line, as a survey without `endsurvey`, offers neither _after_ nor _inside_.

The _New .th file_ or _New .th2 file_ dialog asks for the file name, without extension, and the _Folder_, which starts at the including file's folder (_Browse..._ picks another). The name follows the rules of **New project**, since it is also an id: a new `.th` file holds the survey `<name>`, and a new `.th2` file one empty scrap, `<name>-s1`, or the next free `<name>-s2`, `<name>-s3`… when the survey it goes into already has that scrap. Each starts with `encoding UTF-8`. The dialog shows the file and the line it adds, with the file and line number it goes to. An existing file is never overwritten.

The new file is written at once and opened. The line is an unsaved change of the including file, made on its current text, unsaved changes included, and shown in its tab if it is open: save that file for Therion to read the new file.

A missing `.th` or `.th2` file, one a `source` or `input` line names but that doesn't exist, has _Create file_ in its row's right-click menu: it creates the file with the same starter content, named after it, and the folders on the way, and changes no other file.

**Files not included in the project**: the `.th` and `.th2` files in the project's folder and its subfolders that the project doesn't read are listed at the end of the project tree, under _Not included in the project_, by their path relative to the project folder, dimmed and in italics. Therion ignores them until a `source` or `input` line reads them. Folders whose name starts with `.` (like `.git`) aren't searched, nor links to folders, nor folders outside the project folder. Click the heading to collapse or expand the section. The list follows the project as it changes; files made by other programs show up after the next change of the project or with _Refresh_ in the heading's right-click menu. In a very big folder Mapiah stops searching after 10,000 entries and says _Not every folder was searched_.

Click a `.th2` file there to open it for drawing; a `.th` file opens only once it is included. To include a file, click the _+_ button that shows when the pointer is over its row, or _Include in <file>_ in its right-click menu: the line goes inside the project's `.th` file in the same folder (for a `.th2` file) or in the nearest folder above it. Without one, a `.th` file goes inside the configuration file, while a `.th2` file, which never goes into a configuration file, has no default place: use _Include in…_. The entry names the file before anything changes. _Include in…_ in the same menu lists every other configuration file (for `.th` files only), `.th` file and survey it can go inside. The project rows also have _Include existing file before_, _Include existing file inside_ and _Include existing file after_ next to the _Include new file_ submenus, listing these files; their last entry, _Choose several…_ (or _More…_ when the list is cut short), opens the full list, with a filter and a checkbox for each file: check the files to include, or use the checkbox above the list to check every file shown, and click _Include_. Including a file works like adding a new one, without writing the file: the line is an unsaved change of the including file. When a `.th2` file has a scrap id already used where it would be included, Mapiah asks first; Therion reports an error until the scraps are renamed.

**Including several files at once**: Ctrl+click (Cmd+click on macOS) a row under _Not included in the project_ to add it to the selection or take it out, and Shift+click a row to select every row from the last one clicked to it; neither opens a file. The _+_ button and the right-click menu of a selected row then act on every selected file: when they all share a default place, _Include 2 files in <file>_ puts their lines there, one after the other; otherwise _Include 2 files, each at its default place_ puts each one in its own, and names the files that have none. _Include in…_ lists the places every selected file can go. The files going to one place are included in a single change of the including file. The menu of a row outside the selection acts on that row only.

_Remove from project_, in the right-click menu of an included `.th` or `.th2` file or of a missing file, comments out the `source` or `input` line that reads it, putting `#` at the start of each of its lines. The file stays on disk and moves to _Not included in the project_. As with including, the change is an unsaved edit of the including file: save it to keep it, or undo it with Ctrl+Z in that file's tab, or with _Toggle comment_ (Ctrl+/) on the line. Removing a `.th` file also drops the files only it reads, so Mapiah asks first, saying how many; when any of them has unsaved changes, _Save and remove_ saves them before. If another line still reads the file, Mapiah says where.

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

### Other project commands

_Coordinate systems…_, in the right-click menu of the project's root file, shows and sets the project's coordinate systems (`cs`). _Output coordinate system_, shown when the root is a configuration file, is the `cs` Therion writes its maps in: empty, Therion uses the first input one it finds. Below it, each centreline with `fix` lines has a row with its fixed stations, where the first `fix` is, and the `cs` they are read in: empty means _local_, no coordinate system. _Set all to_ fills every row at once. The fields suggest the systems Therion knows (`UTM33S`, `EPSG:32733`, `lat-long`, `OSGB:SK`…), and a system Therion doesn't know is refused, as is, for the output, one it can't write in (`lat-long`, `long-lat`, `ETRS`, `JTSK`, `JTSK03`). The `cs` of layouts, surfaces and imports are listed read-only. The dialog warns when some location data have a `cs` and others don't, which Therion refuses, and when the configuration file has several top-level `cs` lines. Mapiah edits the `cs` line already in effect, in place, adds `cs` before a centreline's first `fix` when it has none, removes it for _local_, and comments out the output `cs` line when emptied. As with including, the changes are unsaved edits of their files: save them to keep them.

_Fix station…_, in the right-click menu of a survey, a centreline, a `.th` file or the project's root file, writes a station's `fix` line, which gives Therion its position, with a `cs` line right before it. Type the station, with the same suggestions as _Equate stations…_; it must be a station of the project, since its `fix` goes in the centreline that names it. Choosing it from the suggestions, by click or Enter, moves the cursor to _X (easting)_. Then type _X (easting)_, _Y (northing)_ and _Z (altitude)_, in the centreline's length units, meters unless its `units` command says otherwise, and the _Coordinate system_, with the same suggestions as the _Coordinate systems…_ fields. It starts with the `cs` already in effect where the line goes, else the one all the project's `fix` lines share, else `local`, and can't be left empty. Mapiah writes `cs` and `fix` right after the centreline's last `fix`, or before its first data line, always with the `cs`, even when it repeats the one in effect, so each `fix` written by Mapiah has its `cs` on the line before it. For a station already fixed, the dialog says where its `fix` line is, fills the fields from it, and _Update_ edits that line in place, keeping its standard deviations and comment, and the `cs` line before it; a `fix` that follows keeps its own system. The dialog warns when other `fix` lines have no `cs`, or when a local system is mixed with geographic ones, and shows the lines and where they go before anything is written. As with including, the lines are an unsaved edit of their file: save it to keep them.

_Join…_ writes a `join` line, which tells Therion that two scraps, or two or more lines or points, usually of different scraps, connect. It is in the right-click menu of a survey, a `.th` file or the project's root file, and of the scraps, points and lines of the tree; on the canvas, the _Join…_ button opens it. From scraps, points and lines, the dialog starts with them. Those without an ID get one when you join, which _Undo_ in their `.th2` file takes back separately from the `join` line. This isn't _Join lines at coinciding extremities_ (Ctrl+J), which turns lines of a scrap into a single line.

Mapiah first reads the project's `.th2` files, and names those it can't read. Type each item in its own field (_Add item_ adds more), with the same kind of suggestions as _Equate stations…_. An empty field already lists what can be joined to the items filled in, those of other scraps first; _Esc_ closes the list. For a line, _Line point_ chooses what is joined: its nearest end, which Therion finds by itself, its first or last point, in the order they have in the file, or one of its marks. _Join the lines smoothly_ makes the lines meet without a corner. _Number of connections_, only for scraps, says in how many places the two scraps connect.

A scrap can only be joined to one other scrap, and all the items must have the same projection: the dialog says why a join can't be written. An item not found in the drawings is written as typed, with a warning. The dialog also warns about line points that Therion 6.3.4 and earlier versions take wrongly in reversed lines and flipped scraps, and says when Therion already joins the lines by itself. The line goes where an `equate` line would, _Place_ works the same way, and the line is an unsaved edit of its file: save it to keep it.

_Joins…_, in the right-click menu of the project's root file and of surveys, lists the `join` lines of the project, or only those written in that survey, each with its survey, file and line. Clicking one opens its file there. _Edit_ opens the same dialog as _Join…_ with the line's items and options: _Apply_ changes the line where it is, keeping its comment and other options. An item Mapiah can't find is kept as it is written. When an item is outside the survey the line is in, which can't name it, the line moves to where _Join…_ would write it, in another file if needed, and the dialog says so before. _Remove_ takes the line out of the file. Both are unsaved edits of the file, which _Undo_ in its tab takes back: save it to keep them. The `join` lines of `.th2` files come last and can't be edited or removed there: click one to change it in the file's text. The tree also shows them, under their file or scrap.

_Rename station…_ renames a station in the whole project: its data lines, `fix`, `equate`, `station`, `extend` and `mark` lines, and the station points (`-name`, `-from`) and scrap `-stations` of the drawings. It is in the right-click menu of a survey, a centreline, a `.th` or `.th2` file or the project's root file, in the element tree's right-click menu of a station point, and, on the canvas, in the options window of a single selected station point (right click, or O): from a point, the dialog starts with its station. Type the station, with the same suggestions as _Equate stations…_ (choosing one, by click or Enter, moves the cursor to the new name), and its new name, without the survey: the station stays in its survey, and each reference keeps its own form (`2@cave` becomes `20@cave`). A name Therion doesn't accept is refused, with the reason, as is one without the prefix or suffix a centreline or scrap adds with `station-names`. When the new name already belongs to another station, renaming makes the two one station: the dialog says so, and _Rename_ needs _Rename anyway_ ticked. The dialog lists every change before anything is written, and Enter in the new name renames. The `.th` files get unsaved edits, through their tab when one is open; each `.th2` file gets one change, undone with its own Undo (the drawings not open are loaded, and their changes stay unsaved too). A `.th2` file in text mode leaves it, is renamed and goes back to it; if its text has problems, nothing is renamed until they are fixed. Renaming back undoes the whole rename at once.

_Rename survey…_ renames a survey in the whole project: its `survey` line, its `endsurvey` line when it repeats the name, and every reference whose survey path passes through it. These are the stations named with `@` (`1@main`) in centrelines, `equate` lines and the `-entrance` of surveys, `station-names` suffixes such as `@main`, `map` items and their `-survey` and `-preview` options, `join` lines, `select` and `unselect` lines of `thconfig` files and, in the drawings, the `-scrap` of `section` points, the `-name` and `-from` of points, and the `-stations` and `-station-names` of scraps. It is in the right-click menu of a survey, a `.th` file or the project's root file: from a survey, the dialog starts with it. Type the survey, by its full name (`main.cave`) or, when no other survey has it, by its own name, with suggestions from the project's surveys, all of them while the field is empty (choosing one, by click or Enter, moves the cursor to the new name), and its new name. Only the survey's own name changes, so the survey stays where it is, and each reference keeps its own form (`1@main.cave` becomes `1@gallery.cave`). A reference written inside the survey itself doesn't name it, as Therion reads paths from where they are written, and stays as it is. A name Therion doesn't accept is refused, with the reason, as is the name of another survey in the same place. The dialog lists every change before anything is written, and Enter in the new name renames. The `.th` and `thconfig` files get unsaved edits, through their tab when one is open; each `.th2` file gets one change, undone with its own Undo, and drawings not open or in text mode are handled as by _Rename station…_. Renaming back undoes the whole rename at once. File names don't change: a survey `main` in `main.th` keeps its file's name.

**Refresh project**: the _Refresh project_ button (circular arrow) in the project tree's top row, shown while a project is open, reads the project again from disk, for instance after its files were changed by another program or by Therion. The tabs of the project's files are closed, as when the project is opened again; files outside the project keep their tabs.

Before opening another project, refreshing the loaded one (_Refresh project_) or closing it (_Close project_), Mapiah asks about each of the project's files with unsaved changes, one at a time, in project tree order. Each file's tab is shown while it is asked about; a file edited from the tree without a tab gets one. _Save_ saves the file and goes on, _Don't save_ drops its changes and goes on, _Save all_ saves it and every remaining file without asking, and _Cancel_ stops: the project and its tabs stay as they were, and when opening another project the file dialog doesn't open. If a save fails, Mapiah stops as for _Cancel_. Files outside the project aren't asked about, since their tabs stay open.

While any file has unsaved changes, with or without a tab, the toolbar shows _Save all_ (Ctrl+Alt+S, also in its _More actions_ menu), even with no tab open. It saves every such file without asking, including the `.th` and configuration files that _Equate stations…_, _Coordinate systems…_, _Include new file_ and _Remove from project_ change without opening them; only a new file is shown first, for Save As. If a save fails, Mapiah says which file and stops.

Quitting Mapiah, by closing its window or, on macOS, with Cmd+Q or _Quit_ from the Dock, asks the same way about every file with unsaved changes, in the project and outside it: the project's files first, in project tree order, then the other files in tab order. _Cancel_ keeps Mapiah open.

The sidebar contains file nodes and logical nodes. File nodes represent `thconfig`, `.th`, and `.th2` source files. Logical nodes represent scraps, surveys, maps, and centrelines discovered in those files. Use the _Filter tree_ field to show only the nodes whose name contains the typed text (it doesn't search inside files; for that, use _Search in files_; the field is shown only while a project or a `.th2` file is open) and the chevrons to expand or collapse branches. The sidebar width is persisted in settings; the sidebar always starts expanded. A dirty marker means a text file has unsaved changes. Error indicators identify parser or compiler diagnostics; hovering a file's error dot lists the first ones with their lines, and clicking it opens the file at the first one, or at Therion's first when Therion reported any; missing files and circular references are reported as project errors. A missing file's error goes on the file whose `source` or `input` line names it. Clicking a missing file shows, in the drawing area, on which line of which file it is named. As in Therion, an absolute `input` path names the file as written only in files whose name has no folder in it all the way from the configuration file, as one named by `source cave.th`; elsewhere, Therion looks for it under the including file's folder, and so does the project tree. A file named by a `source` line, or by an `input` line of a `.th` file, that isn't where it is named is looked for, as Therion does, in `~/.therion` (on Windows, the `.therion` folder of your home folder), then in Therion's system folders, then in the folder of each configuration file that has a `source` line and is included by an `input` with a folder in its path. `source-path` in `therion.ini` isn't followed. A `source` line names its file from the folder of the configuration file Therion is run with. A `source`, `input` or `import` line without exactly the one file name Therion expects, as `input a b` or `input` alone, gets a warning on its line: Therion stops with an error on it, and the file it was meant to name isn't in the tree. So does a `survey`, `map` or `scrap` line without its id, or an `equate` or `join` line with fewer than two stations or items. It also warns about a `survey`, `map` or `scrap` line with a word that isn't an option after its id, or a `surface` or `centreline` line with any, which Therion reads as an unknown option. So does an `endsurvey` line with more than an id, which Mapiah doesn't read as closing the survey. A line whose command word isn't in lowercase, as `INPUT cave.th`, gets a warning too: Therion knows commands only in lowercase.

Click a `.th2` file node to open its canvas tab. Click a `thconfig` or `.th` node to open its text tab. Clicking a scrap, survey, map, or centreline selects the corresponding source and navigates to its location when a source line is available.

Expanding a `.th2` file row loads its scrap and element list without opening a tab; only the files you expand are loaded. Opening a `.th2` file, by clicking its row, switching to its tab or opening it from the File menu, also expands its row, so its scraps are listed; scraps you expanded before stay expanded. The list shows the file's drawing order. See the **Drawing order and element tree** and **Broken files** sections of the TH2 file edit help for details.

Use **Run Therion** to run the loaded project's root configuration. In the empty state, the project-tree Run Therion action opens a project and runs it; if you pick a `.th` or `.th2` file, it opens as **Open project/file** opens it, without running Therion, and a message says why. With a project loaded, the action reruns that project, unless the project has no configuration file or the active tab is a `.th2` outside it. Compiler diagnostics replace the previous run's compiler diagnostics after the next run; editing alone does not clear them.

## Standalone `.th2` files

Standalone drawings can be opened by clicking a `.th2` file node in a loaded project, or at startup with a positional path or the `--th2` option. `Ctrl/Cmd+O` opens a project in the workspace; it is not a standalone-file picker.

```bash
mapiah file.th2
mapiah --th2 file.th2
```

## Top bar

* **Open project/file**: opens a project configuration, or a `.th` or `.th2` file, in the workspace. `Ctrl/Cmd+O` and `Ctrl/Cmd+Shift+O` use this action.
* **Run Therion**: runs the loaded project, or opens a project and runs it when no project is loaded. Disabled while the active tab is a `.th2` outside the loaded project, or a file of a project without a configuration file.
* **Settings page**: opens application settings.
* **Keyboard shortcuts page**: shows the available shortcuts.
* **Help**: shows this dialog.
* **About**: shows application information.

## Window size and position

Mapiah reopens its window the way it was when you closed it: maximized, or at the same size and position.

On Linux under Wayland, applications can't read or set their own window's position: only the desktop places windows. There Mapiah restores the window's size, and the desktop chooses where it goes. To have it reopen in the same place, ask the desktop to remember the position. On KDE Plasma: _System Settings → Window Management → Window Rules_, add a rule for Mapiah's window and set _Position_ to _Remember_.

## Crash recovery

While you work, Mapiah regularly backs up every file with unsaved changes to a folder of its own (see **Auto save backup interval (minutes)** in the settings help). If Mapiah doesn't close normally, after a crash or a power cut, the next start shows the **Recover unsaved work** dialog before opening anything else.

* The dialog lists the backed-up files of the crashed project and of the files outside any project, each with its folder (or _New file_), when the backup was taken, and a warning when the file changed on disk after the backup or no longer exists.
* There is one decision for all of them: **Recover** brings them all back; **Discard** deletes all their backups, after asking.
* Recovered work comes back as **unsaved changes**: nothing is written to your files until you save. `.th2` files open in text mode with the recovered text, so you can check it; leaving text mode applies it to the drawing, and **Discard changes** goes back to the file on disk. The files of a project come back after Mapiah reopens that project, its `thconfig` and `.th` files in their text tabs. A `.th2` file whose original was deleted comes back as a new file; saving it suggests the original's name, in its folder when that folder still exists.
* When the project's main file no longer exists, its `thconfig` and `.th` files are saved next to their originals instead, named after them with `.recovered-` and the backup's date and time added (for example `cave.th.recovered-20261209-103000`), never over an existing file; a message lists them. Its `.th2` files still open as standalone files.
* Only one project is recovered per start: when backups of several projects exist, the most recent one is offered, and the others are offered at the next starts.
* When the command line names another project, it isn't opened, so the recovered work isn't lost; a message says so. Open it later from the recent projects list.

The backups are kept in an `Autosave` folder of Mapiah's own, never next to your files:

| System | Folder |
|---|---|
| Linux (native and AppImage) | `~/.local/state/org.mapiah.mapiah/Autosave` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave` when `XDG_STATE_HOME` is set) |
| Linux (Flatpak) | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave` |
| macOS | `~/Library/Containers/org.mapiah.mapiah/Data/Library/Application Support/org.mapiah.mapiah/Autosave` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave` |

Each running Mapiah keeps its backups in a folder of its own inside it, so two Mapiah windows open at once never take each other's backups for a crashed one's. On Linux, the Flatpak and the native or AppImage Mapiah use different folders: a crash of one is recovered only by the same one.

## Command-line Arguments

Mapiah supports command-line arguments to open files directly when starting.

### Positional Arguments

```bash
mapiah /path/to/file.th2          # Opens a standalone TH2 canvas
mapiah /path/to/therion.cfg       # Opens the project, without running Therion
mapiah a.th2 b.th2 cave.thconfig  # Opens both drawings and the project
```

Mapiah detects TH2 files by their `.th2` extension and opens each in a canvas tab. A `.th` file opens as a project without a configuration file, and any other file as a project configuration, which becomes the root of the project tree. Only one project can be open: when several are given, the first one opens.

### Named Arguments

#### --th2: Open standalone TH2 files

This option can appear multiple times; each file opens in a separate canvas tab.

```bash
mapiah --th2 file1.th2 --th2 file2.th2
mapiah --th2 /path/to/survey.th2
```

#### --thconfig: Load and run a project

Use at most one `--thconfig` per command. The project tree is loaded for the selected configuration, whose filename does not need to end in `.thconfig`.

```bash
mapiah --thconfig project.cfg
mapiah --thconfig /path/to/therion.cfg
```

#### --therion_run_parameters: Set Therion command-line options

Sets extra options passed to Therion when compiling (for example, `-d` for debug mode). The value is persisted as the `Main_TherionRunParameters` setting.

```bash
mapiah --therion_run_parameters "-d -q"
mapiah --thconfig project.cfg --therion_run_parameters "-d"
```

#### --ide_bridge: Link with an IDE

An IDE (a Therion editor) that starts Mapiah can link with it while both run: `--ide_bridge=127.0.0.1:<port>` (or `--ide_bridge 127.0.0.1:<port>`) makes Mapiah connect to the IDE listening on that port of the same computer, using the one-time key the IDE puts in the `MAPIAH_IDE_BRIDGE_TOKEN` environment variable. Only `127.0.0.1`, `::1` and `localhost` are accepted. A Mapiah started this way always runs on its own, as with `--new_instance`, even when another Mapiah is already running. You don't type this option yourself: the IDE adds it.

While linked, the status bar of a `.th2` drawing shows _Linked to_ and the IDE's name, and:

* selecting elements on the drawing tells the IDE which lines of the file they are on, so it can show them;
* the IDE can open a `.th2` file in Mapiah and bring Mapiah's window to the front;
* the IDE can select the elements of the lines it names and show them on the drawing;
* the IDE can highlight elements with coloured halos, with a tooltip when the mouse is over them: for example the changes since the last commit, stations it couldn't find, or its error and warning markers;
* when the IDE changes a file on disk, Mapiah reloads it, keeping the zoom and position. If the file has unsaved changes, Mapiah asks first: _Keep my changes_ or _Load from disk_.

If Mapiah can't connect, or the link closes, it keeps working as usual and the status bar shows _IDE link: off_. Without `--ide_bridge`, nothing changes.

```bash
MAPIAH_IDE_BRIDGE_TOKEN=<key> mapiah --ide_bridge=127.0.0.1:41234 cave.th2
```

If a required flag value is missing, or more than one `--thconfig` is provided, Mapiah exits with an error.

#### --new_instance: Start a Mapiah of its own

Starts a new Mapiah even when one is already running, instead of sending the files to it (see **Opening files from the file manager** below).

```bash
mapiah --new_instance /path/to/other.thconfig
```

## Opening files from the file manager

Mapiah opens `.th`, `.th2` and `.thconfig` files you double-click in the file manager (Linux), Explorer (Windows) or Finder (macOS), and is offered as their default application. On Linux the AppImage needs an AppImage integrator, such as Gear Lever or AppImageLauncher, for this. On Windows, if another application already opens these files, Windows asks once which one to use.

When Mapiah is already running, the files go to it instead of starting another Mapiah, and its window comes to the front:

* a `.th2` file opens in a canvas tab, or its tab comes to the front;
* a `.th` or configuration file of the open project opens in a text tab, as when you click it in the project tree; the open project's own configuration file changes nothing;
* without an open project, a `.th` or configuration file opens as the project;
* a `.th` or configuration file of another project asks what to do, in the _Open another project?_ dialog:
  * _Replace the open project_ closes it, asking first about its unsaved files, and opens the new one;
  * _Open in a new Mapiah window_ starts a second Mapiah with the new project (not on macOS);
  * _Cancel_ (or Esc) opens nothing.

A file that doesn't exist any more isn't opened; a message names it. Starting Mapiah without a file, from the application menu or the Start menu, still starts a second Mapiah when one is running. Files opened later go to the first Mapiah. Development builds (`flutter run`) always start on their own.
