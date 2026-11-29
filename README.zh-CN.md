[English](README.md) | **简体中文**

# 小米 15S Pro（`dijun`）设备树 — 澎湃 OS 2（`6.6.30-android15` 官方开源基线）

- **小米官方开源上游**：[`MiCode/Xiaomi_Kernel_OpenSource` (`dijun-v-oss`)](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)
- **收录内容**：模块化 `XRING O1` SoC `.dtsi`（`dts/soc/O1_*.dtsi`）、板级 overlay（`dts/overlay/`）、屏幕参数（`dts/panel/`）以及固化补齐的 `include/dt-bindings/xring/` 头文件。
- **独立编译**：直接运行 `make verify` 即可通过 `cpp + dtc` 独立编译校验（无需依赖 Bazel/Kleaf 或完整内核树）。
