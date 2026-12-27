#!/bin/bash
# CJK tabletop localisation test driver.
#
# Compiles tests/tabletop-i18n.tex into tests/tabletop-results/ and asserts the
# Chinese/Japanese panel and round strings, context getters, locale switching
# and restoration.  Also records (and compiles if necessary) the shipped
# Chinese/Japanese i18n guides.  Writes tests/tabletop-results/cjk-report.txt.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/tests/tabletop-results"
GUIDES="$OUT/guides"
REPORT="$OUT/cjk-report.txt"

mkdir -p "$OUT" "$GUIDES"
rm -f "$OUT/tabletop-i18n.aux" "$OUT/tabletop-i18n.log" \
      "$OUT/tabletop-i18n.pdf" "$OUT/tabletop-i18n.out" \
      "$OUT/tabletop-i18n.build.out" "$OUT/tabletop-i18n.flat.log"

: > "$REPORT"
{
  echo "mahjongkit tabletop CJK/i18n test results"
  echo "generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "output dir: $OUT"
  echo
} >> "$REPORT"

pass=0
fail=0
pass_check() { pass=$((pass + 1)); printf 'PASS  %s\n' "$1" | tee -a "$REPORT"; }
fail_check() {
  fail=$((fail + 1))
  if [ -n "${2:-}" ]; then
    printf 'FAIL  %s (%s)\n' "$1" "$2" | tee -a "$REPORT"
  else
    printf 'FAIL  %s\n' "$1" | tee -a "$REPORT"
  fi
}
normalize_log() { tr '\n' ' ' < "$1" | sed 's/(mahjongkit)//g' | tr -s ' '; }
check_contains() {
  if grep -qF -- "$3" "$2"; then pass_check "$1"; else fail_check "$1" "missing: $3"; fi
}
check_not_contains() {
  if grep -qF -- "$3" "$2"; then fail_check "$1" "unexpected: $3"; else pass_check "$1"; fi
}
check_eq() {
  if [ "$2" = "$3" ]; then pass_check "$1"; else fail_check "$1" "got '$2' != '$3'"; fi
}
pdf_flat() {
  if [ $# -ge 2 ]; then
    pdftotext -f "$2" -l "$2" "$1" - 2>/dev/null | tr -d ' \t\r\n'
  else
    pdftotext "$1" - 2>/dev/null | tr -d ' \t\r\n'
  fi
}
check_pdf_page_contains() {
  if pdf_flat "$2" "$3" | grep -qF -- "$4"; then
    pass_check "$1"
  else
    fail_check "$1" "page $3 missing: $4"
  fi
}
check_pdf_page_not_contains() {
  if pdf_flat "$2" "$3" | grep -qF -- "$4"; then
    fail_check "$1" "page $3 unexpected: $4"
  else
    pass_check "$1"
  fi
}
check_pdf_contains() {
  if pdf_flat "$2" | grep -qF -- "$3"; then
    pass_check "$1"
  else
    fail_check "$1" "pdf missing: $3"
  fi
}

echo "COMMAND [tabletop-i18n]: (cd $ROOT && TEXINPUTS=\".:tests:\" xelatex -interaction=nonstopmode -halt-on-error -output-directory=$OUT tests/tabletop-i18n.tex)" >> "$REPORT"
( cd "$ROOT" && TEXINPUTS=".:tests:" timeout 180 xelatex \
    -interaction=nonstopmode -halt-on-error \
    -output-directory="$OUT" tests/tabletop-i18n.tex \
    >"$OUT/tabletop-i18n.build.out" 2>&1 )
rc=$?
if [ "$rc" -eq 0 ] && [ -f "$OUT/tabletop-i18n.pdf" ] && \
   [ -f "$OUT/tabletop-i18n.log" ]; then
  normalize_log "$OUT/tabletop-i18n.log" > "$OUT/tabletop-i18n.flat.log"
  pass_check "compile tabletop-i18n (exit 0, PDF present)"
  log="$OUT/tabletop-i18n.log"
  flat="$OUT/tabletop-i18n.flat.log"
  pdf="$OUT/tabletop-i18n.pdf"

  check_not_contains "cjk tabletop: no Package mahjongkit Error" "$log" "Package mahjongkit Error"
  check_not_contains "cjk tabletop: no Package mahjongkit Warning" "$log" "Package mahjongkit Warning"
  check_not_contains "cjk tabletop: no Missing character" "$log" "Missing character"
  check_eq "cjk tabletop: page count" \
    "$(pdfinfo "$pdf" | sed -n 's/^Pages:[[:space:]]*//p')" "6"

  check_pdf_page_contains "zh page 1 getlocale" "$pdf" 1 "GETLOCALE-ZH=东"
  check_pdf_page_contains "zh page 1 round" "$pdf" 1 "东一局"
  check_pdf_page_contains "zh page 1 cont" "$pdf" 1 "本场2"
  check_pdf_page_contains "zh page 1 bet" "$pdf" 1 "供托1"
  check_pdf_page_contains "zh page 1 rest format" "$pdf" 1 "余牌:"
  check_pdf_page_contains "zh MCR page 2 round" "$pdf" 2 "东风东"
  check_pdf_page_contains "zh MCR page 2 rest" "$pdf" 2 "余牌:"
  check_pdf_page_contains "zh MCR page 3 south 2" "$pdf" 3 "南风南"

  check_pdf_page_contains "ja page 4 getlocale" "$pdf" 4 "GETLOCALE-JA=東"
  check_pdf_page_contains "ja page 4 round" "$pdf" 4 "東一局"
  check_pdf_page_contains "ja page 4 cont" "$pdf" 4 "本場:2"
  check_pdf_page_contains "ja page 4 bet" "$pdf" 4 "供託:1"
  check_pdf_page_contains "ja page 4 rest" "$pdf" 4 "残り:"
  check_pdf_page_contains "ja page 5 round" "$pdf" 5 "南二局"
  check_pdf_page_contains "ja page 5 panel text" "$pdf" 5 "配牌"
  check_pdf_page_contains "ja page 5 raw context getters" "$pdf" 5 "S2"

  check_pdf_page_contains "restored page 6 getlocale" "$pdf" 6 "GETLOCALE-EN=East"
  check_pdf_page_contains "restored page 6 round" "$pdf" 6 "East1"
  check_pdf_page_contains "restored page 6 cont" "$pdf" 6 "Cont.0"
  check_pdf_page_contains "restored page 6 bet" "$pdf" 6 "Bet0"
  check_pdf_page_contains "restored page 6 rest" "$pdf" 6 "Rest120"
  for stale in "东一局" "東一局" "东风" "東風" "南二局" "南風南" "配牌" "余牌" "残り" "本场" "本場" "連荘"; do
    check_pdf_page_not_contains "restored page 6 no stale $stale" "$pdf" 6 "$stale"
  done
else
  fail_check "compile tabletop-i18n" "exit $rc; see $OUT/tabletop-i18n.build.out"
fi

# Shipped i18n guides: reuse the target's build only if it is newer than
# every source/asset it embeds; otherwise recompile from the current tree.
for lang in zh ja; do
  src_pdf="$ROOT/tests/i18n-$lang.pdf"
  src_log="$ROOT/tests/i18n-$lang.log"
  stale=0
  for dep in "$ROOT/mahjongkit-i18n-$lang.tex" "$ROOT/mahjongkit.sty" \
             "$ROOT/mahjongkitdoc.sty" \
             "$ROOT/mahjongkit-tiles-jp.pdf" "$ROOT/mahjongkit-tiles-cn.pdf" \
             "$ROOT/mahjongkit-tile-bodies.pdf" "$ROOT/mahjongkit-sticks.pdf" \
             "$ROOT/mahjongkit-face-overlays.pdf" "$ROOT/mahjongkit-auxiliary-symbols.pdf"; do
    if [ -e "$dep" ] && [ "$dep" -nt "$src_pdf" ]; then stale=1; fi
  done
  if [ -f "$src_pdf" ] && [ -f "$src_log" ] && [ "$stale" -eq 0 ]; then
    cp -f "$src_log" "$GUIDES/i18n-$lang.log"
    cp -f "$src_pdf" "$GUIDES/i18n-$lang.pdf"
    compile_rc=0
  else
    rm -f "$GUIDES/i18n-$lang.aux" "$GUIDES/i18n-$lang.log" \
          "$GUIDES/i18n-$lang.pdf" "$GUIDES/i18n-$lang.out"
    echo "COMMAND [i18n-$lang]: (cd $ROOT && TEXINPUTS=\".\" xelatex -interaction=nonstopmode -halt-on-error -jobname=i18n-$lang -output-directory=$GUIDES mahjongkit-i18n-$lang.tex)" >> "$REPORT"
    ( cd "$ROOT" && TEXINPUTS=".:" timeout 180 xelatex \
        -interaction=nonstopmode -halt-on-error \
        -jobname="i18n-$lang" -output-directory="$GUIDES" \
        "mahjongkit-i18n-$lang.tex" >"$GUIDES/i18n-$lang.build.out" 2>&1 )
    compile_rc=$?
  fi
  if [ "$compile_rc" -eq 0 ] && [ -f "$GUIDES/i18n-$lang.pdf" ] && \
     [ -f "$GUIDES/i18n-$lang.log" ]; then
    pass_check "compile shipped i18n-$lang guide"
    glog="$GUIDES/i18n-$lang.log"
    gpdf="$GUIDES/i18n-$lang.pdf"
    normalize_log "$glog" > "$GUIDES/i18n-$lang.flat.log"
    check_not_contains "i18n-$lang: no Package mahjongkit Error" "$glog" "Package mahjongkit Error"
    check_not_contains "i18n-$lang: no Missing character" "$glog" "Missing character"
    if [ "$lang" = "zh" ]; then
      for s in 东风东 东一局 南二局 配牌 舍牌 最终形 本场; do
        check_pdf_contains "i18n-zh guide: $s" "$gpdf" "$s"
      done
    else
      for s in 東風東 東一局 南二局 配牌 最終形 本場; do
        check_pdf_contains "i18n-ja guide: $s" "$gpdf" "$s"
      done
    fi
  else
    fail_check "compile shipped i18n-$lang guide" "exit $compile_rc"
  fi
done

echo >> "$REPORT"
echo "SUMMARY: $pass passed, $fail failed" | tee -a "$REPORT"
[ "$fail" -eq 0 ]
