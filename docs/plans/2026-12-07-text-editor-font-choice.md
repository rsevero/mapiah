<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Text Editor Font Choice

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07. Differences from the steps below:
- **Row height:** the editor's strut forces every row to 1.4 times the font size, so a taller font doesn't make rows taller (§4.3 expected it would). The gutter keeps the measured row height and stays aligned; `t4023` checks it.
- **`fc-list`:** the query is `:spacing=mono:lang=en`, which leaves out symbol and emoji fonts that fontconfig also calls monospaced. There is no timeout: the field works with the probed common fonts until `fc-list` returns, and a timeout's timer would be left pending in widget tests. Tests replace the lookup with an empty list (`MPFontAux.platformMonospacedFamiliesLoader`, set in `THTestAux`).
- **Probe:** a family is compared with a missing one, both falling back to the bundled font, not to the platform's default font. A family is then "found" when it draws differently from what the editor would draw without it, which also leaves out fonts lacking Latin letters.
- **Tests:** `t4022` (`MPFontAux`), `t4023` (setting and editor), `t4024` (settings page); `t3999` gains a case with a chosen proportional font. Gutter alignment is checked in `t4023` instead of extending `t3998`. The proportional font is the Roboto file of the Flutter SDK; the tests that need it are skipped if it is missing.
**Related:** the `TextEditor_FontSize` setting (help: Settings, "Text editor section").

## 1. Goal

Let the user choose the font of the file text in the text editors (`.th`, `thconfig` and `.th2` text tabs, and `.th2` text mode). Only the file's text changes: line numbers and every other text keep the built-in font. The choice takes effect in open editors as soon as the settings are applied, as the font size does now.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Font | `mpMonospaceFontFamily = 'NotoSansMono'`, `mpMonospaceFontFamilyFallback = ['monospace']` (`mp_constants.dart:~1082`) | Noto Sans Mono, bundled in `assets/fonts` (regular and bold, `pubspec.yaml:126`). `monospace` is a last resort that only Linux resolves. |
| Users of the font (only the editor's two text styles will change, §3.8) | `_thTextEditorTextStyleFor` and `_thTextEditorStrutStyleFor` (`th_text_editor_widget.dart:~46–69`), the line number gutter (`th_text_editor_line_number_gutter_widget.dart:52`), the broken-file listing (`th2_broken_file_body_widget.dart:142`) | All read the two constants. |
| Font size | `TextEditor_FontSize` (`MPSettingType.double`), `MPSettingsController.textEditorFontSize` clamps it to 6–48 | The editor observes `getTrigger(TextEditor_FontSize)`, rebuilds its styles and remeasures the row height in `_updateLineHeight`, keyed on the scaler and the size. |
| Settings page | `mp_settings_page.dart`, section `mpSettingsTextEditorSection` | Each setting is drawn by its `MPSettingType`. `Main_LocaleID` is a `string` setting drawn as a dropdown, special-cased in `_buildSettingField`: the model for a font picker. |
| Tests that load the font | `t3998` (gutter width), `t3999` (caret alignment) | Load `NotoSansMono` with `FontLoader`. |

The editor doesn't assume fixed-width glyphs: the field and the syntax overlay share one `TextStyle`, so the caret follows the visible text whatever the font. Columns and indentation, though, only line up with a monospaced font.

Flutter has no API that lists installed fonts. On Linux, macOS and Windows it does resolve an installed family by name (fontconfig, Core Text, DirectWrite), so a `TextStyle(fontFamily: 'Menlo')` draws in Menlo when Menlo is installed, and in the platform default otherwise.

## 3. Decisions

1. **One new setting**, `TextEditor_FontFamily`, of type `string`, in the Text editor section, above _Font size_. An empty value means the bundled Noto Sans Mono, so the default can change later without touching saved settings.
2. **No new fonts bundled.** The bundled Noto Sans Mono stays the default and the fallback. Bundling more fonts enlarges every package and their licenses must be shipped; users who want another font usually have it installed.
3. **The picker offers fonts that are installed**, found without native code (§4.2):
   - Noto Sans Mono (bundled), always first.
   - On Linux, the monospaced families `fc-list :spacing=mono family` reports. It also works inside the Flatpak, which sees the host's fonts.
   - On every platform, a fixed list of common monospaced families, kept only when the probe in §4.2 finds them installed: Menlo, Monaco, SF Mono, Andale Mono (macOS); Consolas, Cascadia Mono, Cascadia Code, Lucida Console (Windows); DejaVu Sans Mono, Liberation Mono, Ubuntu Mono, Noto Mono, Fira Mono, Fira Code, JetBrains Mono, Source Code Pro, Hack, Inconsolata (often installed by users); Courier New (all).
4. **Any installed family can also be typed**, for fonts the list misses. The field autocompletes from the list above.
5. **A family that isn't found is not rejected**, since fonts can be installed later or the probe can be wrong, but the field warns: "This font wasn't found; Noto Sans Mono is used instead." Drawing then falls back to Noto Sans Mono, not to the platform default (§4.3).
6. **A proportional font is allowed with a warning**: "This font isn't monospaced; columns and indentation won't line up." Editing still works (§2).
7. **A preview line** under the field shows sample Therion text (`point 12.5 -3 station -name 1`) in the chosen font and the current font size, so the user sees the result before applying.
8. **Scope: only the file text.** The chosen font is used by the editor's text field and by the syntax overlay drawn over it (the two must share one style, or the caret drifts away from the visible text). The line number gutter, the broken-file listing and every other text keep Noto Sans Mono. The gutter still follows the font size and the editor's measured row height, so its rows stay aligned with the text rows.
9. **Bold:** the syntax highlighter may use bold. For a system font the platform supplies its bold face or synthesizes one; nothing to do.

## 4. Steps

### 4.1 Setting

- `MPSettingID.TextEditor_FontFamily` (`mp_setting_type.dart`), type `MPSettingType.string`, default `''`, in the Text editor section.
- `MPSettingsController.textEditorFontFamily`: the trimmed stored value, or `mpMonospaceFontFamily` when it is empty.
- Localized label `mpSettingsSettingTextEditorFontFamily` ("Font" / "Fonte"), in `_localizedSettingName`.

### 4.2 Finding installed fonts

New `lib/src/auxiliary/mp_font_aux.dart`, with no widget dependencies so it can be tested:

- `static bool isFontFamilyAvailable(String family)`: lays out a few probe strings (for example `'mmmmmmmmmmlli'`, `'WwIi0Oo'`) with `TextPainter`, once with `fontFamily: family` and once with a family name that can't exist (`'MapiahNoSuchFont-7f3a'`), both with no fallback list. If every width and height is the same, the family wasn't resolved and is treated as missing. Cache the answer per family name.
- `static bool isMonospaced(String family)`: compares the widths of `'iiiiiiiiii'` and `'WWWWWWWWWW'` in that family; equal within 0.5 px means monospaced.
- `static Future<List<String>> linuxMonospacedFamilies()`: runs `fc-list :spacing=mono family` with a short timeout, splits each line at commas (a font can list several names), trims, removes duplicates and sorts case-insensitively. Any error or a missing `fc-list` returns an empty list.
- `static Future<List<String>> availableMonospacedFamilies()`: the bundled family first, then the Linux list and the probed fixed list (§3.3), without duplicates, sorted after the bundled one. Computed once per run and cached; the settings page awaits it.
- Constants in `mp_constants.dart`: the fixed family list, the probe strings, the missing-family sentinel, the `fc-list` timeout and the monospace tolerance.

### 4.3 Applying the font

- Only `th_text_editor_widget.dart` changes. `_thTextEditorTextStyleFor` and `_thTextEditorStrutStyleFor`, used by the text field and the syntax overlay, take the family from the settings controller: family = `textEditorFontFamily`; fallback = `[mpMonospaceFontFamily, 'monospace']` when the family is not the bundled one, else `['monospace']`. With the bundled font in the fallback list, a missing family draws in Noto Sans Mono (§3.5), not in the platform's default proportional font.
- `_updateLineHeight` remeasures when the family changes too (add `_measuredFontFamily` next to `_measuredFontSize`), and the `Observer` also reads `getTrigger(TextEditor_FontFamily)`. The measured row height comes from the chosen font, so a font taller than Noto Sans Mono makes the rows taller.
- The line number gutter (`th_text_editor_line_number_gutter_widget.dart`) and the broken-file listing (`th2_broken_file_body_widget.dart`) keep `mpMonospaceFontFamily`. The gutter keeps receiving the font size and the measured row height from the editor, so each line number stays on its text row; check that its digits stay vertically centered in a taller row.

### 4.4 Settings page

In `_buildSettingField`, special-case `TextEditor_FontFamily` as `Main_LocaleID` is:

- An `Autocomplete<String>` (or `RawAutocomplete`) text field whose options are `availableMonospacedFamilies()` filtered by what was typed (case-insensitive substring). The bundled font is shown as "Noto Sans Mono (built in)" and stored as `''`.
- Under it, the preview line (§3.7), in the draft family and the draft font size.
- Under the preview, the warnings of §3.5 and §3.6, from `isFontFamilyAvailable` and `isMonospaced`, recomputed when the draft changes. They are warnings, not `_errors`: the draft can still be applied.
- The reset button sets the draft back to `''`, like the other settings.
- While the list loads (only the `fc-list` call is asynchronous), the field already works with the fixed probed list.

### 4.5 Localization and help

- New `.arb` strings (EN and PT): the setting label, the built-in font label, the two warnings, and the preview's caption if it has one. The preview text itself is Therion code and isn't translated.
- Help pages `assets/help/{en,pt}/mp_settings_page_help.md`, Text editor section: a new **Font** entry before **Font size**, saying that it changes only the file text, not the line numbers, and listing what the picker offers, that any installed family can be typed, the two warnings, and that the default is the built-in Noto Sans Mono. Add it to the section's table of contents.
- No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail.

- **`MPFontAux`** (new test file): `isFontFamilyAvailable` is true for the bundled family once loaded with `FontLoader` and false for a made-up name; `isMonospaced` is true for Noto Sans Mono and false for a proportional font loaded in the test (Flutter's test font `Roboto`, if loaded, or a small bundled test font); `fc-list` output parsing (split, trim, de-duplicate, sort) as a pure function fed with sample text, including names with commas and an empty output.
- **Settings controller**: `textEditorFontFamily` is `NotoSansMono` for `''` and for blanks, and the trimmed value otherwise.
- **Editor widget**: with `TextEditor_FontFamily` set to a family loaded in the test, the field's and overlay's styles use it, with the bundled font in the fallback list, while the gutter and the broken-file listing still use Noto Sans Mono; changing the setting remeasures the row height and the gutter's rows follow it (extend `t3998`); with an unknown family the fallback list still starts with the bundled font. Extend `t3999` (caret alignment) to also run with a second, monospaced test font.
- **Settings page**: the field lists the bundled font first; typing filters the options; choosing the built-in entry stores `''`; an unknown family shows the "not found" warning and can still be applied; a proportional font shows the monospace warning; reset restores `''`.
- **Help/localization**: if a test checks that every setting is documented in the help pages, it must cover the new entry (check the tests that read `mp_settings_page_help.md`).
- Run `flutter analyze` and the whole suite.

## 6. Documentation

- `CHANGELOG.md`, 1.3.0 (unreleased), **New features**: "The font of the file text in the text editors can be chosen in Settings, Text editor section, from the installed monospaced fonts or by typing any installed font's name; the built-in Noto Sans Mono stays the default." It is a new setting that breaks nothing: a MINOR change (see Versioning in `AGENTS.md`).
- Update this plan's **Status** when implemented.

## 7. Risks

- **Probe false negatives or positives:** a font whose metrics equal the platform default's for every probe string would be reported missing. The probe strings mix narrow and wide glyphs to make that unlikely, and the warning never blocks the choice.
- **`fc-list` speed:** on systems with thousands of fonts it can take a second. It runs once, asynchronously, with a timeout, and the fixed list is available meanwhile.
- **Windows and macOS discovery** is limited to the fixed list plus typing a name. Listing every installed font there would need platform channels (DirectWrite, `NSFontManager`); left out unless users ask for it.
- **Fonts without some glyphs** (accents, box drawing): Flutter falls back per glyph through the fallback list, so the bundled font fills gaps.
