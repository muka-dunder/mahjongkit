#!/bin/bash
# Regression checks for Unicode Mahjong Tiles literals under XeTeX and LuaTeX.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

check_log() { # engine logfile marker
  if ! grep -qF "$1" "$2"; then
    echo "FAIL: $3 log missing: $1"
    fail=1
  fi
}

for engine in xelatex lualatex; do
  job="unicode-$engine"
  rm -f "$TMP/$job".{aux,log,pdf}
  ( cd "$ROOT" && TEXINPUTS=".:" timeout 120 "$engine" \
      -interaction=nonstopmode -halt-on-error \
      -jobname="$job" -output-directory="$TMP" tests/unicode.tex \
      >"$TMP/$engine.out" 2>&1 )
  rc=$?
  log="$TMP/$job.log"
  if [ "$rc" -ne 0 ] || [ ! -s "$TMP/$job.pdf" ]; then
    echo "FAIL: unicode.tex under $engine (exit $rc)"
    fail=1
    continue
  fi
  check_log 'UNI-PLAIN-characters=1m,2m,3m,4m,5m,6m,7m,8m,9m' "$log" "$engine"
  check_log 'UNI-PLAIN-bamboos=1s,2s,3s,4s,5s,6s,7s,8s,9s' "$log" "$engine"
  check_log 'UNI-PLAIN-circles=1p,2p,3p,4p,5p,6p,7p,8p,9p' "$log" "$engine"
  check_log 'UNI-PLAIN-winds=1z,2z,3z,4z' "$log" "$engine"
  check_log 'UNI-PLAIN-dragons=7z,6z,5z' "$log" "$engine"
  check_log 'UNI-PLAIN-flowers=Plu,Orc,Bam,Chr,Spr,Sum,Aut,Win' "$log" "$engine"
  check_log 'UNI-PLAIN-special=Jok,X' "$log" "$engine"
  check_log 'UNI-PLAIN-vs16=7z,1m' "$log" "$engine"
  check_log 'UNI-PLAIN-mixed=1m,1m,E,1z,7z,2m,5p,5p' "$log" "$engine"
  check_log 'UNI-MARKED-mixed={"A"-1m},{<2m>},{=3m},{Cq7z}' "$log" "$engine"
  check_log 'UNI-CLASS-C=m/1/suited' "$log" "$engine"
  check_log 'UNI-CLASS-E=z/1/wind' "$log" "$engine"
  check_log 'UNI-CLASS-F=f//flower' "$log" "$engine"
  check_log 'UNI-CLASS-J=custom//joker' "$log" "$engine"
  check_log 'UNI-CLASS-B=none//back' "$log" "$engine"
  check_log 'UNICODE-OK' "$log" "$engine"
  check_log '<use mahjongkit-tiles-jp.pdf, page 78>' "$log" "$engine"
  check_log '<use mahjongkit-tiles-cn.pdf, page 78>' "$log" "$engine"
  if grep -qE 'Package mahjongkit (Warning|Error)|Unknown character|Missing character' "$log"; then
    echo "FAIL: unicode.tex under $engine logged warnings/errors"
    grep -aE 'Package mahjongkit (Warning|Error)|Unknown character|Missing character' "$log" | head -5
    fail=1
  fi
  if [ "$fail" -eq 0 ]; then
    echo "ok    unicode literals ($engine)"
  fi
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "unicode literal test: PASS"
