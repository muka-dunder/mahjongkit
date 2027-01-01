#!/bin/bash
# Smoke-test the built TDS archive from a clean temporary TEXMFHOME,
# asserting that every required runtime/documentation/source file resolves
# from the unpacked TDS and that a representative document compiles under
# all supported engines.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ZIP="$ROOT/mahjongkit.tds.zip"
[ -f "$ZIP" ] || { echo "FAIL: $ZIP not found (run make tds)"; exit 1; }

mkdir -p "$TMP/texmf" "$TMP/doc"
unzip -q "$ZIP" -d "$TMP/texmf" || { echo "FAIL: could not unzip $ZIP"; exit 1; }
if ! mktexlsr "$TMP/texmf" >/dev/null 2>&1; then
  echo "FAIL: mktexlsr failed on temporary TEXMFHOME"
  exit 1
fi

# Every required file must resolve inside the temporary TDS tree (never
# from a system installation or the repository checkout).
for f in \
  tex/latex/mahjongkit/mahjongkit.sty \
  tex/latex/mahjongkit/mahjongkit-tiles-jp.pdf \
  tex/latex/mahjongkit/mahjongkit-tiles-cn.pdf \
  tex/latex/mahjongkit/mahjongkit-tile-bodies.pdf \
  tex/latex/mahjongkit/mahjongkit-face-overlays.pdf \
  tex/latex/mahjongkit/mahjongkit-sticks.pdf \
  tex/latex/mahjongkit/mahjongkit-auxiliary-symbols.pdf \
  doc/latex/mahjongkit/mahjongkit.pdf \
  doc/latex/mahjongkit/mahjongkit-zh.tex \
  doc/latex/mahjongkit/mahjongkit-zh.pdf \
  doc/latex/mahjongkit/mahjongkit-ja.tex \
  doc/latex/mahjongkit/mahjongkit-ja.pdf \
  doc/latex/mahjongkit/README.md \
  doc/latex/mahjongkit/README-zh.md \
  doc/latex/mahjongkit/README-ja.md \
  doc/latex/mahjongkit/mahjongkit-i18n-zh.tex \
  doc/latex/mahjongkit/mahjongkit-i18n-ja.tex \
  doc/latex/mahjongkit/mahjongkit-i18n-zh.pdf \
  doc/latex/mahjongkit/mahjongkit-i18n-ja.pdf \
  doc/latex/mahjongkit/THIRD-PARTY.md \
  doc/latex/mahjongkit/LICENSE \
  doc/latex/mahjongkit/mahjongkit-banner.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-annotation.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-custom-stack.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-hand.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-inline.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-quad.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-stacked.png \
  doc/latex/mahjongkit/mahjongkit-gallery-notation-veil.png \
  doc/latex/mahjongkit/mahjongkit-gallery-record.png \
  doc/latex/mahjongkit/mahjongkit-gallery-river.png \
  doc/latex/mahjongkit/mahjongkit-gallery-symbols-circles.png \
  doc/latex/mahjongkit/mahjongkit-gallery-symbols-cn-sticks.png \
  doc/latex/mahjongkit/mahjongkit-gallery-symbols-dice.png \
  doc/latex/mahjongkit/mahjongkit-gallery-symbols-jp-sticks.png \
  doc/latex/mahjongkit/mahjongkit-gallery-symbols-winds.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tabletop-3p.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tabletop-4p.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-back.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-cn-honours.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-cn-suits.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-flowers.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-jp-honours.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-jp-suits.png \
  doc/latex/mahjongkit/mahjongkit-gallery-tiles-red.png \
  source/latex/mahjongkit/mahjongkit.dtx \
  source/latex/mahjongkit/mahjongkit.ins \
  source/latex/mahjongkit/mahjongkitdoc.sty
do
  test -f "$TMP/texmf/$f" || { echo "FAIL: TDS archive missing $f"; exit 1; }
done

test ! -e "$TMP/texmf/doc/latex/mahjongkit/README" || { echo "FAIL: TDS archive contains redundant plain README"; exit 1; }

# Runtime tree must be flat: all package PDFs live directly in tex/latex/mahjongkit.
nested_assets="$(find "$TMP/texmf/tex/latex/mahjongkit" -mindepth 1 -type d -print || true)"
[ -z "$nested_assets" ] || { echo "FAIL: TDS tex tree has nested asset directories"; exit 1; }

for f in \
  mahjongkit.sty mahjongkit-tiles-jp.pdf mahjongkit-tiles-cn.pdf \
  mahjongkit-tile-bodies.pdf mahjongkit-face-overlays.pdf \
  mahjongkit-sticks.pdf mahjongkit-auxiliary-symbols.pdf
do
  found="$( cd "$TMP/doc" && TEXMFHOME="$TMP/texmf" TEXINPUTS="$TMP/doc:" \
    kpsewhich "$f" )"
  case "$found" in
    "$TMP/texmf"/*) ;;
    *) echo "FAIL: kpathsea did not resolve $f from TDS (got '$found')"; exit 1 ;;
  esac
done

for f in \
  mahjongkit-i18n-zh.tex mahjongkit-i18n-ja.tex \
  mahjongkit-i18n-zh.pdf mahjongkit-i18n-ja.pdf
do
  found="$( cd "$TMP/doc" && TEXMFHOME="$TMP/texmf" \
    TEXINPUTS="$TMP/doc:$TMP/texmf//:" kpsewhich "$f" )"
  case "$found" in
    "$TMP/texmf/doc/latex/mahjongkit/"*) ;;
    *) echo "FAIL: kpathsea did not resolve doc file $f from TDS doc tree (got '$found')"; exit 1 ;;
  esac
done
python3 "$ROOT/tests/check-pdf-links.py" \
  "$TMP/texmf/doc/latex/mahjongkit" \
  mahjongkit.pdf mahjongkit-zh.pdf \
  mahjongkit-i18n-zh.pdf mahjongkit-i18n-ja.pdf

cat > "$TMP/smoke.tex" <<'SMOKE'
\documentclass{article}
\usepackage{mahjongkit}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>?}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjdie{3}\quad\mjdice{1,4}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjdeftileset{smoke}{tile-pdf=mahjongkit-tiles-jp.pdf}%
\mjsetup{tile-set=smoke, back-color=red}\mjtiles{X}\mjsetup{tile-set=jp}\par
\begin{mjrecord}deal=123m, draw={1m,V}, discard={2m,_}, final=123m\end{mjrecord}\par
\begin{mjrecord}
  deal=123m,
  layout={columns=4},
  final=123m
\end{mjrecord}\par
\begin{mjtable}self-wind=east, tiles={face-background=true},
  self={hand=123m, hand-muted=true},
  next={river={1m,2m}}, opposite={river={3m}}, prev={river={4m}}\end{mjtable}
\end{document}
SMOKE

fail=0
for engine in xelatex pdflatex lualatex latex; do
  dir="$TMP/doc-$engine"
  mkdir -p "$dir"
  cp "$TMP/smoke.tex" "$dir/smoke.tex"
  out=pdf
  [ "$engine" = latex ] && out=dvi
  ( cd "$dir" && TEXMFHOME="$TMP/texmf" TEXINPUTS="$dir:" \
      timeout 60 "$engine" -interaction=nonstopmode -halt-on-error \
        smoke.tex >smoke.out 2>&1 )
  rc=$?
  if [ "$rc" -eq 0 ] && [ -s "$dir/smoke.$out" ] &&
     ! grep -q 'Package mahjongkit Error' "$dir/smoke.log" &&
     ! grep -q 'not found' "$dir/smoke.log"; then
    printf 'ok    install-compile %-9s\n' "$engine"
  else
    printf 'FAIL  install-compile %-9s exit %s\n' "$engine" "$rc"
    grep -E '^!|Package mahjongkit Error|not found' "$dir/smoke.log" | head -5
    fail=1
  fi
done
[ "$fail" -eq 0 ] || exit 1
echo "TDS install smoke test: PASS"
