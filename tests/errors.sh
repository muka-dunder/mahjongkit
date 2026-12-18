#!/bin/bash
# Public API and diagnostic boundary tests.
#
# Each case runs in its own temporary document; the expected exit status and
# log substrings catch low-level TeX errors and broken message formatting.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
pass=0

check() { # name preamble body want_rc want_have want_not
  local name="$1" preamble="$2" body="$3" want_rc="$4" want_have="$5" want_not="$6"
  cat > "$TMP/t.tex" <<EOF
\documentclass{article}
\usepackage{mahjongkit}
$preamble
\begin{document}
$body
\end{document}
EOF
  ( cd "$ROOT" && TEXINPUTS="$ROOT:" timeout 30 xelatex -interaction=nonstopmode \
      -output-directory="$TMP" "$TMP/t.tex" >/dev/null 2>&1 )
  local rc=$?
  local log="$TMP/t.log"
  if [ ! -f "$log" ]; then
    echo "FAIL  $name (no log: xelatex died)"; fail=$((fail+1)); return
  fi
  local why=""
  local flat="$TMP/flat.log"
  tr '\n' ' ' < "$log" > "$flat"
  [ "$rc" = "$want_rc" ] || why="exit $rc != $want_rc"
  if [ -z "$why" ] && [ -n "$want_have" ] && ! grep -qF -- "$want_have" "$flat"; then
    why="missing \"$want_have\""
  fi
  if [ -z "$why" ] && [ -n "$want_not" ] && grep -qF -- "$want_not" "$flat"; then
    why="unexpected \"$want_not\""
  fi
  if [ -z "$why" ]; then
    pass=$((pass+1)); printf 'ok    %-28s\n' "$name"
  else
    fail=$((fail+1)); printf 'FAIL  %-28s %s\n' "$name" "$why"
  fi
}

# --- auxiliary commands ---------------------------------------------------
check 'circnum 0'        '' '\mjcircnum{0}' 1 "Invalid argument '0'" ''
check 'circnum 10'       '' '\mjcircnum{10}' 1 "Invalid argument '10'" ''
check 'circnum text'     '' '\mjcircnum{abc}' 1 "Invalid argument 'abc'" 'Missing number'
check 'stick unknown'    '' '\mjstick{bogus}' 0 'Unknown stick denomination' ''
check 'wind unknown'     '' '\mjwind{X}' 0 'Unknown wind direction' ''
check 'recordmark bad'   '' '\mjrecordmark{zz}' 0 'Unknown record mark code' ''
check 'back colour bad'  '' '\mjsetup{back-color=chartreuse}' 0 'Unknown back colour' ''

# --- \mjget contract ------------------------------------------------------
check 'mjget unknown'    '' '\mjget{bogus}' 1 'Unknown configuration key' ''
check 'mjget edef unknown' '' '\edef\x{\mjget{bogus}}' 1 'Unknown configuration key' ''
check 'mjget write-only' '' '\mjget{tile-bg}' 1 "Unknown configuration key 'tile" ''
check 'mjsetup unknown'  '' '\mjsetup{bogus=1}' 1 'Unknown configuration key' ''
check 'river unknown key' '' '\mjriver[bogus=1]{1m}' 1 'Unknown configuration key' ''
check 'moves unknown key' '' '\mjmoves[bogus=1]{}' 1 'Unknown configuration key' ''
check 'tabletop unknown key' '' '\mjtabletop[bogus=1]' 1 'Unknown configuration key' ''
check 'player unknown key' '' '\mjtabletop[self={bogus=1}]' 1 'Unknown configuration key' ''
check 'circnum trimmed'  '' '\mjcircnum{ 1 }' 0 '' 'Package mahjongkit Error'

# --- tile sets ------------------------------------------------------------
check 'tileset blank'    '' '\mjdeftileset{}{tile-pdf=x.pdf}' 1 'Tile set name cannot be blank' ''
check 'tileset bad name' '' '\mjdeftileset{1bad}{tile-pdf=x.pdf}' 1 'Invalid tile set name' ''
check 'tileset no pdf'   '' '\mjdeftileset{ok}{aspect-ratio=0.7}' 1 "missing required 'tile-pdf'" ''
check 'tileset bad ratio' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=abc}' 1 "Invalid aspect-ratio 'abc'" ''
check 'tileset zero ratio' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=1/0}' 1 'Invalid aspect-ratio' 'Invalid operation'
check 'tileset zero denom' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=17.4pt/0pt}' 1 'Invalid aspect-ratio' 'Invalid operation'
check 'tileset lone length' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=0.5mm}' 1 'Invalid aspect-ratio' ''
check 'tileset bad page' '\mjdeftileset{pm}{tile-pdf=mahjongkit-tiles-jp.pdf, page-map={1m=abc}}' '\mjsetup{tile-set=pm}' 1 'Invalid page-map entry' ''
check 'tileset unknown key' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, bogus=1}' 1 'Unknown configuration key' ''
check 'tileset unknown'  '' '\mjsetup{tile-set=bogus}' 1 "Unknown tile set 'bogus'" ''
check 'render unknown'   '\mjdeftileset{only}{tile-pdf=mahjongkit-tiles-jp.pdf, page-map={1m=1}}\mjsetup{tile-set=only}' '\mjtiles{2m}' 0 "Tile '2m' not found in the tile page map" ''

# --- parser diagnostics ---------------------------------------------------
check 'group braces'     '' '\mjtiles{{1m}}' 1 'Group braces are not part' ''
check 'unknown cs'       '' '\mjtiles{\foo}' 1 'Unknown CS in MPSZ' ''
check 'unclosed annot'   '' '\mjtiles{"A1m}' 0 'Annotation was never closed' ''
check 'unclosed bracket' '' '\mjtiles{1m[}' 0 'Custom stack was never closed' ''
check 'unclosed gray'    '' '\mjtiles{<1m}' 0 "Gray region '<' was never closed" ''
check 'unclosed skip'    '' '\mjtiles{(1m}' 0 "Skip-suppression region '(' was never closed" ''
check 'stray gray close' '' '\mjtiles{1m>}' 0 'Unmatched closing' ''
check 'stray skip close' '' '\mjtiles{1m)}' 0 'Unmatched closing' ''
check 'dangling decor'   '' '\mjtiles{"A",1m}' 0 'Annotation or style before' ''
check 'dangling quad'    '' '\mjtiles{"A"\quad1m}' 0 'Annotation or style before' ''
check 'dangling suit'    '' '\mjtiles{1-m2m}' 0 "Annotation or style before 'm'" ''
check 'dangling eof'     '' '\mjtiles{1m"A"}' 0 "Annotation or style before 'end of input'" ''
check 'incomplete cs'    '' '\mjtiles{1m\mjesc}' 0 'missing its argument at end of' ''

# --- moves boundaries -----------------------------------------------------
check 'moves negative maxcols' '' '\mjmoves[maxcols=-3]{}' 0 'maxcols -3 is too small' 'using 0 columns'

# --- top-view warnings ----------------------------------------------------
check 'bad players'      '' '\mjtabletop[players=5]' 0 'must be 3 or 4 (5 given)' ''
check 'bad view'         '' '\mjtabletop[view=bogus]' 0 "Unknown 'view' value 'bogus'" ''
check 'bad round wind'   '' '\mjtabletop[round-wind=bogus]' 0 "Unknown 'round-wind' value 'bogus'" ''
check 'bad dealer'       '' '\mjtabletop[dealer=bogus]' 0 "Unknown 'dealer' value 'bogus'" ''
check 'too many dora'    '' '\mjtabletop[dora={1m,2m,3m,4m,5m,6m}]' 0 'More than five dora indicators (6 given)' ''
check 'too many dora center' '' '\mjtabletop[center-text={X},dora={1m,2m,3m,4m,5m,6m}]' 0 'More than five dora indicators (6 given)' ''
check 'seat conflict'    '' '\mjtabletop[view=east,self={seat-label=S}]' 0 "seat-label 'S'" ''
check 'width and scale'  '' '\mjtabletop[width=1cm,scale=2]' 0 "Both 'width' and 'scale'" ''
check 'sanma dealer'     '' '\mjtabletop[players=3,view=east,dealer=prev]' 0 'dealer resolved to the empty North' ''

echo
echo "API/diagnostic cases: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
