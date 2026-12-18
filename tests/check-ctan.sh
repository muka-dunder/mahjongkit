#!/bin/bash
# Validate the l3build CTAN archive (mjtex-ctan.zip): required files,
# forbidden build/test files, and a clean compile from the extracted tree.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ZIP="$ROOT/mjtex-ctan.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

[ -f "$ZIP" ] || fail "$ZIP not found (run make l3build-ctan)"
unzip -q "$ZIP" -d "$TMP/zip" || fail "could not unzip $ZIP"
BASE="$TMP/zip/mjtex"
[ -d "$BASE" ] || fail "missing top-level mjtex/ directory in CTAN archive"

# Required package, source, documentation, and runtime files.
for f in \
  mjtex.dtx mjtex.ins mjtexdoc.sty mjtex.pdf \
  README README.md THIRD-PARTY.md LICENSE \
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
  tex/latex/mjtex/symbols/back-green.pdf \
  tex/latex/mjtex/symbols/back-blue.pdf \
  tex/latex/mjtex/symbols/back-yellow.pdf \
  tex/latex/mjtex/symbols/back-purple.pdf \
  tex/latex/mjtex/symbols/back-orange.pdf \
  tex/latex/mjtex/symbols/back-black.pdf \
  tex/latex/mjtex/symbols/back-white.pdf \
  imgs/banner.png \
  imgs/gallery-symbols.png \
  doc/latex/mjtex/imgs/banner.png \
  doc/latex/mjtex/imgs/gallery-symbols.png
do
  test -f "$BASE/$f" || fail "CTAN archive missing mjtex/$f"
done

# Reject tests, tools, VCS/workflow metadata, build workspace, generated
# auxiliaries, and nested archives.
entries="$(unzip -Z1 "$ZIP")"
bad="$(printf '%s\n' "$entries" | grep -E \
  '(^|/)(tests|tools|\.git|\.forgejo|\.opencode|\.jj|build)(/|$)|\.(aux|log|idx|ilg|ind|out|toc|cmds|lpz|xdv|dvi)$|\.zip$' || true)"
[ -z "$bad" ] || fail "CTAN archive contains forbidden entries: $(printf '%s' "$bad" | tr '\n' ' ')"
if printf '%s\n' "$entries" | grep -Eq '(^/|(^|/)\.\.(/|$))'; then
  fail "CTAN archive contains unsafe absolute or parent paths"
fi

# Resolve runtime files from the extracted CTAN tree, then compile a
# representative document under all supported engines.
if ! mktexlsr "$BASE" >/dev/null 2>&1; then
  fail "mktexlsr failed on extracted CTAN tree"
fi
mkdir -p "$TMP/doc"
for f in \
  mjtex.sty mjtex-tiles-jp.pdf mjtex-tiles-cn.pdf \
  mjtex-bg.pdf star.pdf sticks.pdf wind-markers.pdf \
  take.pdf take-face.pdf back-red.pdf symbols/back-red.pdf
do
  found="$( cd "$TMP/doc" && TEXMFHOME="$BASE" TEXINPUTS="$TMP/doc:" \
    kpsewhich "$f" )"
  case "$found" in
    "$BASE"/*) ;;
    *) fail "kpathsea did not resolve $f from extracted CTAN tree (got '$found')" ;;
  esac
done

cat > "$TMP/doc/smoke.tex" <<'EOF'
\documentclass{article}
\usepackage{mjtex}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjriver[cols=2]{1m,2m,3m}\par
\mjtabletop[view=east, tile-bg=true, self={hand=123m, cover=true},
  next={river={1m,2m}}, opposite={river={3m}}, prev={river={4m}}]
\end{document}
EOF

for engine in xelatex pdflatex lualatex latex; do
  dir="$TMP/doc-$engine"
  mkdir -p "$dir"
  cp "$TMP/doc/smoke.tex" "$dir/smoke.tex"
  out=pdf
  [ "$engine" = latex ] && out=dvi
  ( cd "$dir" && TEXMFHOME="$BASE" TEXINPUTS="$dir:" \
      timeout 60 "$engine" -interaction=nonstopmode -halt-on-error \
        smoke.tex >smoke.out 2>&1 )
  rc=$?
  if [ "$rc" -eq 0 ] && [ -s "$dir/smoke.$out" ] &&
     ! grep -q 'Package mjtex Error' "$dir/smoke.log" &&
     ! grep -q 'not found' "$dir/smoke.log"; then
    printf 'ok    ctan-compile %-9s\n' "$engine"
  else
    printf 'FAIL  ctan-compile %-9s exit %s\n' "$engine" "$rc" >&2
    grep -E '^!|Package mjtex Error|not found' "$dir/smoke.log" | head -5 >&2
    exit 1
  fi
done

echo "CTAN package check: PASS ($ZIP)"
