<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: Windows

**Order:** after [Linux](2026-12-26-platform-changes-manual-tests-linux.md). This list has only what Windows can change.

**You need:** Mapiah 1.7.0 installed, and the installers of the _Mapiah Windows release_ run on GitHub: the file `mapiah-windows-installers`, at the end of the run's page.

Tick what works. When something fails, write what happened next to it and go on.

## Mapiah
- [ ] With 1.7.0 open, run the new installer: it offers to close Mapiah. Afterwards, the Start menu has only one Mapiah, with your settings and recent projects.
- [ ] With Windows in dark mode, the title bar is light.
- [ ] F10 opens the main menu, Ctrl+F4 closes a tab, and Alt+F4 closes Mapiah.
- [ ] Ctrl+Z, held in a drawing, stops as soon as you release it.
- [ ] With unsaved changes, close Mapiah: the buttons are in the usual order of Windows, with _Cancel_ last.
- [ ] Add the Polish (Programmers) keyboard and type AltGr+S, AltGr+L and AltGr+Z in a text file of the project: they type ś, ł and ż, and run no command.
- [ ] In the Command Prompt, `"C:\Program Files\Mapiah\mapiah.exe" --help` writes the options and opens no window.

## Mapiah Multiwindow
- [ ] Install it and move a tab to a new window: both title bars are light, and Ctrl+Q quits both windows.
