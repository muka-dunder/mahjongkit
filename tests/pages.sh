#!/bin/bash
# Page-level rendering regression tests.
#
# Some defects cannot be seen from box widths alone: a red honour can be
# replaced by a different tile of the same size, or a veiled literal can use
# the wrong page.  This script compiles a tiny document per case
# and compares the page numbers actually included from the tile PDF.
#
# Expected page numbers assume the bundled 78-page Japanese tile sheet
# (mahjongkit-tiles-jp.pdf), which is the package default.  The CN sheet is
# covered exhaustively by tests/pagemap.py.
#
# Run from the package directory (make test does that).
set -u
TEXDIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
pass=0

compile() { # body -> exit code
  cat > "$TMP/t.tex" <<EOF
\documentclass{article}
\usepackage{mahjongkit}
% Disable the tile box cache so the log records every PDF page include,
% which is what these page-level regression checks count.
\ExplSyntaxOn
\bool_gset_false:N \g__mahjongkit_tile_cache_enabled_bool
\ExplSyntaxOff
\pagestyle{empty}
\begin{document}
$1
\end{document}
EOF
  ( cd "$TEXDIR" && TEXINPUTS=".:" timeout 30 xelatex -interaction=nonstopmode \
      -halt-on-error -output-directory="$TMP" "$TMP/t.tex" >/dev/null 2>&1 )
}

check_pages() { # name body expected-comma-separated-pages
  local name="$1" body="$2" want="$3" rc got
  compile "$body"; rc=$?
  got="$(grep -oE '<use mahjongkit-tiles-[a-z]+\.pdf, page [0-9]+>' "$TMP/t.log" 2>/dev/null |
         grep -oE '[0-9]+' | paste -sd, -)"
  if [ "$rc" -eq 0 ] && [ "$got" = "$want" ]; then
    pass=$((pass+1)); printf 'ok    %-22s pages %s\n' "$name" "$got"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s pages %s (want %s, exit %s)\n' \
      "$name" "$got" "$want" "$rc"
  fi
}

check_ok() { # name body (must compile without error)
  local name="$1" body="$2" rc
  compile "$body"; rc=$?
  if [ "$rc" -eq 0 ]; then
    pass=$((pass+1)); printf 'ok    %-22s compiles\n' "$name"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s exit %s\n' "$name" "$rc"
  fi
}

# rWh must be the red White Dragon (page 75), not red West (73).
check_pages 'rWh'          '\mjtiles{rWh}'                75
check_pages 'r5z alias'    '\mjtiles{r5z}'                75

# Concealed quads with red values and red honours.
check_pages 'Cq5p'         '\mjtiles{Cq5p}'               43,14,14,43
check_pages 'Cqr1m'        '\mjtiles{Cqr1m}'              43,44,44,43
check_pages 'CqrWh'        '\mjtiles{CqrWh}'              43,75,75,43
check_pages 'CqE'          '\mjtiles{CqE}'                43,28,28,43

# Veils must use the normal artwork plus the veil overlay.
check_pages 'veil E'       '\mjtiles{<E>}'                28
check_pages 'veil Spr'     '\mjtiles{<Spr>}'              35
check_pages 'veil Wh'      '\mjtiles{<Wh>}'               32
check_pages 'veil X'       '\mjtiles{<X>}'                43
check_pages 'veil rWh'     '\mjtiles{<rWh>}'              75
check_pages 'veil r1m'     '\mjtiles{<r1m>}'              44
check_pages 'veil 0m'      '\mjtiles{<0m>}'               48

# The veil asset itself must be included (tile background is off by default).
check_veil() { # name body
  local name="$1" body="$2" rc
  compile "$body"; rc=$?
  if [ "$rc" -eq 0 ] && grep -q 'mahjongkit-face-overlays\.pdf' "$TMP/t.log"; then
    pass=$((pass+1)); printf 'ok    %-22s veil overlay\n' "$name"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s veil overlay (exit %s)\n' "$name" "$rc"
  fi
}
check_veil 'veil overlay'  '\mjtiles{<1m>}'
check_veil 'veil literal'  '\mjtiles{<E>}'

# A CQ quad and a custom-stack top must be veiled too: two faces plus two
# backs for Cq, and one veil for each stacked tile.  The old code forced the
# CQ veil off and rendered the stack top without it.
check_veil_count() { # name body expected veil-face uses
  local name="$1" body="$2" want="$3" rc got
  compile "$body"; rc=$?
  got="$(grep -c '<use mahjongkit-face-overlays.pdf, page 1>' "$TMP/t.log" 2>/dev/null)"
  if [ "$rc" -eq 0 ] && [ "$got" = "$want" ]; then
    pass=$((pass+1)); printf 'ok    %-22s veil overlay x%s\n' "$name" "$got"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s veil overlays %s (want %s, exit %s)\n' \
      "$name" "$got" "$want" "$rc"
  fi
}
check_veil_count 'veil Cq'        '\mjtiles{<Cq5p>}'  4
check_veil_count 'veil Cq literal' '\mjtiles{<CqE>}'  4
check_veil_count 'veil stack top' '\mjtiles{<5[E]5p>}' 3
check_veil_count 'veil lit stack' '\mjtiles{<[Wh]E>}' 2
check_veil_count 'nested veil'    '\mjtiles{<<1m>2m>3m}' 2
check_pages 'CqS W'        '\mjtiles{CqSW}'               43,29,29,43,30

# Joker tile: normal, concealed quad, veil and custom-stack top.
check_pages 'Jok joker'      '\mjtiles{Jok}'                  78
check_pages 'CqJok'          '\mjtiles{CqJok}'                43,78,78,43
check_pages 'veil Jok'       '\mjtiles{<Jok>}'                78
check_pages 'stack Jok'      '\mjtiles{5[Jok]5p}'             14,14,78

# Custom-stack tops may be literals or the 0 shorthand.
check_pages 'stack literal' '\mjtiles{5[E]5p}'             14,14,28
check_pages 'stack zero'    '\mjtiles{5[0m]5p}'            14,14,48

# Flower f-suit shorthand: 1f..8f are pages 35..42 (Spring..Chrysanthemum),
# the same tiles as Spr..Chr.
check_pages '1f..4f'        '\mjtiles{1f2f3f4f}'           35,36,37,38
check_pages '5f..8f'        '\mjtiles{5f6f7f8f}'           39,40,41,42
check_pages 'collapsed 12f' '\mjtiles{12f}'                35,36
check_pages 'Cq1f'          '\mjtiles{Cq1f}'               43,35,35,43

# Back recolouring: the back (X) uses the colour page of
# mahjongkit-tile-bodies.pdf behind the black stripe page; white reuses its
# page 1.  Faces must
# keep the normal white background.
check_back() { # name body must-include
  local name="$1" body="$2" want="$3" rc
  compile "$body"; rc=$?
  if [ "$rc" -eq 0 ] && grep -q "$want" "$TMP/t.log"; then
    pass=$((pass+1)); printf 'ok    %-22s %s\n' "$name" "$want"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s missing %s (exit %s)\n' \
      "$name" "$want" "$rc"
  fi
}
check_no_file() { # name body must-not-include
  local name="$1" body="$2" bad="$3" rc
  compile "$body"; rc=$?
  if [ "$rc" -eq 0 ] && ! grep -q "$bad" "$TMP/t.log"; then
    pass=$((pass+1)); printf 'ok    %-22s no %s\n' "$name" "$bad"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s unexpected %s (exit %s)\n' \
      "$name" "$bad" "$rc"
  fi
}
check_back 'back red'       '\mjsetup{back-color=red}\mjtiles{X}' 'mahjongkit-tile-bodies.pdf, page 2'
check_back 'back green'     '\mjsetup{back-color=green}\mjtiles{X}' 'mahjongkit-tile-bodies.pdf, page 3'
check_back 'back black'     '\mjsetup{back-color=black}\mjtiles{X}' 'mahjongkit-tile-bodies.pdf, page 8'
check_back 'back white'     '\mjsetup{back-color=white}\mjtiles{X}' 'mahjongkit-tile-bodies.pdf, page 1'
check_back 'back custom'    '\mjsetup{back-bg=mahjongkit-tile-bodies.pdf}\mjtiles{X}' 'mahjongkit-tile-bodies.pdf, page 1'
check_no_file 'faces white' '\mjsetup{back-color=red}\mjtiles{1m}' 'mahjongkit-tile-bodies.pdf'

# A full row of entries must fit exactly in layout.columns columns (off-by-one
# guard for the trailing alignment tab).
check_ok 'columns exact' \
  '\begin{mjrecord}deal=1m, draw={2m,3m,4m}, discard={5m,6m,7m}, final=8m, layout={columns=3}\end{mjrecord}'
check_ok 'columns adjusted' \
  '\begin{mjrecord}deal=1m, draw={2m,3m,4m}, discard={5m,6m,7m}, final=8m, layout={columns=2}\end{mjrecord}'

# --- custom tiles c[...] --------------------------------------------------
check_pages 'custom page-map' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32}}\mjsetup{tile-set=cj}\mjtiles{c[joker]}' 32
check_pages 'custom page-map mixed' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32,1m=1}}\mjsetup{tile-set=cj}\mjtiles{c[joker]1m}' 32,1
check_pages 'custom/builtin namespace' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[r5p]=32,r5p=5}}\mjsetup{tile-set=cj}\mjtiles{c[r5p] r5p}' 32,5
check_pages 'custom/builtin namespace reverse' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={r5p=5,c[r5p]=32}}\mjsetup{tile-set=cj}\mjtiles{c[r5p] r5p}' 32,5
check_pages 'custom cq' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32,X=43}}\mjsetup{tile-set=cj}\mjtiles{Cqc[joker]}' 43,32,32,43
check_pages 'custom stack' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32,5p=14}}\mjsetup{tile-set=cj}\mjtiles{5[c[joker]]5p}' 14,14,32
check_pages 'custom veil' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32}}\mjsetup{tile-set=cj}\mjtiles{<c[joker]>}' 32
check_pages 'custom alias' \
  '\mjdeftile{jk}{alias=r5p}\mjtiles{c[jk]}' 57
check_pages 'custom alias chain' \
  '\mjdeftile{jk}{alias=r5p}\mjdeftile{jk2}{alias=jk}\mjtiles{c[jk2]}' 57
check_pages 'custom alias literal' \
  '\mjdeftile{jk}{alias=E}\mjtiles{c[jk]}' 28
check_pages 'custom uppercase digit' \
  '\mjdeftile{Joker2}{alias=1z}\mjtiles{c[Joker2]}' 28
check_pages 'custom page option' \
  '\mjdeftile{jk}{page=14}\mjtiles{c[jk]}' 14
check_pages 'custom page override set' \
  '\mjdeftile{pj}{page=14}\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[pj]=32}}\mjsetup{tile-set=cj}\mjtiles{c[pj]}' 32
check_pages 'custom page default set' \
  '\mjdeftile{pj}{page=14}\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[pj]=32}}\mjsetup{tile-set=cj}\mjsetup{tile-set=jp}\mjtiles{c[pj]}' 14
check_veil_count 'veil custom' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32}}\mjsetup{tile-set=cj}\mjtiles{<c[joker]>}' 1
check_pages 'custom tile-set binding' \
  '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={5p=14}}\mjdeftile{ps}{page=32,tile-set=cj}\mjsetup{tile-set=cj}\mjtiles{c[ps]}' 32
check_pages 'custom redefine alias' \
  '\mjdeftile{rj}{page=14}\mjdeftile{rj}{alias=1z}\mjtiles{c[rj]}' 28
check_pages 'custom redefine page' \
  '\mjdeftile{rj}{alias=1z}\mjdeftile{rj}{page=14}\mjtiles{c[rj]}' 14

echo
echo "page-rendering cases: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
