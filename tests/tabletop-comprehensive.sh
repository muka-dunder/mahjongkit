#!/bin/bash
# Comprehensive tabletop (\texttt{mjtable} environment) test driver.
#
# Compiles the tabletop fixtures into tests/tabletop-results/ (removed by
# `make clean`), asserts log/PDF/probe behaviour, runs the error diagnostics,
# and writes tests/tabletop-results/report.txt.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/tests/tabletop-results"
DIAG="$OUT/diagnostics"
REPORT="$OUT/report.txt"

mkdir -p "$OUT" "$DIAG"
for base in tabletop-comprehensive tabletop-warnings tabletop-legacy tabletop-legacy-off; do
  rm -f "$OUT/$base.aux" "$OUT/$base.log" "$OUT/$base.pdf" "$OUT/$base.out" \
        "$OUT/$base.build.out" "$OUT/$base.flat.log"
done
rm -rf -- "$DIAG"
mkdir -p "$DIAG"

: > "$REPORT"
{
  echo "mahjongkit tabletop comprehensive test results"
  echo "generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "output dir: $OUT"
  echo
} >> "$REPORT"

pass=0
fail=0

pass_check() {
  pass=$((pass + 1))
  printf 'PASS  %s\n' "$1" | tee -a "$REPORT"
}
fail_check() {
  fail=$((fail + 1))
  if [ -n "${2:-}" ]; then
    printf 'FAIL  %s (%s)\n' "$1" "$2" | tee -a "$REPORT"
  else
    printf 'FAIL  %s\n' "$1" | tee -a "$REPORT"
  fi
}

normalize_log() {
  tr '\n' ' ' < "$1" | sed 's/(mahjongkit)//g' | tr -s ' '
}

check_contains() { # label file pattern
  if grep -qF -- "$3" "$2"; then
    pass_check "$1"
  else
    fail_check "$1" "missing: $3"
  fi
}

check_exact_line() { # label file line
  if grep -Fxq -- "$3" "$2"; then
    pass_check "$1"
  else
    fail_check "$1" "missing exact line: $3"
  fi
}

check_not_contains() { # label file pattern
  if grep -qF -- "$3" "$2"; then
    fail_check "$1" "unexpected: $3"
  else
    pass_check "$1"
  fi
}

check_count() { # label file pattern want
  local got
  got="$(grep -oF -- "$3" "$2" | wc -l | tr -d ' ')"
  if [ "$got" = "$4" ]; then
    pass_check "$1"
  else
    fail_check "$1" "count $got != $4 for: $3"
  fi
}

check_eq() { # label got want
  if [ "$2" = "$3" ]; then
    pass_check "$1"
  else
    fail_check "$1" "got '$2' != '$3'"
  fi
}

pdf_flat() { # pdf [page]
  if [ $# -ge 2 ]; then
    pdftotext -f "$2" -l "$2" "$1" - 2>/dev/null | tr -d ' \t\r\n'
  else
    pdftotext "$1" - 2>/dev/null | tr -d ' \t\r\n'
  fi
}

check_pdf_page_contains() { # label pdf page pattern
  if pdf_flat "$2" "$3" | grep -qF -- "$4"; then
    pass_check "$1"
  else
    fail_check "$1" "page $3 missing: $4"
  fi
}

check_pdf_page_not_contains() { # label pdf page pattern
  if pdf_flat "$2" "$3" | grep -qF -- "$4"; then
    fail_check "$1" "page $3 unexpected: $4"
  else
    pass_check "$1"
  fi
}

check_pdf_contains() { # label pdf pattern
  if pdf_flat "$2" | grep -qF -- "$3"; then
    pass_check "$1"
  else
    fail_check "$1" "pdf missing: $3"
  fi
}

compile_fixture() { # name file
  local name="$1" file="$2" log="$OUT/$1.log" rc
  echo "COMMAND [$name]: (cd $ROOT && TEXINPUTS=\".:tests:\" xelatex -interaction=nonstopmode -halt-on-error -output-directory=$OUT tests/$file)" >> "$REPORT"
  ( cd "$ROOT" && TEXINPUTS=".:tests:" timeout 180 xelatex \
      -interaction=nonstopmode -halt-on-error \
      -output-directory="$OUT" "tests/$file" \
      >"$OUT/$name.build.out" 2>&1 )
  rc=$?
  if [ "$rc" -eq 0 ] && [ -f "$log" ] && [ -f "$OUT/$name.pdf" ]; then
    normalize_log "$log" > "$OUT/$name.flat.log"
    pass_check "compile $name (exit 0, PDF present)"
    return 0
  else
    fail_check "compile $name" "exit $rc; see $OUT/$name.build.out"
    return 1
  fi
}

# ---------------------------------------------------------------------------
# 1. Comprehensive positive/boundary fixture.
# ---------------------------------------------------------------------------
if compile_fixture tabletop-comprehensive tabletop-comprehensive.tex; then
  log="$OUT/tabletop-comprehensive.log"
  pdf="$OUT/tabletop-comprehensive.pdf"

  check_not_contains "comprehensive: no Package mahjongkit Error" "$log" "Package mahjongkit Error"
  check_not_contains "comprehensive: no Package mahjongkit Warning" "$log" "Package mahjongkit Warning"
  check_not_contains "comprehensive: no Missing character" "$log" "Missing character"
  check_not_contains "comprehensive: no unknown key" "$log" "Unknown configuration key"
  check_not_contains "comprehensive: no panel stack over band" "$log" "PANEL-STACK-OVER-BAND"
  check_contains "comprehensive: panel stack measured within band" "$log" "PANEL-STACK-WITHIN-BAND"
  check_eq "comprehensive: page count" \
    "$(pdfinfo "$pdf" | sed -n 's/^Pages:[[:space:]]*//p')" "11"
  check_contains "comprehensive: Chinese tile set file loaded" "$log" "mahjongkit-tiles-cn.pdf"
  check_contains "comprehensive: stick asset rendered" "$log" "mahjongkit-sticks.pdf"
  check_contains "comprehensive: panel stick asset rendered" "$log" "mahjongkit-sticks.pdf"
  check_contains "comprehensive: wind marker asset rendered" "$log" "mahjongkit-auxiliary-symbols.pdf"

  # Tabletop setup is group-local: package defaults remain after rendering.
  check_exact_line "comprehensive: global tile-set restored" "$log" "GLOBAL-tileset=jpbackbg="
  check_contains "comprehensive: global tile-bg restored" "$log" "GLOBAL-tilebg=F"

  # Canonical/default setup state probes.
  for line in \
    "SETUP-defaults-view=east" "SETUP-defaults-roundwind=E" \
    "SETUP-defaults-roundnum=1" "SETUP-defaults-honba=0" \
    "SETUP-defaults-kyoutaku=0" "SETUP-defaults-restset=F" \
    "SETUP-defaults-total=0" "SETUP-defaults-panelbg=white" \
    "SETUP-defaults-panelfg=black" "SETUP-defaults-tileset=jp" \
    "SETUP-defaults-players=4" "SETUP-defaults-three=F" \
    "SETUP-defaults-tilebg=T" "SETUP-defaults-outerband=F" \
    "SETUP-defaults-sticks=F" "SETUP-defaults-row-round=T" \
    "SETUP-defaults-row-counters=T" "SETUP-defaults-row-rest=F" \
    "SETUP-defaults-row-dora=F" "SETUP-defaults-row-ura=F" \
    "SETUP-defaults-row-text=F" "SETUP-defaults-rows-set=F" \
    "SETUP-defaults-tileheight=OK" "SETUP-defaults-dealer="; do
    check_contains "defaults: $line" "$log" "$line"
  done

  for line in \
    "SETUP-canonical-view=south" "SETUP-canonical-roundwind=W" \
    "SETUP-canonical-roundnum=3" "SETUP-canonical-roundname=ROUNDLABEL" \
    "SETUP-canonical-honba=4" "SETUP-canonical-kyoutaku=5" \
    "SETUP-canonical-restset=T" "SETUP-canonical-total=120" \
    "SETUP-canonical-dora=5p" "SETUP-canonical-ura=1m" \
    "SETUP-canonical-tablecolor=green!42!black" \
    "SETUP-canonical-panelbg=yellow!20" \
    "SETUP-canonical-panelfg=blue!50!black" \
    "SETUP-canonical-paneltext=PANELTEXT" \
    "SETUP-canonical-width=0.75\\linewidth" \
    "SETUP-canonical-dealer=opposite" "SETUP-canonical-tileset=cn" \
    "SETUP-canonical-backbg=mahjongkit-tile-bodies.pdf" \
    "SETUP-canonical-backpage=4" "SETUP-canonical-players=4" \
    "SETUP-canonical-three=F" "SETUP-canonical-tilebg=F" \
    "SETUP-canonical-outerband=T" "SETUP-canonical-sticks=T" \
    "SETUP-canonical-row-round=T" "SETUP-canonical-row-counters=T" \
    "SETUP-canonical-row-rest=T" "SETUP-canonical-row-dora=T" \
    "SETUP-canonical-row-ura=T" "SETUP-canonical-row-text=T" \
    "SETUP-canonical-rows-set=T" "SETUP-canonical-tileheight=OK"; do
    check_contains "canonical: $line" "$log" "$line"
  done

  # Panel row selection / suppression / ordering.
  for line in \
    "SETUP-explicitrows-restset=T" "SETUP-explicitrows-total=120" \
    "SETUP-explicitrows-dora=5p" "SETUP-explicitrows-ura=1m" \
    "SETUP-explicitrows-row-round=T" \
    "SETUP-explicitrows-row-counters=F" \
    "SETUP-explicitrows-row-rest=F" \
    "SETUP-explicitrows-row-dora=F" \
    "SETUP-explicitrows-row-ura=F" \
    "SETUP-explicitrows-row-text=F" \
    "SETUP-explicitrows-rows-set=T" \
    "SETUP-unorderedrows-row-round=T" \
    "SETUP-unorderedrows-row-counters=T" \
    "SETUP-unorderedrows-row-rest=T" \
    "SETUP-unorderedrows-row-dora=T" \
    "SETUP-unorderedrows-row-ura=T" \
    "SETUP-unorderedrows-row-text=T" \
    "SETUP-autorows-restset=T" "SETUP-autorows-total=0" \
    "SETUP-autorows-dora=5p" "SETUP-autorows-ura=1m" \
    "SETUP-autorows-row-round=T" \
    "SETUP-autorows-row-counters=T" "SETUP-autorows-row-rest=T" \
    "SETUP-autorows-row-dora=T" "SETUP-autorows-row-ura=T" \
    "SETUP-autorows-row-text=F" "SETUP-autorows-rows-set=F" \
    "SETUP-paneltextonly-row-round=F" \
    "SETUP-paneltextonly-row-counters=F" \
    "SETUP-paneltextonly-row-rest=F" \
    "SETUP-paneltextonly-row-dora=F" \
    "SETUP-paneltextonly-row-ura=F" \
    "SETUP-paneltextonly-row-text=T" \
    "SETUP-paneltextonly-rows-set=T" \
    "SETUP-paneltextcombined-paneltext=COMBINEPROBE" \
    "SETUP-paneltextcombined-restset=T" \
    "SETUP-paneltextcombined-dora=5p" \
    "SETUP-paneltextcombined-row-round=T" \
    "SETUP-paneltextcombined-row-text=T" \
    "SETUP-paneltextcombined-row-rest=F" \
    "SETUP-paneltextcombined-row-counters=F" \
    "SETUP-paneltextcombined-row-dora=F" \
    "SETUP-paneltextcombined-row-ura=F" \
    "SETUP-countersticks-sticks=T" \
    "SETUP-countersticks-row-counters=T" \
    "SETUP-countersticks-row-round=F" \
    "SETUP-counternumbers-sticks=F" \
    "SETUP-fitwidth-width=0.6\\linewidth" \
    "SETUP-fitscale-scale=0.75" \
    "SETUP-tablestyles-tileset=cn" \
    "SETUP-tablestyles-tileheight=OK" \
    "SETUP-tablestyles-tilebg=F" \
    "SETUP-tablestyles-backbg=mahjongkit-tile-bodies.pdf" \
    "SETUP-tablestyles-backpage=1" \
    "SETUP-tablestyles-tablecolor=none" \
    "SETUP-tablestyles-outerband=F" \
    "SETUP-colorblack-tablecolor=black" \
    "SETUP-colorblack-outerband=T" \
    "SETUP-colorblack-tilebg=T" \
    "SETUP-round0-roundnum=0" "SETUP-round5-roundnum=5"; do
    check_contains "panel/table setup: $line" "$log" "$line"
  done
  check_exact_line "fit width leaves scale empty" "$log" "SETUP-fitwidth-scale="
  check_exact_line "fit scale leaves width empty" "$log" "SETUP-fitscale-width="

  # Wind spelling normalisation: lowercase words, capitals, 1z..4z.
  for spec in \
    "wind-east east E" "wind-E east E" "wind-1z east E" \
    "wind-south south S" "wind-S south S" "wind-2z south S" \
    "wind-west west W" "wind-W west W" "wind-3z west W" \
    "wind-north north N" "wind-N north N" "wind-4z north N"; do
    set -- $spec
    check_contains "wind spelling $1: self-wind" "$log" "SETUP-$1-view=$2"
    check_contains "wind spelling $1: round.wind" "$log" "SETUP-$1-roundwind=$3"
  done

  # Back colours: all valid names map to the documented asset/page.
  for spec in \
    "none|BACKCOLOR-none=bg:,page:" \
    "default|BACKCOLOR-default=bg:,page:" \
    "red|BACKCOLOR-red=bg:mahjongkit-tile-bodies.pdf,page:2" \
    "green|BACKCOLOR-green=bg:mahjongkit-tile-bodies.pdf,page:3" \
    "blue|BACKCOLOR-blue=bg:mahjongkit-tile-bodies.pdf,page:4" \
    "yellow|BACKCOLOR-yellow=bg:mahjongkit-tile-bodies.pdf,page:5" \
    "purple|BACKCOLOR-purple=bg:mahjongkit-tile-bodies.pdf,page:6" \
    "orange|BACKCOLOR-orange=bg:mahjongkit-tile-bodies.pdf,page:7" \
    "black|BACKCOLOR-black=bg:mahjongkit-tile-bodies.pdf,page:8" \
    "white|BACKCOLOR-white=bg:mahjongkit-tile-bodies.pdf,page:1"; do
    name="${spec%%|*}"
    line="${spec#*|}"
    check_exact_line "back colour $name" "$log" "$line"
  done

  # Per-seat keys and values.
  for line in \
    "PLAYER-p_defaults-east-count=13" \
    "PLAYER-p_defaults-east-reveal=" \
    "PLAYER-p_defaults-east-cover=" \
    "PLAYER-p_defaults-east-riichi=" \
    "PLAYER-p_values-east-hand=123m456p" \
    "PLAYER-p_values-east-melds=-123m,5-55p" \
    "PLAYER-p_values-east-river=1m,9p" \
    "PLAYER-p_values-east-flowers=Spr,Sum" \
    "PLAYER-p_values-east-score=25000" \
    "PLAYER-p_values-east-seat-label=Alice" \
    "PLAYER-p_values-east-outer=ALPHA" \
    "PLAYER-p_values-east-cover=" \
    "PLAYER-p_values-east-count=7" \
    "PLAYER-p_values-east-reveal=true" \
    "PLAYER-p_values-east-riichi=true" \
    "PLAYER-p_values-south-hand=123m" \
    "PLAYER-p_values-south-count=13" \
    "PLAYER-p_values-south-reveal=" \
    "PLAYER-p_values-west-hand=123m" \
    "PLAYER-p_values-west-cover=true" \
    "PLAYER-p_values-west-reveal=true" \
    "PLAYER-p_values-north-outer=DELTA" \
    "PLAYER-p_meldcounts-east-count=13" \
    "PLAYER-p_meldcounts-south-count=10" \
    "PLAYER-p_meldcounts-west-count=7" \
    "PLAYER-p_meldcounts-north-count=4" \
    "PLAYER-p_meldcounts2-east-count=10" \
    "PLAYER-p_meldcounts2-south-count=1" \
    "PLAYER-p_meldcounts2-west-hand=123m" \
    "PLAYER-p_meldcounts2-west-melds=-456m" \
    "PLAYER-p_meldcounts2-west-count=10" \
    "PLAYER-p_meldcounts2-north-count=7" \
    "PLAYER-p_labels-east-seat-label=E" \
    "PLAYER-p_labels-south-seat-label=" \
    "PLAYER-p_labels-west-seat-label=" \
    "PLAYER-p_labels-north-seat-label=Carol" \
    "PLAYER-p_handcount-south-count=13" \
    "PLAYER-p_handcount-west-count=13" \
    "PLAYER-p_handcount-north-count=13" \
    "PLAYER-p_handcount-north-reveal=true" \
    "PLAYER-p_handcount-north-cover=true"; do
    check_exact_line "player probe: $line" "$log" "$line"
  done

  # Seat mapping for four-player and sanma views.
  for spec in \
    "p_view_east east SELF south NEXT west OPP north PREV" \
    "p_view_south east PREV south SELF west NEXT north OPP" \
    "p_view_west east OPP south PREV west SELF north NEXT" \
    "p_view_north east NEXT south OPP west PREV north SELF" \
    "p_sanma_east east SELF south NEXT west OPP" \
    "p_sanma_south east PREV south SELF west NEXT" \
    "p_sanma_west east OPP south PREV west SELF"; do
    set -- $spec
    case_name="$1"; shift
    while [ $# -gt 1 ]; do
      seat="$1"; want="$2"; shift 2
      check_contains "seat map $case_name-$seat=$want" "$log" \
        "PLAYER-$case_name-$seat-outer=$want"
    done
    if [ "$case_name" != "p_view_east" ] && [ "$case_name" != "p_view_south" ] && \
       [ "$case_name" != "p_view_west" ] && [ "$case_name" != "p_view_north" ]; then
      check_exact_line "sanma empty North ($case_name)" "$log" \
        "PLAYER-$case_name-north-outer="
    fi
  done

  # First-dealer-marker resolution and auto cycles.
  for spec in \
    "d_self east" "d_next south" "d_opposite west" "d_prev north" \
    "d_auto1 east" "d_auto2 north" "d_auto3 west" "d_auto4 south" \
    "d_sanma_auto1 east" "d_sanma_auto2 west" \
    "d_sanma_auto3 south" "d_sanma_auto4 east" "d_sanma_next south"; do
    set -- $spec
    check_contains "dealer $1 -> $2" "$log" "DEALER-$1-seat=$2"
    check_contains "dealer $1 not skipped" "$log" "DEALER-$1-skip=F"
  done
  check_contains "dealer none: no marker" "$log" "DEALER-d_none=nomarker"
  check_contains "dealer empty: no marker" "$log" "DEALER-d_empty=nomarker"

  # Dora/ura-dora padded to five slots (1 + 4 backs, etc.).
  for spec in \
    "one 5 4" "two 5 3" "emptyentry 5 3" "five 5 0" "six 5 0"; do
    set -- $spec
    check_contains "dora row $1: total slots" "$log" "DORAROW-$1-total=$2"
    check_contains "dora row $1: padding backs" "$log" "DORAROW-$1-backs=$3"
  done

  # River wrapping, forced breaks, empty entries, >18 merge, active |.
  for spec in \
    "six 1" "seven 2" "twelve 2" "thirteen 3" "empty 0" \
    "trailing 1" "pipes 3" "multi 1" "long24 3" "longpipes 3" \
    "activebar 2"; do
    set -- $spec
    check_contains "river $1 rows" "$log" "RIVERPROBE-$1-rows=$2"
  done

  # Hand box state/back counts.
  check_contains "handbox hidden (13 backs)" "$log" \
    "HANDBOX-hidden=XXXXXXXXXXXXX|"
  check_contains "handbox revealed" "$log" "HANDBOX-revealed=123m456p|"
  check_contains "handbox muted" "$log" "HANDBOX-muted=<123m456p>|"
  check_contains "handbox count=7" "$log" "HANDBOX-count7=XXXXXXX|"
  check_contains "handbox auto 1 meld" "$log" "HANDBOX-auto1=XXXXXXXXXX|"
  check_contains "handbox auto 4 melds" "$log" "HANDBOX-auto4=X|"
  check_contains "handbox explicit hidden self" "$log" \
    "HANDBOX-selfhidden=XXXXXXXXXXXXX|"

  # Geometry independent of river/hand/meld content.
  base_geom="$(sed -n 's/^GEOM-base=//p' "$log" | head -1)"
  if [ -n "$base_geom" ]; then
    pass_check "geometry base measured"
  else
    fail_check "geometry base measured" "GEOM-base missing"
  fi
  for k in longriver longhand longmelds; do
    check_eq "geometry stable: $k" \
      "$(sed -n "s/^GEOM-$k=//p" "$log" | head -1)" "$base_geom"
  done

  # Rest calculations.
  for spec in \
    "restA 121" "restB 95" "restC 89" "restD 99" "restE 131"; do
    set -- $spec
    check_contains "rest $1" "$log" "PROBE-STAT-$1-rest=$2"
  done
  check_contains "counter line cont" "$log" "PROBE-STAT-statlines-cont=3"
  check_contains "counter line bet" "$log" "PROBE-STAT-statlines-bet=4"
  check_contains "page 1 rest value" "$log" "PROBE-STAT--rest=87"

  # Page-specific PDF rendering assertions.
  check_pdf_page_contains "page 1 canonical round" "$pdf" 1 "CANONROUND"
  check_pdf_page_contains "page 1 Cont. 1" "$pdf" 1 "Cont.1"
  check_pdf_page_contains "page 1 Bet 2" "$pdf" 1 "Bet2"
  check_pdf_page_contains "page 1 Rest 87" "$pdf" 1 "Rest87"
  for seat in ALICE BRAVO CHARLIE DELTA 11111 22222 33333 44444 \
              OUTERALPHA OUTERBRAVO OUTERCHARLIE OUTERDELTA; do
    check_pdf_page_contains "page 1 text $seat" "$pdf" 1 "$seat"
  done

  check_pdf_page_contains "page 2 text-only panel" "$pdf" 2 "ONLYTEXTPANEL"
  check_pdf_page_contains "page 2 seat label" "$pdf" 2 "TEXTONLY"
  for gone in "East1" "Cont." "Bet" "Rest"; do
    check_pdf_page_not_contains "page 2 suppressed: $gone" "$pdf" 2 "$gone"
  done

  check_pdf_page_contains "page 3 combined text" "$pdf" 3 "COMBINEDTEXTEast-1"
  check_pdf_page_contains "page 3 combined round" "$pdf" 3 "East1"
  check_pdf_page_contains "page 3 combined rest" "$pdf" 3 "Rest131"
  check_pdf_page_not_contains "page 3 counters suppressed" "$pdf" 3 "Cont."
  check_pdf_page_not_contains "page 3 bet suppressed" "$pdf" 3 "Bet"

  check_pdf_page_contains "page 4 sticks round" "$pdf" 4 "East1"
  check_pdf_page_not_contains "page 4 no numeric cont" "$pdf" 4 "Cont."
  check_pdf_page_not_contains "page 4 no numeric bet" "$pdf" 4 "Bet"

  check_pdf_page_contains "page 5 long round label" "$pdf" 5 "EastWindEast"
  check_pdf_page_not_contains "page 5 auto round suppressed" "$pdf" 5 "East1"
  check_pdf_page_contains "page 6 round number 0" "$pdf" 6 "East0"
  check_pdf_page_contains "page 7 round number 5" "$pdf" 7 "East5"

  for lab in OUTERFALSEA OUTERFALSEB OUTERFALSEC OUTERFALSED; do
    check_pdf_page_contains "page 8 outer-label-layout=natural $lab" "$pdf" 8 "$lab"
  done
  for lab in OUTERTRUEA OUTERTRUEB OUTERTRUEC OUTERTRUED; do
    check_pdf_page_contains "page 9 outer-label-layout=band $lab" "$pdf" 9 "$lab"
  done
  check_pdf_page_contains "page 10 Chinese tile set round" "$pdf" 10 "East1"
  check_pdf_page_contains "page 10 Chinese tile set rest" "$pdf" 10 "Rest72"
  for lab in LONGVIS LONGNEXT LONGOPP LONGPREV; do
    check_pdf_page_contains "page 11 overlong $lab" "$pdf" 11 "$lab"
  done
fi

# ---------------------------------------------------------------------------
# 2. Intentional warnings fixture.
# ---------------------------------------------------------------------------
if compile_fixture tabletop-warnings tabletop-warnings.tex; then
  log="$OUT/tabletop-warnings.log"
  flat="$OUT/tabletop-warnings.flat.log"
  pdf="$OUT/tabletop-warnings.pdf"

  check_not_contains "warnings: no Package mahjongkit Error" "$log" "Package mahjongkit Error"
  check_not_contains "warnings: no Missing character" "$log" "Missing character"
  check_not_contains "warnings: no unknown key" "$log" "Unknown configuration key"
  check_eq "warnings: page count" \
    "$(pdfinfo "$pdf" | sed -n 's/^Pages:[[:space:]]*//p')" "2"

  check_count "warn self-wind bogus" "$flat" \
    "Unknown 'self-wind' value 'bogus'; assuming 'east'." 1
  check_count "warn self-wind case-sensitive" "$flat" \
    "Unknown 'self-wind' value 'East'; assuming 'east'." 1
  check_count "warn round.wind bogus" "$flat" \
    "Unknown 'round.wind' value 'bogus'; assuming 'E'." 1
  check_count "warn round.wind case-sensitive" "$flat" \
    "Unknown 'round.wind' value 'East'; assuming 'E'." 1
  check_count "warn players=5 fallback" "$flat" \
    "'players' must be 3 or 4 (5 given); assuming 4." 1
  check_count "warn players=abc fallback" "$flat" \
    "'players' must be 3 or 4 (abc given); assuming 4." 1
  check_count "warn round.number abc fallback" "$flat" \
    "Invalid 'round.number' value 'abc'; using the default." 1
  check_count "warn counters.honba abc fallback" "$flat" \
    "Invalid 'counters.honba' value 'abc'; using the default." 1
  check_count "warn counters.kyoutaku abc fallback" "$flat" \
    "Invalid 'counters.kyoutaku' value 'abc'; using the default." 1
  check_count "warn rest.base abc fallback" "$flat" \
    "Invalid 'rest.base' value 'abc'; using the default." 1
  check_count "warn hand-count abc fallback" "$flat" \
    "Invalid 'hand-count' value 'abc'; using the default." 2
  check_count "warn >5 dora (6 given) in all contexts" "$flat" \
    "More than five dora indicators (6 given); extra ones ignored." 4
  check_count "warn >5 uradora (7 given)" "$flat" \
    "More than five uradora indicators (7 given); extra ones ignored." 1
  check_count "warn >5 uradora (6 given)" "$flat" \
    "More than five uradora indicators (6 given); extra ones ignored." 1
  check_count "warn panel row unknown" "$flat" \
    "Unknown 'panel.rows' entry 'bogus'; ignored." 1
  check_count "warn counter display unknown" "$flat" \
    "Unknown 'panel.counter-display' value 'bogus'; assuming 'numbers'." 1
  check_count "warn hand-state unknown" "$flat" \
    "Unknown 'hand-state' value 'bogus'; keeping the default." 1
  check_count "warn label mismatch" "$flat" \
    "The seat is 'east' but its panel label 'S' names a different wind; the label is cosmetic and the seat stays 'east' (set 'self-wind' to move it)." 1
  check_count "warn muted hidden hand" "$flat" \
    "hand-muted=true has no effect on a hidden hand; ignored." 1
  check_count "warn sanma empty seat data ignored" "$flat" \
    "players=3: a seat resolved to the empty North position; its data is ignored." 4
  check_count "warn sanma dealer empty" "$flat" \
    "players=3: the first-dealer marker resolved to the empty North position." 1
  check_count "warn sanma self-wind north" "$flat" \
    "players=3: 'self-wind=north' is not available; assuming 'east'." 2
  check_count "warn first-dealer-marker bogus" "$flat" \
    "Unknown 'first-dealer-marker' value 'bogus'; no first-dealer marker is drawn." 1
  check_count "warn first-dealer-marker case-sensitive" "$flat" \
    "Unknown 'first-dealer-marker' value 'East'; no first-dealer marker is drawn." 1
  check_count "warn first-dealer-marker absolute wind rejected" "$flat" \
    "Unknown 'first-dealer-marker' value 'N'; no first-dealer marker is drawn." 1
  check_count "warn back colour unknown" "$flat" \
    "Unknown back colour 'chartreuse'" 1
  check_count "warn back colour expected list" "$flat" \
    "expected none, default, red, green, blue, yellow, purple" 1
  check_count "warn panel text row hidden" "$flat" \
    "The panel text was set but the 'text' row is not selected in 'panel.rows'; the text is ignored." 2
  check_count "warn panel round text hidden" "$flat" \
    "The panel round text was set but the 'round' row is not selected in 'panel.rows'; the text is ignored." 1
  check_count "warn outer label layout unknown" "$flat" \
    "Unknown 'table.outer-label-layout' value 'bogus'; assuming 'natural'." 1

  # Fallback / ignored-data probe values.
  for line in \
    "SETUP-view-bogus-view=east" \
    "SETUP-view-East-view=east" \
    "SETUP-round-bogus-roundwind=E" \
    "SETUP-round-East-roundwind=E" \
    "SETUP-players5-players=4" \
    "SETUP-players5-three=F" \
    "SETUP-badint-players=4" \
    "SETUP-badint-roundnum=1" \
    "SETUP-badint-honba=0" \
    "SETUP-badint-kyoutaku=0" \
    "SETUP-badint-total=0" \
    "SETUP-badint-restset=T" \
    "PLAYER-badhandcount-east-count=13" \
    "SETUP-panelrow-bad-row-round=T" \
    "SETUP-counter-bad-sticks=F" \
    "SETUP-outerlayout-bad-outerband=F" \
    "SETUP-roundtext-hidden-roundname=ROUNDHIDDEN" \
    "SETUP-sanma-north-view=east" \
    "PLAYER-handstate-bad-south-reveal=" \
    "PLAYER-handstate-bad-south-cover=" \
    "PLAYER-label-conflict-east-seat-label=S" \
    "PLAYER-muted-hidden-south-reveal=" \
    "PLAYER-muted-hidden-south-cover=" \
    "PROBE-STAT-toomany-dora-rest-rest=92" \
    "PROBE-STAT-toomany-ura-rest-rest=92" \
    "DEALER-sanma-dealer-prev-seat=north" \
    "DEALER-sanma-dealer-prev-skip=T" \
    "DEALER-dealer-bogus-tl=" \
    "DEALER-dealer-bogus=nomarker" \
    "DEALER-dealer-East-tl=" \
    "DEALER-dealer-East=nomarker" \
    "DEALER-dealer-N-tl=" \
    "DEALER-dealer-N=nomarker" \
    "BACKCOLOR-chartreuse=bg:,page:"; do
    check_exact_line "warning fallback: $line" "$log" "$line"
  done

  for case_name in sanma-east-empty sanma-south-empty sanma-west-empty; do
    for field in hand score outer riichi; do
      check_exact_line "sanma ignored $case_name north-$field" "$log" \
        "PLAYER-$case_name-north-$field="
    done
  done

  check_pdf_page_contains "warnings page 1 visible label" "$pdf" 1 "VISIBLEA"
  check_pdf_page_not_contains "warnings page 1 hidden panel text absent" "$pdf" 1 "HIDDENTEXT"
  check_pdf_page_contains "warnings page 2 east visible" "$pdf" 2 "GHOSTSELF"
  check_pdf_page_contains "warnings page 2 south visible" "$pdf" 2 "NEXTEAST"
  check_pdf_page_contains "warnings page 2 west visible" "$pdf" 2 "OPPSOUTH"
  check_pdf_page_contains "warnings page 2 self score visible" "$pdf" 2 "99999"
  check_pdf_page_not_contains "warnings page 2 ignored prev absent" "$pdf" 2 "PREVWEST"
fi

# ---------------------------------------------------------------------------
# 3. Removed legacy keys/options are rejected.
# ---------------------------------------------------------------------------
error_fixture_check() { # label file expected-substring
  local label="$1" file="$2" want="$3"
  local base="${file%.tex}"
  local log="$OUT/$base.log" flat="$OUT/$base.flat.log" rc
  echo "COMMAND [$label]: (cd $ROOT && TEXINPUTS=\".:tests:\" xelatex -interaction=nonstopmode -output-directory=$OUT tests/$file)" >> "$REPORT"
  ( cd "$ROOT" && TEXINPUTS=".:tests:" timeout 60 xelatex \
      -interaction=nonstopmode -output-directory="$OUT" "tests/$file" \
      >"$OUT/$base.build.out" 2>&1 )
  rc=$?
  if [ -f "$log" ]; then
    normalize_log "$log" > "$flat"
  fi
  if [ "$rc" -ne 1 ]; then
    fail_check "$label" "exit $rc != 1"
  elif [ ! -f "$log" ] || ! grep -qF -- "$want" "$flat"; then
    fail_check "$label" "missing: $want"
  else
    pass_check "$label"
  fi
}

error_fixture_check "legacy: removed view key rejected" \
  tabletop-legacy.tex "Unknown configuration key 'view'"
error_fixture_check "legacy-off: removed deprecation-warnings key rejected" \
  tabletop-legacy-off.tex "Unknown configuration key 'deprecation-warnings'"

# ---------------------------------------------------------------------------
# 4. Error diagnostics (nested unknown keys, conflicting options).
# ---------------------------------------------------------------------------
diag_check() { # name body expected-substring
  local name="$1" body="$2" want="$3"
  local tex="$DIAG/$name.tex" log="$DIAG/$name.log" flat="$DIAG/$name.flat.log" rc
  cat > "$tex" <<EOF
\documentclass{article}
\usepackage{mahjongkit}
\begin{document}
$body
\end{document}
EOF
  ( cd "$ROOT" && TEXINPUTS=".:tests:" timeout 60 xelatex \
      -interaction=nonstopmode -output-directory="$DIAG" "$tex" \
      >"$DIAG/$name.build.out" 2>&1 )
  rc=$?
  if [ -f "$log" ]; then
    normalize_log "$log" > "$flat"
  fi
  if [ "$rc" -ne 1 ]; then
    fail_check "diagnostic $name" "exit $rc != 1"
  elif [ ! -f "$log" ] || ! grep -qF -- "$want" "$flat"; then
    fail_check "diagnostic $name" "missing: $want"
  else
    pass_check "diagnostic $name"
  fi
}

diag_check unknown-top '\begin{mjtable}bogus=1\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-round '\begin{mjtable}round={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-counters '\begin{mjtable}counters={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-rest '\begin{mjtable}rest={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-table '\begin{mjtable}table={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-panel '\begin{mjtable}panel={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-fit '\begin{mjtable}table={fit={bogus=1}}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-player '\begin{mjtable}self={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-tiles '\begin{mjtable}tiles={bogus=1}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check unknown-tiles-bare '\begin{mjtable}tiles={bogus}\end{mjtable}' "Unknown configuration key 'bogus'"
diag_check fit-width-scale-grouped \
  '\begin{mjtable}table={fit={width=1cm,scale=2}}\end{mjtable}' \
  "Both 'width' and 'scale' were given; give only one of them."
diag_check back-conflict-grouped \
  '\begin{mjtable}tiles={back-color=red,back-image=mahjongkit-tile-bodies.pdf}\end{mjtable}' \
  "Both 'tiles.back-color' and 'tiles.back-image' were given; choose one."
diag_check table-tileset-unknown \
  '\begin{mjtable}tiles={set=bogus}\end{mjtable}' \
  "Unknown tile set 'bogus'"
diag_check removed-view '\begin{mjtable}view=east\end{mjtable}' \
  "Unknown configuration key 'view'"
diag_check removed-tile-height '\begin{mjtable}table={tile-height=1ex}\end{mjtable}' \
  "Unknown configuration key 'tile-height'"
diag_check removed-table-tileset '\begin{mjtable}table={tile-set=jp}\end{mjtable}' \
  "Unknown configuration key 'tile-set'"
diag_check removed-panel-counter-style \
  '\begin{mjtable}panel={counter-style=sticks}\end{mjtable}' \
  "Unknown configuration key 'counter-style'"
diag_check removed-player-label '\begin{mjtable}self={label=E}\end{mjtable}' \
  "Unknown configuration key 'label'"
diag_check removed-round-label '\begin{mjtable}round={label=E}\end{mjtable}' \
  "Unknown configuration key 'label'"
diag_check removed-deprecation-key '\mjsetup{deprecation-warnings=false}' \
  "Unknown configuration key 'deprecation-warnings'"

echo >> "$REPORT"
echo "SUMMARY: $pass passed, $fail failed" | tee -a "$REPORT"
[ "$fail" -eq 0 ]
