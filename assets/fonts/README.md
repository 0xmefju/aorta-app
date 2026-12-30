# Bundled font

Cascadia Mono Regular is embedded in `aorta.exe` (compiled from `aorta_font.c` with `#embed`)
and loaded privately for the process with `AddFontMemResourceEx`.

- Version: Cascadia Code release `v2407.24` (font version `2407.024`)
- Source: https://github.com/microsoft/cascadia-code/releases/download/v2407.24/CascadiaCode-2407.24.zip
  - file in archive: `ttf/static/CascadiaMono-Regular.ttf`
- Archive SHA-256: `e67a68ee3386db63f48b9054bd196ea752bc6a4ebb4df35adce6733da50c8474`
- Original font SHA-256: `06520d032ec274fa5040b22c6f4a1d829081b24ba40b2da56dae89bf10c7b481`
- License: SIL Open Font License 1.1, from https://raw.githubusercontent.com/microsoft/cascadia-code/v2407.24/LICENSE
  - `OFL.txt` SHA-256: `51882cd3cdba4e16f220f44ddb08a635c38c44ea6e0975db2574f4be6f958238`
  - the installer writes a copy as `OFL.txt` beside the installed executable.

`CascadiaMono-Regular.ttf` is the original lossless subset made with fontTools 4.62.1: it drops
the unused DSIG table, replaces the glyph-name `post` table with format 3.0, removes glyphs
unreachable from the cmap and default OpenType layout, and keeps every cmap codepoint, every
default GSUB/GPOS feature and lookup, all hinting instructions, the family name `Cascadia Mono`,
and the copyright/licence name records. The non-default features (`aalt`, `case`, `ordn`, `sinf`,
`ss19`, `ss20`, `subs`, `sups`, `zero`) are not applied by GDI, and rendering all 2,426 codepoints
matched pixel for pixel without them. It is a Modified Version under the OFL 1.1; the reserved
name is `Cascadia Code` and is not used.

The embedded font is a smaller subset of that file, `CascadiaMono-Regular.ttf.xh` (129,323 B):

- Kept: every letter, combining mark, digit, punctuation, currency and symbol glyph that a path,
  currency name or app label can contain (all Latin, Greek, Cyrillic, Hebrew, Arabic and
  presentation forms, IPA/phonetic, arrows, math, geometric shapes, misc. symbols, U+FFFD),
  1,405 code points. GPOS `mark`/`mkmk` positioning, GSUB shaping, all hinting tables and
  instructions, and name IDs 0-6, 13, 14 are preserved. Subset TTF size is 233,104 B; SHA-256
  `0d67ab331415e45b5ce01998a3d292eeae612765e990417179443c0b3da051c5`.
- Dropped: only terminal/box graphics that cannot matter in paths or labels: control pictures
  U+2400-2429, box drawing U+2500-257F, block elements U+2580-259F, Braille U+2800-28FF, and
  Symbols for Legacy Computing U+1CC00-1CEFF and U+1FB00-1FBFF, plus glyphs unreachable without
  them. `Cascadia Mono` has no programming ligature rules (`calt` is only one context alternate
  for `dcaron`); its single-substitution alternate sequences are default layout and are kept.
- Hinting must stay: rendering every kept code point and combining/string samples through
  `DrawTextW` + `AddFontMemResourceEx` into a 64x64 memory DC at every height 10-32 px (covering
  all mono sizes used at 96-240 DPI) matched the original font pixel for pixel with hinting, while
  dropping hinting changed 31,489 of 32,844 renders across every height including 12-29 px.
- Compression: ntdll `XPRESS_HUFF` (format 4), decompressed once at startup with
  `RtlDecompressBufferEx`. The buffer is passed to `AddFontMemResourceEx` (which copies it) and
  freed immediately; the 166,495-byte workspace is freed in the same call. Compared with Cabinet
  `LZMS`: LZMS is 104,382 B (24,941 B smaller) but its `LoadLibraryExW("cabinet.dll")` +
  `CreateDecompressor` path took 2.3-3.8 ms here, over the ~1 ms startup budget, while
  XPRESS_HUFF took 0.78-0.86 ms (and the smaller subset made `AddFontMemResourceEx` ~0.15 ms
  faster). XPRESS_HUFF adds ~0.7 ms to startup and no retained heap after the call.
  `.xh` SHA-256: `e4ac41a472cfd07fde176b114c2df45111186a0fe5f6ae19939809f12f2115c9`.

Rebuild the embedded `.xh` after changing either the source font or the subset rules:

```sh
python assets/fonts/subset_font.py
```

The script needs Python 3 with fontTools 4.62.1 (and Windows ntdll for compression); a normal
Aorta build needs only Blood and clang because `CascadiaMono-Regular.ttf.xh` is committed.

```sh
python -m fontTools.subset CascadiaMono-Regular.ttf --unicodes='*' \
  --name-IDs='0,1,2,3,4,5,6,13,14' --output-file=CascadiaMono-Regular.subset.ttf
```
