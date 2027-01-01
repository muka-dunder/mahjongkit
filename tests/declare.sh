#!/bin/bash
# Regression checks for top-view seat declarations.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

fail=0
compile() {
  rm -f tests/declare.pdf tests/declare.log tests/declare.aux
  TEXINPUTS=".:tests:" timeout 120 xelatex -interaction=nonstopmode \
    -halt-on-error -output-directory=tests tests/declare.tex >/dev/null 2>&1
  local rc=$?
  if [ "$rc" -ne 0 ] || [ ! -f tests/declare.log ] || [ ! -f tests/declare.pdf ]; then
    echo "FAIL: declare.tex did not compile (exit $rc)"
    exit 1
  fi
}
compile

if grep -q 'Package mahjongkit Error' tests/declare.log; then
  echo "FAIL: declare.tex logged a package error"
  fail=1
fi
if grep -q 'Package mahjongkit Warning' tests/declare.log; then
  echo "FAIL: declare.tex logged a package warning"
  fail=1
fi

geom() { sed -n "s/^GEOM-$1=//p" tests/declare.log | head -1; }
if [ -z "$(geom DECL-BASE)" ]; then
  echo "FAIL: declaration geometry base missing"
  fail=1
fi
if [ "$(geom DECL-BASE)" != "$(geom DECL-SET)" ]; then
  echo "FAIL: declarations must not change table geometry"
  fail=1
fi

for text in "Riichi" "Pon" "Double" "Ron"; do
  if ! pdftotext -f 1 -l 1 tests/declare.pdf - 2>/dev/null | tr -d ' \t\r\n' | grep -qF -- "$text"; then
    echo "FAIL: page 1 missing declaration '$text'"
    fail=1
  fi
done
if ! pdftotext -f 2 -l 2 tests/declare.pdf - 2>/dev/null | tr -d ' \t\r\n' | grep -qF 'Kan'; then
  echo "FAIL: page 2 missing declaration 'Kan'"
  fail=1
fi
if pdftotext -f 2 -l 2 tests/declare.pdf - 2>/dev/null | tr -d ' \t\r\n' | grep -qF 'Riichi'; then
  echo "FAIL: page 2 should not inherit page 1 declarations"
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "declaration test: PASS"
