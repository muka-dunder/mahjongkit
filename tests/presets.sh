#!/bin/bash
# Regression checks for the riichi/mcr presets.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

fail=0

compile() { # base
  rm -f "tests/$1.pdf" "tests/$1.log" "tests/$1.aux" "tests/$1.txt"
  TEXINPUTS=".:tests:" timeout 120 xelatex -interaction=nonstopmode \
    -halt-on-error -output-directory=tests "tests/$1.tex" >/dev/null 2>&1
  local rc=$?
  if [ "$rc" -ne 0 ] || [ ! -f "tests/$1.log" ] || [ ! -f "tests/$1.pdf" ]; then
    echo "FAIL: $1.tex did not compile (exit $rc)"
    exit 1
  fi
}

check_log() { # base pattern
  if ! grep -qF -- "$2" "tests/$1.log"; then
    echo "FAIL: $1 log missing: $2"
    fail=1
  fi
}

compile presets
check_log presets 'GET-DEFAULT-preset=none,tileset=jp'
check_log presets 'GET-RIICHI-preset=riichi,tileset=jp'
check_log presets 'GET-MCR-preset=mcr,tileset=cn'
check_log presets 'GET-RESTORED-preset=none,tileset=jp'

check_log presets 'P-MCR-preset=mcr'
check_log presets 'P-MCR-tileset=cn'
check_log presets 'P-MCR-total=144'
check_log presets 'P-MCR-sticks=F'
check_log presets 'P-MCR-counter-set=F'
check_log presets 'P-MCR-row-round=T'
check_log presets 'P-MCR-row-honba=F'
check_log presets 'P-MCR-row-kyoutaku=F'
check_log presets 'P-MCR-row-rest=F'
check_log presets 'P-MCR-row-dora=F'
check_log presets 'P-MCR-riverrows=4'

check_log presets 'P-MCR-DORA-total=144'
check_log presets 'P-MCR-DORA-row-rest=T'
check_log presets 'P-MCR-DORA-row-dora=F'
check_log presets 'P-MCR-DORA-row-ura=F'

check_log presets 'P-RIICHI-tileset=jp'
check_log presets 'P-RIICHI-total=136'
check_log presets 'P-RIICHI-sticks=T'
check_log presets 'P-RIICHI-counter-set=F'
check_log presets 'P-RIICHI-row-round=T'
check_log presets 'P-RIICHI-row-honba=T'
check_log presets 'P-RIICHI-row-kyoutaku=T'
check_log presets 'P-RIICHI-row-rest=T'
check_log presets 'P-RIICHI-row-dora=T'
check_log presets 'P-RIICHI-riverrows=3'

check_log presets 'P-RIICHI-SANMA-total=108'
check_log presets 'P-RIICHI-DORA-total=136'
check_log presets 'P-RIICHI-DORA-row-rest=T'
check_log presets 'P-RIICHI-DORA-row-dora=T'
check_log presets 'P-RIICHI-DORA-row-ura=F'

check_log presets 'P-RIICHI-NUM-sticks=F'
check_log presets 'P-RIICHI-NUM-counter-set=T'
check_log presets 'P-MCR-ROWS-row-honba=T'
check_log presets 'P-MCR-ROWS-row-dora=T'
check_log presets 'P-MCR-ROWS-row-round=T'
check_log presets 'P-MCR-REST120-total=120'
check_log presets 'P-MCR-REST120-row-rest=T'
check_log presets 'P-MCR-RIVER3-riverrows=3'
check_log presets 'P-RIICHI-RIVER4-riverrows=4'

check_log presets 'P-ORDER1-preset=mcr'
check_log presets 'P-ORDER1-tileset=jp'
check_log presets 'P-ORDER2-preset=mcr'
check_log presets 'P-ORDER2-tileset=jp'
check_log presets 'P-ORDER3-preset=riichi'
check_log presets 'P-ORDER3-tileset=cn'
check_log presets 'P-ORDER4-preset=riichi'
check_log presets 'P-ORDER4-tileset=cn'

check_log presets 'P-NONE-preset=none'
check_log presets 'P-NONE-tileset=jp'
check_log presets 'P-NONE-total=0'
check_log presets 'P-NONE-row-honba=T'
check_log presets 'P-NONE-row-kyoutaku=T'
check_log presets 'P-NONE-riverrows=3'
check_log presets 'P-NONE-CN-tileset=cn'
check_log presets 'P-NONE-CN-total=0'
check_log presets 'P-NONE-CN-riverrows=4'
check_log presets 'P-INHERIT-CN-tileset=cn'
check_log presets 'P-INHERIT-CN-total=0'
check_log presets 'P-INHERIT-CN-riverrows=4'
check_log presets 'P-RIICHI-compact=T'
check_log presets 'P-MCR-compact=T'
check_log presets 'P-MCR-meldfront=T'
check_log presets 'P-RIICHI-meldfront=F'
check_log presets 'P-NONE-meldfront=F'
check_log presets 'P-MCR-MELDHAND-meldfront=F'
check_log presets 'P-RIICHI-MELDFRONT-meldfront=T'
check_log presets 'P-MCR-MELDORDER1-meldfront=F'
check_log presets 'P-MCR-MELDORDER2-meldfront=F'
check_log presets 'P-MELDFRONT-ORDER1-meldfront=T'
check_log presets 'P-MELDFRONT-ORDER2-meldfront=T'
check_log presets 'P-MCR-meldleft=F'
check_log presets 'P-LEFT-meldfront=F'
check_log presets 'P-LEFT-meldleft=T'
check_log presets 'P-MCR-LEFT-meldfront=F'
check_log presets 'P-MCR-LEFT-meldleft=T'
check_log presets 'P-MCR-LEFT-ORDER1-meldleft=T'
check_log presets 'P-MCR-LEFT-ORDER2-meldleft=T'
check_log presets 'P-BAD-MELD-meldfront=T'
check_log presets 'P-BAD-MELD-meldleft=F'
check_log presets 'P-NONE-compact=F'
check_log presets 'P-BAD-RIVER-row-round=T'
check_log presets 'P-BAD-RIVER-riverrows=4'
check_log presets "Unknown 'table.river-rows' value '5'"
check_log presets "Unknown 'table.meld-placement' value 'sideways'"
if grep -q 'Package mahjongkit Error' tests/presets.log; then
  echo "FAIL: presets.tex logged a package error"
  fail=1
fi

pdftotext -f 1 -l 1 -layout tests/presets.pdf tests/presets-p1.txt >/dev/null 2>&1 || {
  echo "FAIL: pdftotext failed"
  fail=1
}
if ! grep -qF 'East 1' tests/presets-p1.txt; then
  echo "FAIL: rendered MCR table missing round label"
  fail=1
fi
if grep -qF 'Rest' tests/presets-p1.txt; then
  echo "FAIL: rendered MCR table must use the tile-back marker instead of Rest text"
  fail=1
fi
if ! grep -qF '90' tests/presets-p1.txt; then
  echo "FAIL: rendered MCR table missing the remaining tile count 90"
  fail=1
fi
if grep -qE 'Bet|Cont\.' tests/presets-p1.txt; then
  echo "FAIL: rendered MCR table shows hidden counter rows"
  fail=1
fi
pdftotext -f 2 -l 2 -layout tests/presets.pdf tests/presets-p2.txt >/dev/null 2>&1 || {
  echo "FAIL: pdftotext failed (page 2)"
  fail=1
}
if grep -qE 'Bet 9 +Cont\. 7' tests/presets-p2.txt; then
  echo "FAIL: riichi compact panel must stack Bet above Cont"
  fail=1
fi
if ! grep -qF 'Bet 9' tests/presets-p2.txt; then
  echo "FAIL: riichi compact panel missing Bet 9"
  fail=1
fi
if ! grep -qF 'Cont. 7' tests/presets-p2.txt; then
  echo "FAIL: riichi compact panel missing Cont. 7"
  fail=1
fi
if ! grep -qF '80' tests/presets-p2.txt; then
  echo "FAIL: riichi compact panel missing the remaining tile count 80"
  fail=1
fi
n_round=$(grep -nF 'East 1' tests/presets-p2.txt | head -1 | cut -d: -f1)
n_bet=$(grep -nF 'Bet 9' tests/presets-p2.txt | head -1 | cut -d: -f1)
n_cont=$(grep -nF 'Cont. 7' tests/presets-p2.txt | head -1 | cut -d: -f1)
if [ -z "$n_round" ] || [ -z "$n_bet" ] || [ -z "$n_cont" ] \
   || [ "$n_round" -ge "$n_bet" ] || [ "$n_bet" -ge "$n_cont" ]; then
  echo "FAIL: riichi compact panel order must be round, Bet, Cont"
  fail=1
fi
rm -f tests/presets-p1.txt tests/presets-p2.txt

compile presets-option-mcr
check_log presets-option-mcr 'OPTION-MCR-preset=mcr,tileset=cn'
compile presets-option-order
check_log presets-option-order 'OPTION-ORDER-preset=mcr,tileset=jp'
for base in presets-option-mcr presets-option-order; do
  if grep -q 'Package mahjongkit Error' "tests/$base.log"; then
    echo "FAIL: $base logged a package error"
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "presets test: PASS"
