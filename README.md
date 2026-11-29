**English** | [简体中文](README.zh-CN.md)

# Xiaomi 15S Pro (`dijun`) Custom Linux 6.18 Kernel Branch (`custom-6.18`)

Derived from `hyperos-4-6.18`: adds KMI-safe Linux `6.18.32 -> 6.18.65` LTS backports (`patches/00-upstream-lts/`), `XRING O1` `LZ4P-Ultra v3.3.1` ZRAM/EROFS & `ARMv9.2-A + ThinLTO` optimizations (`patches/10-xring-opt/`), `scripts/build-kernel.sh`, and pure-text `anykernel3/` packaging.

For GKI ABI/KMI/KCFI verification scripts (`abi-gate.py`, `kcfi-ko-gate.py`), install [`UniOHOS/gki-sdk`](https://github.com/UniOHOS/gki-sdk).
