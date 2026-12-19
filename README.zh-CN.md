[English](README.md) | **简体中文**

# 小米 15S Pro（`dijun`）自编增强 Linux 6.18 内核分支（`custom-6.18`）

派生自 `hyperos-4-6.18`：含 `6.18.32 -> 6.18.65` 上游回移补丁参考（`patches/00-upstream-lts/`），并已演进至 `Linux 6.18.67-4k` LTS 主线，同时收录 `LZ4P-Ultra v3.3.1` ZRAM/EROFS 与 `ARMv9.2-A + ThinLTO` 加速补丁、`scripts/build-kernel.sh` 及纯文本 `anykernel3/` 打包模板。

构建门禁脚本可配合 [`PaeoniaOS/gki-sdk`](https://github.com/PaeoniaOS/gki-sdk) 使用。
