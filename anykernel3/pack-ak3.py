#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# SPDX-License-Identifier: MIT
"""确定性打包 dijun AnyKernel3 极速更新包（<= 25 MiB，Clean R1 == R2，零提权依赖）。

用法：
  python3 anykernel3/pack-ak3.py \
      --kernel <build/arch/arm64/boot/Image> \
      [--module <rust_binder.ko>]... \
      [--script <extra_tune.sh>]... \
      --out <out/dijun-kernel-ak3.zip>
"""
import argparse
import hashlib
import os
import sys
import zipfile

sys.dont_write_bytecode = True

AK3_DIR = os.path.abspath(os.path.dirname(__file__))
FIXED_ZIP_DT = (2023, 11, 14, 22, 13, 20)  # SOURCE_DATE_EPOCH = 1700000000
MAX_AK3_BYTES = 25 * 1024 * 1024           # <= 25 MiB hard gate


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


def add_entry(zf, arcname, data, mode=0o644):
    zi = zipfile.ZipInfo(filename=arcname, date_time=FIXED_ZIP_DT)
    zi.compress_type = zipfile.ZIP_DEFLATED
    zi.create_system = 3
    zi.external_attr = (0o100000 | mode) << 16
    zf.writestr(zi, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)


def build_ak3_bytes(kernel_path, module_paths, script_paths):
    entries = [
        (
            "META-INF/com/google/android/update-binary",
            open(os.path.join(AK3_DIR, "META-INF/com/google/android/update-binary"), "rb").read(),
            0o755,
        ),
        (
            "META-INF/com/google/android/updater-script",
            open(os.path.join(AK3_DIR, "META-INF/com/google/android/updater-script"), "rb").read(),
            0o644,
        ),
        (
            "anykernel.sh",
            open(os.path.join(AK3_DIR, "anykernel.sh"), "rb").read(),
            0o755,
        ),
        ("Image", open(kernel_path, "rb").read(), 0o644),
        (
            "scripts/dijun_ak3_boot_guard.sh",
            open(os.path.join(AK3_DIR, "scripts/dijun_ak3_boot_guard.sh"), "rb").read(),
            0o755,
        ),
    ]
    for sp in script_paths:
        bn = os.path.basename(sp)
        if bn == "dijun_ak3_boot_guard.sh":
            continue
        entries.append((f"scripts/{bn}", open(sp, "rb").read(), 0o755))
    for mp in module_paths:
        bn = os.path.basename(mp)
        entries.append((f"modules/{bn}", open(mp, "rb").read(), 0o644))

    sums = "\n".join(f"{sha256_bytes(data)}  {arc}" for arc, data, _m in entries) + "\n"
    entries.append(("SHA256SUMS", sums.encode("utf-8"), 0o644))
    return entries


def write_deterministic_zip(out_path, entries):
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with zipfile.ZipFile(out_path, "w") as zf:
        for arc, data, mode in entries:
            add_entry(zf, arc, data, mode=mode)


def main(argv):
    ap = argparse.ArgumentParser(description="确定性打包 dijun AnyKernel3 更新包")
    ap.add_argument("--kernel", required=True, help="内核 Image 路径")
    ap.add_argument("--module", action="append", default=[], help="随包携带的 .ko 模块（可重复）")
    ap.add_argument("--script", action="append", default=[], help="随包携带的运行期 .sh 脚本（可重复）")
    ap.add_argument("--out", required=True, help="输出 .zip 路径（请勿写入受控仓库目录）")
    a = ap.parse_args(argv[1:])

    entries = build_ak3_bytes(a.kernel, a.module, a.script)
    tmp_r1 = a.out + ".det_r1.tmp"
    write_deterministic_zip(tmp_r1, entries)
    write_deterministic_zip(a.out, entries)

    b1 = open(tmp_r1, "rb").read()
    b2 = open(a.out, "rb").read()
    os.unlink(tmp_r1)
    if b1 != b2:
        raise SystemExit("确定性校验失败: R1 != R2")
    if len(b2) > MAX_AK3_BYTES:
        raise SystemExit(f"包体积超限: {len(b2)} B > {MAX_AK3_BYTES} B (25 MiB)")
    print(f"AK3_PACK_OK out={a.out} bytes={len(b2)} mib={len(b2)/1048576.0:.2f} sha256={sha256_bytes(b2)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
