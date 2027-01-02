#!/bin/bash
# Regression checks for MCR-style front meld placement.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

fail=0
rm -f tests/mcr-melds.pdf tests/mcr-melds.log tests/mcr-melds.aux
TEXINPUTS=".:tests:" timeout 120 xelatex -interaction=nonstopmode \
  -halt-on-error -output-directory=tests tests/mcr-melds.tex >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -f tests/mcr-melds.log ] || [ ! -f tests/mcr-melds.pdf ]; then
  echo "FAIL: mcr-melds.tex did not compile (exit $rc)"
  exit 1
fi

if grep -q 'Package mahjongkit Error' tests/mcr-melds.log; then
  echo "FAIL: mcr-melds.tex logged a package error"
  fail=1
fi
if grep -qF "Unknown 'table.meld-placement' value 'sideways'" tests/mcr-melds.log; then
  :
else
  echo "FAIL: missing bad meld-placement warning"
  fail=1
fi
# Only the intentional bad-value warning may appear.
if grep -q 'Package mahjongkit Warning' tests/mcr-melds.log; then
  wcount=$(grep -c 'Package mahjongkit Warning' tests/mcr-melds.log)
  if [ "$wcount" -ne 1 ]; then
    echo "FAIL: unexpected package warnings ($wcount)"
    fail=1
  fi
fi

check_log() {
  if ! grep -qF -- "$1" tests/mcr-melds.log; then
    echo "FAIL: log missing: $1"
    fail=1
  fi
}
check_log 'MCRPLACE-DEFAULT=hand'
check_log 'MCRPLACE-MCR=front'
check_log 'MCRPLACE-RIICHI=hand'
check_log 'MCRPLACE-NONE-FRONT=front'
check_log 'MCRPLACE-MCR-HAND=hand'
check_log 'MCRPLACE-ORDER1=hand'
check_log 'MCRPLACE-ORDER2=hand'
check_log 'MCRPLACE-LEFT=left'
check_log 'MCRPLACE-MCR-LEFT=left'
check_log 'MCRPLACE-LEFT-ORDER1=left'
check_log 'MCRPLACE-LEFT-ORDER2=left'
check_log 'MCRPLACE-BAD=front'
check_log 'MELDORDER-HAND=111p|-222m|'
check_log 'MELDORDER-LEFT=-222m|111p|'
check_log 'MCR-OCCL-FULL-OK'

geom() { sed -n "s/^GEOM-$1=//p" tests/mcr-melds.log | head -1; }
base="$(geom MCR-FRONT-BASE)"
if [ -z "$base" ]; then
  echo "FAIL: MCR front geometry missing"
  fail=1
elif [ "$base" != "$(geom MCR-FRONT-LONG)" ]; then
  echo "FAIL: MCR front geometry changed with content"
  fail=1
fi
if [ "$base" = "$(geom MCR-HAND-BASE)" ]; then
  echo "FAIL: front placement must deepen the hand band"
  fail=1
fi
if [ "$(geom LEFT-BASE)" != "$(geom MCR-HAND-BASE)" ]; then
  echo "FAIL: left placement must keep the inline hand band geometry"
  fail=1
fi

# Both pages render and the declaration/panel text is present.
if [ ! -f tests/mcr-melds.pdf ]; then
  echo "FAIL: missing mcr-melds.pdf"
  fail=1
fi
for text in 'East 1' 'MCR'; do
  if ! pdftotext -f 1 -l 1 tests/mcr-melds.pdf - 2>/dev/null | tr -d ' \t\r\n' | grep -qF -- "$(echo "$text" | tr -d ' \t\r\n')"; then
    echo "FAIL: page 1 missing '$text'"
    fail=1
  fi
done
if ! pdftotext -f 3 -l 3 tests/mcr-melds.pdf - 2>/dev/null | tr -d ' \t\r\n' | grep -qF 'LEFTLABEL'; then
  echo "FAIL: page 3 missing left placement label"
  fail=1
fi
if [ "$(pdfinfo tests/mcr-melds.pdf 2>/dev/null | sed -n 's/^Pages:[[:space:]]*//p')" != "3" ]; then
  echo "FAIL: expected 3 pages"
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "MCR meld placement test: PASS"
