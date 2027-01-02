# mahjongkit -- Mahjong Typesetting for LaTeX
#
# Targets: all, sty, pdf, pdf-zh, pdf-ja, pdf-full, i18n-pdf, showcase, test,
# test-tabletop, test-engines, check-install, check-ctan, check-visual,
# panel-center, tabletop-cjk, symmetry, symmetry-standalone, golden-visual,
# l3build-unpack, l3build-doc, l3build-ctan, tds, dist, release,
# release-l3build, check-version, clean
#
# Generated files (mahjongkit.sty, mahjongkit.cmds, mahjongkit.pdf) are NOT
# tracked in git. They are rebuilt here and shipped only inside the release
# bundles.

SHELL = /bin/sh

# Package source and generated files
DTX     = mahjongkit.dtx
INS     = mahjongkit.ins
STY     = mahjongkit.sty
PDF     = mahjongkit.pdf
ZH_DOC  = mahjongkit-zh.tex
ZH_PDF  = mahjongkit-zh.pdf
JA_DOC  = mahjongkit-ja.tex
JA_PDF  = mahjongkit-ja.pdf
PDFFULL = mahjongkit-implementation.pdf
CMDS    = mahjongkit.cmds

# Archives / TDS layout
TDS     = mahjongkit.tds.zip
DIST    = mahjongkit.zip
DOCDIR  = doc/latex/mahjongkit
TEXDIR  = tex/latex/mahjongkit
SRCDIR  = source/latex/mahjongkit

# Runtime assets (installed flat in tex/latex/mahjongkit and shipped in CTAN/TDS)
TILE_JP = mahjongkit-tiles-jp.pdf
TILE_CN = mahjongkit-tiles-cn.pdf
BG      = mahjongkit-tile-bodies.pdf
SYMBOLS = $(BG) mahjongkit-face-overlays.pdf mahjongkit-sticks.pdf \
          mahjongkit-auxiliary-symbols.pdf
RUNTIME_PDFS = $(TILE_JP) $(TILE_CN) $(SYMBOLS)

# Documentation images (banner + README example renders)
DOC_IMAGES = mahjongkit-banner.png \
             mahjongkit-gallery-notation-annotation.png \
             mahjongkit-gallery-notation-custom-stack.png \
             mahjongkit-gallery-notation-hand.png \
             mahjongkit-gallery-notation-inline.png \
             mahjongkit-gallery-notation-quad.png \
             mahjongkit-gallery-notation-stacked.png \
             mahjongkit-gallery-notation-veil.png \
             mahjongkit-gallery-record.png \
             mahjongkit-gallery-river.png \
             mahjongkit-gallery-symbols-circles.png \
             mahjongkit-gallery-symbols-cn-sticks.png \
             mahjongkit-gallery-symbols-dice.png \
             mahjongkit-gallery-symbols-jp-sticks.png \
             mahjongkit-gallery-symbols-winds.png \
             mahjongkit-gallery-tabletop-3p.png \
             mahjongkit-gallery-tabletop-4p.png \
             mahjongkit-gallery-tiles-back.png \
             mahjongkit-gallery-tiles-cn-honours.png \
             mahjongkit-gallery-tiles-cn-suits.png \
             mahjongkit-gallery-tiles-flowers.png \
             mahjongkit-gallery-tiles-jp-honours.png \
             mahjongkit-gallery-tiles-jp-suits.png \
             mahjongkit-gallery-tiles-red.png

# Localisation guides (sources and built PDFs)
I18N_TEXS = mahjongkit-i18n-zh.tex mahjongkit-i18n-ja.tex
I18N_PDFS = mahjongkit-i18n-zh.pdf mahjongkit-i18n-ja.pdf
I18N_DOCS = $(I18N_TEXS) $(I18N_PDFS)

# Shared manual metadata and source files (CTAN/TDS)
DOC_FILES = README.md README-zh.md README-ja.md THIRD-PARTY.md LICENSE
SOURCE_FILES = $(DTX) $(INS) mahjongkitdoc.sty

# Source distribution extras (never in CTAN/TDS)
# Public snapshots omit the showcase/tools trees; wildcard keeps this list
# empty there.
SHOWCASE_FILES = $(wildcard showcase/build.sh showcase/README.md \
                 showcase/classical/ja-wabon.tex showcase/classical/riichi-mahjong.tex \
                 showcase/classical/seiran-guji.tex \
                 showcase/classical/assets/_seal-riichi.tex \
                 showcase/classical/assets/seal-riichi.pdf)
SOCIAL_PREVIEW = mahjongkit-social-preview.png

# Package version and date, parsed from \ProvidesExplPackage in the .dtx
VERSION = $(shell sed -n 's/.*ProvidesExplPackage{mahjongkit}{[^}]*}{\([^}]*\)}.*/\1/p' $(DTX))
DATE    = $(shell sed -n 's/.*ProvidesExplPackage{mahjongkit}{\([^}]*\)}{[^}]*}.*/\1/p' $(DTX))

# Tag passed to `make release` (CI sets it from the git tag)
TAG ?=

# l3build is optional; the Makefile remains the test/visual harness.
L3BUILD ?= l3build

.PHONY: all sty pdf pdf-zh pdf-ja pdf-full i18n-pdf showcase tds dist release release-l3build check-version test test-tabletop test-engines check-install check-ctan check-visual panel-center tabletop-cjk symmetry symmetry-standalone golden-visual l3build-unpack l3build-doc l3build-ctan clean

all: sty pdf pdf-zh pdf-ja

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

# Japanese translation of the English manual.  The English manual above remains
# the primary/authoritative documentation.
pdf-ja: $(JA_PDF)

$(JA_PDF): $(JA_DOC) $(STY) mahjongkitdoc.sty $(TILE_JP) $(TILE_CN) $(SYMBOLS)
	xelatex -interaction=nonstopmode -halt-on-error $(JA_DOC)
	xelatex -interaction=nonstopmode -halt-on-error $(JA_DOC)
	makeindex -o mahjongkit-ja-keys.ind mahjongkit-ja-keys.idx
	xelatex -interaction=nonstopmode -halt-on-error $(JA_DOC)
	xelatex -interaction=nonstopmode -halt-on-error $(JA_DOC)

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

# Rebuild the shipped Chinese/Japanese guide PDFs from their TeX sources.
# Needs XeLaTeX, xeCJK and the Noto CJK SC/JP fonts.
i18n-pdf: $(I18N_PDFS)
$(I18N_PDFS): %.pdf: %.tex $(STY) mahjongkitdoc.sty $(RUNTIME_PDFS)
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error $<
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error $<

# Classical showcase documents under showcase/ (included in the source
# distribution, not in CTAN/TDS bundles or CI; needs LuaTeX-CN fonts).
# Outputs go to showcase/build/.
showcase: sty
	bash showcase/build.sh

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
	@grep -qF 'COUNT-?=1' tests/count.log
	@grep -qF 'COUNT-??=2' tests/count.log
	@grep -qF 'COUNT-Jok=1' tests/count.log
	@grep -qF 'COUNT-CqJok=4' tests/count.log
	@grep -qF 'COUNT-Cq?=4' tests/count.log
	@grep -qF 'COUNT-=?=2' tests/count.log
	@grep -qF 'COUNT-Cq5p=4' tests/count.log
	@grep -qF 'COUNT-LEAK-QUOTE=1' tests/count.log
	@grep -qF 'COUNT-LEAK-DIGIT=1' tests/count.log
	@grep -qF 'COUNT-123m\mjesc {A}=3' tests/count.log
	@grep -qF 'COUNT-123m\mjesc {A}\mjesc {B}=3' tests/count.log
	@grep -qF 'COUNT-ECq5p=5' tests/count.log
	@grep -qF 'COUNT-XCq5p=5' tests/count.log
	@grep -qF 'COUNT-rECq5p=5' tests/count.log
	@grep -qF 'COUNT-ECqE=5' tests/count.log
	@grep -qF 'COUNT-c[joker]=1' tests/count.log
	@grep -qF 'COUNT-=c[joker]=2' tests/count.log
	@grep -qF 'COUNT-Cqc[joker]=4' tests/count.log
	@grep -qF 'COUNT-c[joker]c[red]=2' tests/count.log
	@grep -qF 'COUNT-c[joker]123m=4' tests/count.log
	@grep -qF 'COUNT-Ec[joker]=2' tests/count.log
	@echo "tile count test: PASS"
	@bash tests/analysis.sh
	@bash tests/tilelist.sh
	@bash tests/presets.sh
	@bash tests/declare.sh
	@bash tests/mcr-melds.sh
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
	@! grep -q 'Package mahjongkit Warning' tests/topview-keys.log
	@! grep -q 'Package mahjongkit Error' tests/topview-keys.log
	@test -e tests/topview-keys.pdf
	@echo "tabletop key test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tabletop-api.tex
	@grep -q 'TABLETOP-API-OK' tests/tabletop-api.log
	@! grep -q 'Package mahjongkit Warning' tests/tabletop-api.log
	@! grep -q 'Package mahjongkit Error' tests/tabletop-api.log
	@test -e tests/tabletop-api.pdf
	@echo "tabletop grouped-key API test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/tabletop-flowers.tex
	@grep -qF 'FLOWER-IS-RIVER-river' tests/tabletop-flowers.log
	@grep -qF 'FLOWER-IS-HAND-hand' tests/tabletop-flowers.log
	@grep -qF 'FLOWER-WIDTH-SAME' tests/tabletop-flowers.log
	@grep -qF 'FLOWER-HEIGHT-SAME' tests/tabletop-flowers.log
	@grep -qF 'FLOWER-HAND-WIDER' tests/tabletop-flowers.log
	@! grep -q 'Package mahjongkit Error' tests/tabletop-flowers.log
	@! grep -q 'Package mahjongkit Warning' tests/tabletop-flowers.log
	@test -e tests/tabletop-flowers.pdf
	@echo "tabletop flower placement test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/question.tex
	@grep -q 'QUESTION-OK' tests/question.log
	@! grep -q 'Package mahjongkit Warning' tests/question.log
	@! grep -q 'Package mahjongkit Error' tests/question.log
	@! grep -q 'Missing character' tests/question.log
	@test -e tests/question.pdf
	@echo "question-mark tile test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/joker.tex
	@grep -q 'JOKER-OK' tests/joker.log
	@grep -qF 'JOKER-CLASS=custom//joker' tests/joker.log
	@grep -qF 'JOKER-LIST=1m,Jok,Jok,5p,5p,Jok' tests/joker.log
	@grep -q '<use mahjongkit-tiles-jp.pdf, page 78>' tests/joker.log
	@grep -q '<use mahjongkit-tiles-cn.pdf, page 78>' tests/joker.log
	@! grep -q 'Package mahjongkit Warning' tests/joker.log
	@! grep -q 'Package mahjongkit Error' tests/joker.log
	@! grep -q 'Missing character' tests/joker.log
	@test -e tests/joker.pdf
	@echo "joker tile test: PASS"
	@bash tests/unicode.sh
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/custom-tile.tex
	@grep -q 'CUSTOM-TILE-OK' tests/custom-tile.log
	@! grep -q 'CUSTOM-.*=FAIL' tests/custom-tile.log
	@! grep -q 'Package mahjongkit Warning' tests/custom-tile.log
	@! grep -q 'Package mahjongkit Error' tests/custom-tile.log
	@! grep -q 'Bad literal' tests/custom-tile.log
	@! grep -q 'Unknown character' tests/custom-tile.log
	@test -e tests/custom-tile.pdf
	@echo "custom tile test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/dice.tex
	@grep -q 'DICE-OK' tests/dice.log
	@grep -q '<use mahjongkit-auxiliary-symbols.pdf, page 11>' tests/dice.log
	@! grep -q 'Package mahjongkit Warning' tests/dice.log
	@! grep -q 'Package mahjongkit Error' tests/dice.log
	@test -e tests/dice.pdf
	@echo "dice test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/stick-stack.tex
	@grep -q 'STICKSTACK-OK' tests/stick-stack.log
	@tr '\n' ' ' < tests/stick-stack.log | sed 's/(mahjongkit)//g' | grep -qF 'STACK-p1-riichi=0-honba=2-len=2.5'
	@tr '\n' ' ' < tests/stick-stack.log | sed 's/(mahjongkit)//g' | grep -qF 'STACK-p2-riichi=0-honba=1-len=2.5'
	@tr '\n' ' ' < tests/stick-stack.log | sed 's/(mahjongkit)//g' | grep -qF 'STACK-p3-riichi=3-honba=2-len=2.5'
	@tr '\n' ' ' < tests/stick-stack.log | sed 's/(mahjongkit)//g' | grep -qF 'STACK-p4-riichi=0-honba=0-len=2.5'
	@tr '\n' ' ' < tests/stick-stack.log | sed 's/(mahjongkit)//g' | grep -qF 'STACK-p5-riichi=1-honba=0-len=2.5'
	@! grep -q 'Package mahjongkit Warning' tests/stick-stack.log
	@! grep -q 'Package mahjongkit Error' tests/stick-stack.log
	@test -e tests/stick-stack.pdf
	@echo "stick-stack test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/panel-counters.tex
	@grep -q 'PANELCOUNTERS-OK' tests/panel-counters.log
	@pdftotext -f 1 -l 1 tests/panel-counters.pdf - | grep -qF 'Cont.'
	@! pdftotext -f 1 -l 1 tests/panel-counters.pdf - | grep -qF 'Bet'
	@pdftotext -f 2 -l 2 tests/panel-counters.pdf - | grep -qF 'Bet'
	@! pdftotext -f 2 -l 2 tests/panel-counters.pdf - | grep -qF 'Cont.'
	@! pdftotext -f 3 -l 3 tests/panel-counters.pdf - | grep -qF 'Cont.'
	@! pdftotext -f 3 -l 3 tests/panel-counters.pdf - | grep -qF 'Bet'
	@pdftotext -f 4 -l 4 tests/panel-counters.pdf - | grep -qF 'Cont.'
	@pdftotext -f 4 -l 4 tests/panel-counters.pdf - | grep -qF 'Bet'
	@pdftotext -f 4 -l 4 -layout tests/panel-counters.pdf - | grep -qE 'Bet 2 +Cont\. 1'
	@pdftotext -f 5 -l 5 tests/panel-counters.pdf - | grep -qF '7'
	@! pdftotext -f 5 -l 5 tests/panel-counters.pdf - | grep -qF '9'
	@pdftotext -f 6 -l 6 tests/panel-counters.pdf - | grep -qF '9'
	@! pdftotext -f 6 -l 6 tests/panel-counters.pdf - | grep -qF '7'
	@! grep -q 'Package mahjongkit Warning' tests/panel-counters.log
	@! grep -q 'Package mahjongkit Error' tests/panel-counters.log
	@test -e tests/panel-counters.pdf
	@echo "panel-counter visibility test: PASS"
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
	@! grep -q 'Package mahjongkit Warning' tests/panel-layout.log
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
	@grep -qF 'RIVER-FIVEGROUPS=3' tests/river-rows.log
	@grep -qF 'RIVER-TWO=2' tests/river-rows.log
	@grep -qF 'RIVER-EIGHTEEN=3' tests/river-rows.log
	@grep -qF 'RIVER-TWENTYFOUR=3' tests/river-rows.log
	@grep -qF 'RIVER-MCR-GROUPS=4' tests/river-rows.log
	@grep -qF 'RIVER-MCR-FIVEGROUPS=4' tests/river-rows.log
	@grep -qF 'RIVER-MCR-TWENTYFOUR=4' tests/river-rows.log
	@grep -qF 'RIVER-FOUR-ROWS-FIT' tests/river-rows.log
	@grep -qF 'RIVER-FOUR-ROWS-WIDTH-OK' tests/river-rows.log
	@grep -qF 'RIVER-MIXED-GEOM-OK' tests/river-rows.log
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
	@grep -qF 'API-INLINE-RAISE-OK' tests/api.log
	@grep -qF 'API-RAISE-GEOM-OK' tests/api.log
	@grep -qF 'API-RAISE-NEG-OK' tests/api.log
	@grep -qF 'API-MOVES-NO-RAISE-OK' tests/api.log
	@grep -qF 'API-AUTO-DROP-OK' tests/api.log
	@grep -qF 'API-AUTO-SCALE-OK' tests/api.log
	@grep -qF 'API-INLINE-ALIGN-GET-OK' tests/api.log
	@grep -qF 'API-INLINE-DROP-GET-OK' tests/api.log
	@grep -qF 'API-MATH-DROP-IGNORED-OK' tests/api.log
	@grep -qF 'API-MOVES-AUTO-NO-SHIFT-OK' tests/api.log
	@grep -qF 'API-INLINE-MATH-GET-OK' tests/api.log
	@grep -qF 'API-STICK-STYLE-CENTER-OK' tests/api.log
	@grep -qF 'API-STICK-STYLE-ENDS-OK' tests/api.log
	@grep -qF 'API-STICK-STYLE-RESTORE-OK' tests/api.log
	@grep -qF '<use mahjongkit-sticks.pdf, page 10>' tests/api.log
	@grep -qF '<use mahjongkit-sticks.pdf, page 18>' tests/api.log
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
	@grep -qF 'API-LOCAL-NO-LEAK-REC-DRAW=Drawn3' tests/api.log
	@grep -qF 'API-LOCAL-NO-LEAK-MARK-TENPAI=T3' tests/api.log
	@tr '\n' ' ' < tests/api.log | sed 's/(mahjongkit) *//g' | grep -qF "label/record/bogus"
	@tr '\n' ' ' < tests/api.log | sed 's/(mahjongkit) *//g' | grep -qF "mark/record/bogus"
	@tr '\n' ' ' < tests/api.log | sed 's/(mahjongkit) *//g' | grep -qF "for record labels"
	@tr '\n' ' ' < tests/api.log | sed 's/(mahjongkit) *//g' | grep -qF "for record marks"
	@grep -qF "Unknown localisation key 'bogus' for table names" tests/api.log
	@grep -qF "Unknown localisation key 'barekey'" tests/api.log
	@! grep -q 'Package mahjongkit Error' tests/api.log
	@test -e tests/api.pdf
	@echo "public API test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/i18n.tex
	@! grep -q 'Package mahjongkit Error' tests/i18n.log
	@! grep -q 'Package mahjongkit Warning' tests/i18n.log
	@pdftotext tests/i18n.pdf - | grep -qF 'East 1'
	@pdftotext -f 1 -l 1 tests/i18n.pdf - | grep -Eq '(^|[^A-Za-z])E([^A-Za-z]|$$)'
	@pdftotext -f 1 -l 1 tests/i18n.pdf - | grep -Eq '(^|[^A-Za-z])S([^A-Za-z]|$$)'
	@pdftotext -f 1 -l 1 tests/i18n.pdf - | grep -Eq '(^|[^A-Za-z])W([^A-Za-z]|$$)'
	@pdftotext -f 1 -l 1 tests/i18n.pdf - | grep -Eq '(^|[^A-Za-z])N([^A-Za-z]|$$)'
	@pdftotext tests/i18n.pdf - | grep -qF 'Rest 88'
	@pdftotext tests/i18n.pdf - | grep -qF 'Cont. 0'
	@pdftotext tests/i18n.pdf - | grep -qF 'Bet 0'
	@pdftotext tests/i18n.pdf - | grep -qF 'WNDEONEKY'
	@pdftotext tests/i18n.pdf - | grep -qF '[2:HON]'
	@pdftotext tests/i18n.pdf - | grep -qF '<POT=3>'
	@pdftotext tests/i18n.pdf - | grep -qF '/WALL'
	@pdftotext tests/i18n.pdf - | grep -qF 'SEATE'
	@pdftotext tests/i18n.pdf - | grep -qF 'SEATS'
	@pdftotext tests/i18n.pdf - | grep -qF 'SEATW'
	@pdftotext tests/i18n.pdf - | grep -qF 'SEATN'
	@pdftotext tests/i18n.pdf - | grep -qF 'South 2'
	@pdftotext tests/i18n.pdf - | grep -qF 'Honja 1'
	@pdftotext tests/i18n.pdf - | grep -qF 'Pot0 2'
	@pdftotext tests/i18n.pdf - | grep -qF 'Wall0'
	@pdftotext tests/i18n.pdf - | grep -qF 'Ost 2'
	@pdftotext tests/i18n.pdf - | grep -qF 'WNDE:ONE'
	@pdftotext tests/i18n.pdf - | grep -qF 'Cont.:LATEB'
	@pdftotext tests/i18n.pdf - | grep -qF 'WNDE/ONE'
	@pdftotext tests/i18n.pdf - | grep -qF 'CTWINS:WNDE'
	@! pdftotext tests/i18n.pdf - | grep -qF 'DEFAULT-ROUND'
	@! pdftotext tests/i18n.pdf - | grep -qF 'RNAME-LOSES'
	@pdftotext tests/i18n.pdf - | grep -qF 'WNDE:5'
	@pdftotext tests/i18n.pdf - | grep -qF 'WNDE:0'
	@pdftotext tests/i18n.pdf - | grep -qF 'EMPTYEND'
	@! pdftotext tests/i18n.pdf - | grep -qF 'label/round'
	@pdftotext tests/i18n.pdf - | grep -qF 'RAW=E-2'
	@pdftotext tests/i18n.pdf - | grep -qF 'GETLOCALE=DEALX'
	@pdftotext tests/i18n.pdf - | grep -qF 'GETLOCALE-MARK=TENX'
	@pdftotext tests/i18n.pdf - | grep -qF 'DEALX'
	@pdftotext tests/i18n.pdf - | grep -qF 'FINX'
	@pdftotext tests/i18n.pdf - | grep -qF 'CHIUX'
	@pdftotext tests/i18n.pdf - | grep -qF 'RIICHIX'
	@pdftotext tests/i18n.pdf - | grep -qF 'PONX'
	@pdftotext tests/i18n.pdf - | grep -qF 'TENX'
	@pdftotext tests/i18n.pdf - | grep -qF 'GETLOCALE-FLOWER=FLWX'
	@pdftotext tests/i18n.pdf - | grep -qF 'GETLOCALE-NUKI=NUKX'
	@pdftotext tests/i18n.pdf - | grep -qF 'FLWX'
	@pdftotext tests/i18n.pdf - | grep -qF 'FLWX2'
	@pdftotext tests/i18n.pdf - | grep -qF 'NUKX'
	@test -e tests/i18n.pdf
	@echo "i18n test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-22.tex
	@grep -qF 'MOVES-22-OK' tests/moves-22.log
	@grep -qF 'MOVES-22-AUTO-OK' tests/moves-22.log
	@tr '\n' ' ' < tests/moves-22.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF 'columns 15 is too small; using 22 columns'
	@! grep -qE 'Warning:.*maxcols' tests/moves-22.log
	@! grep -q 'Extra alignment tab' tests/moves-22.log
	@! grep -q 'Package mahjongkit Error' tests/moves-22.log
	@test -e tests/moves-22.pdf
	@echo "22-entry moves test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-four.tex
	@grep -qF 'MOVES-FOUR-OK' tests/moves-four.log
	@! grep -q 'Package mahjongkit Warning' tests/moves-four.log
	@! grep -q 'Extra alignment tab' tests/moves-four.log
	@! grep -q 'Package mahjongkit Error' tests/moves-four.log
	@test -e tests/moves-four.pdf
	@echo "four-player moves test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-markers.tex
	@grep -qF 'MOVES-MARKERS-OK' tests/moves-markers.log
	@tr '\n' ' ' < tests/moves-markers.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF 'columns 15 is too small; using 30 columns'
	@! grep -q 'Extra alignment tab' tests/moves-markers.log
	@! grep -q 'Package mahjongkit Error' tests/moves-markers.log
	@test -e tests/moves-markers.pdf
	@pdftotext -layout -f 1 -l 1 tests/moves-markers.pdf - | tr '\n' ' ' | tr -s ' ' | grep -qF '6 12 18 Discard'
	@! pdftotext -layout -f 1 -l 1 tests/moves-markers.pdf - | grep -qE '(^|[^0-9])24([^0-9]|$$)'
	@pdftotext -layout -f 2 -l 2 tests/moves-markers.pdf - | tr '\n' ' ' | tr -s ' ' | grep -qF '6 12 18 24 30 36 Discard'
	@pdftotext -layout -f 3 -l 3 tests/moves-markers.pdf - | tr '\n' ' ' | tr -s ' ' | grep -qF '6 12 18 24 30 Discard'
	@! pdftotext -layout -f 3 -l 3 tests/moves-markers.pdf - | grep -qE '(^|[^0-9])36([^0-9]|$$)'
	@pdftotext -layout -f 4 -l 4 tests/moves-markers.pdf - | tr '\n' ' ' | tr -s ' ' | grep -qF '1 6 Discard'
	@! pdftotext -layout -f 4 -l 4 tests/moves-markers.pdf - | grep -qE '(^|[^0-9])12([^0-9]|$$)'
	@echo "turn-marker default range test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/moves-notes.tex
	@grep -qF 'MOVES-NOTES-MAIN-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-AUTO-EMIT-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-WIDTH=OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-HEIGHT=OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-LEADING-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-INVALID-WIDTH=OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-INVALID-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-AUTO-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-LOCAL-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-CANONICAL-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-AFTER-MODE=VMODE' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-PARAGRAPH-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-HYPERREF-OK' tests/moves-notes.log
	@grep -qF 'MOVES-NOTES-OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-DEFAULT=OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-SCALE=OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-RESTORE=OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-NO-LEAK=OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-INVALID=OK' tests/moves-notes.log
	@grep -qF 'MOVES-ROW-STRETCH-OK' tests/moves-notes.log
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "Invalid 'layout.row-stretch' value '0'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "Invalid 'layout.row-stretch' value '-0.5'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "Invalid 'layout.row-stretch' value 'abc'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "Invalid 'layout.row-stretch' value ''"
	@test "$$(tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' | grep -oF "Invalid 'layout.row-stretch' value" | wc -l)" = "4"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key '99'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key 'abc'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key ''"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key '4'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key '000'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key '12345678901234567890'"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF "notes key '5'"
	@test "$$(tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' | grep -oF 'record: notes key' | wc -l)" = "7"
	@tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' \
	  | grep -qF 'columns 2 is too small; using 4 columns'
	@test "$$(tr '\n' ' ' < tests/moves-notes.log | sed 's/(mahjongkit) *//g' | grep -oF 'columns 2 is too small; using 4 columns' | wc -l)" = "1"
	@! grep -qE 'Warning:.*maxcols' tests/moves-notes.log
	@! grep -q "notes key '01'" tests/moves-notes.log
	@! grep -q "notes key '03'" tests/moves-notes.log
	@! grep -q 'Unknown localisation key' tests/moves-notes.log
	@! grep -q 'Number too big' tests/moves-notes.log
	@! grep -q 'Extra alignment tab' tests/moves-notes.log
	@! grep -qF 'Overfull \hbox' tests/moves-notes.log
	@! grep -q 'Package mahjongkit Error' tests/moves-notes.log
	@test -e tests/moves-notes.pdf
	@pdftotext tests/moves-notes.pdf - | grep -qF 'Note:'
	@! pdftotext tests/moves-notes.pdf - | grep -qF 'unreleased note'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] riichi; raw & comma, here'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[2] dama; see the key discard'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[3] long prose with bold text and & ampersand'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] leading zero note'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[2] nested a, b = ok'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] third col'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[2] fourth col'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'LocalNote:'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] local heading'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'LTP!'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'CanonNote:'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] canonical heading'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'GTP!'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'BeforeParagraph'
	@pdftotext tests/moves-notes.pdf - | grep -qF 'AfterParagraph'
	@grep -qF 'MOVES-NOTES-COLLISION-OK' tests/moves-notes.log
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] canonical winner'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[2] seven note'
	@! pdftotext tests/moves-notes.pdf - | grep -qF 'stale first'
	@pdftotext tests/moves-notes.pdf - | grep -qF '[1] new note list'
	@! pdftotext tests/moves-notes.pdf - | grep -qF 'old note list'
	@last=$$(pdfinfo tests/moves-notes.pdf | sed -n 's/^Pages:[[:space:]]*//p'); \
	  pdftotext -f $$last -l $$last tests/moves-notes.pdf - | grep -qF '[1]'; \
	  ! pdftotext -f $$last -l $$last tests/moves-notes.pdf - | grep -qF '12'
	@echo "moves notes test: PASS"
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
	@grep -qF 'OPT-RAISE=OK' tests/options.log
	@grep -qF 'OPT-SET=OK' tests/options.log
	@grep -qF 'OPT-ALIGN=OK' tests/options.log
	@grep -qF 'OPT-DROP=OK' tests/options.log
	@grep -qF 'OPT-STICK=OK' tests/options.log
	@grep -qF '<use mahjongkit-sticks.pdf, page 10>' tests/options.log
	@grep -qF '<use mahjongkit-sticks.pdf, page 16>' tests/options.log
	@grep -qF 'OPT-OK' tests/options.log
	@grep -q 'mahjongkit-tiles-cn.pdf' tests/options.log
	@grep -q 'mahjongkit-tile-bodies.pdf' tests/options.log
	@grep -q 'mahjongkit-tile-bodies.pdf, page 2' tests/options.log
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
	@! grep -q 'Package mahjongkit Warning' tests/record-marks.log
	@pdftotext -f 1 -l 1 tests/record-marks.pdf - | grep -q 'ZZZ'
	@pdftotext -f 1 -l 1 tests/record-marks.pdf - | grep -q 'QQQ'
	@pdftotext -f 2 -l 2 tests/record-marks.pdf - | grep -q 'LOCALV'
	@pdftotext -f 2 -l 2 tests/record-marks.pdf - | grep -q 'LOCALB'
	@! pdftotext -f 2 -l 2 tests/record-marks.pdf - | grep -q 'ZZZ'
	@pdftotext -f 3 -l 3 tests/record-marks.pdf - | grep -q 'ZZZ'
	@pdftotext -f 3 -l 3 tests/record-marks.pdf - | grep -q 'QQQ'
	@! pdftotext -f 3 -l 3 tests/record-marks.pdf - | grep -q 'LOCALV'
	@test -e tests/record-marks.pdf
	@echo "record mark customisation test: PASS"
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/record-flower-nuki.tex
	@! grep -q 'Package mahjongkit Error' tests/record-flower-nuki.log
	@test "$$(grep -c 'Invalid flower replacement count' tests/record-flower-nuki.log)" = "3"
	@test "$$(grep -c 'only valid in discard marks' tests/record-flower-nuki.log)" = "1"
	@test "$$(pdftotext -f 1 -l 1 tests/record-flower-nuki.pdf - | grep -o 'Flower' | wc -l)" = "4"
	@pdftotext -f 1 -l 1 tests/record-flower-nuki.pdf - | grep -q 'Flower2'
	@pdftotext -f 1 -l 1 tests/record-flower-nuki.pdf - | grep -q 'Flower3'
	@pdftotext -f 1 -l 1 tests/record-flower-nuki.pdf - | grep -q 'Nuki'
	@pdftotext -f 2 -l 2 tests/record-flower-nuki.pdf - | grep -q 'Tsumo'
	@pdftotext -f 2 -l 2 tests/record-flower-nuki.pdf - | grep -q 'Flower2'
	@pdftotext -f 3 -l 3 tests/record-flower-nuki.pdf - | grep -q 'LOCALF2'
	@pdftotext -f 3 -l 3 tests/record-flower-nuki.pdf - | grep -q 'LOCALN'
	@pdftotext -f 3 -l 3 tests/record-flower-nuki.pdf - | grep -q 'LOCALF'
	@! pdftotext -f 3 -l 3 tests/record-flower-nuki.pdf - | grep -q 'Nuki'
	@pdftotext -f 4 -l 4 tests/record-flower-nuki.pdf - | grep -q 'Flower'
	@pdftotext -f 4 -l 4 tests/record-flower-nuki.pdf - | grep -q 'Nuki'
	@! pdftotext -f 4 -l 4 tests/record-flower-nuki.pdf - | grep -q 'LOCALF'
	@! pdftotext -f 5 -l 5 tests/record-flower-nuki.pdf - | grep -q 'Flower'
	@! pdftotext -f 6 -l 6 tests/record-flower-nuki.pdf - | grep -q 'Flower'
	@test "$$(pdftotext -f 7 -l 7 tests/record-flower-nuki.pdf - | grep -o 'Kan' | wc -l)" = "2"
	@test -e tests/record-flower-nuki.pdf
	@echo "record flower/north test: PASS"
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
	@$(MAKE) --no-print-directory test-tabletop

# Comprehensive tabletop (\texttt{mjtable} environment) coverage: grouped keys, boundaries,
# warnings, removed-legacy-key rejection, and diagnostics.  Artifacts and
# report are written to tests/tabletop-results/ (removed by `make clean`).
test-tabletop: sty
	bash tests/tabletop-comprehensive.sh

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
tabletop-cjk: sty pdf-zh pdf-ja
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
	@! grep -q 'Missing character' mahjongkit-ja.log
	@pdftotext mahjongkit-ja.pdf - | grep -qF '日本語マニュアル'
	@pdftotext mahjongkit-ja.pdf - | tr -d '\n ' | grep -qF '英語原版を正とします'
	@pdftotext mahjongkit-ja.pdf - | grep -qF 'キー索引'
	@test -e mahjongkit-ja.pdf
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -output-directory=tests tests/locale-cjk.tex
	@! grep -q 'Package mahjongkit Error' tests/locale-cjk.log
	@pdftotext tests/locale-cjk.pdf - | tr -d '\n ' | grep -qF '东一局'
	@pdftotext tests/locale-cjk.pdf - | tr -d '\n ' | grep -qF '东风东'
	@test -e tests/locale-cjk.pdf
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -jobname=i18n-zh -output-directory=tests mahjongkit-i18n-zh.tex
	@! grep -q 'Package mahjongkit Error' tests/i18n-zh.log
	@! grep -q 'Package mahjongkit Warning' tests/i18n-zh.log
	@! grep -q 'Missing character' tests/i18n-zh.log
	@pdftotext tests/i18n-zh.pdf - | grep -qF '东风东'
	@pdftotext tests/i18n-zh.pdf - | grep -qF '东一局'
	@pdftotext tests/i18n-zh.pdf - | grep -qF '南二局'
	@pdftotext tests/i18n-zh.pdf - | grep -qF '配牌'
	@test -e tests/i18n-zh.pdf
	TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
	  -jobname=i18n-ja -output-directory=tests mahjongkit-i18n-ja.tex
	@! grep -q 'Package mahjongkit Error' tests/i18n-ja.log
	@! grep -q 'Package mahjongkit Warning' tests/i18n-ja.log
	@! grep -q 'Missing character' tests/i18n-ja.log
	@pdftotext tests/i18n-ja.pdf - | grep -qF '東風東'
	@pdftotext tests/i18n-ja.pdf - | grep -qF '東一局'
	@pdftotext tests/i18n-ja.pdf - | grep -qF '南二局'
	@pdftotext tests/i18n-ja.pdf - | grep -qF '配牌'
	@test -e tests/i18n-ja.pdf
	@bash tests/tabletop-cjk.sh
	@echo "CJK tabletop examples: PASS"
	@echo "Simplified Chinese manual: PASS"
	@echo "Japanese manual: PASS"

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

# TDS bundle: runtime, documentation, and sources only (no tests/tools/showcase).
TDS_DOC_FILES = $(DOC_FILES) $(PDF) $(ZH_DOC) $(ZH_PDF) $(JA_DOC) $(JA_PDF) $(I18N_DOCS) $(DOC_IMAGES)

$(TDS): $(STY) $(PDF) $(ZH_PDF) $(ZH_DOC) $(JA_PDF) $(JA_DOC) $(I18N_DOCS) $(RUNTIME_PDFS) $(DOC_IMAGES) $(DOC_FILES)
	rm -f $(TDS)
	rm -rf mahjongkit.tds
	mkdir -p mahjongkit.tds/$(TEXDIR) mahjongkit.tds/$(DOCDIR) mahjongkit.tds/$(SRCDIR)
	cp $(STY) $(RUNTIME_PDFS) mahjongkit.tds/$(TEXDIR)/
	cp $(TDS_DOC_FILES) mahjongkit.tds/$(DOCDIR)/
	cp $(SOURCE_FILES) mahjongkit.tds/$(SRCDIR)/
	cd mahjongkit.tds && zip -q -r ../$(TDS) .
	rm -rf mahjongkit.tds

dist: $(DIST)

# Source distribution: package, docs, tests (sources/helpers only), tools,
# showcase, and the social preview.  Generated test artefacts, caches, build
# workspaces, and the repository-only editable SVG sources are never copied.
# tests/README.md (and any tests/*.md) are picked up by the wildcard once
# present; tools/README.md arrives with the recursive tools/ copy.
DIST_TEST_FILES = $(wildcard tests/*.tex tests/*.sh tests/*.py tests/*.md) \
                  tests/golden-expected.txt tests/cq-edge-expected.txt
TOOLS_FILES = $(shell find tools -type f \
                 ! -path '*/__pycache__/*' ! -path '*/.ruff_cache/*' \
                 ! -name '*.pyc' ! -name '*.pyo' 2>/dev/null | LC_ALL=C sort)

$(DIST): $(DTX) $(INS) $(PDF) $(ZH_PDF) $(ZH_DOC) $(JA_PDF) $(JA_DOC) $(RUNTIME_PDFS) \
         $(DOC_FILES) $(DOC_IMAGES) $(I18N_DOCS) $(TDS) \
         Makefile build.lua $(SHOWCASE_FILES) $(SOCIAL_PREVIEW) \
         $(DIST_TEST_FILES) tests/golden/visual.png $(TOOLS_FILES)
	rm -f $(DIST)
	rm -rf mahjongkit
	mkdir -p mahjongkit/tests/golden
	cp $(DTX) $(INS) $(PDF) $(ZH_PDF) $(ZH_DOC) $(JA_PDF) $(JA_DOC) $(RUNTIME_PDFS) \
	  $(DOC_FILES) $(DOC_IMAGES) $(I18N_DOCS) $(SOCIAL_PREVIEW) \
	  mahjongkitdoc.sty mahjongkit/
	cp Makefile build.lua mahjongkit/
	cp $(DIST_TEST_FILES) mahjongkit/tests/
	cp tests/golden/visual.png mahjongkit/tests/golden/
	if [ -d tools ]; then \
	  cp -R tools mahjongkit/tools; \
	  find mahjongkit/tools -type d \( -name __pycache__ -o -name .ruff_cache \) \
	    -prune -exec rm -rf {} +; \
	  find mahjongkit/tools -type f \( -name '*.pyc' -o -name '*.pyo' \) -delete; \
	fi
	if [ -d showcase ]; then \
	  mkdir -p mahjongkit/showcase/classical/assets; \
	  cp showcase/build.sh showcase/README.md mahjongkit/showcase/; \
	  cp showcase/classical/*.tex mahjongkit/showcase/classical/; \
	  cp showcase/classical/assets/_seal-riichi.tex showcase/classical/assets/seal-riichi.pdf mahjongkit/showcase/classical/assets/; \
	fi
	cp $(TDS) mahjongkit/
	zip -q -r $(DIST) mahjongkit
	rm -rf mahjongkit

check-version:
	@test -n "$(VERSION)" || { echo "ERROR: could not parse package version from $(DTX)"; exit 1; }
	@test -n "$(DATE)" || { echo "ERROR: could not parse package date from $(DTX)"; exit 1; }
	@grep -qF "{$(DATE)}{$(VERSION)}" mahjongkitdoc.sty || { echo "ERROR: mahjongkitdoc.sty version/date out of sync"; exit 1; }
	@grep -qF "![Version: $(VERSION)](https://img.shields.io/badge/version-$(VERSION)-blue.svg)" README.md || { echo "ERROR: README.md badge version out of sync"; exit 1; }
	@grep -qF "**Version $(VERSION) " README.md || { echo "ERROR: README.md headline version out of sync"; exit 1; }
	@grep -qF "$(DATE)" README.md || { echo "ERROR: README.md date out of sync"; exit 1; }
	@grep -qF "the package version ($(VERSION))" README.md || { echo "ERROR: README.md contact version out of sync"; exit 1; }
	@grep -qF "![Version: $(VERSION)](https://img.shields.io/badge/version-$(VERSION)-blue.svg)" README-zh.md || { echo "ERROR: README-zh.md badge version out of sync"; exit 1; }
	@grep -qF "**版本 $(VERSION)" README-zh.md || { echo "ERROR: README-zh.md headline version out of sync"; exit 1; }
	@grep -qF "$(DATE)" README-zh.md || { echo "ERROR: README-zh.md date out of sync"; exit 1; }
	@grep -qF "宏包版本（$(VERSION)）" README-zh.md || { echo "ERROR: README-zh.md contact version out of sync"; exit 1; }
	@grep -qF "![Version: $(VERSION)](https://img.shields.io/badge/version-$(VERSION)-blue.svg)" README-ja.md || { echo "ERROR: README-ja.md badge version out of sync"; exit 1; }
	@grep -qF "**バージョン $(VERSION)" README-ja.md || { echo "ERROR: README-ja.md headline version out of sync"; exit 1; }
	@grep -qF "$(DATE)" README-ja.md || { echo "ERROR: README-ja.md date out of sync"; exit 1; }
	@grep -qF "パッケージのバージョン（$(VERSION)）" README-ja.md || { echo "ERROR: README-ja.md contact version out of sync"; exit 1; }
	@grep -qF "\\item[$(VERSION)]" $(DTX) || { echo "ERROR: Changes entry missing for $(VERSION)"; exit 1; }
	@grep -qF "\\item[$(VERSION)]" $(ZH_DOC) || { echo "ERROR: Chinese Changes entry missing for $(VERSION)"; exit 1; }
	@grep -qF "\\hfill $(DATE)" $(ZH_DOC) || { echo "ERROR: Chinese manual date out of sync"; exit 1; }
	@grep -qF "\\date{$(DATE)}" mahjongkit-i18n-zh.tex || { echo "ERROR: Chinese i18n guide date out of sync"; exit 1; }
	@grep -qF "\\date{$(DATE)}" mahjongkit-i18n-ja.tex || { echo "ERROR: Japanese i18n guide date out of sync"; exit 1; }
	@grep -qF "\\pkg{mahjongkit} $(VERSION)" mahjongkit-i18n-zh.tex || { echo "ERROR: Chinese i18n guide version out of sync"; exit 1; }
	@grep -qF "\\pkg{mahjongkit} $(VERSION)" mahjongkit-i18n-ja.tex || { echo "ERROR: Japanese i18n guide version out of sync"; exit 1; }
	@if [ -f showcase/README.md ]; then \
	  grep -qF "\`mahjongkit\` $(VERSION)" showcase/README.md || { echo "ERROR: showcase README version out of sync"; exit 1; }; \
	fi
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
	rm -f $(I18N_PDFS)
	$(MAKE) i18n-pdf
	$(MAKE) test
	$(MAKE) test-engines
	$(MAKE) tabletop-cjk
	$(MAKE) check-visual
	$(MAKE) tds
	$(MAKE) check-install
	$(MAKE) dist
	@echo
	@echo "=== mahjongkit $(VERSION) release bundle ==="
	@ls -lh $(STY) $(PDF) $(ZH_PDF) $(JA_PDF) $(TDS) $(DIST)

# Hybrid l3build path: l3build does DocStrip/doc/CTAN packaging; the
# Makefile remains the source of truth for the custom test/visual gates.
l3build-unpack:
	$(L3BUILD) unpack

l3build-doc:
	$(L3BUILD) doc

l3build-ctan: $(PDF) $(ZH_PDF) $(JA_PDF) i18n-pdf
	$(L3BUILD) ctan

# Validate the CTAN upload archive (layout, forbidden files, install compile).
check-ctan: l3build-ctan
	bash tests/check-ctan.sh

release-l3build: check-version
	$(MAKE) clean
	$(MAKE) all
	rm -f $(I18N_PDFS)
	$(MAKE) i18n-pdf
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
	rm -f $(STY) $(PDF) $(ZH_PDF) $(JA_PDF) $(PDFFULL) $(CMDS) \
	  mahjongkit.dvi mahjongkit.tds.zip mahjongkit.zip mahjongkit-ctan.zip \
	  *.cmds *.aux *.glo *.gls *.hd *.idx *.ilg *.ind *.out *.toc *.log *.lpz \
	  *.xdv *.lof *.lot *.fls *.fdb_latexmk *.synctex* *.nav *.snm *.vrb
	rm -f tests/*.aux tests/*.log tests/*.pdf tests/*.dvi tests/*.xdv \
	  tests/*.hd tests/*.out tests/*.toc tests/*.idx tests/*.ilg tests/*.ind \
	  tests/*.lof tests/*.lot tests/*.fls tests/*.fdb_latexmk \
	  tests/*.synctex* tests/*-actual.txt tests/i18n-zh.* tests/i18n-ja.*
	rm -rf tests/tabletop-results tests/__pycache__ .ruff_cache
	rm -rf mahjongkit.tds mahjongkit build symmetry-report symmetry-standalone showcase/build
	find tools tests -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true
	find tools tests -type d -name .ruff_cache -prune -exec rm -rf {} + 2>/dev/null || true
	find tools tests -type f \( -name '*.pyc' -o -name '*.pyo' \) -delete 2>/dev/null || true
