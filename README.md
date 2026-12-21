**English** | [简体中文](README.zh-CN.md)

# Xiaomi 15S Pro (`dijun` / `XRING O1`) Pure-Source DeviceTree & Kernel Support

[![CI](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/actions/workflows/ci.yml/badge.svg)](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/actions/workflows/ci.yml) [![Latest Release](https://img.shields.io/github/v/release/Hi-Jiajun/xiaomi-dijun-devicetree?include_prereleases&label=Release)](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/releases) [![License: GPL-2.0-only](https://img.shields.io/badge/License-GPL--2.0--only-23644C)](LICENSE) [![Docs Portal](https://img.shields.io/badge/Docs-PaeoniaOS_Portal-D62846)](https://paeoniaos.github.io/docs/devices/xiaomi-dijun)

> **Official Documentation**: [Xiaomi 15S Pro (`dijun`) Device Guide — PaeoniaOS Docs Portal](https://paeoniaos.github.io/docs/devices/xiaomi-dijun)  
> **Zero Proprietary Binaries**: Zero extracted `.dtb`, `.dtbo`, `.ko`, or firmware binaries are stored in this repository. All targets compile directly from human-readable `.dts` / `.dtsi` / `.dtso` sources via standard `dtc`.

Platform-neutral, pure-UTF-8 Linux DeviceTree (`base.dts` + 8 `dtbo/*.dts`), `XRING O1` (`O1 ASIC`, model `25042PN24C`) `dt-bindings` headers, GKI 6.18 KMI symbol references, and custom kernel patch stack across Xiaomi HyperOS 2, HyperOS 3, and HyperOS 4.

---

## 1. Branch & Firmware Generation Matrix

| Branch | Official Firmware / OS Generation | Kernel Version | Scope |
| :--- | :--- | :--- | :--- |
| **`main`** *(default)* | Xiaomi HyperOS 4 (`OS4.0.5.0`) | Linux `6.18.21` / `6.18.32-4k` | Active `OS4.0.5.0` pure-source DeviceTree (`dts-current`), `dt-bindings/xring/`, KMI `.symvers`, and 19-module topology contract |
| **`hyperos-2-6.6-oss`** | Xiaomi HyperOS 2 (`Android 15 V` OSS) | Linux `6.6.30-android15` | Standalone-buildable modular `XRING O1` SoC `.dtsi` & board overlays derived from official [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss) |
| **`hyperos-3-6.6`** | Xiaomi HyperOS 3 (`OS3.0.304.0`) | Linux `6.6.118-android15-4k` | Lossless reconstructed `OS3` `base.dts` + all 8 `dtbo/entry00..07.dts` sources |
| **`hyperos-4-6.18`** | Xiaomi HyperOS 4 (`OS4.0.0.19 ~ 4.0.5.0`) | Linux `6.18.21` / `6.18.32-4k` | All three `OS4` revisions (`4.0.0.19`, `4.0.4.0`, `4.0.5.0`), stock GKI KMI `.config` files, and `symvers/` |
| **`custom-6.18`** | Custom Self-Built Kernel Stack | Linux `6.18.32 -> 6.18.67-4k` LTS | Derived from `hyperos-4-6.18`: includes `6.18.32 -> 6.18.65` upstream backport reference (`patches/00-upstream-lts/`) and evolved to `Linux 6.18.67-4k` LTS (`KMI_GENERATION=6`, `O1_Xhee2KVM`, `rust_binder.ko`), `LZ4P-Ultra` ZRAM/EROFS acceleration, `ARMv9.2-A + ThinLTO`, block guard, standalone `dt-bindings`, and pure-text `AnyKernel3` template |

> **Branch Provenance Distinction**:
> - **Official `MiCode` GPL-2.0 Source-Derived Branch** (orphan history): `hyperos-2-6.6-oss` originates directly from [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss).
> - **Clean Hardware Topology / Reconstructed DTS Branches** (for user-owned devices): `main` (default), `hyperos-3-6.6` (orphan history), `hyperos-4-6.18` (shares merge-base `9315087` with `main`), and `custom-6.18` (shares merge-base `9315087` with `main`, derived from `hyperos-4-6.18`). See [`NOTICE`](NOTICE) for full branch lineage and header copyright attributions.

---

## 2. Board Overlay Map (`dtbo/entry00..07.dts`)

On Xiaomi 15S Pro (`hwid.project_name=dijun`, `hwid.hwid_value=0x90F0008`), the bootloader matches **Entry 05** (`entry05_id090f0000_rev0.dts`, `id=0x090f0000`, `model = "XiaoMi Xring_o1 O2S PHONE"`, `compatible = "XiaoMi,Xring_o1-o2s-phone"`).

---

## 3. Quick Start (Build & Verification)

```bash
make b          # Compile base.dtb + all 8 entry*.dtbo overlays
make dtboimg    # Pack build/dtbo-6.18.21-os4.0.5.0.img via tools/mkdtboimg.py
make verify     # Run hygiene gate + full DTB/DTBO build verification
```

---

## 4. Official & Downstream Ecosystem Links

- **PaeoniaOS Documentation Portal**: [Xiaomi 15S Pro (`dijun`) Device Guide](https://paeoniaos.github.io/docs/devices/xiaomi-dijun)
- **Official Xiaomi GPL Kernel Source (`OS2 / 6.6.30`)**: [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)
- **OpenHarmony / HarmonyOS Kernel Adaptation (`PaeoniaOS`)**: [`PaeoniaOS-Devices/xiaomi-xring-o1-kernel`](https://github.com/PaeoniaOS-Devices/xiaomi-xring-o1-kernel) (consumes this repository as its upstream DeviceTree baseline)
- **GKI ABI / KMI / DTB Toolkit**: [`PaeoniaOS/gki-sdk`](https://github.com/PaeoniaOS/gki-sdk)

---

## 5. License & Compliance

- DeviceTree sources, `include/dt-bindings/`, and kernel patches are licensed under `GPL-2.0-only` ([`LICENSE`](LICENSE)). Standalone build/packaging scripts (`tools/`, `scripts/`, `Makefile`) are licensed under `MIT` ([`LICENSE-MIT`](LICENSE-MIT)). See [`NOTICE`](NOTICE) for complete branch provenance and third-party header attributions.
- **Compliance & Contributing**: Pure-source only (zero extracted `.dtb`/`.dtbo`/firmware blobs); commits require DCO 1.1 sign-off (`git commit -s`). See [`LEGAL.md`](https://github.com/PaeoniaOS/.github/blob/main/LEGAL.md) and [`CONTRIBUTING.md`](https://github.com/PaeoniaOS/.github/blob/main/CONTRIBUTING.md).
- **Non-Affiliation**: Independent open-source project, not affiliated with Xiaomi Corporation, X-Ring technologies Inc., Huawei Technologies Co., Ltd., OpenHarmony, HarmonyOS, or any silicon vendor; trademarks and hardware identifiers are used strictly for device compatibility.
