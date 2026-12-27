#!/bin/bash
# Tokenizer state-machine edge cases.
#
# Each case: body | expected exit code | must-match in log | must-not-match
# ("" = no requirement).  A case fails the suite if any field disagrees.
#
# Run from the package directory (make edge runs it that way).
set -u
TEXDIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
pass=0

check() { # name body want_rc want_have want_not
  local name="$1" body="$2" want_rc="$3" want_have="$4" want_not="$5"
  cat > "$TMP/t.tex" <<EOF
\documentclass{article}
\usepackage{mahjongkit}
\begin{document}
\mjtiles{$body}
\end{document}
EOF
  ( cd "$TEXDIR" && TEXINPUTS=".:" timeout 30 xelatex -interaction=nonstopmode \
      -output-directory="$TMP" "$TMP/t.tex" >/dev/null 2>&1 )
  local rc=$?
  local log="$TMP/t.log"
  [ -f "$log" ] || { echo "FAIL  $name (no log: xelatex died)"; fail=$((fail+1)); return; }
  local why=""
  [ "$rc" = "$want_rc" ] || why="exit $rc != $want_rc"
  if [ -z "$why" ] && [ -n "$want_have" ] && ! grep -qF -- "$want_have" "$log"; then
    why="missing \"$want_have\""
  fi
  if [ -z "$why" ] && [ -n "$want_not" ] && grep -qF -- "$want_not" "$log"; then
    why="unexpected \"$want_not\""
  fi
  if [ -z "$why" ]; then
    pass=$((pass+1)); printf 'ok    %-22s %s\n' "$name" "$body"
  else
    fail=$((fail+1)); printf 'FAIL  %-22s %-14s %s\n' "$name" "$body" "$why"
  fi
}

W='Package mahjongkit Warning'
E='Package mahjongkit Error'
NOSUIT='without a closing suit'
NOSUITV='without a preceding value'
BAD='Bad literal'

# --- red values and suits -------------------------------------------------
check 'r1m'            'r1m'                        0 '' ''
check 'r9s'            'r9s'                        0 '' ''
check 'r1z'            'r1z'                        0 '' ''
check 'all nine'       'r1m r2p r3s r4m r5p r6s r7m r8p r9s' 0 '' ''
check 'adjacent'       'r1mr2mr3m'                  0 '' ''
check 'mixed plain'    'r1m2m3m'                    0 '' ''
check 'zero'           '0m 0p 0s 00m'               0 '' ''
check 'veiled red'     '<r1m r9s>'                  0 '' 'Unknown character'

# --- honor literals (new) ------------------------------------------------
check 'rE'             'rE'                         0 '' ''
check 'rS rW rN'       'rS rW rN'                   0 '' ''
check 'rG rR rWh'      'rG rR rWh'                  0 '' ''
check 'veiled honors'  '<rE rW rWh>'                0 '' 'Unknown character'
check 'rWh adjacency'  'rWh rW rWh'                 0 '' ''
check 'rW vs rWh'      'rWrWh'                      0 '' ''

# --- what must still be rejected ----------------------------------------
check 'lone r'         'r'                          0 "$W" ''
check 'lone r reported' 'r'                         0 'Bad literal:r' ''
check 'lone 1'         '1'                          1 "$E" ''
check 'digit+junk'     '1x'                         1 "$NOSUIT" ''
check 'red+junk'       'r1x'                        1 "$NOSUIT" ''
check 'open bracket'   '5['                         1 "$NOSUIT" ''
check 'literal+suit'   'rEz'                        1 "$NOSUITV" ''
check 'bad literal rX' 'rX'                         0 'Bad literal:rX' ''
check 'bad literal QX' 'QX'                         0 'Bad literal:Q' ''
check 'W then X (valid)' 'WX'                       0 '' "$BAD"
check 'double r'       'rr1m'                       0 'Bad literal:rr' ''
check 'rCq'            'rCq'                        0 'Bad literal:rC' ''

# --- longest-prefix recovery when a literal is cut mid-string ------------
# Sp is not a literal, but S is: recover S, then report the stray p suit.
# (Exit 1 is the suit error; no "Bad literal" may be reported for Sp.)
check 'mid literal Sp5m'    'Sp5m'                  1 "$E" "$BAD"
check 'mid literal Spquad5m' 'Sp\quad5m'            1 "$E" "$BAD"

# --- separators and spacing CS cannot interrupt a value block ------------
# A value block is <value>+ <suit>; a separator here must be reported (and
# must never be silently dropped, which would merge two blocks).
check 'sep in block'    '345;m'                    1 "$E" ''
check 'colon in block'  '1:2m'                     1 "$E" ''
check 'literal in block' '12Em'                    1 'finish the value' ''
check 'quad in block'   '1\quad2m'                 1 "$E" ''
check 'hspace in block' '1\hspace{1em}2m'          1 "$E" ''
check 'mjesc in block'  '1\mjesc{+}2m'             1 "$E" ''
check 'sep after suit'  '123m,456p'                0 '' ''

# --- things that must be tolerated silently ------------------------------
check 'junk after lit' 'rWhx'                       0 'Unknown character' "$BAD"
check 'unknown char'   'q'                          0 'Unknown character' "$BAD"
check 'bare g'         'g'                          0 'Unknown character' ''
check 'angle block'    '<r1m>'                      0 '' ''
check 'separators'     'r1m;r2m:r3m'                0 '' ''
check 'tab and space'  'r1m	r2m'                   0 '' ''
check 'Cq red'         'Cqr1m'                      0 '' ''
check 'flowers 1f-8f'  '1f2f3f4f5f6f7f8f'           0 '' ''
check 'CqSp fallback'  'CqSp'                       1 "$NOSUITV" 'Bad literal'
check 'CqWi fallback'  'CqWi'                       0 'Unknown character' 'Bad literal'
check 'Cq bad suit'    'Cq5x'                       0 'Incomplete CQ' 'not found'
check 'brackets'       '5[r5p]55p'                  0 '' 'Unknown character'
check 'stray rbracket' '1m]2m'                     0 'Unknown character' ''
check 'unclosed bracket' '1m['                     0 'never closed' ''
check 'unclosed veil'  '<1m'                      0 'never closed' ''
check 'unclosed skip'    '(1m'                      0 'never closed' ''
check 'stray gray close' '1m>'                      0 'Unmatched closing' ''
check 'stray skip close' '1m)'                      0 'Unmatched closing' ''
check 'nested gray'      '<<1m>>'                   0 '' 'never closed'
check 'nested skip'      '(123m(456p)789s)'         0 '' 'never closed'
check 'dangling sep'     '"A",1m'                   0 'Annotation or style before' ''
check 'dangling Cq'      '-Cq5p1m'                  0 'Annotation or style before' ''
check 'dangling quad'    '"A"\quad1m'               0 'Annotation or style before' ''
check 'dangling hspace'  '"A"\hspace{1em}1m'        0 'Annotation or style before' ''
check 'dangling suit'    '1-m2m'                    0 "Annotation or style before 'm'" ''
check 'dangling eof'     '1m"A"'                    0 "Annotation or style before 'end of input'" ''
check 'incomplete esc'   '1m\mjesc'                 0 'missing its argument at end of' ''
check 'incomplete hspace' '1m\hspace'               0 'missing its argument at end of' ''
check 'nested veil mid'  '<<1m>2m>3m'               0 '' 'Unmatched closing'
check 'Cq tail W'        'CqSW'                     0 '' 'Bad literal'
check 'Cq tail Q'        'CQSQ'                     0 'Bad literal:Q' ''
check 'empty mjesc arg'  '1p\mjesc{}2p'            0 '' ''

# --- custom tile syntax c[...] boundary cases -----------------------------
check 'custom basic'       'c[joker]'                0 '' 'Bad literal'
check 'custom unclosed'    'c[joker'                 0 'never closed' ''
check 'custom unclosed eof' 'c['                      0 'never closed' ''
check 'custom lone c'      'c'                       0 "must be followed by '['" ''
check 'custom needs bracket' 'cE'                    0 "must be followed by '['" ''
check 'custom empty'       'c[]'                     0 'has an empty name' ''
check 'custom blank name'  'c[ ]'                    0 'has an empty name' ''
check 'custom digit start' 'c[1bad]'                 0 'Invalid custom tile name' ''
check 'custom hyphen name' 'c[jo-ker]'               0 'Invalid custom tile name' ''
check 'custom digit inside' 'c[joker_2]'             0 '' 'Invalid custom tile name'
check 'custom reserved name' 'c[E]'                  0 "Tile 'c[E]' not found" ''
check 'custom reserved red' 'c[r5p]'                 0 "Tile 'c[r5p]' not found" ''
check 'custom adjacent E'  'c[joker]E'               0 '' 'Bad literal'
check 'custom adjacent 9m' 'c[joker]9m'              0 '' 'Bad literal'
check 'custom in block'    '1c[joker]m'              1 'inside a value block' ''
check 'custom quoted'      '"c[joker]"1m'            0 '' 'Custom tile'
check 'custom cq'          'Cqc[joker]'              0 '' 'Incomplete CQ'
check 'custom cq unclosed' 'Cqc[joker'               0 'never closed' 'Incomplete CQ'
check 'custom nested stack' '5[c[joker]]5p'          0 '' 'never closed'
check 'custom stack invalid' '5[c[bad-name]]5p'     0 'Invalid custom tile name' ''
check 'custom stack cs'      '5[\foo]5p'              0 'Bad literal:\foo' 'Undefined control sequence'
check 'custom stack quad'    '5[\quad]5p'             0 'Bad literal:\quad' ''
check 'custom stack par'     '5[\par]5p'              0 'Bad literal:\par' ''
check 'custom stack unclosed' '5[c[joker]5p'         1 'Custom stack was never closed' ''
check 'custom stray close' 'c[joker]]'               0 "Unknown character ']'" ''
check 'custom cs interrupt' 'c[joker\quad]1m'        0 'interrupted by a control' ''

echo
echo "state-machine cases: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
