[English](README.md) | **简体中文**

# 小米 15S Pro（`dijun`）自编增强 Linux 6.18 内核分支（`custom-6.18`）

派生自 `hyperos-4-6.18`：收录 KMI 零漂移 Linux `6.18.32 -> 6.18.65` LTS 回移（`patches/00-upstream-lts/`）、`LZ4P-Ultra v3.3.1` ZRAM/EROFS 与 `ARMv9.2-A + ThinLTO` 加速补丁（`patches/10-xring-opt/`）、`scripts/build-kernel.sh` 及纯文本 `anykernel3/` 打包模板。

构建门禁脚本（`abi-gate.py`、`kcfi-ko-gate.py`）可直接配合 [`UniOHOS/gki-sdk`](https://github.com/UniOHOS/gki-sdk) 使用。
