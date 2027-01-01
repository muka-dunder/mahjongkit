#!/bin/bash
# Regression checks for \mjtilelist and \mjmarkedtilelist.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

rm -f tests/tilelist.pdf tests/tilelist.log tests/tilelist.aux
TEXINPUTS=".:" timeout 120 xelatex -interaction=nonstopmode -halt-on-error \
  -output-directory=tests tests/tilelist.tex >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -f tests/tilelist.log ]; then
  echo "FAIL: tilelist.tex did not compile (exit $rc)"
  exit 1
fi

fail=0
check_log() {
  if ! grep -qF "$1" tests/tilelist.log; then
    echo "FAIL: tilelist log missing: $1"
    fail=1
  fi
}
check_log 'TILELIST-PLAIN-simple=1m,2m,3m,4p,5p,6p,7s,8s,9s,1z,1z'
check_log 'TILELIST-PLAIN-marks=1m,2p,3s,r5p,E,c[joker]'
check_log 'TILELIST-PLAIN-cq=5p,5p,5p,5p'
check_log 'TILELIST-PLAIN-joker=1m,Jok,Jok,5p,5p,Jok'
check_log 'TILELIST-MARKED-simple={1m},{2m},{3m},{4p},{5p},{6p},{7s},{8s},{9s},{1z},{1z}'
check_log 'TILELIST-MARKED-marks={"A"-1m},{<2p>},{3s},{=r5p},{[Wh]E},{c[joker]}'
check_log 'TILELIST-MARKED-comma={"A,B"1m}'
check_log 'TILELIST-MARKED-cq={<Cq5p>},{5p},{[r5p]5p},{5p}'
check_log 'TILELIST-MARKED-joker={1m},{Jok},{CqJok},{5p},{[Jok]5p},{<Jok>}'

if command -v pdftotext >/dev/null 2>&1; then
  text="$(pdftotext tests/tilelist.pdf - 2>/dev/null)"
  if ! printf '%s' "$text" | grep -qF 'USER-PLAIN: 1m,2p,3s,r5p,E,c[joker]'; then
    echo "FAIL: PDF text missing plain tile list"
    fail=1
  fi
  if ! printf '%s' "$text" | grep -qF 'USER-MARKED: "A"-1m,<2p>,3s,=r5p,[Wh]E,c[joker]'; then
    echo "FAIL: PDF text missing marked tile list"
    fail=1
  fi
  if ! printf '%s' "$text" | grep -qF 'USER-JOKER: 1m,Jok,Jok,5p,5p,Jok'; then
    echo "FAIL: PDF text missing joker tile list"
    fail=1
  fi
fi

if grep -q 'Package mahjongkit Error' tests/tilelist.log; then
  echo "FAIL: tilelist.tex logged a package error"
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "tile list test: PASS"
