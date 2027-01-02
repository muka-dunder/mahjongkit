# Test suite

This directory holds the `mahjongkit` test suite. It is included in the
source distribution (`mahjongkit.zip`) but not in the CTAN upload or the TDS
bundle. Run the targets from the repository root; they are defined in the
`Makefile`.

## Layout and conventions

- `tests/*.tex` are small standalone fixtures compiled with XeLaTeX (or by a
  shell/Python driver). `tests/tabletop-probes.tex` is a shared `expl3` probe
  fixture loaded by the tabletop tests. Newer fixtures include
  `tests/record-flower-nuki.tex` (flower/north record marks),
  `tests/moves-markers.tex` (turn-marker defaults), `tests/tabletop-flowers.tex`
  (river flower placement), `tests/panel-counters.tex`, and `tests/rest.tex`.
- Shell and Python drivers are `*.sh` and `*.py`, including `golden.sh`,
  `edge.sh`, `pages.sh`, `errors.sh`, `engines.sh`, `pagemap.py`,
  `tabletop-comprehensive.sh`, `tabletop-cjk.sh`, `check-symmetry.sh`,
  `golden-visual.sh`, `install-smoke.sh`, `check-namespaces.py`,
  `check-panel-center.py`, `symmetry_diff.py`, `symmetry_standalone.py`,
  `check-ctan-hygiene.py`, and the CTAN driver `check-ctan.sh`.
- Golden files are `tests/golden-expected.txt`, `tests/cq-edge-expected.txt`,
  and `tests/golden/visual.png`. `golden-actual.txt` and
  `tests/cq-edge-actual.txt` are generated during runs and compared against
  the expected files.
- Generated outputs (`tests/*.pdf`, `*.aux`, `*.log`, `*.dvi`, `*.xdv`,
  `*-actual.txt`, and `tests/tabletop-results/`) are gitignored. `make clean`
  removes the per-fixture outputs (`tests/*.pdf`, logs, auxiliaries,
  `*-actual.txt`) and the `tests/tabletop-results/` report directory.

## Fixture groups

- Core parser, rendering, and API fixtures: tokenizer and order
  (`tokenizer*.tex`), tile counting and page checks (`count.tex`, `pages.sh`,
  `pagemap.py`, `question.tex`, `joker.tex`), Unicode Mahjong Tiles literals
  (`unicode.tex`, `unicode.sh`), red tiles (`aka.tex`), diagnostics
  (`edge.sh`, `errors.sh`, `regression.tex`), options and public API
  (`api.tex`, `options.tex`, `splitting.tex`, `record-marks.tex`), and
  examples (`riichi.tex`, `guobiao.tex`, `sanma*.tex`, `moves-22.tex`,
  `moves-four.tex`, `tsumo.tex`, `scale.tex`).
- `tests/presets.tex`, `tests/presets-option-mcr.tex`,
  `tests/presets-option-order.tex`, and `tests/presets.sh` cover the
  `riichi`/`mcr` presets, readback, explicit override order independence,
  preset-aware rest/panel/counter/river defaults, and legacy `preset=none`.
- `tests/analysis.tex` and `tests/analysis.sh` cover tile classifiers
  (`\mjsuitof`, `\mjrankof`, `\mjtypeof`) and custom-tile metadata.
- `tests/tilelist.tex` and `tests/tilelist.sh` cover plain and marked tile
  extraction (`\mjtilelist`, `\mjmarkedtilelist`), including annotations,
  veils, stacking, concealed quads, and comma-safe list items.
- `tests/declare.tex` and `tests/declare.sh` cover per-seat top-view
  declaration badges, including blank values and geometry invariance.
- `tests/mcr-melds.tex` and `tests/mcr-melds.sh` cover
  `table.meld-placement=auto|hand|front|left`, preset-aware defaults,
  explicit overrides in either key order, the left-before-hand meld order,
  content-independent geometry, and clearance of a full 24-tile river from
  stacked front-row melds.
- `tests/moves-notes.tex` covers the `mjrecord` environment `notes` key:
  centered turn-marker-row markers, automatic note-block output,
  hyperref links, the left-aligned endnote block,
  width/height invariance, invalid/leading-zero/oversized notes keys,
  `layout.columns` widening, `layout.row-stretch` scaling/restoration and
  invalid-value fallback, global/local label and mark overrides, and
  paragraph flow.
- `tests/tabletop-*` fixtures and drivers cover top-view tables:
  `topview-keys.tex`, `tabletop-api.tex`, `panel-layout.tex`,
  `outer-band.tex`, `river-rows.tex`, `river-catcode.tex`,
  `tabletop-river-catcode.tex`, the comprehensive
  `tabletop-comprehensive.tex` (using `tabletop-probes.tex`),
  `tabletop-warnings.tex`, `tabletop-legacy.tex` and
  `tabletop-legacy-off.tex` (removed legacy key and `deprecation-warnings`
  rejection fixtures), and the CJK fixture `tabletop-i18n.tex` with
  `tabletop-comprehensive.sh` and `tabletop-cjk.sh`.
- CJK fixtures (`topview.tex`, `showcase.tex`, `locale-cjk.tex`,
  `tabletop-i18n.tex`, `symmetry-cjk.tex`) require xeCJK and Noto CJK fonts.
- Visual fixtures: `symmetry-square.tex`, `symmetry-rect.tex`,
  `symmetry-cjk.tex`, `golden-visual.tex`, and `panel-center.tex`.

## Targets and prerequisites

- `make test` runs the core XeLaTeX suite using ASCII fixtures (no CJK fonts
  or cross-engine matrix) and invokes `make test-tabletop` at the end.
- `make test-tabletop` runs `tabletop-comprehensive.sh` for comprehensive
  grouped-key, boundary, warning, removed-legacy-key rejection, and error
  diagnostic coverage; artifacts and `report.txt` are written to
  `tests/tabletop-results/` and removed by `make clean`.
- `make test-engines` runs the `engines.sh` smoke test under pdfLaTeX,
  XeLaTeX, LuaLaTeX, and `latex` in DVI mode.
- `make tabletop-cjk` compiles the CJK tabletop fixtures and checks the
  Chinese/Japanese localisation guides (needs xeCJK and Noto CJK fonts, and
  builds `mahjongkit-zh.pdf` first).
- `make check-visual` runs the release visual gates: `symmetry`
  (`check-symmetry.sh`), `golden-visual` (`golden-visual.sh`), and
  `panel-center` (`check-panel-center.py`). The optional
  `make symmetry-standalone` target runs `symmetry_standalone.py`.
- `make check-ctan` builds the CTAN archive with l3build and runs
  `check-ctan.sh`, which validates the flat `mahjongkit/` layout, required
  files, archive hygiene/freshness, relative PDF link targets, and a smoke
  compile under all engines.
- `make check-install` builds the TDS bundle and runs `install-smoke.sh` in a
  temporary TEXMFHOME, checking that every required file resolves from the
  unpacked TDS, relative PDF link targets resolve beside the TDS docs, and
  the smoke document compiles under all engines.

The core suite needs XeLaTeX, `pdftotext` (poppler), and Python 3. The CJK
targets need xeCJK and Noto CJK fonts. The visual gates need poppler,
ImageMagick, Python with Pillow and NumPy, plus XeLaTeX, xeCJK, and Noto CJK
fonts for the CJK symmetry fixture. `make check-ctan` additionally needs
l3build; `make check-install` needs the usual kpathsea/zip tools (not l3build).
