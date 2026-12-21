[English](README.md) | **简体中文**

# 小米 15S Pro（`dijun` / 玄戒 `XRING O1`）纯文本设备树与多代内核支持仓库

[![CI 状态](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/actions/workflows/ci.yml/badge.svg)](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/actions/workflows/ci.yml) [![最新版本](https://img.shields.io/github/v/release/Hi-Jiajun/xiaomi-dijun-devicetree?include_prereleases&label=%E7%89%88%E6%9C%AC)](https://github.com/Hi-Jiajun/xiaomi-dijun-devicetree/releases) [![开源许可证：GPL-2.0-only](https://img.shields.io/badge/%E8%AE%B8%E5%8F%AF%E8%AF%81-GPL--2.0--only-23644C)](LICENSE) [![官方文档站](https://img.shields.io/badge/%E6%96%87%E6%A1%A3-PaeoniaOS_%E4%B8%AD%E6%96%87%E9%97%A8%E6%88%B7-D62846)](https://paeoniaos.github.io/docs/zh/devices/xiaomi-dijun)

> **官方文档专题**：[Xiaomi 15S Pro（`dijun`）移植文档：PaeoniaOS 文档站](https://paeoniaos.github.io/docs/zh/devices/xiaomi-dijun)  
> **零专有二进制**：本仓库不存放任何提取自固件的 `.dtb`、`.dtbo`、`.ko` 或闭源镜像，所有目标均直接由纯文本 `.dts` / `.dtsi` / `.dtso` 经标准 `dtc` 编译生成。

平台中立、100% 纯 UTF-8 源码的小米 15S Pro（代号 `dijun`，玄戒 `XRING O1`，型号 `25042PN24C`）Linux 设备树（`base.dts` + 全 8 枚 `dtbo/*.dts`）、`dt-bindings/xring/` 头文件、GKI 6.18 KMI 符号表与自编增强内核补丁仓库，完整覆盖澎湃 OS2、OS3、OS4 三大官方世代及自编内核分支。

---

## 1. 规范分支与固件代际对照表

| 分支名称 | 对应官方系统 / 代际 | 内核版本 | 收录范围 |
| :--- | :--- | :--- | :--- |
| **`main`** *（默认）* | 小米澎湃 OS 4（`OS4.0.5.0`） | Linux `6.18.21` / `6.18.32-4k` | 现役 `OS4.0.5.0` 纯文本设备树（`dts-current`）、`dt-bindings/xring/`、KMI `.symvers` 与 19 模块拓扑契约 |
| **`hyperos-2-6.6-oss`** | 小米澎湃 OS 2（`Android 15 V` 官方开源） | Linux `6.6.30-android15` | 整理自小米官方开源仓 [`MiCode/Xiaomi_Kernel_OpenSource`（`dijun-v-oss`）](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss) 的完整模块化 `O1` SoC `.dtsi` 与板级 overlay（固化构建头，免 Bazel/内核树直接 `make`） |
| **`hyperos-3-6.6`** | 小米澎湃 OS 3（`OS3.0.304.0`） | Linux `6.6.118-android15-4k` | `OS3` 无损还原纯文本 `base.dts` 与全 8 枚 `dtbo/entry00..07.dts` 源码 |
| **`hyperos-4-6.18`** | 小米澎湃 OS 4（`OS4.0.0.19 ~ 4.0.5.0`） | Linux `6.18.21` / `6.18.32-4k` | 完整收录 `OS4` 三个小版本（`4.0.0.19`、`4.0.4.0`、`4.0.5.0`）纯文本设备树、原厂 GKI KMI `.config` 与 `symvers/` 符号基线 |
| **`custom-6.18`** | 自编通用增强内核分支 | Linux `6.18.32 -> 6.18.67-4k` LTS | 派生自 `hyperos-4-6.18`：含 `6.18.32 -> 6.18.65` 上游回移补丁参考（`patches/00-upstream-lts/`），并已演进至 `Linux 6.18.67-4k` LTS 主线（`KMI_GENERATION=6`、`O1_Xhee2KVM`、纯内存 `rust_binder.ko`），以及 `LZ4P-Ultra` ZRAM/EROFS 加速、`ARMv9.2-A + ThinLTO`、护盘锁、独立 `dt-bindings` 与纯文本 `AnyKernel3` 模板 |

> **分支来源区分声明**：
> - **官方 `MiCode` GPL-2.0 源码派生分支**（独立孤立历史）：`hyperos-2-6.6-oss` 直接整理自 [`MiCode/Xiaomi_Kernel_OpenSource`（`dijun-v-oss`）](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)。
> - **面向用户自有设备的干净硬件拓扑/DTS 整理分支**：`main`（默认）、`hyperos-3-6.6`（独立孤立历史）、`hyperos-4-6.18`（与 `main` 共享基线提交 `9315087`）以及 `custom-6.18`（与 `main` 共享基线提交 `9315087`，派生自 `hyperos-4-6.18`）。完整分支溯源与头文件第三方版权归属见 [`NOTICE`](NOTICE)。

---

## 2. 板级 DTBO 命中关系

小米 15S Pro 真机（`hwid.project_name=dijun`，`hwid.hwid_value=0x90F0008`）由引导加载器匹配 **Entry 05**（`entry05_id090f0000_rev0.dts`，`id=0x090f0000`，`model = "XiaoMi Xring_o1 O2S PHONE"`，`compatible = "XiaoMi,Xring_o1-o2s-phone"`）。

---

## 3. 快速上手（离线编译与校验）

```bash
make b          # 编译 base.dtb 与全部 8 枚 entry*.dtbo
make dtboimg    # 打包生成 build/dtbo-6.18.21-os4.0.5.0.img
make verify     # 执行合规门禁与 DTB/DTBO 完整编译校验
```

---

## 4. 官方上游与关联仓库

- **PaeoniaOS 官方文档站**：[Xiaomi 15S Pro（`dijun`）专题文档](https://paeoniaos.github.io/docs/zh/devices/xiaomi-dijun)
- **小米官方 GPL 开源内核仓库（`OS2 / 6.6.30`）**：[`MiCode/Xiaomi_Kernel_OpenSource`（`dijun-v-oss`）](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/dijun-v-oss)
- **PaeoniaOS 社区 OpenHarmony / HarmonyOS 特化内核仓**：[`PaeoniaOS-Devices/xiaomi-xring-o1-kernel`](https://github.com/PaeoniaOS-Devices/xiaomi-xring-o1-kernel)（以本仓库作为上游基础设备树源）
- **GKI ABI / KMI / DTB 纯 Python 工具箱**：[`PaeoniaOS/gki-sdk`](https://github.com/PaeoniaOS/gki-sdk)

---

## 5. 开源许可与合规

- 设备树源码、`include/dt-bindings/` 与内核补丁遵循 `GPL-2.0-only`（见 [`LICENSE`](LICENSE)）；独立构建与打包辅助脚本遵循 `MIT`（见 [`LICENSE-MIT`](LICENSE-MIT)）。完整分支来源区分与头文件第三方版权归属见 [`NOTICE`](NOTICE)。
- **开源合规与贡献**：仅接收纯文本源码与配置（不含任何提取自固件的 `.dtb`/`.dtbo`/二进制），提交须附带 DCO 1.1 签名（`git commit -s`），详见 [`LEGAL.zh-CN.md`](https://github.com/PaeoniaOS/.github/blob/main/LEGAL.zh-CN.md) 与 [`CONTRIBUTING.zh-CN.md`](https://github.com/PaeoniaOS/.github/blob/main/CONTRIBUTING.zh-CN.md)。
- **非官方声明**：本项目为独立开源社区维护，与小米科技、玄戒科技、华为、OpenHarmony、HarmonyOS 及各芯片厂商无隶属或背书关系，文中商标与型号仅用于硬件兼容说明。
