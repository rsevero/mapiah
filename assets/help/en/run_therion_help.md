<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below._

<!-- /keys-note -->

This dialog runs Therion on the open project, and shows its output as it runs. It uses the configuration file of the project.

1. Wait until _Status_ is no longer _running_.
2. If there are errors or warnings, click one in the list below the output to see it there.
3. To see the results, click _Open generated files_.

After you correct a problem and save the file, run Therion again with _Rerun Therion_.

## Status

* _running_: Therion is running.
* _ok_: Therion finished, with no warnings or errors.
* _warning_: Therion finished, with one or more warnings.
* _error_: Therion finished with errors, or couldn't be started.

## Run parameters

These are options for Therion's command line. For example, `-d` is for debugging. By default there are none.

What you type is saved for the next runs, and used the next time you click _Rerun Therion_. It is the same as the _Therion run parameters_ setting.

You can also set them with the `--therion_run_parameters` option when you start Mapiah.

## Output

This is the text that Therion writes. When the run finishes, Therion's log file is added at the end. The start and end times are shown too.

Errors and warnings are in color. You can select and copy the text.

## Errors and warnings

The list below the output has the errors and warnings of the run. It appears only if there are any. Click one to see it in the output.

They are also in the project tree. Click one there to open the file at its line. Some of them have no file or line, so they are only here.

They stay in the project tree until you run Therion again, even if you have already corrected the file.

## Elapsed time

How long the run has taken. It stops when Therion finishes.

## Open generated files

_Open generated files_ opens the files that Therion wrote in this run. Each one opens in the program your computer uses for its type, such as your PDF viewer for a map or Loch for a `.lox` model.

The button is disabled while Therion runs, and when the run wrote no files. Rest the pointer on it to see which files it opens.

Some details:

* With more than 5 files, Mapiah shows the list and asks before opening them.
* Files left from earlier runs aren't opened, and neither are those that this run failed to write.
* Log files and folders are never opened. A shapefile export is a folder.
* If your computer can't open a file, a message says so. The others open anyway.

**Which files these are**: those of the `export` commands of the configuration file, and of the files it reads with `input`. The name of each one is in its `-o` or `-output` option. Without it, Therion uses names such as `cave.pdf` for a map and `cave.lox` for a model.

## Broken files warning

Therion may fail because of a broken `.th2` file. If the project has any, a warning above the output shows their paths. The run starts anyway.

To correct them, see _Broken files_ in the help of the drawing editor.

Some details:

* Therion reads the files from the disk. A file you corrected but didn't save is still in the list, marked "(fix not saved)".
* Mapiah only knows about the files it has loaded: those you expanded in the project tree or opened in a tab.
* The list is made when the dialog opens. A file you correct and save leaves it in the next run.
* There is no warning when you have just chosen the project to run, since it hasn't loaded yet. Nor is there one when you run a configuration file that isn't the open project.

## Buttons and keyboard shortcuts

* _Open generated files_ (O): opens the files of the last run.
* _Rerun Therion_ (T): runs Therion again, with the same configuration file and the current run parameters. It is disabled while Therion is running.
* _Close_ (Esc): closes the dialog. If Therion is still running, it is stopped.

With no project open, press Ctrl+T in the main window to choose a project and run Therion on it.
