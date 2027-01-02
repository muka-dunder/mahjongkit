# mahjongkit — Mahjong Typesetting for LaTeX

[![Licence: LPPL 1.3 or later](https://img.shields.io/badge/licence-LPPL%201.3%20or%20later-blue.svg)](https://www.latex-project.org/lppl/lppl-1-3/)
[![LaTeX3](https://img.shields.io/badge/LaTeX3-expl3-008080.svg)](https://www.latex-project.org/latex3/)
[![CTAN: mahjongkit](https://img.shields.io/badge/CTAN-mahjongkit-blue.svg)](https://ctan.org/pkg/mahjongkit)
![Version: 1.1.2](https://img.shields.io/badge/version-1.1.2-blue.svg)

**Version 1.1.2 (2027-01-02):** MCR front-row meld placement, `table.meld-placement=auto|hand|front|left`, and declaration-overlap documentation.

[English](README.md) · [简体中文](README-zh.md) · [日本語](README-ja.md)

[Quick start](#quick-start) · [Examples](#examples) · [Install](#install) · [Features](#features) · [Commands](#commands) · [Documentation](#documentation) · [Licence](#licence-and-attribution)

![mahjongkit — mahjong typesetting for LaTeX: a game record with Japanese tiles and a four-player table diagram, two illustrated tiles, and a faint 麻雀 watermark](mahjongkit-banner.png)

**mahjongkit** typesets Japanese and Chinese mahjong hands, rivers, records,
and table diagrams. One compact extended MPSZ notation covers all of them,
from inline tiles to complete four- or three-player top-view tables.

## Quick start

```latex
\documentclass{article}
\usepackage[inter-tile-skip=1pt]{mahjongkit} % default inter-tile spacing is 0pt
\begin{document}
% Inline tiles and a veiled group
\mjtiles{123m456p789s\quad<123p>}
% Complete hand with one called chi (the 2s is the called tile)
\mjhand{123m456p789s11z; -234s}
% Stacked tiles (promoted quad / kakan, and custom stacking)
\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}
% Game record
\begin{mjrecord}
  deal    = 245788m259p169s3z5z,
  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},
  discard = {9s, 5z, 3z, 2p, 9s, 2m},
  final   = 34578m456p68s/-678m
\end{mjrecord}
\end{document}
```

Custom tiles are written `c[name]` and mapped to a page in a custom tile PDF
or to an existing tile:

```latex
% Add a joker page to a custom tile set and use it in notation
\mjdeftileset{mytiles}{
  tile-pdf = my-tiles.pdf,
  page-map = {1m=12, 5p=5, 9p=27, X=40, c[joker]=17}
}
\mjsetup{tile-set=mytiles}
\mjtiles{1m c[joker] 9p; -c[joker]; Cqc[joker]; 5[c[joker]]5p}

% Or simply alias a custom name to an existing tile
\mjdeftile{myjoker}{alias=Wh}
\mjtiles{c[myjoker]}
```

The built-in joker tile is `Jok` (both JP and CN sets have its face); `c[joker]`
above is only an example of a custom tile.

## Examples

Each image below is a single render of the notation beside it. The
[manual](https://ctan.org/pkg/mahjongkit) has complete worked examples.

### Tile sets and faces

| Example | Rendered |
| --- | --- |
| **Japanese suits (`jp`)**<br>`\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![Japanese suit tiles](mahjongkit-gallery-tiles-jp-suits.png) |
| **Japanese honours (`jp`)**<br>`\mjtiles{E S W N Wh G R}` | ![Japanese honour tiles](mahjongkit-gallery-tiles-jp-honours.png) |
| **Chinese suits (`cn`)**<br>`\mjsetup{tile-set=cn}\mjtiles{1m5m9m1p5p9p1s5s9s}` | ![Chinese suit tiles](mahjongkit-gallery-tiles-cn-suits.png) |
| **Chinese honours (`cn`)**<br>`\mjsetup{tile-set=cn}\mjtiles{E S W N Wh G R}` | ![Chinese honour tiles](mahjongkit-gallery-tiles-cn-honours.png) |
| **Red variants**<br>`\mjtiles{r5m r5p r5s rE rWh}` | ![Red tile variants](mahjongkit-gallery-tiles-red.png) |
| **Flowers `1f`–`8f`**<br>`\mjtiles{1f2f3f4f5f6f7f8f}` | ![Eight flower tiles](mahjongkit-gallery-tiles-flowers.png) |
| **Tile back `X`**<br>`\mjtiles{X}` | ![Tile back](mahjongkit-gallery-tiles-back.png) |

### Notation and melds

| Example | Rendered |
| --- | --- |
| **Inline tiles and a veiled group**<br>`\mjtiles{123m456p789s\quad<123p>}` | ![Inline tiles and a veiled group](mahjongkit-gallery-notation-inline.png) |
| **Hand with a called chi**<br>`\mjhand{123m456p789s11z; -234s}` | ![Hand with a called chi](mahjongkit-gallery-notation-hand.png) |
| **Stacked tiles (kakan)**<br>`\mjhand{5[r5p]55p}` | ![Stacked tiles](mahjongkit-gallery-notation-stacked.png) |
| **Promoted quad and custom stack**<br>`\mjsetup{stack-gap=2pt}\mjhand{=111p;5[r5p]55p}` | ![Promoted quad and custom stack](mahjongkit-gallery-notation-custom-stack.png) |
| **Annotated tile**<br>`\mjhand{"A"1m}` | ![Annotated tile](mahjongkit-gallery-notation-annotation.png) |
| **Veiled group**<br>`\mjhand{<4r56p>}` | ![Veiled tile group](mahjongkit-gallery-notation-veil.png) |
| **Concealed quad**<br>`\mjhand{Cq9p}` | ![Concealed quad](mahjongkit-gallery-notation-quad.png) |

### Top-view tables

| Example | Rendered |
| --- | --- |
| **Four-player riichi table (South 2)**<br>`mjtable` with revealed hands, melds, rivers, dora indicators, deposit sticks, `rest`, and a centre panel | ![Four-player riichi table](mahjongkit-gallery-tabletop-4p.png) |
| **Three-player sanma table**<br>`mjtable` with `players=3` and `preset=riichi` | ![Three-player sanma table](mahjongkit-gallery-tabletop-3p.png) |

### Game records and rivers

| Example | Rendered |
| --- | --- |
| **Four-row game record**<br><pre><code>\begin{mjrecord}<br>  tiles   = {height = 3.6ex},<br>  layout  = {columns = 13},<br>  deal    = 245788m259p169s3z5z,<br>  draw    = {_, 1s, 9p, 7m, V, 4p, 8s},<br>  discard = {9s, 5z, 3z, 2p, 9s, 2m},<br>  final   = 34578m456p68s/-678m,<br>\end{mjrecord}</code></pre> | ![Four-row game record](mahjongkit-gallery-record.png) |
| **Standalone discard river**<br>`\mjriver[cols=6]{1m,9p,-r5s,1z,3z,<4s>,2m,6p,8s,4z,7m,1p}` | ![Standalone discard river](mahjongkit-gallery-river.png) |

### Symbols

| Example | Rendered |
| --- | --- |
| **Japanese score sticks**<br>`\mjstick{10k}`, `\mjstick{5k}`, `\mjstick{1k}`, `\mjstick{500}`, `\mjstick{100}` | ![Japanese score sticks](mahjongkit-gallery-symbols-jp-sticks.png) |
| **Chinese score sticks**<br>`\mjstick{heaven}`, `\mjstick{earth}`, `\mjstick{human}`, `\mjstick{goose}` | ![Chinese score sticks](mahjongkit-gallery-symbols-cn-sticks.png) |
| **Round-wind plates**<br>`\mjwind{E}`, `\mjwind{S}`, `\mjwind{W}`, `\mjwind{N}` | ![Round-wind plates](mahjongkit-gallery-symbols-winds.png) |
| **Dice**<br>`\mjdice{1,2,3,4,5,6}` | ![Die faces](mahjongkit-gallery-symbols-dice.png) |
| **Numbered circles and minus**<br><code>\mjcircnum{1}\mjcircnum{2}\mjcircnum{3}</code><br><code>\mjcircnum{4}\mjcircnum{5}\mjcircnum{6}</code><br><code>\mjcircnum{7}\mjcircnum{8}\mjcircnum{9}</code><br><code>\qquad\mjminus</code> | ![Numbered circles and minus](mahjongkit-gallery-symbols-circles.png) |

## Install

**From a TeX distribution or CTAN.** `mahjongkit` is available on
[CTAN](https://ctan.org/pkg/mahjongkit). TeX Live users can install it with:

```bash
tlmgr install mahjongkit
```

Alternatively, install it with your TeX distribution's package manager
(MiKTeX, TeX Live Manager, or your distribution's packaging system). After
installation, open the manual with:

```bash
texdoc mahjongkit
```

**From a TDS bundle.** If you have `mahjongkit.tds.zip`, unpack it into your
`texmf`, `TEXMFLOCAL`, or `TEXMFHOME` tree and refresh the file database:

```bash
unzip mahjongkit.tds.zip -d "$(kpsewhich -var-value TEXMFHOME)"
mktexlsr
```

**Manual install.** Run `latex mahjongkit.ins` to generate `mahjongkit.sty`,
then place the files in your TDS tree:

```text
tex/latex/mahjongkit/:     mahjongkit.sty,
                           mahjongkit-tiles-jp.pdf, mahjongkit-tiles-cn.pdf,
                           mahjongkit-tile-bodies.pdf,
                           mahjongkit-face-overlays.pdf,
                           mahjongkit-sticks.pdf,
                           mahjongkit-auxiliary-symbols.pdf
doc/latex/mahjongkit/:     mahjongkit.pdf, mahjongkit-zh.pdf, mahjongkit-zh.tex,
                           mahjongkit-ja.pdf, mahjongkit-ja.tex,
                           mahjongkit-i18n-zh.tex, mahjongkit-i18n-ja.tex,
                           mahjongkit-i18n-zh.pdf, mahjongkit-i18n-ja.pdf,
                           README.md, README-zh.md, README-ja.md,
                           THIRD-PARTY.md, LICENSE,
                           mahjongkit-banner.png,
                           mahjongkit-gallery-*.png
source/latex/mahjongkit/:  mahjongkit.dtx, mahjongkit.ins, mahjongkitdoc.sty
```

Run `mktexlsr` if necessary.

## Features

- **One notation everywhere.** Extended MPSZ drives inline tiles, hands,
  rivers, records, and tables. Tiles, honours, flowers, red variants, backs,
  the joker (`Jok`), and unknown face-up tiles (`?`) work everywhere; `<...>`
  veils, `(...)` controls spacing, annotations sit above tiles, and `Cq`
  writes a concealed quad. Inline hands and records may use `//` to separate
  melds; tabletop seats use the `melds` key.
- **Top-view tables.** `mjtable` draws a four- or three-player table with
  concealed hands, exposed and concealed melds, discard rivers, dora and
  ura-dora indicators, deposit sticks, a remaining-tile count, and a centre
  panel. Grouped keys cover `players`, winds, `round`, `counters`, `dice`,
  `stick-stack`, `rest`, `tiles`, `table`, and `panel`; per-seat keys include
  `hand`, `melds`, `river`, `flowers`, `score`, `hand-state`, `riichi`, and
  `declare`. The `preset` key (`riichi` or `mcr`) supplies presentation
  defaults, and `rest={base=auto}` computes the remaining tile count.
- **Game records and rivers.** `mjrecord` builds a four-row table from
  `deal`, `draw`, `discard`, and `final`, with chii/pon/kan/ron/tsumo/riichi
  marks, flower and north-extraction entries, and optional `notes`. `\mjriver`
  sets a standalone discard river.
- **Unicode tile literals.** Under XeLaTeX and LuaLaTeX, characters from
  the Unicode Mahjong Tiles block (`U+1F000`–`U+1F02B`) can be written
  directly as tile literals. Mapping produces canonical ASCII names for
  `\mjtilelist`/`\mjmarkedtilelist` and classifiers; a trailing `U+FE0F`
  variation selector is consumed automatically. pdfLaTeX and DVI keep the
  ASCII notation.
- **Custom tile sets and tiles.** Register multi-page PDF sets with
  `\mjdeftileset`; map `c[name]` to an alias, a page, or a `page-map` entry,
  optionally with `kind`, `suit`, and `rank` metadata. `\mjsuitof`,
  `\mjrankof`, and `\mjtypeof` are expandable tile queries.
- **Symbols and configuration.** `\mjstick`/`\mjsticks`, `\mjwind`, `\mjdie`/
  `\mjdice`, `\mjcircnum`, and `\mjminus` cover extra tabletop marks.
  Height, alignment, spacing, background, tile set, and back style are set
  with `\mjsetup` or package options.

## Commands

| Command | Purpose |
| --- | --- |
| `\mjtiles[height]{mpsz}` / `\mjhand[height]{mpsz}` | Inline tiles / centred display; defaults `3ex` and `5ex` |
| `\mjesc{tex}` | Raw TeX inside MPSZ |
| `\mjsetup{key=value,...}` | Runtime configuration and package options |
| `\mjget{key}` | Expandable readback for `inline-height`, `inline-align`, `inline-drop`, `inline-raise`, `display-height`, `inter-tile-skip`, `stack-gap`, `tile-set`, `preset`, or `stick-style` |
| `\mjdeftileset{name}{opts}` | Register a custom PDF tile set (`tile-pdf`, `bg-pdf`, `aspect-ratio`, `page-map`; custom names in `page-map` are used as `c[name]`) |
| `\mjdeftile{name}{opts}` | Map a custom tile `c[name]` to an alias (`alias=...`) or a page (`page=...`, optional `tile-set=...`, and optional `kind`/`suit`/`rank` metadata) |
| `\mjsuitof{tile}`, `\mjrankof{tile}`, `\mjtypeof{tile}` | Expandable single-tile suit, rank, and type queries (aliases, red tiles, and custom-tile metadata supported) |
| `\mjtilelist{mpsz}`, `\mjmarkedtilelist{mpsz}` | Extract plain tile names / marked self-contained tile items from ex-MPSZ notation without typesetting |
| `mjrecord` environment | Four-row game-record table (`deal`, `draw`, `discard`, `final`, `notes`; `tiles`, `layout`, `labels`, `marks` groups) |
| `\mjrecordmark{code}` | Render one record mark or special entry |
| `\mjriver[opts]{tiles}` | Standalone discard river |
| `mjtable` environment | Four- or three-player top-view table |
| `\mjgetcontext{key}` | Read round data in `format/round`, `panel.round-text`, `panel.text`; counter data only in `format/table/*` |
| `\mjsetlocale{k=v,...}` | Localisation labels, marks, and format templates (`label/*`, `mark/*`, `format/*`) |
| `\mjgetlocale{key}` | Read a stored localisation value (`label/*`, `mark/*`, `format/*`) |
| `\mjsettablenames{k=v,...}` | Compatibility wrapper for top-view panel labels |
| `\mjstick`, `\mjsticks`, `\mjwind`, `\mjcircnum`, `\mjminus` | Score sticks, round-wind plates, circles, minus |
| `\mjdie[height]{face}`, `\mjdice[height]{faces}` | Die face (1–6) / comma-separated dice side by side |

Common configuration keys (also package options): `inline-height` (`3ex`),
`inline-align` (`auto` or `math`), `inline-drop` (`0.1em`), `inline-raise`
(`0pt`), `display-height` (`5ex`), `inter-tile-skip` (`0pt`), `stack-gap`
(`0pt`), `tile-bg` (`false`), `tile-set` (`jp`), `stick-style` (`center` or
`ends`), `veil-pdf`, `veil-face-pdf`, `back-color` (`none`), and `back-bg`
(`none`). In `auto` mode the tile bottom sits `inline-drop` below the
baseline; `math` keeps the legacy centred alignment and ignores `inline-drop`.
Relative units such as `em` and `ex` follow the current font. The full command
reference, top-view key list, and formal grammar are in `mahjongkit.pdf` (see
[Documentation](#documentation)).

## Compared with other packages

[`mahjonggame`](https://ctan.org/pkg/mahjonggame) is the closest full-table
package; [`mahjong`](https://ctan.org/pkg/mahjong) and
[`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) are the notation-level
options. `mahjongkit` is designed for the overlap: one MPSZ notation and one
asset set from inline prose to a finished table, with no TikZ or `ctex`.

| Feature | **mahjongkit** | [`mahjonggame`](https://ctan.org/pkg/mahjonggame) | [`mahjong`](https://ctan.org/pkg/mahjong) / [`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) |
| --- | --- | --- | --- |
| Inline notation | Extended MPSZ | Own notation | MPSZ |
| Full-table diagram | `mjtable` environment | Yes | — |
| Game-record table | `mjrecord` environment | — | — |
| Standalone river | `\mjriver` | — | `\mahjongriver` (`mahjong-tiles`) |
| Per-tile `<...>` veil | Yes | Per-tile overlay | — |
| Table-drawing dependencies | Standard LaTeX `picture` and graphics | TikZ, `ctex` | PDF assets / `stackengine` |

## Requirements

Supported engines: pdfLaTeX, XeLaTeX, LuaLaTeX, or `latex` in DVI mode. Minimum
LaTeX kernel: 2022-06-01 (`\NeedsTeXFormat{LaTeX2e}[2022-06-01]`). Required
packages: `expl3`, `xparse`, `array`, `amssymb`, `graphicx`, `stackengine`,
and `xcolor`.

In pdfTeX DVI mode, the package automatically passes `dvipdfmx` to `graphicx`
and `xcolor` only when it is loaded before those packages. For other DVI
engines, or if `graphicx` or `xcolor` is loaded before mahjongkit, put these
lines before loading either package:

```latex
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
```

Loading `graphicx` or `xcolor` before these options has the same failure.

## Documentation

`mahjongkit.pdf` is the authoritative English manual and ships with the
package; `texdoc mahjongkit` opens it. The Simplified Chinese translation is
`mahjongkit-zh.pdf`, with source `mahjongkit-zh.tex`; the Japanese translation
is `mahjongkit-ja.pdf`, with source `mahjongkit-ja.tex`. The Chinese and
Japanese localisation guides, `mahjongkit-i18n-zh.pdf` and
`mahjongkit-i18n-ja.pdf` (with `.tex` sources), explain the localisation API
(`\mjsetlocale`, `\mjgetlocale`, `\mjgetcontext`, labels, and format templates)
and typeset complete worked examples of localised tables and game records.

## Contributing and feedback

Bug reports, feature requests, and documentation corrections are welcome via
the project and maintainer contact details on the CTAN package page,
<https://ctan.org/pkg/mahjongkit>. When reporting a problem, include the engine
and TeX Live version, the package version (1.1.2), and a minimal example. The
package is maintained by Muka Ngae.

## Licence and attribution

mahjongkit is distributed under the LaTeX Project Public License 1.3 or later;
the full LPPL 1.3c text is in [LICENSE](LICENSE). Copyright (C) 2025–2027 Muka
Ngae. This work has the LPPL maintenance status `maintained`; the current
maintainer is Muka Ngae.

The Japanese tile sheet `mahjongkit-tiles-jp.pdf` (including its red pages) is
adapted from [**GL-MahjongTile**](https://github.com/Gutenberg-Labo/DingbatFonts)
by Gutenberg Labo and is distributed under GL-MahjongTile’s upstream terms:
unlimited permission to use, copy, and distribute it, with or without
modification, commercially or non-commercially, equivalent to the M+ font
licence. The Chinese tile sheet `mahjongkit-tiles-cn.pdf` (including its red
pages) is adapted from the
[**I.Mahjong**](https://github.com/SyaoranHinata/I.Mahjong) font family by
內木一郎 (SyaoranHinata), based on GL-MahjongTile, and is distributed under the
M+ font licence. Both tile sheets are **not** part of the LPPL-licensed work.
See [THIRD-PARTY.md](THIRD-PARTY.md) for full attribution and upstream licence
terms.

The tile background, the other symbol PDFs, the veils, the recoloured back
bodies, the question-mark face, the banner and example images, their editable
SVG sources (`mahjongkit-banner.svg` and `mahjongkit-social-preview.svg`), and
`mahjongkit-social-preview.png` are original package/documentation artwork
under LPPL 1.3 or later. The banner uses
[**TeX Gyre Schola**](https://www.gust.org.pl/projects/e-foundry/tex-gyre/schola)
for the wordmark (GUST Font License, an instance of LPPL 1.3c or later) and
[**QIJI (齊伋體)**](https://github.com/LingDong-/qiji-font) by Lingdong Huang
for the 麻雀 watermark (SIL Open Font License 1.1); see
[THIRD-PARTY.md](THIRD-PARTY.md) for their copyright notices and full licence
terms. The editable SVG sources stay in the repository and are not included
in any distribution bundle; the social preview PNG is included in the source
distribution only. The sources and scripts under `tests/`, `tools/`, and
`showcase/` (including `showcase/classical/assets/seal-riichi.pdf` and
`_seal-riichi.tex`) are also LPPL 1.3 or later except for referenced
third-party assets; they are included in the source distribution but not in
the CTAN or TDS bundles. See [THIRD-PARTY.md](THIRD-PARTY.md) for attribution
and [LICENSE](LICENSE) for the full LPPL text.
