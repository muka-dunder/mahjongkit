#!/usr/bin/env python3
"""Hygiene checks for the flat mahjongkit CTAN upload archive.

Invoked from tests/check-ctan.sh with the archive path and repository root.
Checks the exact flat allowlist, naming rules, metadata, text encodings,
archive freshness, documentation source pairing, README contents, and the
mahjongkit.ins installation banner rule.
"""

from __future__ import annotations

import hashlib
import os
import re
import stat
import sys
import zipfile

# Exact flat allowlist of files under mahjongkit/ in the CTAN upload archive.
# Keep this in sync with build.lua's sourcefiles/docfiles/textfiles lists.
SOURCE_FILES = {
    "mahjongkit.dtx",
    "mahjongkit.ins",
    "mahjongkitdoc.sty",
}

RUNTIME_ASSET_PDFS = {
    "mahjongkit-tiles-jp.pdf",
    "mahjongkit-tiles-cn.pdf",
    "mahjongkit-tile-bodies.pdf",
    "mahjongkit-face-overlays.pdf",
    "mahjongkit-sticks.pdf",
    "mahjongkit-auxiliary-symbols.pdf",
}

DOC_FILES = {
    "mahjongkit.pdf",
    "mahjongkit-zh.tex",
    "mahjongkit-zh.pdf",
    "mahjongkit-ja.tex",
    "mahjongkit-ja.pdf",
    "mahjongkit-i18n-zh.tex",
    "mahjongkit-i18n-ja.tex",
    "mahjongkit-i18n-zh.pdf",
    "mahjongkit-i18n-ja.pdf",
    "mahjongkit-banner.png",
    "mahjongkit-gallery-notation-annotation.png",
    "mahjongkit-gallery-notation-custom-stack.png",
    "mahjongkit-gallery-notation-hand.png",
    "mahjongkit-gallery-notation-inline.png",
    "mahjongkit-gallery-notation-quad.png",
    "mahjongkit-gallery-notation-stacked.png",
    "mahjongkit-gallery-notation-veil.png",
    "mahjongkit-gallery-record.png",
    "mahjongkit-gallery-river.png",
    "mahjongkit-gallery-symbols-circles.png",
    "mahjongkit-gallery-symbols-cn-sticks.png",
    "mahjongkit-gallery-symbols-dice.png",
    "mahjongkit-gallery-symbols-jp-sticks.png",
    "mahjongkit-gallery-symbols-winds.png",
    "mahjongkit-gallery-tabletop-3p.png",
    "mahjongkit-gallery-tabletop-4p.png",
    "mahjongkit-gallery-tiles-back.png",
    "mahjongkit-gallery-tiles-cn-honours.png",
    "mahjongkit-gallery-tiles-cn-suits.png",
    "mahjongkit-gallery-tiles-flowers.png",
    "mahjongkit-gallery-tiles-jp-honours.png",
    "mahjongkit-gallery-tiles-jp-suits.png",
    "mahjongkit-gallery-tiles-red.png",
}

METADATA_FILES = {
    "README.md",
    "README-zh.md",
    "README-ja.md",
    "THIRD-PARTY.md",
    "LICENSE",
}

EXPECTED_FILES = (
    SOURCE_FILES | RUNTIME_ASSET_PDFS | DOC_FILES | METADATA_FILES
)

# Every documentation PDF must ship its TeX source alongside it.
DOC_PDF_SOURCES = {
    "mahjongkit.pdf": "mahjongkit.dtx",
    "mahjongkit-zh.pdf": "mahjongkit-zh.tex",
    "mahjongkit-ja.pdf": "mahjongkit-ja.tex",
    "mahjongkit-i18n-zh.pdf": "mahjongkit-i18n-zh.tex",
    "mahjongkit-i18n-ja.pdf": "mahjongkit-i18n-ja.tex",
}

TEXT_EXTS = (".md", ".tex", ".dtx", ".ins", ".sty", ".txt")


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("usage: check-ctan-hygiene.py ZIP ROOT", file=sys.stderr)
        return 2
    zip_path, root = argv[1], argv[2]
    failures: list[str] = []
    seen: set[str] = set()

    with zipfile.ZipFile(zip_path) as z:
        infos = z.infolist()
        names: list[str] = []
        for info in infos:
            name = info.filename
            names.append(name)
            if not name.startswith("mahjongkit/"):
                failures.append(f"entry outside mahjongkit/: {name}")
                continue
            rel = name[len("mahjongkit/"):]
            if not rel:
                # The top-level directory entry is optional structural metadata.
                if not info.is_dir() and not name.endswith("/"):
                    failures.append(f"empty entry name under mahjongkit/: {name!r}")
                continue
            if info.is_dir() or name.endswith("/"):
                failures.append(f"unexpected directory in flat archive: {name}")
                continue

            seen.add(rel)
            if rel not in EXPECTED_FILES:
                failures.append(f"unexpected extra entry in CTAN archive: {rel}")

            if any(c.isspace() for c in name):
                failures.append(f"filename contains whitespace: {name!r}")
            if not all(ord(c) < 128 for c in name):
                failures.append(f"filename is not ASCII: {name!r}")
            if rel.startswith(".") or "/." in rel:
                failures.append(f"hidden path component: {name}")
            if "\\" in name or re.match(r"^(/|.*\.\./)", rel):
                failures.append(f"unsafe path: {name}")
            mode = (info.external_attr >> 16) & 0xFFFF
            if mode:
                if stat.S_ISLNK(mode):
                    failures.append(f"symlink in archive: {name}")
                if mode & 0o111:
                    failures.append(
                        f"executable file in archive: {name} ({oct(mode)})"
                    )
            if info.file_size == 0:
                failures.append(f"empty file in archive: {name}")
            if rel.lower().endswith(TEXT_EXTS):
                data = z.read(name)
                if data.startswith(b"\xef\xbb\xbf"):
                    failures.append(f"UTF-8 BOM in text file: {name}")
                if b"\r" in data:
                    failures.append(f"non-LF line ending in text file: {name}")
                try:
                    data.decode("utf-8")
                except UnicodeDecodeError:
                    failures.append(f"not valid UTF-8 text file: {name}")

            # Freshness: the archive must reflect the current working tree.
            # For the primary manual l3build may have regenerated it into
            # build/doc before copying it into the CTAN staging tree.  When
            # that fallback is used, require the build copy to be newer than
            # the manual sources so a leftover stale build/doc PDF cannot
            # mask an out-of-date archive.
            candidates = [os.path.join(root, rel)]
            if rel == "mahjongkit.pdf":
                build_manual = os.path.join(root, "build", "doc", rel)
                manual_sources = [
                    os.path.join(root, s)
                    for s in ("mahjongkit.dtx", "mahjongkit.ins",
                              "mahjongkitdoc.sty")
                ]
                if (
                    os.path.isfile(build_manual)
                    and os.path.getmtime(build_manual)
                    >= max(os.path.getmtime(s) for s in manual_sources
                           if os.path.isfile(s))
                ):
                    candidates.append(build_manual)
            existing = [c for c in candidates if os.path.isfile(c)]
            if existing:
                h = hashlib.sha256(z.read(name)).hexdigest()
                if not any(
                    hashlib.sha256(open(c, "rb").read()).hexdigest() == h
                    for c in existing
                ):
                    failures.append(
                        f"archive entry is stale vs working tree: {rel}"
                    )

        # Exact allowlist: every expected file must be present.
        for missing in sorted(EXPECTED_FILES - seen):
            failures.append(f"CTAN archive missing mahjongkit/{missing}")

        # No nested archives (notably .tds.zip) or generated package style.
        for name in names:
            if name.lower().endswith(".tds.zip"):
                failures.append(
                    f"CTAN archive contains nested TDS archive: {name}"
                )
            elif name.lower().endswith(".zip"):
                failures.append(f"CTAN archive contains nested archive: {name}")
        if "mahjongkit.sty" in seen:
            failures.append(
                "CTAN archive contains generated mahjongkit.sty"
            )

        # Every documentation PDF must ship its TeX source in the archive.
        for pdf, source in sorted(DOC_PDF_SOURCES.items()):
            if pdf in seen and source not in seen:
                failures.append(
                    f"documentation PDF {pdf} has no source {source} in archive"
                )
        # Every PDF in the allowlist must either be a documentation PDF with
        # its TeX source mapped above or a whitelisted runtime source asset.
        for name in sorted(EXPECTED_FILES):
            if (
                name.endswith(".pdf")
                and name not in DOC_PDF_SOURCES
                and name not in RUNTIME_ASSET_PDFS
            ):
                failures.append(
                    f"unclassified PDF (no source pairing or runtime "
                    f"whitelist): {name}"
                )

        # TE X Live/CTAN guidance: reserve '***' (and \Msg{*...} banners) for
        # errors, not informational installation banners in .ins files.
        ins_name = "mahjongkit/mahjongkit.ins"
        if ins_name in names:
            ins_text = z.read(ins_name).decode("utf-8", errors="replace")
            bad_lines = []
            for lineno, line in enumerate(ins_text.splitlines(), 1):
                stripped = line.lstrip()
                if stripped.startswith("%"):
                    continue
                if re.search(r"\\Msg\s*\{\s*\*", line) or "***" in line:
                    bad_lines.append(lineno)
            if bad_lines:
                failures.append(
                    "mahjongkit.ins contains informational \\Msg{*...}/'***' "
                    "banner lines at lines "
                    + ", ".join(str(n) for n in bad_lines)
                )

        readmes = [
            n for n in names
            if n.lower() in (
                "mahjongkit/readme",
                "mahjongkit/readme.txt",
                "mahjongkit/readme.md",
            )
        ]
        if len(readmes) != 1:
            failures.append(
                f"expected exactly one README at top level, found {readmes}"
            )
        readme = (
            z.read(readmes[0]).decode("utf-8") if len(readmes) == 1 else ""
        )
        for needle in ("# mahjongkit", "LPPL", "Muka Ngae"):
            if needle not in readme:
                failures.append(
                    f"README missing expected text: {needle!r}"
                )
        if re.search(r"<p\s+align", readme, re.I):
            failures.append("README contains raw HTML alignment wrappers")

        # Additional localised READMEs are allowed by CTAN (the primary
        # README must remain English); check the shipped translations.
        for localised in (
            "mahjongkit/README-zh.md",
            "mahjongkit/README-ja.md",
        ):
            if localised in names:
                readme_localised = z.read(localised).decode("utf-8")
                for needle in ("# mahjongkit", "LPPL", "Muka Ngae"):
                    if needle not in readme_localised:
                        failures.append(
                            f"{localised} missing expected text: {needle!r}"
                        )
                if re.search(r"<p\s+align", readme_localised, re.I):
                    failures.append(
                        f"{localised} contains raw HTML alignment wrappers"
                    )

    for msg in failures:
        print("FAIL: " + msg, file=sys.stderr)
    if failures:
        return 1
    print("ok    ctan-archive allowlist, hygiene, and freshness")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
