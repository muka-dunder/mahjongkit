#!/bin/bash
# Validate the l3build CTAN archive (mahjongkit-ctan.zip): flat package tree,
# unique prefixed assets, no duplicates, and a clean compile from the extracted
# tree.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ZIP="$ROOT/mahjongkit-ctan.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

[ -f "$ZIP" ] || fail "$ZIP not found (run make l3build-ctan)"
unzip -q "$ZIP" -d "$TMP/zip" || fail "could not unzip $ZIP"
BASE="$TMP/zip/mahjongkit"
[ -d "$BASE" ] || fail "missing top-level mahjongkit/ directory in CTAN archive"

# The CTAN archive must be flat: only top-level files inside mahjongkit/.
nested="$(unzip -Z1 "$ZIP" | grep -E '^mahjongkit/.+/' || true)"
[ -z "$nested" ] || fail "CTAN archive is not flat: $(printf '%s' "$nested" | tr '\n' ' ')"

# Required package, source, documentation, and runtime files at the archive root.
for f in \
  mahjongkit.dtx mahjongkit.ins mahjongkitdoc.sty mahjongkit.pdf \
  mahjongkit-zh.tex mahjongkit-zh.pdf \
  README.md THIRD-PARTY.md LICENSE \
  mahjongkit-tiles-jp.pdf mahjongkit-tiles-cn.pdf \
  mahjongkit-bg.pdf mahjongkit-symbols.pdf mahjongkit-sticks.pdf \
  mahjongkit-wind-markers.pdf \
  mahjongkit-veil.pdf mahjongkit-veil-face.pdf mahjongkit-back.pdf \
  mahjongkit-banner.png \
  mahjongkit-gallery-tiles.png \
  mahjongkit-gallery-notation.png \
  mahjongkit-gallery-tabletop.png \
  mahjongkit-gallery-record.png \
  mahjongkit-gallery-symbols.png
do
  test -f "$BASE/$f" || fail "CTAN archive missing mahjongkit/$f"
done

test ! -e "$BASE/README" || fail "CTAN archive contains redundant plain README"
test ! -e "$BASE/mahjongkit.sty" || fail "CTAN archive contains generated mahjongkit.sty"

# Reject tests, tools, VCS/workflow metadata, build workspace, generated
# auxiliaries, and nested archives.
entries="$(unzip -Z1 "$ZIP")"
bad="$(printf '%s\n' "$entries" | grep -E \
  '(^|/)(tests|tools|\.git|\.forgejo|\.opencode|\.jj|build|symbols|imgs)(/|$)|\.(aux|log|idx|ilg|ind|out|toc|cmds|lpz|xdv|dvi)$|\.zip$' || true)"
[ -z "$bad" ] || fail "CTAN archive contains forbidden entries: $(printf '%s' "$bad" | tr '\n' ' ')"
if printf '%s\n' "$entries" | grep -Eq '(^/|(^|/)\.\.(/|$))'; then
  fail "CTAN archive contains unsafe absolute or parent paths"
fi
dups="$(printf '%s\n' "$entries" | grep -v '/$' | sed 's|^mahjongkit/||' | sort | uniq -d || true)"
[ -z "$dups" ] || fail "CTAN archive contains duplicate entries: $(printf '%s' "$dups" | tr '\n' ' ')"

# Generate the package style from the shipped sources, as CTAN does not
# accept generated files in the upload archive.
if ! ( cd "$BASE" && timeout 60 latex -interaction=nonstopmode -halt-on-error \
      mahjongkit.ins >"$TMP/unpack.out" 2>&1 ); then
  cat "$TMP/unpack.out" >&2
  fail "could not generate mahjongkit.sty from mahjongkit.ins"
fi
test -f "$BASE/mahjongkit.sty" || fail "mahjongkit.ins did not generate mahjongkit.sty"

# No conflicting legacy alias or old package/image names.
if grep -q '\\mahjongriver' "$BASE/mahjongkit.sty"; then
  fail "generated mahjongkit.sty still defines \\mahjongriver"
fi
for old in take.pdf take-face.pdf star.pdf symbols.pdf sticks.pdf wind-markers.pdf back-red.pdf back-white.pdf; do
  test ! -e "$BASE/$old" || fail "CTAN archive contains unprefixed asset $old"
done

# Resolve runtime files from the extracted flat CTAN tree, then compile a
# representative document under all supported engines.
mkdir -p "$TMP/doc"
for f in \
  mahjongkit.sty mahjongkit-tiles-jp.pdf mahjongkit-tiles-cn.pdf \
  mahjongkit-bg.pdf mahjongkit-symbols.pdf mahjongkit-sticks.pdf \
  mahjongkit-wind-markers.pdf mahjongkit-veil.pdf mahjongkit-veil-face.pdf \
  mahjongkit-back.pdf
do
  found="$( cd "$TMP/doc" && TEXINPUTS="$BASE:" \
    kpsewhich "$f" )"
  case "$found" in
    "$BASE"/*) ;;
    *) fail "kpathsea did not resolve $f from extracted CTAN tree (got '$found')" ;;
  esac
done

cat > "$TMP/doc/smoke.tex" <<'SMOKE'
\documentclass{article}
\usepackage{mahjongkit}
\pagestyle{empty}
\begin{document}
\mjtiles{123m<456p>}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjriver[cols=2]{1m,2m,3m}\par
\mjtabletop[view=east, tile-bg=true, self={hand=123m, cover=true},
  next={river={1m,2m}}, opposite={river={3m}}, prev={river={4m}}]
\end{document}
SMOKE

for engine in xelatex pdflatex lualatex latex; do
  dir="$TMP/doc-$engine"
  mkdir -p "$dir"
  cp "$TMP/doc/smoke.tex" "$dir/smoke.tex"
  out=pdf
  [ "$engine" = latex ] && out=dvi
  ( cd "$dir" && TEXINPUTS="$BASE:" \
      timeout 60 "$engine" -interaction=nonstopmode -halt-on-error \
        smoke.tex >smoke.out 2>&1 )
  rc=$?
  if [ "$rc" -eq 0 ] && [ -s "$dir/smoke.$out" ] &&
     ! grep -q 'Package mahjongkit Error' "$dir/smoke.log" &&
     ! grep -q 'not found' "$dir/smoke.log"; then
    printf 'ok    ctan-compile %-9s\n' "$engine"
  else
    printf 'FAIL  ctan-compile %-9s exit %s\n' "$engine" "$rc" >&2
    grep -E '^!|Package mahjongkit Error|not found' "$dir/smoke.log" | head -5 >&2
    exit 1
  fi
done

echo "CTAN package check: PASS ($ZIP)"
