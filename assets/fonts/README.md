# Bundled font

Cascadia Mono Regular is embedded in `aorta.exe` (compiled from `aorta_font.c` with `#embed`)
and loaded privately for the process with `AddFontMemResourceEx`.

- Version: Cascadia Code release `v2407.24` (font version `2407.024`)
- Source: https://github.com/microsoft/cascadia-code/releases/download/v2407.24/CascadiaCode-2407.24.zip
  - file in archive: `ttf/static/CascadiaMono-Regular.ttf`
- Archive SHA-256: `e67a68ee3386db63f48b9054bd196ea752bc6a4ebb4df35adce6733da50c8474`
- Original font SHA-256: `06520d032ec274fa5040b22c6f4a1d829081b24ba40b2da56dae89bf10c7b481`
- Bundled font SHA-256: `71e6413a66b9e1942370568d5bd9706c02bbae9316421f237f157217aaf4ddb5`
- License: SIL Open Font License 1.1, from https://raw.githubusercontent.com/microsoft/cascadia-code/v2407.24/LICENSE
  - `OFL.txt` SHA-256: `51882cd3cdba4e16f220f44ddb08a635c38c44ea6e0975db2574f4be6f958238`
  - the installer writes a copy as `OFL.txt` beside the installed executable.

The bundled file is a lossless subset of the original made with fontTools 4.62.1:
it drops the unused DSIG table, replaces the glyph-name `post` table with format 3.0,
removes glyphs unreachable from the cmap and default OpenType layout, and keeps every
cmap codepoint, every default GSUB/GPOS feature and lookup, all hinting instructions,
the family name `Cascadia Mono`, and the copyright/licence name records. The non-default
features (`aalt`, `case`, `ordn`, `sinf`, `ss19`, `ss20`, `subs`, `sups`, `zero`) are not
applied by GDI, and rendering all 2,426 codepoints matched pixel for pixel without them.
It is a Modified Version under the OFL 1.1; the reserved name is `Cascadia Code` and is not used.

```sh
python -m fontTools.subset CascadiaMono-Regular.ttf --unicodes='*' \
  --name-IDs='0,1,2,3,4,5,6,13,14' --output-file=CascadiaMono-Regular.subset.ttf
```
