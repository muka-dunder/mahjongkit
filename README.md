# mahjongkit — Mahjong Tile Typesetting in LaTeX

[![Licence: LPPL 1.3 or later](https://img.shields.io/badge/licence-LPPL%201.3%20or%20later-blue.svg)](https://www.latex-project.org/lppl/lppl-1-3/)
[![LaTeX3](https://img.shields.io/badge/LaTeX3-expl3-008080.svg)](https://www.latex-project.org/latex3/)
![Version: 1.0.0](https://img.shields.io/badge/version-1.0.0-blue.svg)

**Version 1.0.0 — first public release, 2026-12-18.**

[Quick start](#quick-start) · [Install](#install) · [Gallery](#gallery) · [Commands](#commands) · [Documentation](#documentation) · [Licence](#licence-and-attribution)

<p align="center"><img src="mahjongkit-banner.png" alt="mahjongkit — mahjong tile typesetting for LaTeX: a melded hand with its LaTeX source, over a typeset example on fu calculation" width="100%"></p>

**mahjongkit** typesets Japanese and Chinese mahjong tiles in LaTeX3 from a compact
extended MPSZ notation. The same syntax drives inline tiles, a play-by-play
record of up to six rows, standalone discard rivers, and complete four- or
three-player top-view tables.

## Quick start

```latex
\documentclass{article}
\usepackage[inter-tile-skip=1pt]{mahjongkit}
\begin{document}
% Inline tiles and a veiled group
\mjtiles{123m456p789s\quad<123p>}
% Complete hand with one called chi (the 2s is the called tile)
\mjhand{123m456p789s11z; -234s}
% Stacked tiles (kakan and custom)
\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}
% Game record
\mjmoves{
  init    = 245788m259p169s3z5z,
  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},
  discard = {9s, 5z, 3z, 2p, 9s, 2m},
  final   = 34578m456p68s/-678m
}
\end{document}
```

The manual contains full `\mjtabletop` examples; the gallery below shows
rendered examples.

## Install

Three ways to install:

1. **CI artifact or published release package.** The tag CI workflow produces
   the workflow artifact `mahjongkit-release`, containing `mahjongkit.pdf`, `mahjongkit.zip`,
   `mahjongkit.tds.zip`, and `mahjongkit-ctan.zip`; a publisher may mirror the same files
   as release assets. Unpack `mahjongkit.tds.zip` from that artifact or published
   package into your `texmf`, `TEXMFLOCAL`, or `TEXMFHOME` tree and refresh the
   file database:

   ```bash
   unzip mahjongkit.tds.zip -d "$(kpsewhich -var-value TEXMFHOME)"
   mktexlsr
   ```

   `mahjongkit.tds.zip` is the installable TDS tree; `mahjongkit.zip` is the source
   bundle for working from source (it includes `Makefile`, `build.lua`, and
   `tests/`).

2. **From a checkout (`make tds`).** Build the TDS bundle and manual, then
   unpack it:

   ```bash
   make tds          # creates mahjongkit.tds.zip (and typesets mahjongkit.pdf)
   unzip mahjongkit.tds.zip -d "$(kpsewhich -var-value TEXMFHOME)"
   mktexlsr
   ```

   This path needs `zip` and the manual build prerequisites listed under
   [Documentation](#documentation).

3. **Manual install.** Run `latex mahjongkit.ins` to generate `mahjongkit.sty`, then place
   the files in your TDS tree:

   ```text
   tex/latex/mahjongkit/:     mahjongkit.sty, mahjongkit-tiles-*.pdf,
                         mahjongkit-*.pdf (mahjongkit-bg.pdf required for tile-bg=true)
   doc/latex/mahjongkit/:     mahjongkit.pdf, README, README.md, THIRD-PARTY.md,
                         LICENSE, mahjongkit-*.png
   source/latex/mahjongkit/:  mahjongkit.dtx, mahjongkit.ins, mahjongkitdoc.sty
   ```

   Run `mktexlsr` if necessary.

## Gallery

<p align="center"><img src="mahjongkit-gallery-tiles.png" alt="Tile-face gallery: JP/CN suits and honours, red variants (red fives and red honours), flowers, and tile backs" width="80%"></p>

Japanese and Chinese suits and honours, eight flowers (`Spr`–`Chr`, equivalently `1f`–`8f`), red variants (red fives and red honours), and tile backs.

<p align="center"><img src="mahjongkit-gallery-notation.png" alt="Notation reference: chi, pon/kan, stacked, annotation, veil, and concealed quad" width="80%"></p>

Notation: annotations, lying and stacked melds, the `<...>` veil, and explicit `Cq` concealed quads.

<p align="center"><img src="mahjongkit-gallery-tabletop.png" alt="Four-player riichi table with revealed hands, melds, rivers, dora, a lying riichi discard, deposit sticks, and remaining-tile count" width="80%"></p>

Top-view tables: the manual’s legal East 1 riichi example, with revealed hands, chi/pon/kan melds, four dora indicators, a lying riichi discard, deposit sticks, and the Rest line. The manual also includes a complete three-player (sanma) example.

<p align="center"><img src="mahjongkit-gallery-record.png" alt="Game record: initial hand, draws, discards, and final hand" width="80%"></p>

Game records: `\mjmoves` builds a play-by-play table of up to six rows for the initial hand, draws, discards, and final hand; the gallery image shows a Deal/Draw/Discard/Final four-row excerpt with turn markers.

<p align="center"><img src="mahjongkit-gallery-symbols.png" alt="Auxiliary symbols: Japanese point sticks 10k to 100, four Chinese sticks labelled heaven, earth, human and goose, and the orange East, South, West and North round-wind plates used as dealer markers" width="80%"></p>

Auxiliary symbols: Japanese score sticks (`10k`, `5k`, `1k`, `500`, `100`), Chinese score sticks (`heaven`, `earth`, `human`, `goose`), and the orange round-wind plates (`\mjwind{E}`, `\mjwind{S}`, `\mjwind{W}`, `\mjwind{N}`), which are also drawn as the dealer marker in top-view tables.

Centre-panel styling is covered in the manual’s “Centre-panel styles” subsection: `panel-fill` and `panel-text` set the panel colours, `center-text` replaces the automatic panel content (including the dora, deposit, and Rest lines), and `\mjsettablenames` localises the panel strings.

## What you get

- **One notation everywhere.** MPSZ drives prose, hands, records, rivers, and
  tables. `<...>` is a translucent grey (`take`) veil; separators are
  `, : ; / //`, `\quad`, `\qquad`, `\hspace{...}`, `\hspace*{...}`;
  `\mjesc{...}` inserts raw LaTeX; `Cq` is a concealed quad; `//` separates a
  hand from its melds. `<...>` and `(...)` nest and warn when unclosed or
  unmatched. Annotations/styles must immediately precede their value or
  literal; a separator, `\mjesc`, suit, or `Cq` in between warns
  `parse/dangling-decor` and ignores the decoration. Annotations and `\mjesc`
  may contain separators (`| , ; //`); river, tabletop, and move splitting
  does not cut inside annotation quotes. A `[...]` stacked top tile is veiled.
- **Top-view tables.** `\mjtabletop` draws a four- or three-player table with
  relative seats (`self`, `next`, `opposite`, `prev`), melds, rivers, a central
  panel, cover/reveal, and optional outer labels. `tile-bg` defaults to `true`
  in a table (package default `false`); rivers accept `|` row breaks even when
  `|` is active. `count-tiles` computes Rest from `total-tiles` (136, or 108
  for `players=3`, unless set) minus revealed seats’ concealed tiles (or
  `hand-count` for hidden hands), melds, rivers, flowers, and the first five
  `dora`/`uradora` entries; padding backs and empty entries are not counted.
  Over-long indicator lists warn and extras are ignored; the count is
  validated even when `center-text` hides the dora rows.
- **Records, rivers, red tiles, and backs.** `\mjmoves` builds a six-row
  play-by-play table with marks for chii, pon, kan, ron, tsumo, riichi, and
  tenpai; `\mjrecordmark`, `\mjsetrecordnames`, and `\mjsetrecordmarks` cover
  marks and labels (`V` and `_` work through `\mjsetrecordmarks`, including
  consecutive entries). `\mjriver` sets a standalone
  river with `cols`, `row-gap`, and `|`; `cols` counts entries, not tiles.
  Every suited and honour tile has a red variant (`r1m`–`r9m`, `r1p`–`r9p`,
  `r1s`–`r9s`, `r1z`–`r7z`, `rE`, `rS`, `rW`, `rN`, `rWh`, `rG`, `rR`); `0` is
  the red-five shorthand and `0z` resolves to `r5z`/`rWh`. `back-color`
  accepts `red`, `green`, `blue`, `yellow`, `purple`, `orange`, `black`,
  `white`, `none` (`default` = `none`); `back-bg` supplies a custom body.
- **Tile sets, page maps, aspect ratio, configuration.** Japanese and Chinese
  sets are built in with shared page numbering; `\mjdeftileset` registers
  custom sets. `aspect-ratio` accepts a positive unitless decimal or a
  fraction of two lengths (`17.4pt/24.9pt`, `23.2mm/33.2mm`); single lengths,
  zero denominators, and non-positive values raise
  `tileset/invalid-aspect-ratio` and are not registered. `page-map` aliases
  are normalised in both input and map keys (`rE`→`r1z`, `rWh`→`r5z`,
  `1f`–`8f`→`Spr`–`Chr`); pages must be positive integers or
  `tileset/invalid-page-map` is raised and the entry ignored. No TikZ or
  `ctex`: table layout uses `picture`, `graphicx`, `xcolor`, `graphbox`
  baselines, and `stackengine` for stacks/annotations. `\mjsetup` configures;
  `\mjget` reads back `inline-height`, `display-height`, `inter-tile-skip`,
  `stack-gap`, or `tile-set` expandably. Unknown keys raise `api/unknown-key`
  for `\mjget` and all key–value APIs (`\mjsetup`, `\mjdeftileset`, `\mjriver`,
  `\mjmoves`, `\mjtabletop`, and custom player keys).
- **Parser and auxiliaries.** Handwritten LL(1)-style state machine with BNF
  grammar and 22 core parser/rendering/API diagnostics (11 errors and
  11 warnings), including `parse/incomplete-cs` and `tileset/invalid-page-map`;
  other subsystems also emit `Package mahjongkit` messages. `\mjstick`, `\mjsticks`,
  `\mjwind`, `\mjcircnum`, `\mjminus` cover sticks (`100`, `500`, `1k`/`1000`,
  `5k`/`5000`, `10k`/`10000`, `heaven`, `earth`, `human`, `goose`), winds,
  circles, and the minus triangle.

## Commands

| Command | Purpose |
| --- | --- |
| `\mjtiles[height]{mpsz}` / `\mjhand[height]{mpsz}` | Inline tiles / centred display; defaults `3ex` and `5ex` |
| `\mjesc{tex}` | Raw TeX inside MPSZ |
| `\mjsetup{key=value,...}` | Runtime configuration and package options |
| `\mjget{key}` | Expandable readback for `inline-height`, `display-height`, `inter-tile-skip`, `stack-gap`, or `tile-set` |
| `\mjdeftileset{name}{opts}` | Register a custom PDF tile set (`tile-pdf`, `bg-pdf`, `aspect-ratio`, `page-map`) |
| `\mjmoves[opts]{data}` | Up to six-row game-record table |
| `\mjrecordmark{code}` | Render one record mark or special entry |
| `\mjsetrecordnames{k=v,...}` / `\mjsetrecordmarks{k=v,...}` | Customise record text labels / symbol marks |
| `\mjriver[opts]{tiles}` | Standalone discard river |
| `\mjtabletop[opts]` | Four- or three-player top-view table |
| `\mjsettablenames{k=v,...}` | Localise top-view centre-panel strings |
| `\mjstick`, `\mjsticks`, `\mjwind`, `\mjcircnum`, `\mjminus` | Score sticks, wind markers, circles, minus |

The full command reference, top-view key list, and BNF grammar are in
`mahjongkit.pdf` (distributed with the release/TDS packages and built locally with
`make pdf`; see [Documentation](#documentation)).

## Compared with other packages

[`mahjonggame`](https://ctan.org/pkg/mahjonggame) is the closest full-table
package; [`mahjong`](https://ctan.org/pkg/mahjong) and
[`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) are the notation-level
options. `mahjongkit` is designed for the overlap: one MPSZ notation and one asset
set from inline prose to a finished table, with no TikZ or `ctex`.

Capability comparison is as of December 2026 and is based on CTAN upstream
documentation; consult those CTAN pages for current details.

| Feature | **mahjongkit** | [`mahjonggame`](https://ctan.org/pkg/mahjonggame) | [`mahjong`](https://ctan.org/pkg/mahjong) / [`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) |
| --- | --- | --- | --- |
| Inline notation | Extended MPSZ | Own notation | MPSZ |
| Full-table diagram | `\mjtabletop` | Yes | — |
| Game-record table | `\mjmoves` | — | — |
| Standalone river | `\mjriver` | — | `\mahjongriver` (`mahjong-tiles`) |
| Per-tile `<...>` veil | Yes | Per-tile overlay | — |
| Table-drawing dependencies | `picture` + `graphicx`/`xcolor`; `graphbox` baselines; `stackengine` for stacks and annotations | TikZ, `ctex` | PDF assets / `stackengine` |

The manual’s introduction compares the packages; its notation section contains
the parser and BNF details.

## Requirements

Supported engines: pdfLaTeX, XeLaTeX, LuaLaTeX, or `latex` in DVI mode. Minimum LaTeX kernel: 2022-06-01 (`\NeedsTeXFormat{LaTeX2e}[2022-06-01]`). Required packages: `expl3`, `xparse`, `array`, `amssymb`, `graphicx`, `graphbox`, `stackengine`, and `xcolor`.

In pdfTeX DVI mode, the package automatically passes `dvipdfmx` to `graphicx` and `xcolor` only when it is loaded before those packages. For other DVI engines, or if `graphicx` or `xcolor` is loaded before mahjongkit, put these lines before loading either package — e.g. at the very top of the preamble, before mahjongkit and before any package that loads `graphicx` or `xcolor`:

```latex
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
```

Loading `graphicx` or `xcolor` before these options has the same failure.

## Documentation

`mahjongkit.pdf` is distributed with release and TDS packages; from a source checkout, build it with `make pdf`. The target needs XeLaTeX, `latex` (used by `latex mahjongkit.ins` to generate `mahjongkit.sty`), `makeindex`, `l3doc`, `tcolorbox`, `booktabs`, `tabularx`, `trimclip`, and `url`. It runs `xelatex`, `xelatex`, `makeindex` for the key index (`mahjongkit-keys.ind`), `xelatex`, and `xelatex`; the manual includes a “Key index” chapter in the table of contents. `make pdf-full` additionally builds the annotated implementation as `mahjongkit-implementation.pdf`.

## Testing

Unless noted, fixtures are typeset with XeLaTeX. Every target depending on
`sty` shares the `latex` prerequisite (`latex mahjongkit.ins`).

- **`make test`** needs XeLaTeX, Python 3, poppler (`pdftotext`), `standalone`,
  `geometry`, and `xcolor`; covers tokenizer, page/page-map, API, errors,
  regression, options, moves, river, panel, splitting, Rest/count, and non-CJK
  tabletop tests (including tabletop river catcode handling).
- **`make test-engines`** smoke-tests pdfLaTeX, XeLaTeX, LuaLaTeX, and `latex`
  in DVI mode. **`make tabletop-cjk`** needs xeCJK, Noto CJK, `listings`, `geometry`.
- **`make symmetry`** needs XeLaTeX, poppler (`pdftoppm`), ImageMagick, Python 3
  with Pillow and NumPy, `geometry`, xeCJK and Noto CJK fonts; default suite
  includes `symmetry-cjk`. **`make check-visual`** runs `symmetry`,
  `golden-visual`, and `panel-center` and needs poppler, ImageMagick, Pillow,
  NumPy, xeCJK, Noto CJK, and `geometry`.
- **`make check-install`** depends on `make tds`; unpacks `mahjongkit.tds.zip` into a
  temporary `TEXMFHOME`, runs `mktexlsr`, verifies the TDS file layout, and
  smoke-compiles under XeLaTeX, pdfLaTeX, LuaLaTeX, and `latex` in DVI mode
  (needs `unzip`, `mktexlsr`/`kpsewhich`, and all four engines).

`make release` runs `check-version` first, then `clean`, `all`, `test`,
`test-engines`, `tabletop-cjk`, `check-visual`, `tds`, `check-install`, `dist`;
a non-empty `TAG` must match package version `1.0.0`. Push/PR CI runs
`make all`, `make pdf-full`, `make test`, `make test-engines`,
`make tabletop-cjk`, `make check-visual`, `make tds`, `make check-install`,
`make dist`, and `make check-ctan`. Tag CI runs
`make release TAG=...`, then `make check-ctan`, and uploads workflow artifact
`mahjongkit-release` (`mahjongkit.pdf`, `mahjongkit.zip`, `mahjongkit.tds.zip`, `mahjongkit-ctan.zip`);
it does not automatically create Forgejo Release assets (a publisher may attach
the same files as release assets).

With `l3build` installed, `make l3build-ctan` builds
`build/distrib/ctan/mahjongkit-ctan.zip`, `build/distrib/tds/mahjongkit.tds.zip`, and the
repository-root `mahjongkit-ctan.zip`; `make check-ctan` rebuilds that archive and
validates its required/forbidden contents plus a clean compile from the
extracted CTAN tree under all four engines. `make l3build-unpack` and
`make l3build-doc` expose unpack and documentation steps;
`make release-l3build` runs the full test/visual/install checks then
`l3build ctan`.

## Contributing and feedback

Bug reports, feature requests, and documentation corrections are welcome
through the project’s issue tracker; use the source repository hosting page
for releases and development history. When reporting a problem, include the
engine and TeX Live version, the package version (1.0.0), and a minimal example.

## Licence and attribution

mahjongkit is distributed under the LaTeX Project Public License 1.3 or later; the
full LPPL 1.3c text is in [LICENSE](LICENSE). Copyright (C) 2025-2026
Muka Ngae. This work has the LPPL maintenance status `maintained`; the
current maintainer is Muka Ngae.

The Japanese tile sheet `mahjongkit-tiles-jp.pdf` (including its red pages) is
adapted from [**GL-MahjongTile**](https://github.com/Gutenberg-Labo/DingbatFonts)
by Gutenberg Labo and is distributed under GL-MahjongTile’s upstream terms:
unlimited permission to use, copy, and distribute it, with or without
modification, commercially or non-commercially. These permissions are
equivalent to the M+ font licence; the upstream `LICENSE.txt` is reproduced
in THIRD-PARTY.md and linked from the GL-MahjongTile repository.
The Chinese tile sheet `mahjongkit-tiles-cn.pdf` (including its red pages) is
adapted from the [**I.Mahjong**](https://github.com/SyaoranHinata/I.Mahjong)
font family by 內木一郎 (SyaoranHinata), based on GL-MahjongTile, and is
distributed under the M+ font licence (reproduced in
[THIRD-PARTY.md](THIRD-PARTY.md)). Both tile sheets are **not** part of the
LPPL-licensed work.

The tile background `mahjongkit-bg.pdf`, the other symbol PDFs
(`mahjongkit-sticks.pdf`, `mahjongkit-wind-markers.pdf`, `mahjongkit-symbols.pdf`), the
take veils, the recoloured back body `mahjongkit-back.pdf`, and `mahjongkit-*.png` are original package
artwork under LPPL 1.3 or later. See [THIRD-PARTY.md](THIRD-PARTY.md) for
full attribution and terms (the LPPL text is in [LICENSE](LICENSE)).
