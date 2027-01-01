#!/usr/bin/env python3
"""Verify every page-map entry against the bundled 78-page tile sheets.

For each name in \\c_@@_tile_page_prop, render the corresponding page
through the internal tile renderer (not the public tokenizer) and check
that the page included from the tile PDF equals the mapped page.  Both
the JP and CN sheets are checked.
"""
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DTX = os.path.join(ROOT, 'mahjongkit.dtx')


def load_map():
    s = open(DTX, encoding='utf-8').read()
    m = re.search(
        r'\\prop_const_from_keyval:Nn \\c_@@_tile_page_prop\s*\{(.*?)\n\}',
        s, re.S)
    if not m:
        raise SystemExit('could not locate tile page map')
    pairs = re.findall(r'([A-Za-z0-9]+)\s*=\s*(\d+)', m.group(1))
    if len(pairs) != len(set(k for k, _ in pairs)):
        raise SystemExit('duplicate tile name in page map')
    return pairs


def run_case(pairs, tag, tmp):
    tex = os.path.join(tmp, 'pagemap-%s.tex' % tag)
    with open(tex, 'w', encoding='utf-8') as fh:
        fh.write('\\documentclass{article}\n')
        fh.write('\\usepackage{mahjongkit}\n')
        fh.write('% disable tile box cache so every include appears in the log\n')
        fh.write('\\ExplSyntaxOn\n')
        fh.write('\\bool_gset_false:N \\g__mahjongkit_tile_cache_enabled_bool\n')
        fh.write('\\ExplSyntaxOff\n')
        fh.write('\\pagestyle{empty}\n')
        fh.write('\\begin{document}\n')
        if tag == 'cn':
            fh.write('\\mjsetup{tile-set=cn}\n')
        fh.write('\\ExplSyntaxOn\n')
        fh.write('\\dim_set:Nn \\l__mahjongkit_tile_height_dim {3ex}\n')
        fh.write('\\dim_set:Nn \\l__mahjongkit_tile_width_dim '
                 '{3ex * \\__mahjongkit_aspect_ratio:}\n')
        for name, _ in pairs:
            fh.write('\\noindent\\__mahjongkit_tile:n {%s}\\par\n' % name)
        fh.write('\\ExplSyntaxOff\n')
        fh.write('\\end{document}\n')
    env = dict(os.environ, TEXINPUTS=ROOT + os.pathsep)
    r = subprocess.run(
        ['xelatex', '-interaction=nonstopmode', '-halt-on-error',
         '-output-directory=' + tmp, tex],
        cwd=ROOT, env=env, stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL)
    if r.returncode != 0:
        return False, 'xelatex failed'
    log = open(os.path.join(tmp, 'pagemap-%s.log' % tag),
               encoding='utf-8', errors='replace').read()
    got = [int(n) for n in re.findall(r'<use mahjongkit-tiles-%s\.pdf, page (\d+)>' % tag, log)]
    want = [int(p) for _, p in pairs]
    if got != want:
        for i, (g, w) in enumerate(zip(got, want)):
            if g != w:
                return False, 'entry %d (%s): got page %d, want %d' % (
                    i + 1, pairs[i][0], g, w)
        return False, 'rendered %d pages, expected %d' % (len(got), len(want))
    return True, 'ok (%d pages)' % len(got)


# Shorthand aliases that intentionally share a page with a canonical name.
# 1f..8f are the flower shorthand (Spring..Chrysanthemum).
ALIASES = {'%df' % i: 34 + i for i in range(1, 9)}


def main():
    pairs = load_map()
    if len(pairs) != 85 + len(ALIASES):
        print('FAIL: expected %d page-map entries, got %d'
              % (85 + len(ALIASES), len(pairs)))
        return 1
    canonical = [(k, p) for k, p in pairs if k not in ALIASES]
    pages = [int(p) for _, p in canonical]
    if len(canonical) != 85 or sorted(set(pages)) != list(range(1, 79)):
        print('FAIL: canonical page map does not cover 1..78')
        return 1
    if dict(pairs).get('Jok') != '78':
        print('FAIL: joker Jok does not map to page 78')
        return 1
    by_name = dict(pairs)
    for name, page in ALIASES.items():
        if by_name.get(name) != str(page):
            print('FAIL: alias %s maps to %r, want %d'
                  % (name, by_name.get(name), page))
            return 1
    failed = False
    with tempfile.TemporaryDirectory(prefix='mahjongkit-pagemap-') as tmp:
        for tag in ('jp', 'cn'):
            ok, msg = run_case(pairs, tag, tmp)
            print('%s %-3s %s' % ('ok  ' if ok else 'FAIL', tag, msg))
            failed = failed or not ok
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
