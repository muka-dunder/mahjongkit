#!/usr/bin/env python3
"""Check horizontal centring of the automatic top-view centre panel.

The package lays the automatic panel out as a vertical box.  A plain
vertical box left-aligns its lines, so narrower dora/text/deposit rows can
drift left of the panel centre.  This test compiles tests/panel-center.tex,
renders it at 600 dpi, locates the white panel and each central dark row,
and verifies that every row centre is within a small pixel tolerance of the
panel centre.

Requires poppler (pdftoppm), Pillow and NumPy; all are already needed by
the symmetry and golden visual checks.
"""
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
FIXTURE = ROOT / "tests" / "panel-center.tex"
PDF = ROOT / "tests" / "panel-center.pdf"
# Ink-bounding-box centre vs panel centre.  8 px at 600 dpi (about 0.34 mm)
# absorbs glyph sidebearings and the stick asset's internal padding; a
# left-drifted row in the old un-centred stack was off by tens of pixels.
TOLERANCE = 8.0  # pixels at 600 dpi


def runs(mask):
    out = []
    start = None
    for i, value in enumerate(mask):
        if value and start is None:
            start = i
        elif not value and start is not None:
            out.append((start, i - 1))
            start = None
    if start is not None:
        out.append((start, len(mask) - 1))
    return out


def table_crop(image):
    rgb = np.asarray(image).astype(np.int16)
    red, green, blue = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    mask = (
        (green > 70)
        & (2 * green > 3 * red)
        & (2 * green > 3 * blue)
    )
    ys, xs = np.where(mask)
    if len(xs) == 0:
        raise SystemExit("panel-center: no green table found")
    return rgb[ys.min() : ys.max() + 1, xs.min() : xs.max() + 1]


def panel_box(crop):
    """Find the central white panel by projection through the table centre."""
    white = (
        (crop[:, :, 0] > 240)
        & (crop[:, :, 1] > 240)
        & (crop[:, :, 2] > 240)
    )
    side = max(crop.shape[:2])
    cx, cy = crop.shape[1] // 2, crop.shape[0] // 2
    columns = [r for r in runs(white.sum(axis=0) > 0.08 * side) if r[0] <= cx <= r[1]]
    rows = [r for r in runs(white.sum(axis=1) > 0.08 * side) if r[0] <= cy <= r[1]]
    if not columns or not rows:
        raise SystemExit("panel-center: could not locate the centre panel")
    x0, x1 = columns[0]
    y0, y1 = rows[0]
    return crop[y0 : y1 + 1, x0 : x1 + 1]


def row_centres(panel):
    """Locate the panel centre and the ink box of every layout row.

    Row bands are derived from the ink in the central 70 % of the panel
    only.  Rotated player scores and corner seat labels live in the outer
    bands, and their tall glyphs (a sideways ``25000`` spans several
    lines) would otherwise bridge the gap between two short text lines and
    merge them into one band.  Vertically, a row may contain short blank
    gaps: a deposit stick is drawn as a hollow outline, so between its top
    and bottom stroke only the 2 px side edges and the count glyph carry
    ink.  Gaps shorter than 1 % of the panel height (about 0.7 pt at the
    default size) therefore still belong to the same row, while the
    smallest real line spacing in the fixtures is more than twice that.
    """
    dark = panel.max(axis=2) < 100
    height, width = dark.shape
    core = dark[:, int(0.15 * width) : int(0.85 * width) + 1].sum(axis=1)
    blank_limit = max(2, int(round(0.01 * height)))

    bands = []
    start = None
    blank = 0
    for i, count in enumerate(core):
        if count:
            if start is None:
                start = i
            blank = 0
        elif start is not None:
            blank += 1
            if blank > blank_limit:
                bands.append((start, i - blank))
                start = None
    if start is not None:
        bands.append((start, height - 1))

    centre = (width - 1) / 2
    found = []
    for y0, y1 in bands:
        # Corner seat names and edge scores live in the outer 15 % bands.
        if y0 < 0.15 * height or y1 > 0.85 * height:
            continue
        columns = np.where(dark[y0 : y1 + 1].any(axis=0))[0]
        if len(columns) == 0:
            continue
        central = columns[(columns > 0.15 * width) & (columns < 0.85 * width)]
        if len(central) < 0.10 * width:
            continue
        found.append(
            (y0, y1, (central.min() + central.max()) / 2, central.min(), central.max())
        )
    return centre, found


def main():
    env = os.environ.copy()
    env["TEXINPUTS"] = f"{ROOT}:" + env.get("TEXINPUTS", "")
    result = subprocess.run(
        [
            "xelatex",
            "-interaction=nonstopmode",
            "-halt-on-error",
            "-output-directory",
            str(ROOT / "tests"),
            str(FIXTURE),
        ],
        cwd=ROOT,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode != 0:
        print(result.stdout[-4000:])
        raise SystemExit("panel-center: fixture did not compile")

    with tempfile.TemporaryDirectory(prefix="mahjongkit-panel-center-") as tmp:
        prefix = Path(tmp) / "page"
        render = subprocess.run(
            ["pdftoppm", "-png", "-r", "600", str(PDF), str(prefix)],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        pages = sorted(Path(tmp).glob("page-*.png"))
        if render.returncode != 0 or not pages:
            raise SystemExit("panel-center: could not render the fixture")

        failed = 0
        for number, page in enumerate(pages, 1):
            panel = panel_box(table_crop(Image.open(page).convert("RGB")))
            centre, rows = row_centres(panel)
            if len(rows) < 2:
                print(f"page {number}: only {len(rows)} central row(s)")
                failed += 1
                continue
            offsets = [abs(row[2] - centre) for row in rows]
            worst = max(offsets)
            print(
                "page {}: panel {}x{}, centre {:.1f}px, rows {}, "
                "max offset {:.1f}px".format(
                    number, panel.shape[1], panel.shape[0], centre, len(rows), worst
                )
            )
            if worst > TOLERANCE:
                failed += 1
                for y0, y1, row_centre, left, right in rows:
                    if abs(row_centre - centre) > TOLERANCE:
                        print(
                            f"  FAIL row y={y0}-{y1}: centre {row_centre:.1f}px, "
                            f"offset {row_centre - centre:+.1f}px (x {left}-{right})"
                        )
        if failed:
            raise SystemExit(
                f"panel-center: {failed} page(s) exceeded {TOLERANCE:.1f}px tolerance"
            )
        print(f"panel center test: PASS ({len(pages)} pages)")


if __name__ == "__main__":
    main()
