<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 2.1.1 - not yet released

* Fixes:
  * In Mapiah Multiwindow, the _Sketch_ option now fits its small window, on macOS: the button that removes a sketch, the coordinates and the buttons that add a sketch go to another line when they lack room. The button that removes a sketch was out of the window, which didn't scroll sideways. A long message below a coordinate and a long file name in the list of the loaded images take more lines there instead of being cut. In the drawing area, nothing changes. Added tests to `t4115` and `t3955`.
  * In Mapiah Multiwindow on macOS, the other options too wide for this small window, such as _Dimensions_, _Projection_ and the scale of a scrap with its eight values, now scroll sideways, with a bar that always shows. A part of their fields was out of the window. The title and its close button stay in view. In the drawing area, nothing changes. Added `t4297` and tests to `t4115`.
  * In a narrow window, or with a large system text, some rows no longer go past the edge. In _Search and select_, the three buttons of each option go below its name. In the status bar, the message, the link with an IDE and the mouse position are shortened. In the settings, the chosen value of a menu stays inside its field, and the buttons at the bottom take more lines, as in every dialog with a button apart at the left. In the file's properties, the encoding menu gets wider. Added `t4298`.
  * Typing in a large `.th` or `thconfig` file is faster. Each key colored the whole text again, and measured about 600 lines for the line numbers and the overview ruler. It now colors only the lines around the view, and measures only the lines it changes; the lines are measured so in `.th2` text mode too. In a file of 20,000 lines, a key takes over a quarter less time, or about 10 % less when its lines are long and wrapped. Flutter still lays out the whole text at each key, which takes most of the time left. Added tests to `t3900` and `t4147`.
  * Typing in the text mode of a large `.th2` file is faster too. Each key colored the whole text again. It now reads only the lines it can change, and colors only those around the view. A key that opens or closes a block, such as `comment`, still reads the lines after it, as far as their colors can change. A key takes about 15 % less time in a file of 75,000 lines. Flutter's layout of the whole text takes most of the time left. Added `t4299`, and changed a test of `t3972`.
  * Text editor: in `.th` and configuration files, an emoji outside comments and quoted values is shown as it is, instead of as two replacement characters (�). The syntax colors split it in two. Other rare characters, such as those of some historic scripts, had the same problem. Added a test to `t3900`.
* Infrastructure maintenance:
  * `t4192` waits until the _New project_ dialog opens, instead of for a fixed time, too short on a slow computer: it stopped the macOS build of 2.1.0 in Codemagic.
  * Added `benchmark/text_editor_typing_benchmark.dart`, which measures the work of each key typed in a large `.th` file, and apart that of Flutter's text field alone.
  * Regenerated `mp_workspace_window_controller.g.dart`, which lacked `toggleProjectTreeView`, so this method didn't run as a single MobX action.
