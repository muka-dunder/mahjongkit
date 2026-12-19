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
  tex/latex/mahjongkit/mahjongkit-bg.pdf \
  tex/latex/mahjongkit/mahjongkit-symbols.pdf \
  tex/latex/mahjongkit/mahjongkit-sticks.pdf \
  tex/latex/mahjongkit/mahjongkit-wind-markers.pdf \
  tex/latex/mahjongkit/mahjongkit-veil.pdf \
  tex/latex/mahjongkit/mahjongkit-veil-face.pdf \
  tex/latex/mahjongkit/mahjongkit-back.pdf \
  doc/latex/mahjongkit/mahjongkit.pdf \
  doc/latex/mahjongkit/README.md \
  doc/latex/mahjongkit/THIRD-PARTY.md \
  doc/latex/mahjongkit/LICENSE \
  doc/latex/mahjongkit/mahjongkit-banner.png \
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
  mahjongkit-bg.pdf mahjongkit-symbols.pdf mahjongkit-sticks.pdf \
  mahjongkit-wind-markers.pdf mahjongkit-veil.pdf mahjongkit-veil-face.pdf \
  mahjongkit-back.pdf
do
  found="$( cd "$TMP/doc" && TEXMFHOME="$TMP/texmf" TEXINPUTS="$TMP/doc:" \
    kpsewhich "$f" )"
  case "$found" in
    "$TMP/texmf"/*) ;;
    *) echo "FAIL: kpathsea did not resolve $f from TDS (got '$found')"; exit 1 ;;
  esac
done

cat > "$TMP/smoke.tex" <<'SMOKE'
\documentclass{article}
\usepackage{mahjongkit}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjdeftileset{smoke}{tile-pdf=mahjongkit-tiles-jp.pdf}%
\mjsetup{tile-set=smoke, back-color=red}\mjtiles{X}\mjsetup{tile-set=jp}\par
\mjtabletop[view=east, tile-bg=true, self={hand=123m, cover=true},
  next={river={1m,2m}}, opposite={river={3m}}, prev={river={4m}}]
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
