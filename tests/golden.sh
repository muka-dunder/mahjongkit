#!/bin/bash
# Golden output regression for the MPSZ parser.
#
# Compares tests/golden-expected.txt with the token streams produced by
# tests/golden.tex.  Any difference is a behaviour change: a parser/flush
# refactor must keep these byte-identical.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/tests" || exit 1

rm -f golden-actual.txt
TEXINPUTS="..:.:" timeout 60 xelatex -interaction=nonstopmode -halt-on-error \
  golden.tex >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -f golden-actual.txt ]; then
  echo "FAIL: golden.tex did not produce golden-actual.txt (exit $rc)"
  exit 1
fi

if diff -u golden-expected.txt golden-actual.txt; then
  echo "golden output test: PASS"
else
  echo "FAIL: golden token stream changed"
  exit 1
fi
