#!/bin/bash
# Regression checks for tile classifiers and custom-tile metadata.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

rm -f tests/analysis.pdf tests/analysis.log tests/analysis.aux tests/analysis.txt
TEXINPUTS=".:" timeout 120 xelatex -interaction=nonstopmode -halt-on-error \
  -output-directory=tests tests/analysis.tex >/dev/null 2>&1
rc=$?
if [ "$rc" -ne 0 ] || [ ! -f tests/analysis.log ]; then
  echo "FAIL: analysis.tex did not compile (exit $rc)"
  exit 1
fi

fail=0
check_log() {
  if ! grep -qF "$1" tests/analysis.log; then
    echo "FAIL: analysis log missing: $1"
    fail=1
  fi
}
check_log 'SUIT-5m=m'
check_log 'SUIT-r5p=p'
check_log 'SUIT-0p=p'
check_log 'SUIT-Wh=z'
check_log 'SUIT-rE=z'
check_log 'SUIT-Spr=f'
check_log 'SUIT-1f=f'
check_log 'SUIT-X=none'
check_log 'SUIT-Jok=custom'
check_log 'SUIT-Q=none'
check_log 'SUIT-multi=none'
check_log 'SUIT-space=m'
check_log 'TYPE-5m=suited'
check_log 'TYPE-Wh=dragon'
check_log 'TYPE-R=dragon'
check_log 'TYPE-Spr=flower'
check_log 'TYPE-X=back'
check_log 'TYPE-Jok=joker'
check_log 'TYPE-Q=none'
check_log 'TYPE-multi=none'
check_log 'RANK-7s=7'
check_log 'RANK-r5s=5'
check_log 'RANK-1z=1'
check_log 'RANK-Wh=5'
check_log 'RANK-Jok=[]'
check_log 'RANK-Spr=[]'
check_log 'RANK-multi=[]'
check_log 'META-4m=m/4/suited'
check_log 'META-5p=p/5/suited'
check_log 'META-east=z/1/wind'
check_log 'META-hatsu=z/6/dragon'
check_log 'META-flower=f//flower'
check_log 'META-joker=custom//joker'
check_log 'META-plain=custom//custom'
check_log 'META-alias=m/5/suited'
check_log 'META-unknown=custom//custom'
if grep -q 'Package mahjongkit Error' tests/analysis.log; then
  echo "FAIL: analysis.tex logged a package error"
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "tile classifier test: PASS"
