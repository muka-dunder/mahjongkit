#!/bin/bash
# Visual golden check for a parser/flush refactor.
#
# Renders tests/golden-visual.tex at a fixed dpi and compares it with
# tests/golden/visual.png.  Requires poppler (pdftoppm) and ImageMagick
# (compare).  Intentionally not part of `make test` (optional tooling).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TEXINPUTS=".:" timeout 60 xelatex -interaction=nonstopmode -halt-on-error \
  -output-directory=tests tests/golden-visual.tex >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -f tests/golden-visual.pdf ]; then
  echo "FAIL: golden-visual.tex did not compile (exit $rc)"
  exit 1
fi

rm -f "$TMP/actual.png"
pdftoppm -png -r 200 -singlefile tests/golden-visual.pdf "$TMP/actual" \
  >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -s "$TMP/actual.png" ]; then
  echo "FAIL: could not render golden-visual.pdf (exit $rc)"
  exit 1
fi

metric="$(compare -metric AE tests/golden/visual.png "$TMP/actual.png" \
  "$TMP/diff.png" 2>&1 >/dev/null || true)"
metric="${metric%% *}"
if [ "$metric" = "0" ]; then
  echo "golden visual test: PASS (0 differing pixels)"
else
  echo "FAIL: golden visual changed ($metric differing pixels)"
  echo "  baseline: tests/golden/visual.png"
  echo "  actual:   $TMP/actual.png"
  echo "  diff:     $TMP/diff.png"
  exit 1
fi
