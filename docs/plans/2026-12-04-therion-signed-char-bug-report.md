<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion bug report: signed `char` in `thinput::read_line()`

**Date:** 2026-12-04
**Status:** To do: Rodrigo to file it upstream (https://github.com/therion/therion/issues). Item 10 of [Therion File Parsing: Remaining Issues](2026-12-03-therion-file-parsing-remaining-issues.md).

Checked against Therion's `master` at `1d7093be` (`src/therion-core/thinput.cxx`). The text below is ready to paste as the issue.

---

## Title

`read_line()` strips a trailing non-ASCII character where `char` is signed

## Body

`thinput::read_line()` drops the whitespace at the end of each line with:

```cpp
// src/therion-core/thinput.cxx, read_line(), line 429
idxptr = this->lnbuffer.get() + lnlen - 1;
while ((lnlen > 0) && (*idxptr < 33)) {
  idxptr--;
  lnlen--;
}
```

`idxptr` is a plain `char *`. Where `char` is signed (x86-64 Linux, Windows, macOS), every byte from 0x80 up is negative, so `*idxptr < 33` is also true for the bytes of a UTF-8 character, and the loop strips them too. Where `char` is unsigned (ARM Linux), it doesn't.

So a line ending in a non-ASCII character is read differently depending on the platform. For example:

```
input caverná
```

opens `cavern.th` on x86-64 Linux, Windows and macOS (the two bytes of `á`, 0xC3 0xA1, are stripped), and `caverná.th` on ARM Linux. The same happens to any command whose last argument ends the line in a non-ASCII character, and to a line ending in a non-breaking space (0xC2 0xA0), which is stripped on some platforms and kept on others.

`thsplit_word()` and `thsplit_args()` in `thparse.cxx` already cast to `unsigned char` before comparing, so they don't have the problem.

The same comparison appears further down in `read_line()`, in the branch taken when `cmd_sensitivity` is off, which skips leading whitespace before checking for a `#` comment:

```cpp
// src/therion-core/thinput.cxx, read_line(), line 513
idxptr = this->linebf.data();
lnlen = (long)strlen(idxptr);
while ((lnlen > 0) && (*idxptr < 33)) {
  lnlen--;
  idxptr++;
}
if (*idxptr == '#')
  continue;
```

Where `char` is signed, a line starting with a non-ASCII character has it skipped, so, for example, `á#` would be taken as a comment. This effect is inferred from the code and wasn't tried.

### Suggested fix

Compare as `unsigned char` in both loops, as `thsplit_word()` and `thsplit_args()` do:

```cpp
while ((lnlen > 0) && (static_cast<unsigned char>(*idxptr) < 33)) {
```

### How it was found

While making Mapiah (https://github.com/rsevero/mapiah) read Therion files as Therion does. Mapiah now warns about a `source`, `input` or `import` path ending its line in a non-ASCII character, since the file it names depends on the platform; putting the path in quotes, or a comment after it, avoids the problem.
