# mahjongkit — Mahjong Tile Typesetting in LaTeX

[![Licence: LPPL 1.3 or later](https://img.shields.io/badge/licence-LPPL%201.3%20or%20later-blue.svg)](https://www.latex-project.org/lppl/lppl-1-3/)
[![LaTeX3](https://img.shields.io/badge/LaTeX3-expl3-008080.svg)](https://www.latex-project.org/latex3/)
[![CTAN: mahjongkit](https://img.shields.io/badge/CTAN-mahjongkit-blue.svg)](https://ctan.org/pkg/mahjongkit)
![Version: 1.1.0](https://img.shields.io/badge/version-1.1.0-blue.svg)

**Version 1.1.0 — custom tile literals, tabletop dice and point-stick stacks, both-ends stick styles, river flower placement, four-row MCR rivers, multiples-of-six record turn markers, record `layout.row-stretch`, and clearer user documentation, 2026-12-29.**

[Quick start](#quick-start) · [Install](#install) · [Gallery](#gallery) · [What you get](#what-you-get) · [Commands](#commands) · [Documentation](#documentation) · [Licence](#licence-and-attribution)

![mahjongkit — mahjong tile typesetting for LaTeX: a melded hand with its LaTeX source, over a typeset example on fu calculation](mahjongkit-banner.png)

**mahjongkit** typesets Japanese and Chinese mahjong tiles in LaTeX3 from a compact
extended MPSZ notation. The same syntax drives inline tiles, a four-row
play-by-play record, standalone discard rivers, and complete four- or
three-player top-view tables.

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

The manual contains complete game-record and `mjtable` environment
examples, and the Chinese and Japanese localisation guides provide full i18n
recipes and showcases; the gallery below shows rendered samples.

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
                           mahjongkit-i18n-zh.tex, mahjongkit-i18n-ja.tex,
                           mahjongkit-i18n-zh.pdf, mahjongkit-i18n-ja.pdf,
                           README.md, THIRD-PARTY.md, LICENSE,
                           mahjongkit-banner.png,
                           mahjongkit-gallery-tiles.png, mahjongkit-gallery-notation.png,
                           mahjongkit-gallery-tabletop.png, mahjongkit-gallery-record.png,
                           mahjongkit-gallery-symbols.png
source/latex/mahjongkit/:  mahjongkit.dtx, mahjongkit.ins, mahjongkitdoc.sty
```

Run `mktexlsr` if necessary.

## Gallery

![Tile-face gallery: JP/CN suits and honours, red variants (red fives and a red honour example), flowers, and tile backs](mahjongkit-gallery-tiles.png)

Japanese and Chinese suits and honours, eight flowers (`Spr`–`Chr`, equivalently `1f`–`8f`), red variants (red fives and a red honour example), and tile backs.

![Notation reference: chi, pon/kan, stacked, annotation, veil, and concealed quad](mahjongkit-gallery-notation.png)

Notation: annotations, lying and stacked melds, the `<...>` veil, and explicit `Cq` concealed quads.

![Four-player riichi table with revealed hands, melds, rivers, dora, a lying riichi discard, deposit sticks, and remaining-tile count](mahjongkit-gallery-tabletop.png)

Top-view tables: a complete South 2 riichi table example, with revealed hands, chi/pon/kan melds, four dora indicators, a lying riichi discard, deposit sticks, and the Rest line. The manual also includes a complete three-player (sanma) example.

![Game record: initial hand, draws, discards, and final hand](mahjongkit-gallery-record.png)

Game records: the `mjrecord` environment builds a four-row play-by-play table for the initial hand, draws, discards, and final hand; the gallery image shows a Deal/Draw/Discard/Final excerpt with turn markers.

![Auxiliary symbols: Japanese point sticks 10k to 100, four Chinese sticks labelled heaven, earth, human and goose, and the orange East, South, West and North round-wind plates used as first-dealer markers](mahjongkit-gallery-symbols.png)

Auxiliary symbols: Japanese score sticks (`10k`, `5k`, `1k`, `500`, `100`), Chinese score sticks (`heaven`, `earth`, `human`, `goose`), and the orange round-wind plates (`\mjwind{E}`, `\mjwind{S}`, `\mjwind{W}`, `\mjwind{N}`), which are also used as the optional first-dealer marker in top-view tables (`first-dealer-marker=auto` or an explicit relative seat).

Centre-panel styling is covered in the manual’s “Centre-panel styles” subsection: `panel.background` and `panel.foreground` set the panel colours, `panel.rows` selects the visible rows (`round`, `honba`, `kyoutaku`, `dora-indicators`, `uradora-indicators`, `rest`, `text`, or `auto`), `panel.round-text` replaces the automatic round line in round context, and `\mjsetlocale{k=v,...}` sets localisation labels, marks, and `format/round` / `format/table/*` templates (`label/*`, `mark/*`, `format/*`). `\mjgetlocale{key}` reads a stored localisation value, and `\mjgetcontext{key}` reads round data inside `format/round`, `panel.round-text`, and `panel.text`, as well as counter data inside `format/table/*`; `\mjsettablenames` sets the top-view panel labels.

## What you get

- **One notation everywhere.** The same MPSZ notation drives prose, hands,
  records, rivers, and tables. Tiles, honours, flowers, red variants, tile
  backs, and face-up unknown tiles (`?`) work the same way everywhere.
  `<...>` draws a translucent grey veil; `(...)` controls inter-tile spacing
  (tiles are flush by default: `inter-tile-skip=0pt`); annotations sit above
  individual tiles; and `Cq` writes a concealed quad.
  Inline hands and records can use `//` to separate a hand from its melds;
  in top-view seats, write melds with the separate `melds` key.
- **Top-view tables.** The `mjtable` environment draws a four- or three-player table with grouped keys
  (`players`, `self-wind`, `first-dealer-marker`, `round`, `counters`,
  `dora-indicators`, `uradora-indicators`, `dice`, `stick-stack`, `rest`,
  `tiles`, `table`, `panel`), concealed hands, exposed melds (called, promoted, and concealed
  quads), discard rivers, dora and ura-dora indicators, deposit sticks, a
  remaining-tile count, and a central information panel. Relative seats are
  `self`, `next`, `opposite`, and `prev`; per-seat keys include `hand`,
  `melds`, `river`, `flowers`, `score`, `panel-label`, `outer-label`,
  `hand-state` (`hidden`/`revealed`), `hand-muted=true|false`,
  `hand-count`, and `riichi`. `tiles.face-background` defaults to `true` in
  a table (package default `tile-bg=false`); `tiles` takes `set`, `height`,
  `face-background`, and `back-color`/`back-image`; `table` takes
  `background`, `fit={width=...}` or `{scale=...}`,
  `outer-label-layout=natural|band`, and `flower-placement=river|hand`
  (`river` default);
  `panel` takes `background`,
  `foreground`, `rows`, `counter-display=numbers|sticks`, `text`, and
  `round-text`. `self-wind` uses lowercase full words (`east`, `south`,
  `west`, `north`) as canonical values and also accepts `E`/`S`/`W`/`N` and
  `1z`–`4z`; `first-dealer-marker` takes `auto`, `none`, or a relative seat.
  `rest={base=auto}` computes Rest from 136 (or 108 for `players=3`, or an
  explicit total) minus revealed seats’ concealed tiles (or `hand-count` for
  hidden hands; `hand-count=auto` derives 13 minus three per meld), melds,
  rivers, flowers, and the first five
  `dora-indicators`/`uradora-indicators` entries; padding backs and empty
  entries are not counted. Over-long indicator lists warn and extras are
  ignored, and the count is validated even when `panel.rows` hides the
  indicator rows. `panel.rows=auto` shows the round, honba and kyoutaku rows,
  the dora/uradora rows when indicators are given, and the rest row when
  `rest` is set; explicit lists are pure visibility controls. `panel.round-text`
  (with the `round` row) replaces the automatic round line, and `panel.text`
  (with the `text` row) supplies custom panel text.
- **Game records and rivers.** The `mjrecord` environment builds a
  four-row play-by-play table with `deal`, `draw`, `discard`, and
  `final` data keys, marks for chii, pon, kan, ron, tsumo, riichi, tenpai,
  and other common record marks, including optional flower-replacement
  counts (e.g. `f2@` in Draw; bare lowercase `f@` in Discard for flowers
  exposed from the standing hand), north extraction (lowercase `n@`,
  default `Nuki`), and discard-side `K@` for concealed/added kan;
  multiple mark prefixes may be chained on one entry, and optional per-column endnotes via the
  `notes` key (shown as centered `[n]` markers in the turn-marker row,
  replacing any turn number in the same column, and linked to the notes when
  `hyperref` is loaded). The note block is emitted automatically below the
  table and its heading and entries are left-aligned. Layout uses `tiles={height=...}` and
  `layout={columns=..., turn-markers={...}, row-stretch=...}` (`row-stretch`
  is a positive row-spacing factor, default `0.8`, applied only to the current
  record; invalid values warn with `record/row-stretch-invalid` and fall back
  to `0.8`); per-table `labels` and `marks`
  overrides are local, while the shared registries use `label/record/*` for
  row labels (including the notes heading colon, e.g. `Note:`) and `mark/record/*` for all marks.
  Data short codes map to semantic mark keys (`C`→`chii`, `t1`→`one-shanten`,
  `V`→`tsumogiri`, `_`→`blank`, `f`→`flower`, `n`→`nuki`,
  and likewise for the other codes).
  `\mjriver` sets a standalone discard river outside a table.
- **Red tiles and tile backs.** Every suited and honour tile has a red
  variant, and red fives can be written with the standard shorthand `0m`,
  `0p`, `0s`. The tile back `X` can be recoloured or replaced with a custom
  body.
- **Tile sets, page maps, and configuration.** Japanese and Chinese tile sets
  are built in; custom tile sets can be registered from multi-page PDFs with
  optional page maps and aspect ratios. Users can also add custom tiles:
  `c[joker]` is a custom literal mapped to an existing tile with
  `\mjdeftile{joker}{alias=r5m}`, to a page in the active set with
  `page=17`, or through a tile set's `page-map` (`c[joker]=17`). Custom tiles
  work in hands, rivers, records, tables, veils, stacks, annotations, and
  concealed quads (`Cqc[joker]`). Tile height, inline alignment,
  spacing, background, tile set, and back style are configurable with
  `\mjsetup` or package options.
- **Extra symbols.** Score sticks (`\mjstick`, `\mjsticks`; `stick-style=center`
  for the default centred dots or `stick-style=ends` for dots at both ends,
  for both Japanese and Chinese denominations), round-wind plates
  (`\mjwind`, also used as the optional first-dealer marker), dice
  (`\mjdie`, `\mjdice`, with Japanese red-1 and Chinese red-1/4 pip
  conventions following `tile-set`), numbered circles (`\mjcircnum`), and a
  score-minus marker (`\mjminus`) are included. In a top-view table,
  `dice={...}` places the dice at the current dealer’s right, continuing
  inward from a first-dealer wind plate when the two share a corner;
  point sticks stack above them by default (1000-point riichi sticks default
  to `kyoutaku` minus `riichi=true` seats, 100-point honba sticks to
  `honba`), and `stick-stack=none` or
  `stick-stack={riichi-sticks=..., honba-sticks=...}` disables or overrides
  the stack. Dice and point-stick stacks rotate with the dealer's seat using
  the same orientation as the seat labels. Tabletop point sticks (including
  river riichi sticks) are about 2.5 tile lengths long; the central panel
  uses shortened stick icons, slightly enlarged for legibility.
  `panel.rows` lists `honba` and `kyoutaku` separately, so either or both
  central-panel counter displays can be hidden.

## Commands

| Command | Purpose |
| --- | --- |
| `\mjtiles[height]{mpsz}` / `\mjhand[height]{mpsz}` | Inline tiles / centred display; defaults `3ex` and `5ex` |
| `\mjesc{tex}` | Raw TeX inside MPSZ |
| `\mjsetup{key=value,...}` | Runtime configuration and package options |
| `\mjget{key}` | Expandable readback for `inline-height`, `inline-align`, `inline-drop`, `inline-raise`, `display-height`, `inter-tile-skip`, `stack-gap`, `tile-set`, or `stick-style` |
| `\mjdeftileset{name}{opts}` | Register a custom PDF tile set (`tile-pdf`, `bg-pdf`, `aspect-ratio`, `page-map`; custom names in `page-map` are used as `c[name]`) |
| `\mjdeftile{name}{opts}` | Map a custom tile `c[name]` to an alias (`alias=...`) or a page (`page=...`, optional `tile-set=...`) |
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

Configuration keys (also package options): `inline-height` (`3ex`),
`inline-align` (`math` keeps the legacy centred `align=c`-style baseline;
`auto` places the tile bottom `inline-drop` below the current baseline
from font metrics), `inline-drop` (`0.1em`,
target depth of the tile bottom below the baseline in `auto` mode; `0pt`
puts the bottom on the baseline, a negative value raises it above, and it
is ignored in `math` mode), `inline-raise` (`0pt`, manual upward baseline
shift for `\mjtiles`; the sole shift in `math` mode and an additive
fine-tune in `auto` mode), `display-height` (`5ex`), `inter-tile-skip`
(default `0pt`), `stack-gap` (default `0pt`), `tile-bg` (`false`; tabletop key
`tiles.face-background` defaults to `true`), `tile-set` (`jp`), `stick-style`
(`center`; `center` or `ends`), `veil-pdf`
(`mahjongkit-tile-bodies.pdf`), `veil-face-pdf` (`mahjongkit-face-overlays.pdf`),
`back-color` (`none`; `default` is a synonym; red, green, blue, yellow,
purple, orange, black, white), and `back-bg` (`none`).
`inline-height`, `inline-drop`, and `inline-raise` are evaluated at use
time, so relative units such as `em` and `ex` follow the current font size
and family. For CJK text, use `\mjsetup{inline-align=auto}`; the manual and
localisation examples use `\mjsetup{inline-height=3ex, inline-align=auto}`
to match the illustrated tile scale, while
`\mjsetup{inline-height=0.95em, inline-align=auto}` gives a more compact
inline height (the default `inline-drop=0.1em` needs no manual tuning).

The full command reference, top-view key list, and formal grammar are in
`mahjongkit.pdf` (see [Documentation](#documentation)).

## Compared with other packages

[`mahjonggame`](https://ctan.org/pkg/mahjonggame) is the closest full-table
package; [`mahjong`](https://ctan.org/pkg/mahjong) and
[`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) are the notation-level
options. `mahjongkit` is designed for the overlap: one MPSZ notation and one asset
set from inline prose to a finished table, with no TikZ or `ctex`.

| Feature | **mahjongkit** | [`mahjonggame`](https://ctan.org/pkg/mahjonggame) | [`mahjong`](https://ctan.org/pkg/mahjong) / [`mahjong-tiles`](https://ctan.org/pkg/mahjong-tiles) |
| --- | --- | --- | --- |
| Inline notation | Extended MPSZ | Own notation | MPSZ |
| Full-table diagram | `mjtable` environment | Yes | — |
| Game-record table | `mjrecord` environment | — | — |
| Standalone river | `\mjriver` | — | `\mahjongriver` (`mahjong-tiles`) |
| Per-tile `<...>` veil | Yes | Per-tile overlay | — |
| Table-drawing dependencies | Standard LaTeX `picture` and graphics | TikZ, `ctex` | PDF assets / `stackengine` |

The manual’s introduction compares the packages; its notation section includes
the formal grammar.

## Requirements

Supported engines: pdfLaTeX, XeLaTeX, LuaLaTeX, or `latex` in DVI mode. Minimum LaTeX kernel: 2022-06-01 (`\NeedsTeXFormat{LaTeX2e}[2022-06-01]`). Required packages: `expl3`, `xparse`, `array`, `amssymb`, `graphicx`, `stackengine`, and `xcolor`.

In pdfTeX DVI mode, the package automatically passes `dvipdfmx` to `graphicx` and `xcolor` only when it is loaded before those packages. For other DVI engines, or if `graphicx` or `xcolor` is loaded before mahjongkit, put these lines before loading either package — e.g. at the very top of the preamble, before mahjongkit and before any package that loads `graphicx` or `xcolor`:

```latex
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
```

Loading `graphicx` or `xcolor` before these options has the same failure.

## Documentation

`mahjongkit.pdf` is the authoritative English manual and ships with the package; `texdoc mahjongkit` opens it. The Simplified Chinese translation is `mahjongkit-zh.pdf`, with source `mahjongkit-zh.tex`. The Chinese and Japanese localisation guides are full showcase-style guides: `mahjongkit-i18n-zh.pdf` / `mahjongkit-i18n-zh.tex` and `mahjongkit-i18n-ja.pdf` / `mahjongkit-i18n-ja.tex`. They explain the localisation API (`\mjsetlocale`, `\mjgetlocale`, `\mjgetcontext`, labels, and format templates) and typeset complete worked examples of localised tables and game records rather than short summaries.

## Contributing and feedback

Bug reports, feature requests, and documentation corrections are welcome via the project and maintainer contact details on the CTAN package page, <https://ctan.org/pkg/mahjongkit>. When reporting a problem, include the engine and TeX Live version, the package version (1.1.0), and a minimal example. The package is maintained by Muka Ngae.

## Licence and attribution

mahjongkit is distributed under the LaTeX Project Public License 1.3 or later; the full LPPL 1.3c text is in [LICENSE](LICENSE). Copyright (C) 2025–2026 Muka Ngae. This work has the LPPL maintenance status `maintained`; the current maintainer is Muka Ngae.

The Japanese tile sheet `mahjongkit-tiles-jp.pdf` (including its red pages) is adapted from [**GL-MahjongTile**](https://github.com/Gutenberg-Labo/DingbatFonts) by Gutenberg Labo and is distributed under GL-MahjongTile’s upstream terms: unlimited permission to use, copy, and distribute it, with or without modification, commercially or non-commercially, equivalent to the M+ font licence. The Chinese tile sheet `mahjongkit-tiles-cn.pdf` (including its red pages) is adapted from the [**I.Mahjong**](https://github.com/SyaoranHinata/I.Mahjong) font family by 內木一郎 (SyaoranHinata), based on GL-MahjongTile, and is distributed under the M+ font licence. Both tile sheets are **not** part of the LPPL-licensed work. See [THIRD-PARTY.md](THIRD-PARTY.md) for full attribution and upstream licence terms.

The tile background, the other symbol PDFs, the veils, the recoloured back bodies, the question-mark face, the banner and gallery images, and `mahjongkit-social-preview.png` are original package/documentation artwork under LPPL 1.3 or later. The sources and scripts under `tests/`, `tools/`, and `showcase/` (including `showcase/classical/assets/seal-riichi.pdf` and `_seal-riichi.tex`) are also LPPL 1.3 or later except for referenced third-party assets; they are included in the source distribution but not in the CTAN or TDS bundles. See [THIRD-PARTY.md](THIRD-PARTY.md) for attribution and [LICENSE](LICENSE) for the full LPPL text.
