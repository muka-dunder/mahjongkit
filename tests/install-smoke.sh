#!/bin/bash
# Smoke-test the built TDS archive from a clean temporary TEXMFHOME,
# asserting that every required runtime/documentation/source file resolves
# from the unpacked TDS and that a representative document compiles under
# all supported engines.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ZIP="$ROOT/mjtex.tds.zip"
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
  tex/latex/mjtex/mjtex.sty \
  tex/latex/mjtex/mjtex-tiles-jp.pdf \
  tex/latex/mjtex/mjtex-tiles-cn.pdf \
  tex/latex/mjtex/symbols/mjtex-bg.pdf \
  tex/latex/mjtex/symbols/star.pdf \
  tex/latex/mjtex/symbols/sticks.pdf \
  tex/latex/mjtex/symbols/wind-markers.pdf \
  tex/latex/mjtex/symbols/take.pdf \
  tex/latex/mjtex/symbols/take-face.pdf \
  tex/latex/mjtex/symbols/back-red.pdf \
  doc/latex/mjtex/mjtex.pdf \
  doc/latex/mjtex/README \
  doc/latex/mjtex/README.md \
  doc/latex/mjtex/THIRD-PARTY.md \
  doc/latex/mjtex/LICENSE \
  doc/latex/mjtex/imgs/banner.png \
  source/latex/mjtex/mjtex.dtx \
  source/latex/mjtex/mjtex.ins \
  source/latex/mjtex/mjtexdoc.sty
do
  test -f "$TMP/texmf/$f" || { echo "FAIL: TDS archive missing $f"; exit 1; }
done

for f in \
  mjtex.sty mjtex-tiles-jp.pdf mjtex-tiles-cn.pdf \
  mjtex-bg.pdf star.pdf sticks.pdf wind-markers.pdf \
  take.pdf take-face.pdf back-red.pdf symbols/back-red.pdf
do
  found="$( cd "$TMP/doc" && TEXMFHOME="$TMP/texmf" TEXINPUTS="$TMP/doc:" \
    kpsewhich "$f" )"
  case "$found" in
    "$TMP/texmf"/*) ;;
    *) echo "FAIL: kpathsea did not resolve $f from TDS (got '$found')"; exit 1 ;;
  esac
done

cat > "$TMP/smoke.tex" <<'EOF'
\documentclass{article}
\usepackage{mjtex}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjdeftileset{smoke}{tile-pdf=mjtex-tiles-jp.pdf}%
\mjsetup{tile-set=smoke, back-color=red}\mjtiles{X}\mjsetup{tile-set=jp}\par
\mjtabletop[view=east, tile-bg=true, self={hand=123m, cover=true},
  next={river={1m,2m}}, opposite={river={3m}}, prev={river={4m}}]
\end{document}
EOF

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
     ! grep -q 'Package mjtex Error' "$dir/smoke.log" &&
     ! grep -q 'not found' "$dir/smoke.log"; then
    printf 'ok    install-compile %-9s\n' "$engine"
  else
    printf 'FAIL  install-compile %-9s exit %s\n' "$engine" "$rc"
    grep -E '^!|Package mjtex Error|not found' "$dir/smoke.log" | head -5
    fail=1
  fi
done
[ "$fail" -eq 0 ] || exit 1
echo "TDS install smoke test: PASS"
