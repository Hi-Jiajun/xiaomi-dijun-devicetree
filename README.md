**English** | [简体中文](README.zh-CN.md)

# Xiaomi 15S Pro (`dijun` / `XRING O1`) Pure-Source DeviceTree & Kernel Support

Platform-neutral, pure-UTF-8 Linux DeviceTree (`base.dts` + 8 `dtbo/*.dts`), `XRING O1` (`O1 ASIC`, model `25042PN24C`) `dt-bindings` headers, GKI 6.18 KMI symbol references, and custom kernel patch stack across Xiaomi HyperOS 2, HyperOS 3, and HyperOS 4.

> **Zero Proprietary Binaries**: Zero extracted `.dtb`, `.dtbo`, `.ko`, or firmware binaries are stored in this repository. All targets compile directly from human-readable `.dts` / `.dtsi` / `.dtso` sources via standard `dtc`.

## Branch & Firmware Generation Matrix

| Branch | Official Firmware / OS Generation | Kernel Version | Scope |
| :--- | :--- | :--- | :--- |
| **`main`** *(default)* | Xiaomi HyperOS 4 (`OS4.0.5.0`) | Linux `6.18.21` / `6.18.32-4k` | Active `OS4.0.5.0` pure-source DeviceTree (`dts-current`), `dt-bindings/xring/`, KMI `.symvers`, and 19-module topology contract |
| **`hyperos-2-6.6-oss`** | Xiaomi HyperOS 2 (`Android 15 V` OSS) | Linux `6.6.30-android15` | Standalone-buildable modular `XRING O1` SoC `.dtsi` & board overlays derived from official [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss) |
| **`hyperos-3-6.6`** | Xiaomi HyperOS 3 (`OS3.0.304.0`) | Linux `6.6.118-android15-4k` | Lossless reconstructed `OS3` `base.dts` + all 8 `dtbo/entry00..07.dts` sources |
| **`hyperos-4-6.18`** | Xiaomi HyperOS 4 (`OS4.0.0.19 ~ 4.0.5.0`) | Linux `6.18.21` / `6.18.32-4k` | All three `OS4` revisions (`4.0.0.19`, `4.0.4.0`, `4.0.5.0`), stock GKI KMI `.config` files, and `symvers/` |
| **`custom-6.18`** | Custom Self-Built Kernel Stack | Linux `6.18.32 -> 6.18.65` | Derived from `hyperos-4-6.18`: adds KMI-safe `6.18.65` LTS backports, `LZ4P-Ultra v3.3.1` ZRAM/EROFS acceleration, `ARMv9.2-A + ThinLTO`, `Dijun-BBG` block guard, standalone `dt-bindings`, and pure-text `AnyKernel3` template |

## Board Overlay Map (`dtbo/entry00..07.dts`)

On Xiaomi 15S Pro (`hwid.project_name=dijun`, `hwid.hwid_value=0x90F0008`), the bootloader matches **Entry 05** (`id=0x090f0000`, `model = "XiaoMi Xring_o1 O2S PHONE"`, `compatible = "XiaoMi,Xring_o1-o2s-phone"`).

## Quick Build & Verification

```bash
make b          # Compile base.dtb + all 8 entry*.dtbo overlays
make dtboimg    # Pack build/dtbo-6.18.21-os4.0.5.0.img via tools/mkdtboimg.py
make verify     # Run hygiene gate + full DTB/DTBO build verification
```

## Official & Downstream Ecosystem Links

- **Official Xiaomi GPL Kernel Source (`OS2 / 6.6.30`)**: [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)
- **OpenHarmony / HarmonyOS Kernel Adaptation (`UniOHOS`)**: [`UniOHOS-Devices/xiaomi-xring-o1-kernel`](https://github.com/UniOHOS-Devices/xiaomi-xring-o1-kernel) (consumes this repository as its upstream DeviceTree baseline)
- **GKI ABI / KMI / DTB Toolkit**: [`UniOHOS/gki-sdk`](https://github.com/UniOHOS/gki-sdk)

## License

DeviceTree sources, `include/dt-bindings/`, and kernel patches are licensed under `GPL-2.0-only` ([`LICENSE`](LICENSE)). Standalone build/packaging scripts (`tools/`, `scripts/`, `Makefile`) are licensed under `MIT` ([`LICENSE-MIT`](LICENSE-MIT)).
