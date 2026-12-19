# mahjongkit -- Mahjong Tile Typesetting in LaTeX
# Targets: sty, pdf, pdf-zh, pdf-full, all, tds, dist, release, check-version, test, check-visual, panel-center, clean
#
# Generated files (mahjongkit.sty, mahjongkit.cmds, mahjongkit.pdf) are NOT tracked in git.
# They are rebuilt here and shipped only inside the release bundles.

SHELL = /bin/sh

STY     = mahjongkit.sty
PDF     = mahjongkit.pdf
ZH_DOC  = mahjongkit-zh.tex
ZH_PDF  = mahjongkit-zh.pdf
PDFFULL = mahjongkit-implementation.pdf
CMDS    = mahjongkit.cmds
DTX     = mahjongkit.dtx
INS     = mahjongkit.ins
TDS     = mahjongkit.tds.zip
DIST    = mahjongkit.zip
DOCDIR  = doc/latex/mahjongkit
TEXDIR  = tex/latex/mahjongkit
SRCDIR  = source/latex/mahjongkit

TILE_JP = mahjongkit-tiles-jp.pdf
TILE_CN = mahjongkit-tiles-cn.pdf
BG      = mahjongkit-bg.pdf
SYMBOLS = $(BG) mahjongkit-symbols.pdf mahjongkit-sticks.pdf mahjongkit-wind-markers.pdf \
          mahjongkit-veil.pdf mahjongkit-veil-face.pdf mahjongkit-back.pdf
IMGS = mahjongkit-banner.png mahjongkit-gallery-tiles.png mahjongkit-gallery-notation.png \
       mahjongkit-gallery-tabletop.png mahjongkit-gallery-record.png \
       mahjongkit-gallery-symbols.png

# Package version and date, parsed from \ProvidesExplPackage in the .dtx
VERSION = $(shell sed -n 's/.*ProvidesExplPackage{mahjongkit}{[^}]*}{\([^}]*\)}.*/\1/p' $(DTX))
DATE    = $(shell sed -n 's/.*ProvidesExplPackage{mahjongkit}{\([^}]*\)}{[^}]*}.*/\1/p' $(DTX))

# Tag passed to `make release` (CI sets it from the git tag)
TAG ?=

# l3build is optional; the Makefile remains the test/visual harness.
L3BUILD ?= l3build

.PHONY: all sty pdf pdf-zh pdf-full tds dist release release-l3build check-version test test-engines check-install check-ctan check-visual panel-center tabletop-cjk symmetry symmetry-standalone golden-visual l3build-unpack l3build-doc l3build-ctan clean

all: sty pdf pdf-zh

sty: $(STY)

$(STY): $(DTX) $(INS)
	latex -interaction=nonstopmode -halt-on-error $(INS)

pdf: $(PDF)

# Simplified Chinese translation of the English manual.  The English manual
# above remains the primary/authoritative documentation.
pdf-zh: $(ZH_PDF)

$(ZH_PDF): $(ZH_DOC) $(STY) mahjongkitdoc.sty $(TILE_JP) $(TILE_CN) $(SYMBOLS)
	xelatex -interaction=nonstopmode -halt-on-error $(ZH_DOC)
	xelatex -interaction=nonstopmode -halt-on-error $(ZH_DOC)
	makeindex -o mahjongkit-zh-keys.ind mahjongkit-zh-keys.idx
	xelatex -interaction=nonstopmode -halt-on-error $(ZH_DOC)
	xelatex -interaction=nonstopmode -halt-on-error $(ZH_DOC)

# The manual embeds the tile, background and symbol PDFs in its examples, so
# it must be rebuilt when any of them (or the doc style) changes -- otherwise
# the shipped mahjongkit.pdf goes stale relative to the artwork.
$(PDF): $(DTX) $(STY) mahjongkitdoc.sty $(TILE_JP) $(TILE_CN) $(SYMBOLS)
	xelatex -interaction=nonstopmode -halt-on-error $(DTX)
	xelatex -interaction=nonstopmode -halt-on-error $(DTX)
	makeindex -o mahjongkit-keys.ind mahjongkit-keys.idx
	xelatex -interaction=nonstopmode -halt-on-error $(DTX)
	xelatex -interaction=nonstopmode -halt-on-error $(DTX)

# Annotated implementation for maintainers (not shipped as the manual).
pdf-full: $(PDFFULL)

$(PDFFULL): $(DTX) $(STY) mahjongkitdoc.sty $(TILE_JP) $(TILE_CN) $(SYMBOLS)
	xelatex -interaction=nonstopmode -halt-on-error -jobname=mahjongkit-implementation \
	  "\def\mjImplementation{}\input{$(DTX)}"
	xelatex -interaction=nonstopmode -halt-on-error -jobname=mahjongkit-implementation \
	  "\def\mjImplementation{}\input{$(DTX)}"
	makeindex -o mahjongkit-implementation-keys.ind mahjongkit-implementation-keys.idx
	xelatex -interaction=nonstopmode -halt-on-error -jobname=mahjongkit-implementation \
	  "\def\mjImplementation{}\input{$(DTX)}"
	xelatex -interaction=nonstopmode -halt-on-error -jobname=mahjongkit-implementation \
	  "\def\mjImplementation{}\input{$(DTX)}"

test: sty
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tokenizer.tex
	@grep -Eq 'Bad literal: ?QX' tests/tokenizer.log
	@test "$$(grep -c 'Bad literal' tests/tokenizer.log)" = "1"
	@! grep -Eq 'Bad literal: ?(WX|SX|Wh)' tests/tokenizer.log
	@echo "tokenizer regression test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tokenizer-order.tex
	@grep -qF 'ORD-WXQUAD=emit-W,emit-X,cs-quad,' tests/tokenizer-order.log
	@grep -qF 'ORD-SPQUAD=emit-S,emit-p,cs-quad,' tests/tokenizer-order.log
	@grep -qF 'ORD-SP5M=emit-S,emit-p,emit-5,emit-m,' tests/tokenizer-order.log
	@grep -qF 'ORD-SPQUAD5M=emit-S,emit-p,cs-quad,emit-5,emit-m,' tests/tokenizer-order.log
	@echo "tokenizer order test: PASS"
	@python3 tests/check-namespaces.py
	@echo "namespace contract test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/cq-edge.tex
	@diff -u tests/cq-edge-expected.txt tests/cq-edge-actual.txt
	@! grep -q 'Unknown character' tests/cq-edge.log
	@! grep -q 'Illegal parameter' tests/cq-edge.log
	@! grep -q 'Package mahjongkit Error' tests/cq-edge.log
	@echo "CQ edge test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/count.tex
	@grep -qF 'COUNT-ESWN=4' tests/count.log
	@grep -qF 'COUNT-1z2z3z4z=4' tests/count.log
	@grep -qF 'COUNT-Spr=1' tests/count.log
	@grep -qF 'COUNT-Wh=1' tests/count.log
	@grep -qF 'COUNT-Win=1' tests/count.log
	@grep -qF 'COUNT-Cq5p=4' tests/count.log
	@grep -qF 'COUNT-LEAK-QUOTE=1' tests/count.log
	@grep -qF 'COUNT-LEAK-DIGIT=1' tests/count.log
	@grep -qF 'COUNT-123m\mjesc {A}=3' tests/count.log
	@grep -qF 'COUNT-123m\mjesc {A}\mjesc {B}=3' tests/count.log
	@grep -qF 'COUNT-ECq5p=5' tests/count.log
	@grep -qF 'COUNT-XCq5p=5' tests/count.log
	@grep -qF 'COUNT-rECq5p=5' tests/count.log
	@grep -qF 'COUNT-ECqE=5' tests/count.log
	@echo "tile count test: PASS"
	@bash tests/golden.sh
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/aka.tex
	@! grep -q 'render/unknown-tile' tests/aka.log
	@! grep -q 'Bad literal' tests/aka.log
	@! grep -q 'Unknown character' tests/aka.log
	@! grep -q 'Package mahjongkit Error' tests/aka.log
	@test -e tests/aka.pdf
	@! pdftotext tests/aka.pdf - | grep -qE '(^|[^a-z])(r[1-9][mpsz]|r[ESWNRG]|rWh|gr[1-9][mpsz])'
	@echo "red tile coverage test: PASS"
	@bash tests/edge.sh
	@bash tests/pages.sh
	@python3 tests/pagemap.py
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tsumo.tex
	@! grep -q 'Package mahjongkit Error' tests/tsumo.log
	@test -e tests/tsumo.pdf
	@echo "tsumo example test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/scale.tex
	@! grep -q 'Package mahjongkit Error' tests/scale.log
	@test -e tests/scale.pdf
	@echo "scale example test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/sanma.tex
	@! grep -q 'Package mahjongkit Error' tests/sanma.log
	@! grep -q 'Package mahjongkit Warning' tests/sanma.log
	@test -e tests/sanma.pdf
	@echo "sanma example test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/sanma-empty.tex
	@grep -qF 'a seat resolved to the empty North' tests/sanma-empty.log
	@! grep -q 'Package mahjongkit Error' tests/sanma-empty.log
	@test -e tests/sanma-empty.pdf
	@! pdftotext tests/sanma-empty.pdf - | grep -qF 'GhostSeat'
	@echo "sanma empty-seat test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/riichi.tex
	@! grep -q 'Package mahjongkit Error' tests/riichi.log
	@test -e tests/riichi.pdf
	@echo "riichi example test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/guobiao.tex
	@! grep -q 'Package mahjongkit Error' tests/guobiao.log
	@test -e tests/guobiao.pdf
	@echo "MCR example test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/topview-keys.tex
	@grep -q 'MJTOPVIEW-KEYS-OK' tests/topview-keys.log
	@! grep -q 'is unknown and is being' tests/topview-keys.log
	@! grep -q 'does not have a key' tests/topview-keys.log
	@! grep -q 'Package mahjongkit Error' tests/topview-keys.log
	@test -e tests/topview-keys.pdf
	@echo "tabletop key test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/panel-layout.tex
	@grep -qF 'PANEL-DEFAULT-2ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-DEFAULT-6ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-DORAURA-2ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-DORAURA-6ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-CUSTOM-2ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-CUSTOM-6ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-SHRINK-2ex-OK' tests/panel-layout.log
	@grep -qF 'PANEL-LAYOUT-OK' tests/panel-layout.log
	@test "$$(grep -c 'PANEL-STACK-WITHIN-BAND' tests/panel-layout.log)" = "7"
	@! grep -q 'PANEL-STACK-OVER-BAND' tests/panel-layout.log
	@grep -qF 'PANEL-TEXT-SHRUNK' tests/panel-layout.log
	@! grep -q 'Package mahjongkit Error' tests/panel-layout.log
	@test -e tests/panel-layout.pdf
	@echo "panel layout test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/outer-band.tex
	@grep -qF 'OUTER-BAND-OK' tests/outer-band.log
	@! grep -q 'Package mahjongkit Error' tests/outer-band.log
	@test -e tests/outer-band.pdf
	@echo "outer band test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/river-rows.tex
	@grep -qF 'RIVER-GROUPS=3' tests/river-rows.log
	@grep -qF 'RIVER-TWO=2' tests/river-rows.log
	@grep -qF 'RIVER-EIGHTEEN=3' tests/river-rows.log
	@grep -qF 'RIVER-TWENTYFOUR=3' tests/river-rows.log
	@! grep -q 'Package mahjongkit Error' tests/river-rows.log
	@test -e tests/river-rows.pdf
	@echo "river row test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/river-catcode.tex
	@grep -qF 'RIVERCAT-ROWS=2' tests/river-catcode.log
	@! grep -q "Unknown character '|'" tests/river-catcode.log
	@! grep -q 'Package mahjongkit Error' tests/river-catcode.log
	@test -e tests/river-catcode.pdf
	@echo "river catcode test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/api.tex
	@grep -q 'MJAPI-OK' tests/api.log
	@grep -qF 'API-TAB-EAST=East' tests/api.log
	@grep -qF 'API-TAB-CONT=Cnt' tests/api.log
	@grep -qF 'API-TAB-BET=Bet2' tests/api.log
	@grep -qF 'API-REC-DEAL=Deal' tests/api.log
	@grep -qF 'API-REC-DRAW=Drawn' tests/api.log
	@grep -qF 'API-MARK-TENPAI=T!' tests/api.log
	@grep -qF 'API-MARK-V=V2' tests/api.log
	@grep -qF 'API-UNKNOWN-REC-DRAW=Drawn3' tests/api.log
	@grep -qF 'API-UNKNOWN-MARK-TENPAI=T3' tests/api.log
	@grep -qF 'API-UNKNOWN-TAB-BET=Bet3' tests/api.log
	@grep -qF 'API-UNKNOWN-BAD-REC=ABSENT' tests/api.log
	@grep -qF 'API-UNKNOWN-BAD-MARK=ABSENT' tests/api.log
	@grep -qF 'API-UNKNOWN-BAD-TAB=ABSENT' tests/api.log
	@grep -qF 'API-UNKNOWN-BAD-BARE=ABSENT' tests/api.log
	@grep -qF "Unknown localisation key 'bogus' for record names" tests/api.log
	@grep -qF "Unknown localisation key 'bogus' for record marks" tests/api.log
	@grep -qF "Unknown localisation key 'bogus' for table names" tests/api.log
	@grep -qF "Unknown localisation key 'barekey'" tests/api.log
	@! grep -q 'Package mahjongkit Error' tests/api.log
	@test -e tests/api.pdf
	@echo "public API test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-22.tex
	@grep -qF 'MOVES-22-OK' tests/moves-22.log
	@grep -qF 'MOVES-22-AUTO-OK' tests/moves-22.log
	@grep -qF 'moves: maxcols 15 is too small; using 22 columns' tests/moves-22.log
	@! grep -q 'Extra alignment tab' tests/moves-22.log
	@! grep -q 'Package mahjongkit Error' tests/moves-22.log
	@test -e tests/moves-22.pdf
	@echo "22-entry moves test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-four.tex
	@grep -qF 'MOVES-FOUR-OK' tests/moves-four.log
	@! grep -q 'moves: maxcols' tests/moves-four.log
	@! grep -q 'Extra alignment tab' tests/moves-four.log
	@! grep -q 'Package mahjongkit Error' tests/moves-four.log
	@test -e tests/moves-four.pdf
	@echo "four-player moves test: PASS"
	@bash tests/errors.sh
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/regression.tex
	@grep -qF 'REG-OK' tests/regression.log
	@! grep -q 'REG-.*=FAIL' tests/regression.log
	@! grep -q 'not found in the tile page map' tests/regression.log
	@! grep -Eq 'invalid-stick|invalid-wind|record/unknown-mark' tests/regression.log
	@! grep -q 'Package mahjongkit Error' tests/regression.log
	@test -e tests/regression.pdf
	@echo "regression test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/options.tex
	@grep -qF 'OPT-INLINE=OK' tests/options.log
	@grep -qF 'OPT-DISPLAY=OK' tests/options.log
	@grep -qF 'OPT-SKIP=OK' tests/options.log
	@grep -qF 'OPT-GAP=OK' tests/options.log
	@grep -qF 'OPT-SET=OK' tests/options.log
	@grep -qF 'OPT-OK' tests/options.log
	@grep -q 'mahjongkit-tiles-cn.pdf' tests/options.log
	@grep -q 'mahjongkit-bg.pdf' tests/options.log
	@grep -q 'mahjongkit-back.pdf, page 1' tests/options.log
	@! grep -q 'Package mahjongkit Error' tests/options.log
	@test -e tests/options.pdf
	@echo "package options test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tabletop-river-catcode.tex
	@grep -qF 'TABLETOP-RIVER-ROWS=2' tests/tabletop-river-catcode.log
	@! grep -q "Unknown character '|'" tests/tabletop-river-catcode.log
	@! grep -q 'Package mahjongkit Error' tests/tabletop-river-catcode.log
	@test -e tests/tabletop-river-catcode.pdf
	@echo "tabletop river catcode test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/record-marks.tex
	@! grep -q 'Package mahjongkit Error' tests/record-marks.log
	@pdftotext tests/record-marks.pdf - | grep -q 'ZZZ'
	@pdftotext tests/record-marks.pdf - | grep -q 'QQQ'
	@test -e tests/record-marks.pdf
	@echo "record mark customisation test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/splitting.tex
	@grep -qF 'SPLITTING-OK' tests/splitting.log
	@! grep -q 'Annotation was never closed' tests/splitting.log
	@! grep -q "Unknown character" tests/splitting.log
	@! grep -q 'Package mahjongkit Error' tests/splitting.log
	@test -e tests/splitting.pdf
	@echo "annotation separator splitting test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/rest.tex
	@! grep -q 'Package mahjongkit Error' tests/rest.log
	@test "$$(pdftotext tests/rest.pdf - | grep -o 'Rest' | wc -l)" = "2"
	@test "$$(pdftotext tests/rest.pdf - | grep -o '128' | wc -l)" = "2"
	@test -e tests/rest.pdf
	@echo "Rest count test: PASS"

# Cross-engine smoke test (pdfLaTeX, XeLaTeX, LuaLaTeX, latex DVI).
test-engines: sty
	bash tests/engines.sh

# Verify the packaged TDS tree installs and compiles in a clean TEXMFHOME.
check-install: tds
	bash tests/install-smoke.sh

# Centre-panel horizontal alignment (pixel check; poppler + Pillow + NumPy).
panel-center: sty
	python3 tests/check-panel-center.py

# CJK examples (require xeCJK + Noto CJK fonts).
tabletop-cjk: sty pdf-zh
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/topview.tex
	@! grep -q 'render/unknown-tile' tests/topview.log
	@! grep -q 'Package mahjongkit Error' tests/topview.log
	@test -e tests/topview.pdf
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/showcase.tex
	@! grep -q 'Package mahjongkit Error' tests/showcase.log
	@test -e tests/showcase.pdf
	@! grep -q 'Missing character' mahjongkit-zh.log
	@pdftotext mahjongkit-zh.pdf - | grep -qF '简体中文手册'
	@pdftotext mahjongkit-zh.pdf - | tr -d '\n ' | grep -qF '英文版为权威版本'
	@pdftotext mahjongkit-zh.pdf - | grep -qF '键索引'
	@test -e mahjongkit-zh.pdf
	@echo "CJK tabletop examples: PASS"
	@echo "Simplified Chinese manual: PASS"

# Rotational-symmetry regression (needs XeLaTeX, ImageMagick, poppler,
# Python+Pillow+NumPy, plus xeCJK and Noto CJK fonts for the cjk fixture).
symmetry: sty
	tests/check-symmetry.sh

# Standalone single-figure pixel comparison (600 dpi, 90-degree rotation).
symmetry-standalone: sty
	python3 tests/symmetry_standalone.py

# Parser/flush golden visual fixture (optional; needs poppler + ImageMagick).
golden-visual: sty
	bash tests/golden-visual.sh

# Release visual gate: rotational symmetry, golden pixel fixture, and
# centre-panel horizontal alignment.
check-visual: sty
	$(MAKE) symmetry
	$(MAKE) golden-visual
	$(MAKE) panel-center

tds: $(TDS)

$(TDS): $(STY) $(PDF) $(ZH_PDF) $(ZH_DOC) $(DTX) $(INS) README.md THIRD-PARTY.md LICENSE $(TILE_JP) $(TILE_CN) $(SYMBOLS) $(IMGS)
	rm -f $(TDS)
	rm -rf mahjongkit.tds
	mkdir -p mahjongkit.tds/$(TEXDIR) mahjongkit.tds/$(DOCDIR) mahjongkit.tds/$(SRCDIR)
	cp $(STY) $(TILE_JP) $(TILE_CN) $(SYMBOLS) mahjongkit.tds/$(TEXDIR)/
	cp $(PDF) $(ZH_PDF) $(ZH_DOC) README.md THIRD-PARTY.md LICENSE $(IMGS) mahjongkit.tds/$(DOCDIR)/
	cp $(DTX) $(INS) mahjongkitdoc.sty mahjongkit.tds/$(SRCDIR)/
	cd mahjongkit.tds && zip -q -r ../$(TDS) .
	rm -rf mahjongkit.tds

dist: $(DIST)

$(DIST): $(DTX) $(INS) $(PDF) $(ZH_PDF) $(ZH_DOC) $(TILE_JP) $(TILE_CN) $(SYMBOLS) README.md THIRD-PARTY.md LICENSE $(IMGS) $(TDS) Makefile build.lua
	rm -f $(DIST)
	rm -rf mahjongkit
	mkdir -p mahjongkit/tests/golden
	cp $(DTX) $(INS) $(PDF) $(ZH_PDF) $(ZH_DOC) $(TILE_JP) $(TILE_CN) README.md THIRD-PARTY.md LICENSE mahjongkitdoc.sty mahjongkit/
	cp Makefile build.lua mahjongkit/
	cp $(SYMBOLS) $(IMGS) mahjongkit/
	cp tests/*.tex tests/*.sh tests/*.py tests/golden-expected.txt tests/cq-edge-expected.txt mahjongkit/tests/
	cp tests/golden/visual.png mahjongkit/tests/golden/
	cp $(TDS) mahjongkit/
	zip -q -r $(DIST) mahjongkit
	rm -rf mahjongkit

check-version:
	@test -n "$(VERSION)" || { echo "ERROR: could not parse package version from $(DTX)"; exit 1; }
	@test -n "$(DATE)" || { echo "ERROR: could not parse package date from $(DTX)"; exit 1; }
	@grep -qF "{$(DATE)}{$(VERSION)}" mahjongkitdoc.sty || { echo "ERROR: mahjongkitdoc.sty version/date out of sync"; exit 1; }
	@grep -qF "$(VERSION)" README.md || { echo "ERROR: README.md version out of sync"; exit 1; }
	@grep -qF "$(DATE)" README.md || { echo "ERROR: README.md date out of sync"; exit 1; }
	@grep -qF "\\item[$(VERSION)]" $(DTX) || { echo "ERROR: Changes entry missing for $(VERSION)"; exit 1; }
	@if [ -n "$(TAG)" ]; then \
	  case "$(TAG)" in \
	    v$(VERSION)|$(VERSION)) echo "version OK: $(VERSION) ($(DATE))";; \
	    *) echo "ERROR: tag '$(TAG)' does not match package version '$(VERSION)'"; exit 1;; \
	  esac; \
	else \
	  echo "package version: $(VERSION) ($(DATE)) (no TAG given, skipping tag check)"; \
	fi

release: check-version
	$(MAKE) clean
	$(MAKE) all
	$(MAKE) test
	$(MAKE) test-engines
	$(MAKE) tabletop-cjk
	$(MAKE) check-visual
	$(MAKE) tds
	$(MAKE) check-install
	$(MAKE) dist
	@echo
	@echo "=== mahjongkit $(VERSION) release bundle ==="
	@ls -lh $(STY) $(PDF) $(ZH_PDF) $(TDS) $(DIST)

# Hybrid l3build path: l3build does DocStrip/doc/CTAN packaging; the
# Makefile remains the source of truth for the custom test/visual gates.
l3build-unpack:
	$(L3BUILD) unpack

l3build-doc:
	$(L3BUILD) doc

l3build-ctan: $(ZH_PDF)
	$(L3BUILD) ctan

# Validate the CTAN upload archive (layout, forbidden files, install compile).
check-ctan: l3build-ctan
	bash tests/check-ctan.sh

release-l3build: check-version
	$(MAKE) clean
	$(MAKE) all
	$(MAKE) test
	$(MAKE) test-engines
	$(MAKE) tabletop-cjk
	$(MAKE) check-visual
	$(MAKE) check-install
	$(L3BUILD) ctan
	@echo
	@echo "=== mahjongkit $(VERSION) l3build bundles ==="
	@ls -lh build/distrib/ctan/mahjongkit-ctan.zip build/distrib/tds/mahjongkit.tds.zip mahjongkit-ctan.zip

clean:
	rm -f $(STY) $(PDF) $(ZH_PDF) $(PDFFULL) $(CMDS) *.cmds *.aux *.glo *.gls *.hd *.idx *.ilg *.ind *.out *.toc *.log *.lpz mahjongkit.dvi mahjongkit.tds.zip mahjongkit.zip mahjongkit-ctan.zip
	rm -f tests/*.aux tests/*.log tests/*.pdf tests/*.dvi tests/*.xdv tests/golden-actual.txt tests/cq-edge-actual.txt
	rm -rf mahjongkit.tds mahjongkit tools/aka/__pycache__ symmetry-report symmetry-standalone build
