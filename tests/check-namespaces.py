#!/usr/bin/env python3
"""Guard the mjtex module namespace contract.

`mjtex.dtx` is a single source file with three docstrip module regions:
core (`%<@@=mjtex>`), record (`%<@@=mjtexrecord>`) and topview
(`%<@@=mjtopview>`).  Module-local `\\@@_...` definitions therefore get the
matching `\\__mjtex_...`, `\\__mjtexrecord_...` or `\\__mjtopview_...`
prefix in the generated `mjtex.sty`.

This check fails if a module region defines an explicitly core-prefixed
internal function/variable (a sign that the definition escaped its module),
or if the core region defines a record/topview-prefixed symbol.  It also
requires the generated `.sty` to contain all three prefixes, so a broken
docstrip/module switch cannot silently flatten the namespaces.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DTX = ROOT / "mjtex.dtx"
STY = ROOT / "mjtex.sty"

SWITCH = re.compile(r"^%<@@=([A-Za-z0-9]*)>")
DEF = re.compile(
    r"^\s*\\(?:cs_new|cs_set|cs_gset|tl_new|tl_const|tl_gset|"
    r"prop_new|prop_const|prop_gset|clist_const|clist_new|seq_new|"
    r"box_new|dim_new|int_new|bool_new|str_const|fp_new)"
    r"[A-Za-z_]*(?::[A-Za-z]+)?\s+"
    r"(\\(?:[lgc]_)?@@_[A-Za-z0-9_:]+|\\__[A-Za-z0-9_:]+)"
)
PREFIX = re.compile(r"\\(__mjtex(?:record|topview)?_)")


def regions():
    """Yield (module, start_line, end_line, [non-comment lines])."""
    lines = DTX.read_text(encoding="utf-8").splitlines()
    current: str | None = None
    start = 0
    for i, line in enumerate(lines, 1):
        m = SWITCH.match(line)
        if not m:
            continue
        if current is not None:
            yield current, start, i - 1, lines[start - 1 : i - 1]
        current = m.group(1) or None
        start = i + 1
    if current is not None:
        yield current, start, len(lines), lines[start - 1 :]


def main() -> int:
    failures: list[str] = []
    counts = {"mjtex": 0, "mjtexrecord": 0, "mjtopview": 0}
    module_regions = 0
    for module, start, end, body in regions():
        if module is None:
            continue
        module_regions += 1
        for offset, line in enumerate(body, start):
            if line.lstrip().startswith("%"):
                continue
            m = DEF.match(line)
            if not m:
                continue
            name = m.group(1)
            if "@@" in name:
                counts[module] = counts.get(module, 0) + 1
                continue
            prefix = PREFIX.match(name)
            if not prefix:
                continue
            got = prefix.group(1).strip("_")
            counts[got] = counts.get(got, 0) + 1
            if got != module and not got.startswith(module + "_"):
                failures.append(
                    f"{module} region defines {name} at line {offset}"
                )

    if module_regions < 3:
        failures.append(
            f"expected >=3 module regions, found {module_regions}"
        )
    for module in ("mjtex", "mjtexrecord", "mjtopview"):
        if counts.get(module, 0) == 0:
            failures.append(f"no explicit {module}-prefixed definitions found")

    if STY.exists():
        sty = STY.read_text(encoding="utf-8", errors="replace")
        for module in ("mjtex", "mjtexrecord", "mjtopview"):
            if f"\\__{module}_" not in sty:
                failures.append(f"generated mjtex.sty lacks \\__{module}_ names")
        # A documentation-only command must never leak into the generated package.
        if "\\clearpage" in sty:
            failures.append("generated mjtex.sty contains a leaked \\clearpage")
        if "\\begin{documentation}" in sty:
            failures.append("generated mjtex.sty contains documentation markup")

    if failures:
        print("FAIL: module namespace violations:")
        for failure in failures:
            print("  -", failure)
        return 1
    print(
        "namespace contract: OK "
        f"(core={counts['mjtex']} record={counts['mjtexrecord']} "
        f"topview={counts['mjtopview']})"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
