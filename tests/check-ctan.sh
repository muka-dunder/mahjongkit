#!/bin/bash
# Validate the l3build CTAN archive (mahjongkit-ctan.zip): flat package tree,
# exact flat allowlist, unique prefixed assets, no duplicates, and a clean
# compile from the extracted tree.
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
  mahjongkit-ja.tex mahjongkit-ja.pdf \
  README.md README-zh.md README-ja.md THIRD-PARTY.md LICENSE \
  mahjongkit-i18n-zh.tex mahjongkit-i18n-ja.tex \
  mahjongkit-i18n-zh.pdf mahjongkit-i18n-ja.pdf \
  mahjongkit-tiles-jp.pdf mahjongkit-tiles-cn.pdf \
  mahjongkit-tile-bodies.pdf mahjongkit-face-overlays.pdf \
  mahjongkit-sticks.pdf mahjongkit-auxiliary-symbols.pdf \
  mahjongkit-banner.png \
  mahjongkit-gallery-notation-annotation.png \
  mahjongkit-gallery-notation-custom-stack.png \
  mahjongkit-gallery-notation-hand.png \
  mahjongkit-gallery-notation-inline.png \
  mahjongkit-gallery-notation-quad.png \
  mahjongkit-gallery-notation-stacked.png \
  mahjongkit-gallery-notation-veil.png \
  mahjongkit-gallery-record.png \
  mahjongkit-gallery-river.png \
  mahjongkit-gallery-symbols-circles.png \
  mahjongkit-gallery-symbols-cn-sticks.png \
  mahjongkit-gallery-symbols-dice.png \
  mahjongkit-gallery-symbols-jp-sticks.png \
  mahjongkit-gallery-symbols-winds.png \
  mahjongkit-gallery-tabletop-3p.png \
  mahjongkit-gallery-tabletop-4p.png \
  mahjongkit-gallery-tiles-back.png \
  mahjongkit-gallery-tiles-cn-honours.png \
  mahjongkit-gallery-tiles-cn-suits.png \
  mahjongkit-gallery-tiles-flowers.png \
  mahjongkit-gallery-tiles-jp-honours.png \
  mahjongkit-gallery-tiles-jp-suits.png \
  mahjongkit-gallery-tiles-red.png
do
  test -f "$BASE/$f" || fail "CTAN archive missing mahjongkit/$f"
done

test ! -e "$BASE/README" || fail "CTAN archive contains redundant plain README"
test ! -e "$BASE/mahjongkit.sty" || fail "CTAN archive contains generated mahjongkit.sty"

# Reject tests, tools, docs, showcase, VCS/workflow metadata, build
# workspace, build tooling, the source-only social preview and editable SVG
# sources, generated auxiliaries, and nested archives (including .tds.zip).
entries="$(unzip -Z1 "$ZIP")"
bad="$(printf '%s\n' "$entries" | grep -E \
  '(^|/)(tests|tools|docs|showcase|\.git|\.forgejo|\.opencode|\.jj|build|symbols|imgs)(/|$)|(^|/)(Makefile|build\.lua|mahjongkit\.sty|mahjongkit-social-preview\.(png|svg)|mahjongkit-banner\.svg)$|\.(aux|log|idx|ilg|ind|out|toc|cmds|lpz|xdv|dvi|hd|glo|gls|fls|fdb_latexmk|nav|snm|vrb|lof|lot)$|\.synctex|\.zip$' || true)"
[ -z "$bad" ] || fail "CTAN archive contains forbidden entries: $(printf '%s' "$bad" | tr '\n' ' ')"
if printf '%s\n' "$entries" | grep -q '\.tds\.zip$'; then
  fail "CTAN archive contains nested TDS archive (.tds.zip)"
fi
if printf '%s\n' "$entries" | grep -Eq '(^/|(^|/)\.\.(/|$))'; then
  fail "CTAN archive contains unsafe absolute or parent paths"
fi
dups="$(printf '%s\n' "$entries" | grep -v '/$' | sed 's|^mahjongkit/||' | sort | uniq -d || true)"
[ -z "$dups" ] || fail "CTAN archive contains duplicate entries: $(printf '%s' "$dups" | tr '\n' ' ')"

# CTAN Upload Addendum hygiene: exact flat allowlist (missing and extra
# entries), valid names, no empty files, no symlinks or executable bits,
# UTF-8/LF text, README presence, archive freshness, doc PDF/source pairing,
# and the mahjongkit.ins installation-banner rule.
python3 "$ROOT/tests/check-ctan-hygiene.py" "$ZIP" "$ROOT" || exit 1

# Relative PDF links must resolve beside the shipped PDFs.
python3 "$ROOT/tests/check-pdf-links.py" "$BASE" \
  mahjongkit.pdf mahjongkit-zh.pdf mahjongkit-ja.pdf \
  mahjongkit-i18n-zh.pdf mahjongkit-i18n-ja.pdf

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
for old in star.pdf symbols.pdf sticks.pdf panel-sticks.pdf wind-markers.pdf dice.pdf back-red.pdf back-white.pdf tile-bodies.pdf face-overlays.pdf auxiliary-symbols.pdf; do
  test ! -e "$BASE/$old" || fail "CTAN archive contains unprefixed asset $old"
done

# Resolve runtime files from the extracted flat CTAN tree, then compile a
# representative document under all supported engines.
mkdir -p "$TMP/doc"
for f in \
  mahjongkit.sty mahjongkit-tiles-jp.pdf mahjongkit-tiles-cn.pdf \
  mahjongkit-tile-bodies.pdf mahjongkit-face-overlays.pdf \
  mahjongkit-sticks.pdf mahjongkit-auxiliary-symbols.pdf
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
\mjtiles{123m<456p>?}\quad\mjstick{1k}\quad\mjwind{E}\quad\mjdie{3}\quad\mjdice{1,4}\quad\mjcircnum{1}\quad\mjminus\par
\mjhand{123m456p789s11z; -234s}\par
\mjriver[cols=2]{1m,2m,3m}\par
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
     ! grep -q 'deprecated since' "$dir/smoke.log" &&
     ! grep -q 'not found' "$dir/smoke.log"; then
    printf 'ok    ctan-compile %-9s\n' "$engine"
  else
    printf 'FAIL  ctan-compile %-9s exit %s\n' "$engine" "$rc" >&2
    grep -E '^!|Package mahjongkit Error|not found' "$dir/smoke.log" | head -5 >&2
    exit 1
  fi
done

echo "CTAN package check: PASS ($ZIP)"
