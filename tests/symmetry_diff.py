#!/usr/bin/env python3
"""Structural symmetry metric for a trimmed table and its 90-degree rotation.

The structural comparison normalises the layout to a 24x24 grid after a
Gaussian blur, so one-pixel anti-aliasing on rotated tiles and glyphs is
filtered out.  The full-resolution fraction is reported separately.

Usage: symmetry_diff.py ORIGINAL ROTATED DIFF_OUT
"""
import sys
from PIL import Image, ImageFilter
import numpy as np

SIZE = 24
BLUR = 3


def rgb(path):
    return np.asarray(Image.open(path).convert("RGB")).astype(np.int16)


def main():
    orig, rot, out = sys.argv[1:4]
    A = rgb(orig)
    B = rgb(rot)
    n = min(A.shape[0], B.shape[0])
    A, B = A[:n, :n], B[:n, :n]

    d = np.abs(A - B)
    fr = d.max(axis=2)
    raster = float((fr[8:-8, 8:-8] > 10).mean())

    blur = ImageFilter.GaussianBlur(BLUR)
    A24 = Image.fromarray(A.astype(np.uint8)).filter(blur).resize((SIZE, SIZE), Image.BOX)
    B24 = Image.fromarray(B.astype(np.uint8)).filter(blur).resize((SIZE, SIZE), Image.BOX)
    ds = np.abs(np.asarray(A24, np.int16) - np.asarray(B24, np.int16)).max(axis=2)
    struct = float((ds > 10).mean())
    half = int(SIZE * 0.30)
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    mask = ~((np.abs(yy - SIZE / 2) < half) & (np.abs(xx - SIZE / 2) < half))
    arms = float((ds[mask] > 10).mean())

    raw = np.clip(d * 4, 0, 255).astype(np.uint8)
    Image.fromarray(raw).save(out.replace(".png", "-raw.png"))
    bits = np.where(ds > 10, 255, 0).astype(np.uint8)
    Image.fromarray(bits).resize((n, n), Image.NEAREST).save(out)
    print(f"0 0 {float(d.mean()):.4f} {raster*100:.4f} {struct*100:.4f} {arms*100:.4f}")


if __name__ == "__main__":
    main()
