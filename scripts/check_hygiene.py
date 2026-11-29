#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Zero-binary, zero-PII, SPDX & DCO hygiene gate for xiaomi-dijun-devicetree."""
from __future__ import annotations

import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
FORBIDDEN_EXTS = {
    ".dtb", ".dtbo", ".ko", ".so", ".img", ".erofs", ".bin", ".fw", ".ta",
    ".o", ".a", ".pyc", ".key", ".pem", ".der", ".zip", ".gz", ".xz", ".zst",
}
RX_HOME = re.compile(r"/home/(?!runner\b|ubuntu\b|user\b|debian\b)[A-Za-z0-9._-]+")
RX_SERIAL = re.compile(r"(?<![A-Fa-f0-9])0285[A-Fa-f0-9]{8,16}(?![A-Fa-f0-9])", re.I)
RX_KEY = re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")


def main() -> int:
    errs: list[str] = []
    tracked = subprocess.check_output(["git", "-C", str(ROOT), "ls-files"], text=True).splitlines()
    for rel in tracked:
        p = ROOT / rel
        if p.is_symlink():
            if not p.exists():
                errs.append(f"broken_symlink:{rel}")
            continue
        if p.suffix.lower() in FORBIDDEN_EXTS:
            errs.append(f"forbidden_binary:{rel}")
            continue
        raw = p.read_bytes()
        if b"\x00" in raw:
            errs.append(f"nul_binary:{rel}")
            continue
        txt = raw.decode("utf-8")
        if "\u00b7" in txt or "\u30fb" in txt:
            errs.append(f"middledot:{rel}")
        if RX_HOME.search(txt) or RX_SERIAL.search(txt) or RX_KEY.search(txt):
            errs.append(f"pii_or_host_path:{rel}")
        if p.suffix in {".c", ".h", ".dts", ".dtsi", ".dtso"}:
            if "SPDX-License-Identifier:" not in "\n".join(txt.splitlines()[:12]):
                errs.append(f"missing_spdx:{rel}")

    revs = subprocess.check_output(
        ["git", "-C", str(ROOT), "rev-list", "--no-merges", "--all"], text=True
    ).splitlines()
    for rev in revs:
        if not rev.strip():
            continue
        msg = subprocess.check_output(["git", "-C", str(ROOT), "show", "-s", "--format=%B", rev], text=True)
        if "Signed-off-by:" not in msg:
            errs.append(f"missing_dco:{rev[:12]}")

    if errs:
        for e in errs:
            print(f"[FAIL] {e}", file=sys.stderr)
        return 1
    print(f"[PASS] xiaomi-dijun-devicetree hygiene gate ({len(tracked)} tracked files, 0 binaries)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
