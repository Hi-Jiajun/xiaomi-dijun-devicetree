**English** | [简体中文](README.zh-CN.md)

# Xiaomi 15S Pro (`dijun`) DeviceTree — HyperOS 2 (`6.6.30-android15` Official OSS)

- **Official Upstream Source**: [`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)
- **Contents**: Modular `XRING O1` SoC `.dtsi` (`dts/soc/O1_*.dtsi`), board overlays (`dts/overlay/`), DSI panel curves (`dts/panel/`), and materialized `include/dt-bindings/xring/` headers.
- **Standalone Build**: Run `make verify` (compiles `O1_basic.dtb` and `o2s_phone_overlay.dtbo` directly via `cpp + dtc` without Bazel/Kleaf).
