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
check 'back colour msg default' '' '\mjsetup{back-color=chartreuse}' 0 'default' ''
check 'locale unknown key' '' '\mjsetlocale{bogus=ignored}' 0 "Unknown localisation key 'bogus' for i18n" ''
check 'locale bare key'  '' '\mjsetlocale{barekey}' 0 "Unknown localisation key 'barekey' for i18n" ''
check 'getcontext no ctx' '' '\mjgetcontext{round-wind}' 1 'in this context' ''
check 'getcontext unknown' '' '\mjgetcontext{bogus}' 1 "Unknown key 'bogus' for" ''
check 'getcontext bad ctx' '' '\begin{mjtable}self-wind=east, panel={rows={round}, round-text={\mjgetcontext{stat-number}}}\end{mjtable}' 1 'in this context' ''
check 'mjgetlocale unknown' '' '\mjgetlocale{bogus}' 1 "Unknown i18n key 'bogus'" ''

# --- \mjget contract ------------------------------------------------------
check 'mjget inline-raise' '' '\mjget{inline-raise}' 0 '' 'Package mahjongkit Error'
check 'mjget inline-align' '' '\mjget{inline-align}' 0 '' 'Package mahjongkit Error'
check 'mjget inline-drop' '' '\mjget{inline-drop}' 0 '' 'Package mahjongkit Error'
check 'mjget trimmed key' '' '\edef\x{\mjget{ inline-raise }}\edef\y{\mjget{inline-raise}}\ifx\x\y\typeout{MJGET-TRIM-OK}\else\typeout{MJGET-TRIM-FAIL}\fi' 0 'MJGET-TRIM-OK' 'MJGET-TRIM-FAIL'
check 'inline-align bad' '' '\mjsetup{inline-align=bogus}' 1 "Key 'mahjongkit/inline-align' accepts only a fixed set of" ''
check 'stick-style bad' '' '\mjsetup{stick-style=bogus}' 1 "Key 'mahjongkit/stick-style' accepts only a fixed set of" ''
check 'mjget unknown'    '' '\mjget{bogus}' 1 "Unknown configuration key 'bogus'" ''
check 'mjget edef unknown' '' '\edef\x{\mjget{bogus}}' 1 "Unknown configuration key 'bogus'" ''
check 'mjget write-only' '' '\mjget{tile-bg}' 1 "Unknown configuration key 'tile" ''
check 'mjsetup unknown'  '' '\mjsetup{bogus=1}' 1 "Unknown configuration key 'bogus'" ''
check 'old take-pdf key' '' '\mjsetup{take-pdf=mahjongkit-tile-bodies.pdf}' 1 "Unknown configuration key 'take-pdf'" ''
check 'old take-face-pdf key' '' '\mjsetup{take-face-pdf=mahjongkit-face-overlays.pdf}' 1 "Unknown configuration key 'take-face-pdf'" ''
check 'river unknown key' '' '\mjriver[bogus=1]{1m}' 1 "Unknown configuration key 'bogus'" ''
check 'moves unknown key' '' '\begin{mjrecord}bogus=1\end{mjrecord}' 1 "Unknown configuration key 'bogus'" ''
check 'tabletop unknown key' '' '\begin{mjtable}bogus=1\end{mjtable}' 1 "Unknown configuration key 'bogus'" ''
check 'tabletop tiles unknown key' '' '\begin{mjtable}tiles={bogus=1}\end{mjtable}' 1 "Unknown configuration key 'bogus'" ''
check 'tabletop tiles bare key' '' '\begin{mjtable}tiles={bogus}\end{mjtable}' 1 "Unknown configuration key 'bogus'" ''
check 'player unknown key' '' '\begin{mjtable}self={bogus=1}\end{mjtable}' 1 "Unknown configuration key 'bogus'" ''
check 'old flat key'      '' '\begin{mjtable}view=east\end{mjtable}' 1 "Unknown configuration key 'view'" ''
check 'old table key'     '' '\begin{mjtable}table={tile-height=1ex}\end{mjtable}' 1 "Unknown configuration key 'tile-height'" ''
check 'old player key'    '' '\begin{mjtable}self={label=E}\end{mjtable}' 1 "Unknown configuration key 'label'" ''
check 'old round shorthand' '' '\begin{mjtable}round=1\end{mjtable}' 1 'Unknown' ''
check 'circnum trimmed'  '' '\mjcircnum{ 1 }' 0 '' 'Package mahjongkit Error'

# --- inline optionals, dimensions, and line breaking ---------------------
check 'mjtiles empty opt' '' '\mjtiles[]{1m}' 0 '' 'Package mahjongkit Error'
check 'mjtiles space opt' '' '\mjtiles[ ]{1m}' 0 '' 'Package mahjongkit Error'
check 'mjhand empty opt' '' '\mjhand[]{1m}' 0 '' 'Package mahjongkit Error'
check 'mjhand expr dim' '' '\mjhand[2ex+5pt]{1m}' 0 '' 'Package mahjongkit Error'
check 'hand expr width' '' '\ExplSyntaxOn\dim_set:Nn \l_tmpa_dim {2ex+5pt}\setbox0=\hbox{\__mahjongkit_tiles:nn {2ex+5pt}{1m}}\setbox2=\hbox{\__mahjongkit_tiles:nn {\l_tmpa_dim}{1m}}\ifdim\wd0=\wd2\iow_term:n {HAND-EXPR-WIDTH-OK}\else\iow_term:n {HAND-EXPR-WIDTH-FAIL}\fi\ExplSyntaxOff' 0 'HAND-EXPR-WIDTH-OK' 'HAND-EXPR-WIDTH-FAIL'
check 'mjtiles raise linebreak' '\mjsetup{inline-raise=1pt}' '\parbox{120pt}{\mjtiles{1m,2m,3m,4m,5m,6m,7m,8m,9m,1p,2p,3p,4p,5p,6p}}' 0 '' 'Overfull \hbox'
check 'mjtiles auto linebreak' '\mjsetup{inline-align=auto,inline-height=0.95em,inline-drop=0.1em}' '\parbox{120pt}{\mjtiles{1m,2m,3m,4m,5m,6m,7m,8m,9m,1p,2p,3p,4p,5p,6p}}' 0 '' 'Overfull \hbox'
check 'mjtiles raise fill' '\mjsetup{inline-raise=1pt}' '\hbox to 200pt{\mjtiles{1m//2m}}' 0 '' 'Underfull \hbox'

# --- tile sets ------------------------------------------------------------
check 'tileset blank'    '' '\mjdeftileset{}{tile-pdf=x.pdf}' 1 'Tile set name cannot be blank' ''
check 'tileset bad name' '' '\mjdeftileset{1bad}{tile-pdf=x.pdf}' 1 'Invalid tile set name' ''
check 'tileset no pdf'   '' '\mjdeftileset{ok}{aspect-ratio=0.7}' 1 "missing required 'tile-pdf'" ''
check 'tileset bad ratio' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=abc}' 1 "Invalid aspect-ratio 'abc'" ''
check 'tileset zero ratio' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=1/0}' 1 'Invalid aspect-ratio' 'Invalid operation'
check 'tileset zero denom' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=17.4pt/0pt}' 1 'Invalid aspect-ratio' 'Invalid operation'
check 'tileset lone length' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, aspect-ratio=0.5mm}' 1 'Invalid aspect-ratio' ''
check 'tileset bad page' '\mjdeftileset{pm}{tile-pdf=mahjongkit-tiles-jp.pdf, page-map={1m=abc}}' '\mjsetup{tile-set=pm}' 1 'Invalid page-map entry' ''
check 'tileset unknown key' '' '\mjdeftileset{ok}{tile-pdf=mahjongkit-tiles-jp.pdf, bogus=1}' 1 "Unknown configuration key 'bogus'" ''
check 'tileset unknown'  '' '\mjsetup{tile-set=bogus}' 1 "Unknown tile set 'bogus'" ''
check 'render unknown'   '\mjdeftileset{only}{tile-pdf=mahjongkit-tiles-jp.pdf, page-map={1m=1}}\mjsetup{tile-set=only}' '\mjtiles{2m}' 0 "Tile '2m' not found in the tile page map" ''

# --- custom tile declarations --------------------------------------------
check 'tile invalid name' '\mjdeftile{bad-name}{alias=1m}' '' 1 'Invalid custom tile name' ''
check 'tile digit start'  '\mjdeftile{1bad}{alias=1m}' '' 1 'Invalid custom tile name' ''
check 'tile reserved name' '\mjdeftile{E}{alias=1m}' '' 1 'conflicts with a built-in' ''
check 'tile reserved joker' '\mjdeftile{Jok}{alias=1m}' '' 1 'conflicts with a built-in' ''
check 'tile both options' '\mjdeftile{joker}{alias=1m, page=1}' '' 1 "cannot set both 'alias'" ''
check 'tile bad page'     '\mjdeftile{joker}{page=abc}' '' 1 "Invalid page 'abc'" ''
check 'tile zero page'    '\mjdeftile{joker}{page=0}' '' 1 "Invalid page '0'" ''
check 'tile bad alias'    '\mjdeftile{joker}{alias=bad-name}' '' 1 "Invalid alias target 'bad-name'" ''
check 'tile unknown key'  '\mjdeftile{joker}{bogus=1}' '' 1 "Unknown configuration key 'bogus'" ''
check 'tile set no page'  '\mjdeftile{joker}{tile-set=jp}' '' 1 "can only use 'tile-set'" ''
check 'tile set unknown'  '\mjdeftile{joker}{page=1,tile-set=bogus}' '' 1 "Unknown tile set 'bogus'" ''
check 'tile missing definition' '' '\mjdeftile{joker}{}' 1 "must set 'alias' or 'page'" ''
check 'tile empty alias' '' '\mjdeftile{joker}{alias=}' 1 "must set 'alias' or 'page'" ''
check 'tile bad alias digit' '' '\mjdeftile{joker}{alias=1bad}' 1 "Invalid alias target '1bad'" ''
check 'tile bad alias embedded' '' '\mjdeftile{joker}{alias=a?b}' 1 "Invalid alias target 'a?b'" ''
check 'tile page overflow' '' '\mjdeftile{joker}{page=999999999999}' 1 "Invalid page '999999999999'" 'Number too big'
check 'tileset page overflow' '' '\mjdeftileset{bad}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={1m=999999999999}}\mjsetup{tile-set=bad}' 1 "Invalid page-map entry '1m=999999999999'" 'Number too big'
check 'tileset unknown key' '' '\mjdeftileset{bad}{tile-pdf=mahjongkit-tiles-jp.pdf,bogus=1}' 1 "Unknown configuration key 'bogus'" ''
check 'tile render unknown' '\mjdeftile{joker}{alias=notmapped}' '\mjtiles{c[joker]}' 0 "Tile 'c[joker]' not found in the tile page" ''
check 'tile alias cycle'  '\mjdeftile{loop}{alias=loop}' '\mjtiles{c[loop]}' 0 'Custom tile alias cycle detected' ''
check 'tile redefined warning' '\mjdeftile{joker}{alias=1z}\mjdeftile{joker}{page=1}' '' 0 'was already mapped; replacing' ''
check 'tile stack wrapper' '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={c[joker]=32}}\mjsetup{tile-set=cj}' '\mjtiles{5[joker]5p}' 0 'in a stack top must be written' ''
check 'page-map bare custom' '\mjdeftileset{cj}{tile-pdf=mahjongkit-tiles-jp.pdf,page-map={joker=32}}\mjsetup{tile-set=cj}' '\mjtiles{c[joker]}' 1 'not a built-in tile name' ''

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
check 'red question'     '' '\mjtiles{r?}' 0 'Bad literal:r?' ''
check 'incomplete cs'    '' '\mjtiles{1m\mjesc}' 0 'missing its argument at end of' ''

# --- moves / record boundaries -------------------------------------------
check 'moves columns invalid' '' '\begin{mjrecord}layout={columns=-3}\end{mjrecord}' 0 "Invalid 'layout.columns' value '-3'" ''
check 'moves columns invalid text' '' '\begin{mjrecord}layout={columns=abc}\end{mjrecord}' 0 "Invalid 'layout.columns' value 'abc'" ''
check 'moves columns zero' '' '\begin{mjrecord}layout={columns=0}\end{mjrecord}' 0 "Invalid 'layout.columns' value '0'" ''
check 'moves columns overflow' '' '\begin{mjrecord}layout={columns=12345678901234567890}\end{mjrecord}' 0 "Invalid 'layout.columns' value" 'Number too big'
check 'moves columns leading zero' '' '\begin{mjrecord}layout={columns=0003}\end{mjrecord}' 0 '' "Invalid 'layout.columns'"
check 'moves row-stretch zero' '' '\begin{mjrecord}layout={row-stretch=0}\end{mjrecord}' 0 "Invalid 'layout.row-stretch' value '0'" ''
check 'moves row-stretch negative' '' '\begin{mjrecord}layout={row-stretch=-0.5}\end{mjrecord}' 0 "Invalid 'layout.row-stretch' value '-0.5'" ''
check 'moves row-stretch text' '' '\begin{mjrecord}layout={row-stretch=abc}\end{mjrecord}' 0 "Invalid 'layout.row-stretch' value 'abc'" ''
check 'moves row-stretch empty' '' '\begin{mjrecord}layout={row-stretch=}\end{mjrecord}' 0 "Invalid 'layout.row-stretch' value ''" ''
check 'moves row-stretch valid' '' '\begin{mjrecord}deal=123m, layout={row-stretch=0.5}\end{mjrecord}' 0 '' "Invalid 'layout.row-stretch'"
check 'moves row-stretch leading dot' '' '\begin{mjrecord}deal=123m, layout={row-stretch=.5}\end{mjrecord}' 0 '' "Invalid 'layout.row-stretch'"
check 'moves columns expanded' '' '\begin{mjrecord}draw={1m,2m,3m}, layout={columns=2}\end{mjrecord}' 0 'using 3 columns' ''
check 'moves notes key out' '' '\begin{mjrecord}notes={99={x}}\end{mjrecord}' 0 "notes key '99'" ''
check 'moves notes key bare' '' '\begin{mjrecord}notes={4}\end{mjrecord}' 0 "notes key '4'" ''
check 'moves old init key' '' '\begin{mjrecord}init=123m\end{mjrecord}' 1 "Unknown configuration key 'init'" ''
check 'moves old note key' '' '\begin{mjrecord}note={1={x}}\end{mjrecord}' 1 "Unknown configuration key 'note'" ''
check 'moves old maxcols key' '' '\begin{mjrecord}maxcols=3\end{mjrecord}' 1 "Unknown configuration key 'maxcols'" ''
check 'moves old tile-height key' '' '\begin{mjrecord}tile-height=2ex\end{mjrecord}' 1 "Unknown configuration key 'tile-height'" ''
check 'moves old turn-markers key' '' '\begin{mjrecord}turn-markers={6}\end{mjrecord}' 1 "Unknown configuration key 'turn-markers'" ''
check 'record local label unknown' '' '\begin{mjrecord}deal=123m, labels={bogus=ignored}\end{mjrecord}' 0 'for record' ''
check 'record local mark unknown' '' '\begin{mjrecord}deal=123m, marks={bogus=ignored}\end{mjrecord}' 0 'for record' ''
check 'old mjtabletop command' '' '\mjtabletop{self-wind=east}' 1 'Undefined control sequence' ''
check 'old mjmoves command' '' '\mjmoves{deal=123m}' 1 'Undefined control sequence' ''
check 'old recordnames command' '' '\mjsetrecordnames{draw=Draw}' 1 'Undefined control sequence' ''
check 'old recordmarks command' '' '\mjsetrecordmarks{tenpai={T}}' 1 'Undefined control sequence' ''
check 'old record mark label key' '' '\mjsetlocale{label/record/chii=Chii}' 0 'label/record/chii' ''
check 'old record note label key' '' '\mjsetlocale{label/record/note=X}' 0 'label/record/note' ''

# --- top-view warnings ----------------------------------------------------
check 'bad players'      '' '\begin{mjtable}players=5\end{mjtable}' 0 'must be 3 or 4 (5 given)' ''
check 'bad players text' '' '\begin{mjtable}players=abc\end{mjtable}' 0 "'players' must be 3 or 4 (abc given); assuming 4." ''
check 'bad players overflow' '' '\begin{mjtable}players=12345678901234567890\end{mjtable}' 0 "must be 3 or 4" 'Number too big'
check 'bad round number' '' '\begin{mjtable}round={number=abc}\end{mjtable}' 0 "Invalid 'round.number' value 'abc'" 'Missing number'
check 'bad round number overflow' '' '\begin{mjtable}round={number=12345678901234567890}\end{mjtable}' 0 "Invalid 'round.number' value" 'Number too big'
check 'bad round number negative' '' '\begin{mjtable}round={number=-1}\end{mjtable}' 0 "Invalid 'round.number' value '-1'" ''
check 'bad rest base negative' '' '\begin{mjtable}rest={base=-2}\end{mjtable}' 0 "Invalid 'rest.base' value '-2'" ''
check 'bad hand count negative' '' '\begin{mjtable}self={hand-count=-1}\end{mjtable}' 0 "Invalid 'hand-count' value '-1'" ''
check 'record note macro value' '\def\foo{FOO}' '\begin{mjrecord}deal=1m,draw={1m},discard={1m},final=1m,notes={3={\foo}}\end{mjrecord}' 0 '' 'Undefined control sequence'
check 'panel label macro value' '\def\foo{FOO}' '\begin{mjtable}self-wind=east,self={hand=1m,panel-label={\foo}}\end{mjtable}' 0 '' 'Undefined control sequence'
check 'circnum macro' '' '\mjcircnum{\foo}' 1 "Invalid argument '\foo" 'Undefined control sequence'
check 'mjget macro key' '\def\foo{bar}' '\edef\x{\mjget{\foo}}' 1 "Unknown configuration key '\foo'" 'Undefined control sequence'
check 'bad honba' '' '\begin{mjtable}counters={honba=abc}\end{mjtable}' 0 "Invalid 'counters.honba' value 'abc'" 'Missing number'
check 'bad kyoutaku' '' '\begin{mjtable}counters={kyoutaku=abc}\end{mjtable}' 0 "Invalid 'counters.kyoutaku' value 'abc'" 'Missing number'
check 'bad rest base' '' '\begin{mjtable}rest={base=abc}\end{mjtable}' 0 "Invalid 'rest.base' value 'abc'" 'Missing number'
check 'bad hand count' '' '\begin{mjtable}self={hand-count=abc}\end{mjtable}' 0 "Invalid 'hand-count' value 'abc'" 'Missing number'
check 'bad self-wind'    '' '\begin{mjtable}self-wind=bogus\end{mjtable}' 0 "Unknown 'self-wind'" ''
check 'bad round wind'   '' '\begin{mjtable}round={wind=bogus}\end{mjtable}' 0 "Unknown 'round.wind'" ''
check 'bad dealer'       '' '\begin{mjtable}first-dealer-marker=bogus\end{mjtable}' 0 "Unknown 'first-dealer-marker'" ''
check 'bad panel row'    '' '\begin{mjtable}panel={rows={bogus}}\end{mjtable}' 0 "Unknown 'panel.rows' entry 'bogus'" ''
check 'bad counter display' '' '\begin{mjtable}panel={counter-display=bogus}\end{mjtable}' 0 "Unknown 'panel.counter-display'" ''
check 'bad hand state'   '' '\begin{mjtable}self={hand-state=bogus}\end{mjtable}' 0 "Unknown 'hand-state' value 'bogus'" ''
check 'covered removed'  '' '\begin{mjtable}self={hand-state=covered}\end{mjtable}' 0 "Unknown 'hand-state' value 'covered'" ''
check 'hidden muted'     '' '\begin{mjtable}self={hand-state=hidden, hand-muted=true}\end{mjtable}' 0 "hand-muted=true has no effect" ''
check 'bad outer layout' '' '\begin{mjtable}table={outer-label-layout=bogus}\end{mjtable}' 0 "Unknown 'table.outer-label-layout'" ''
check 'back conflict'    '' '\begin{mjtable}tiles={back-color=red, back-image=mahjongkit-tile-bodies.pdf}\end{mjtable}' 1 'choose one' ''
check 'text row hidden'  '' '\begin{mjtable}panel={text={Hello}}\end{mjtable}' 0 'The panel text was set' ''
check 'round text hidden' '' '\begin{mjtable}panel={rows={text}, text={Hello}, round-text={R}}\end{mjtable}' 0 'The panel round text was set' ''
check 'too many dora'    '' '\begin{mjtable}dora-indicators={1m,2m,3m,4m,5m,6m}\end{mjtable}' 0 'More than five dora indicators (6 given)' ''
check 'too many dora text' '' '\begin{mjtable}dora-indicators={1m,2m,3m,4m,5m,6m}, panel={rows={text}, text={X}}\end{mjtable}' 0 'More than five dora indicators (6 given)' ''
check 'too many uradora' '' '\begin{mjtable}uradora-indicators={1m,2m,3m,4m,5m,6m,7m}\end{mjtable}' 0 'More than five uradora indicators (7 given)' ''
check 'seat conflict'    '' '\begin{mjtable}self-wind=east, self={panel-label=S}\end{mjtable}' 0 "label 'S'" ''
check 'width and scale'  '' '\begin{mjtable}table={fit={width=1cm, scale=2}}\end{mjtable}' 1 'give only one' ''
check 'sanma dealer'     '' '\begin{mjtable}players=3, self-wind=east, first-dealer-marker=prev\end{mjtable}' 0 'first-dealer marker resolved to the' ''
check 'sanma north'      '' '\begin{mjtable}players=3, self-wind=north\end{mjtable}' 0 "'self-wind=north' is not available" ''

echo
echo "API/diagnostic cases: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
