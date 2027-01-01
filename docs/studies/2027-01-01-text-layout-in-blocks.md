<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Laying out the editor's text in blocks

**Status**: studied with a throwaway prototype on 2027-01-01, not implemented. Nothing of it is in Mapiah. Related to #100 and, for the memory, to #101.

## Summary

* In a very large file, most of the time of each key typed in the text editor is Flutter laying out the whole text again.
* A prototype that lays it out in blocks of 50 lines took a key from 451 ms to 102 ms in a real `.th2` file of 75,793 lines.
* Flutter has no way to plug this in, so a real version means maintaining a copy of its text code, or a patch of it.
* The layout of the whole text also filled the memory, which #101 fixed in another way (see _Memory_). The prototype's memory wasn't measured.
* Decision: stop here. Take it up again if people often type in the text mode of very large drawings.

## The problem

At each key, Flutter's text field builds and lays out one `ui.Paragraph` with the whole text, so a key takes longer the larger the file is. In that file of 75,793 lines and 1.19 million characters, in Mapiah 2.1.1:

| Step | Each key | Longest freeze after typing stops |
|---|---|---|
| Before the changes below | 537 ms | 804 ms |
| Coloring only the lines shown (`caf3aad1`) | 456 ms | not changed |
| Looking for errors in slices (`95f731eb`) | about 452 ms | 129 ms |

Of those 452 ms, about 410 ms are of Flutter's field alone, so Mapiah's own code has little left to gain. Turning off line wrapping, ligatures or the fixed line height gains 5 % at most.

The time is about proportional to the size of the text. By size, and not measured, a drawing of 15,000 lines takes about 90 ms per key, and files of a few thousand lines have no noticeable delay.

This estimate is for lines as short as those of that file, about 16 characters each. The time seems to depend on the characters, not on the lines, so a `.th` file with longer lines may be slow with far fewer of them. In the memory runs below, with 20,000 lines of 40 characters (0.8 million characters), a key took very roughly 0.35 s. That is not a proper timing: it includes waiting for the screen, in a virtual machine with two runs at once. But it is close to the 0.3 s that the number of characters gives, and far from the 0.12 s that the number of lines gives.

## Memory

Flutter's graphics engine also kept the layout of the whole text at each key, for about the last hundred texts. #101 stops it from keeping them. The whole text is still laid out at each key, so the times above don't change.

#101 was measured on Linux. This is the private memory of the process on Windows 11, in a virtual machine with 12 GB, in release builds. A test program typed in the text editor's widget, in the middle of a `.th` file of 20,000 lines of 40 characters:

| | Before #101 (`9208c64e`, 2 runs) | With #101 (`dafd09a6`, 3 runs) |
|---|---|---|
| Key 0 | 0.27 GB | 0.27 GB |
| Key 20 | 2.3 GB | 0.34 GB |
| Key 60 | 6.3 GB | 0.47 GB |
| Key 180 | 6.4 GB | 0.59 GB |

With #101, a small rise remains. In one run of 600 keys for each size, from key 100 to key 600:

| File | Key 100 | Key 600 | Each key |
|---|---|---|---|
| 20,000 lines | 0.48 GB | 0.76 GB | 0.57 MB |
| 5,000 lines | 0.33 GB | 0.40 GB | 0.14 MB |

So the rise is proportional to the size of the text. The likely cause, from reading the code and not tested, is the undo history of Flutter's own text field: it keeps a copy of the whole text, at most one every 500 ms, with no limit. Mapiah has its own undo history for the text editor, which keeps only what changed.

What this means for the layout in blocks, by reasoning and not tested:

* Blocks would probably avoid most of the memory problem by themselves, as the engine would keep only the small blocks laid out again.
* The fix of #101 relies on the whole text being laid out in one piece, just after a short text with the same start. It may not work the same way with blocks.
* Blocks wouldn't change the small rise that remains, if it comes from the undo history.

## The prototype

It changes only `packages/flutter/lib/src/painting/text_painter.dart`, in a private copy of Flutter 3.50.4 (`fd84ba6db81a`), with about 415 more lines. Mapiah runs on it unchanged:

* `TextPainter` uses a `_BlockParagraph`, which implements `ui.Paragraph`, for a text of 20,000 characters or more. It must be a single span, left to right, aligned to the left, with no maximum of lines and no ellipsis. Any other text keeps the normal layout.
* The text is split at line breaks into blocks of 50 lines, each with a paragraph of its own. The empty line after a block's last line break belongs to the next block and is left out.
* After an edit, the blocks before and after it are kept. Only those it touches are built and laid out again. A change of width or style lays out all of them.
* Only the blocks in the visible area of the canvas are painted.

## Results

### Speed

Medians of 3 alternated runs of 5 keys each, in release builds on Linux, with the computer idle:

| | Normal layout | In blocks |
|---|---|---|
| Each key | 451 ms | 102 ms |
| Flutter's field alone | 404 ms | 67 ms |
| Longest freeze after typing stops | 131 ms | 119 ms |

In a profile of the prototype, the time left is spread over several parts. Two stand out in the field: painting, about 8 ms per key, and Material's `TextField` counting the characters of the whole text, about 9 ms per key.

### Correctness

* **Compared with the normal layout**, after 1,500 random edits, with blocks of 4 lines: sizes, line metrics, cursor, selection, lines and the position under the mouse are the same. The texts had wrapped lines, tabs, CRLF, emoji, Chinese and Hebrew. The only difference is the word at offset 0 with upstream affinity: both layouts give an empty range, at different places.
* **Mapiah's tests**, with blocks of 3 lines forced on for every text that can use them: 6,662 pass and 2 fail. Both are in `t4246`, whose fake canvas returns null for `getLocalClipBounds()`. The test would have to change, not the layout.

### Limits and what wasn't tested

* While a character is being composed (accents with dead keys, Chinese, Japanese and Korean input), the text has more than one span, so the prototype goes back to the normal, slow layout. This comes from reading the code and wasn't timed.
* Opening a file and changing the width still lay out all the blocks.
* Not tested: memory, real composed input, screen readers, use by hand, a comparison of the painted pixels, Windows and macOS.

## Ways to implement it

1. **A copy of Flutter's files in Mapiah**: `editable.dart`, `editable_text.dart` and `text_painter.dart`, about 12,000 lines to bring up to date at each Flutter upgrade. The builds don't change, and only the text editor uses it.
2. **A patched Flutter**: a small patch, but every computer and service that builds Mapiah needs it, and it reaches every text of the app.
3. **A proposal to Flutter**: nothing for Mapiah to maintain, but it may take long or be refused.

If it is taken up again, option 1 is the recommended one, as it keeps the builds simple. That option wasn't tried: the prototype used a patched Flutter.

## If it is taken up again

1. Confirm that people type in the text mode of files this large.
2. Support a composed text of several spans in blocks, and test it with dead keys and an Asian input method.
3. Turn the comparison with the normal layout into a test of the suite.
4. Compare the painted pixels, and try the editor by hand with the mouse, the keyboard and a screen reader, on the three systems.
5. Time it again, including `.th` files of 5,000 to 20,000 lines with lines of 40 characters or more. This can be done first, with the normal layout: if they are slow too, more people are affected than the decision to stop assumes.
6. Measure the memory while typing, with the fix of #101 and without it.

## The prototype's files

They are kept by Rodrigo Severo, outside the repository, in `mapiah-prototypes/text_block_layout/`:

* `blocks_prototype.patch`: the change to Flutter. Apply it with `git apply` in a copy of Flutter 3.50.4, never in the one used to build Mapiah.
* `zz_blocks_test.dart`: the comparison with the normal layout. Copy it into `test/` and run it with the patched Flutter.
* `blocks.dart` and `blocks_profile.dart`: the timing and the profile. Copy them into `benchmark/` and build them with `flutter build linux -t`, adding `--release` for the first and `--profile` for the second, which also needs the engine switch `enable-dart-profiling=true`. `REAL_TH2` gives the file to open, and `BLOCKS=1` turns the blocks on.
