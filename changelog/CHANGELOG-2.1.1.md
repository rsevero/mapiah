<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 2.1.1 - not yet released

* Fixes:
  * In Mapiah Multiwindow, the _Sketch_ option now fits its small window, on macOS: the button that removes a sketch, the coordinates and the buttons that add a sketch go to another line when they lack room. The button that removes a sketch was out of the window, which didn't scroll sideways. A long message below a coordinate and a long file name in the list of the loaded images take more lines there instead of being cut. In the drawing area, nothing changes. Added tests to `t4115` and `t3955`.
  * In Mapiah Multiwindow on macOS, the other options too wide for this small window, such as _Dimensions_, _Projection_ and the scale of a scrap with its eight values, now scroll sideways, with a bar that always shows. A part of their fields was out of the window. The title and its close button stay in view. In the drawing area, nothing changes. Added `t4297` and tests to `t4115`.
  * In a narrow window, or with a large system text, some rows no longer go past the edge. In _Search and select_, the three buttons of each option go below its name. In the status bar, the message, the link with an IDE and the mouse position are shortened. In the settings, the chosen value of a menu stays inside its field, and the buttons at the bottom take more lines, as in every dialog with a button apart at the left. In the file's properties, the encoding menu gets wider. Added `t4298`.
* Infrastructure maintenance:
  * `t4192` waits until the _New project_ dialog opens, instead of for a fixed time, too short on a slow computer: it stopped the macOS build of 2.1.0 in Codemagic.
