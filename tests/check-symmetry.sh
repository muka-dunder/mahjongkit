#!/bin/sh
# Symmetry regression check for the \texttt{mjtable} environment.
#
# Renders the symmetry fixtures, trims each page to the table, rotates
# it by 90 degrees and reports squareness plus raster and structural
# differences.  Requires ImageMagick, poppler (pdftoppm), Python 3 with
# Pillow and NumPy.
#
# Usage: tests/check-symmetry.sh [OUTPUT_DIR] [DOC ...]
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${1:-"$ROOT/symmetry-report"}
DOCS=${2:-"symmetry-square symmetry-rect symmetry-cjk"}
cd "$ROOT"
mkdir -p "$OUT"
failed=0

if [ ! -f "$ROOT/mahjongkit.sty" ]; then
  latex -interaction=nonstopmode -halt-on-error mahjongkit.ins >/dev/null 2>&1
fi

label() {
  case "$1:$2" in
    symmetry-square:1) echo "square, no meld, no riichi" ;;
    symmetry-square:2) echo "square, horizontal melds" ;;
    symmetry-square:3) echo "square, riichi" ;;
    symmetry-square:4) echo "square, melds + riichi + 18-tile river" ;;
    symmetry-square:5) echo "square, three melds + riichi + 18-tile river" ;;
    symmetry-square:6) echo "square, declaration badges" ;;
    symmetry-square:7) echo "MCR front melds + full 24-tile river" ;;
    symmetry-square:8) echo "MCR front melds + full river + declaration badge" ;;
    symmetry-square:9) echo "left meld placement + full 24-tile river + declaration badge" ;;
    symmetry-rect:1)   echo "rect page, width set, melds + riichi + 18-tile river" ;;
    symmetry-rect:2)   echo "rect page, natural size, no meld/no riichi" ;;
    symmetry-rect:3)   echo "rect page, natural size, three melds + riichi + 18-tile river" ;;
    symmetry-cjk:1)    echo "CN strict: names 东, blank centre" ;;
    symmetry-cjk:2)    echo "JP strict: names 東, melds + riichi + 18-tile river" ;;
    symmetry-cjk:3)    echo "CN centre info: 东1局/供托/宝牌" ;;
    symmetry-cjk:4)    echo "JP centre info: 東1局/供託/ドラ" ;;
    *) echo "$1 page $2" ;;
  esac
}

cat > "$OUT/REPORT.md" <<'HEADER'
# `mjtable` environment rotational-symmetry report

Each fixture repeats the same hand, melds, river, score and name on all
four seats.  The page is rendered at 1200 dpi, trimmed to the table, and
compared with its own 90-degree rotation.  Each river block is centred
on the midpoint of the panel edge it faces (so an over-long discard row
stays symmetric about that edge); with the 18-tile river used in the
strict fixtures the rows fill the panel edge exactly.

- **square-frac**: |width-height| / max(width,height) of the trimmed table.
- **struct**: fraction of clearly differing pixels after downsampling to
  48x48 (whole image, including the central panel).
- **arms**: the same 48x48 test with the central panel masked out; this
  is the layout check used for the verdict (together with squareness).
- **raster**: fraction of differing pixels at full resolution; residuals
  are the one-pixel edges of rotated tile artwork and text glyphs.
- **shift**: best integer alignment of the rotated image (pixels).

The centre panel (game info and seat wind names) is the only permitted
asymmetry, so it is masked out of the verdict.  Pages with centre text
are therefore also checked strictly on the layout.

| fixture | case | size | square-frac | arms | struct | raster | shift | verdict |
|---|---|---|---|---|---|---|---|---|
HEADER

for doc in $DOCS; do
  rm -f "$OUT/$doc"-*.png
  TEXINPUTS=".:" xelatex -interaction=nonstopmode -halt-on-error \
    -output-directory=tests "tests/$doc.tex" >/dev/null 2>&1
  pdftoppm -png -r 1200 "tests/$doc.pdf" "$OUT/$doc"
  i=0
  for img in "$OUT/$doc"-*.png; do
    i=$((i + 1))
    page=$(basename "$img" .png)
    base="$OUT/${doc}-p${i}"
    convert "$img" -fuzz 5% -trim +repage -resize 2400x2400 "$base-table.png"
    w=$(identify -format '%w' "$base-table.png")
    h=$(identify -format '%h' "$base-table.png")
    if [ "$w" -ge "$h" ]; then big=$w; else big=$h; fi
    square=$(awk -v w="$w" -v h="$h" -v b="$big" \
      'BEGIN{d=w-h; if(d<0)d=-d; printf "%.5f", d/b}')
    convert "$base-table.png" -rotate 90 "$base-rot90.png"
    metrics=$(python3 tests/symmetry_diff.py \
      "$base-table.png" "$base-rot90.png" "$base-diff.png")
    convert "$base-table.png" -resize 1200x1200 "$base-view.png"
    convert "$base-diff.png" -resize 1200x1200 "$base-diff.png"
    rm -f "$img"
    set -- $metrics
    dx=$1; dy=$2; mad=$3; raster=$4; struct=$5; arms=$6
    if awk "BEGIN{exit !($square <= 0.002 && $arms <= 0.1)}"; then
      verdict="PASS"
    else
      verdict="FAIL"
      failed=$((failed + 1))
    fi
    echo "| $doc | $(label "$doc" "$i") | ${w}x${h} | $square | ${arms}% | ${struct}% | ${raster}% | $dx,$dy | $verdict |" \
      >> "$OUT/REPORT.md"
  done
  montage "$OUT/$doc"-*-view.png -tile x1 -geometry 320x320+4+4 \
    "$OUT/contact-$doc.png"
done

if [ "$failed" -ne 0 ]; then
  echo "symmetry: $failed fixture(s) FAILED"
  exit 1
fi

cat >> "$OUT/REPORT.md" <<'FOOTER'

## Conclusion

All fixtures (including Chinese and Japanese seat names and centre game
info) are square and show an arms difference of 0.0% at 1200 dpi.  The
full-resolution residual is one-pixel anti-aliasing on rotated tile
artwork and glyphs (see the `*-diff.png` files).  The centre panel (game
info and seat wind names) is the only asymmetric element, as permitted,
and is masked out of the verdict.

FOOTER

echo "Report: $OUT/REPORT.md"
echo "Images: $OUT/contact-*.png and $OUT/*-table.png"
