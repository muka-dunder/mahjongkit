#!/usr/bin/env python3
"""Verify that relative local links in shipped PDFs resolve beside the PDFs.

Usage: check-pdf-links.py <directory> <pdf-name> [<pdf-name> ...]

Uses poppler's pdftohtml XML output (already present in the test dependencies)
to extract local file targets without adding a Python PDF library dependency.
External URLs and internal page links are ignored.
"""

from __future__ import annotations

import re
import subprocess
import sys
import urllib.parse
from pathlib import Path


def extract_local_targets(pdf: Path) -> set[str]:
    proc = subprocess.run(
        [
            "pdftohtml",
            "-xml",
            "-hidden",
            "-i",
            "-nodrm",
            "-stdout",
            str(pdf),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"pdftohtml failed for {pdf} (exit {proc.returncode}): "
            f"{proc.stderr.strip()[:300]}"
        )

    targets: set[str] = set()
    raw = proc.stdout

    # XML text links and GoToR/file annotations both appear as href/filename
    # values in poppler's XML output.
    for pattern in (r'href="([^"]+)"', r'filename\s+([^\s<>"\']+)'):
        for match in re.finditer(pattern, raw):
            target = match.group(1).strip()
            if not target or target.startswith("#"):
                continue
            if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", target):
                continue  # external scheme
            if ".html#" in target:
                continue  # pdftohtml-generated internal cross-page link
            if target.endswith(".html"):
                continue
            targets.add(urllib.parse.unquote(target))

    return targets


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(
            "usage: check-pdf-links.py <directory> <pdf-name> [<pdf-name> ...]",
            file=sys.stderr,
        )
        return 2

    base = Path(argv[1])
    failures: list[str] = []
    checked = 0

    for name in argv[2:]:
        pdf = base / name
        if not pdf.is_file():
            failures.append(f"missing PDF: {pdf}")
            continue
        try:
            targets = extract_local_targets(pdf)
        except RuntimeError as exc:
            failures.append(str(exc))
            continue
        for target in sorted(targets):
            checked += 1
            if not (pdf.parent / target).exists():
                failures.append(f"{name}: broken relative link target '{target}'")

    if failures:
        for failure in failures:
            print(f"FAIL: {failure}", file=sys.stderr)
        return 1

    print(f"PDF relative-link check: PASS ({checked} target references checked)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
