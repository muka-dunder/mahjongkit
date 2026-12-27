#!/bin/bash
# Cross-engine smoke test: pdfLaTeX, XeLaTeX, LuaLaTeX, and pdfTeX DVI.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
pass=0

cat > "$TMP/engine.tex" <<'EOF'
\documentclass{article}
\usepackage{mahjongkit}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\quad\mjdie{3}\quad\mjdice{1,4}\par
\mjhand{123m456p789s11z; -234s}\par
\mjriver[cols=2]{1m,2m,3m}\par
\begin{mjrecord}deal=123m,draw={1m,V},discard={2m,_},final=123m\end{mjrecord}\par
\begin{mjrecord}
  deal=123m,
  draw={1m,V},
  discard={2m,_},
  final=123m
\end{mjrecord}\par
\begin{mjtable}self-wind=east, tiles={height=1.6ex},
  first-dealer-marker=auto, dice={3,4},
  self={hand=123m, hand-muted=true}, next={river={1m,2m}},
  opposite={river={3m}}, prev={river={4m}}\end{mjtable}
\end{document}
EOF

for engine in pdflatex xelatex lualatex latex; do
  rm -f "$TMP"/engine.{aux,log,pdf,dvi}
  ( cd "$ROOT" && TEXINPUTS="$ROOT:" timeout 60 "$engine" \
      -interaction=nonstopmode -halt-on-error -output-directory="$TMP" \
      "$TMP/engine.tex" >"$TMP/$engine.out" 2>&1 )
  rc=$?
  out=pdf
  [ "$engine" = latex ] && out=dvi
  if [ "$rc" -eq 0 ] && [ -s "$TMP/engine.$out" ] &&
     ! grep -q 'Package mahjongkit Error' "$TMP/engine.log" &&
     ! grep -q 'Cannot determine size of graphic' "$TMP/engine.log"; then
    pass=$((pass+1)); printf 'ok    engine %-9s\n' "$engine"
  else
    fail=$((fail+1)); printf 'FAIL  engine %-9s exit %s\n' "$engine" "$rc"
    grep -E '^!|Package mahjongkit Error|Cannot determine size' "$TMP/engine.log" | head -5
  fi
done

# DVI with graphicx/xcolor preloaded: the documented workaround passes the
# dvipdfmx driver options before loading those packages, then loads mahjongkit.
cat > "$TMP/preload.tex" <<'EOF'
\documentclass{article}
\PassOptionsToPackage{dvipdfmx}{graphicx}
\PassOptionsToPackage{dvipdfmx}{xcolor}
\usepackage{graphicx}
\usepackage{xcolor}
\usepackage{mahjongkit}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\par
\end{document}
EOF
rm -f "$TMP/preload."{aux,log,pdf,dvi}
( cd "$ROOT" && TEXINPUTS="$ROOT:" timeout 60 latex \
    -interaction=nonstopmode -halt-on-error -output-directory="$TMP" \
    "$TMP/preload.tex" >"$TMP/preload.out" 2>&1 )
rc=$?
if [ "$rc" -eq 0 ] && [ -s "$TMP/preload.dvi" ] &&
   ! grep -q 'Cannot determine size of graphic' "$TMP/preload.log"; then
  pass=$((pass+1)); printf 'ok    engine %-9s\n' 'latex+preload'
else
  fail=$((fail+1)); printf 'FAIL  engine %-9s exit %s\n' 'latex+preload' "$rc"
  grep -E '^!|Package mahjongkit Error|Cannot determine size' "$TMP/preload.log" | head -5
fi

echo
echo "engine cases: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
