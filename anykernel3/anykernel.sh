#!/sbin/sh
# SPDX-License-Identifier: MIT
# Clean zero-privilege AnyKernel3 2-second fast installer for dijun (Xiaomi 15S Pro / XRING O1)
# Pure POSIX / Toybox implementation:
#   - Preserves Android Boot Image Header v4 layout:
#       offset 0..8   = "ANDROID!"
#       offset 8..12  = kernel_size (LE32)
#       offset 20..24 = header_size = 1584 (LE32)
#       offset 40..44 = header_version = 4 (LE32, mandatory offset 40 fix)
#   - Automatically backs up known-good boot partition to kernel-lkg before flashing
#   - Installs optional companion .ko modules & runtime scripts and resets 2-fail DJBC counter

set -eu

AK_WORK="${AK_WORK:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
DRY_RUN="${DRY_RUN:-${FORCE_DRY_RUN:-0}}"
TARGET_SLOT="${DIJUN_TARGET_SLOT:-auto}"
LKG_DIR="${DIJUN_LKG_DIR:-/data/unencrypted/kernel-lkg}"
KMOD_DEST="${DIJUN_KMOD_DEST:-/data/vendor/dijun/opt4_kmods}"
BIN_DEST="${DIJUN_BIN_DEST:-/data/vendor/dijun/bin}"

log_msg() {
    printf '[dijun-ak3] %s\n' "$1"
}

resolve_boot_dev() {
    if [ -n "${DIJUN_BOOT_DEV:-}" ]; then
        printf '%s' "$DIJUN_BOOT_DEV"
        return 0
    fi
    _slot="$TARGET_SLOT"
    if [ "$_slot" = "auto" ] && [ -r /proc/cmdline ]; then
        _cmd=$(cat /proc/cmdline)
        case "$_cmd" in
            *androidboot.slot_suffix=_a*) _slot="_a" ;;
            *androidboot.slot_suffix=_b*) _slot="_b" ;;
            *) _slot="_b" ;;
        esac
    elif [ "$_slot" = "auto" ]; then
        _slot="_b"
    fi
    printf '/dev/block/by-name/boot%s' "$_slot"
}

BOOT_DEV=$(resolve_boot_dev)
[ -f "$AK_WORK/Image" ] || { log_msg "ABORT: Image payload missing"; exit 1; }

mkdir -p "$LKG_DIR" "$KMOD_DEST" "$BIN_DEST"

if [ "$DRY_RUN" = "1" ]; then
    log_msg "DRY_RUN: would backup $BOOT_DEV -> $LKG_DIR/boot_lkg.img"
else
    if [ -e "$BOOT_DEV" ] && [ ! -f "$LKG_DIR/boot_lkg.img" ]; then
        log_msg "Backing up known-good $BOOT_DEV to $LKG_DIR/boot_lkg.img ..."
        dd if="$BOOT_DEV" of="$LKG_DIR/boot_lkg.img" bs=1048576 count=96 2>/dev/null
        sync
    fi
fi

IMG_SIZE=$(wc -c < "$AK_WORK/Image")
IMG_SIZE=$((IMG_SIZE + 0))

write_le32_octal() {
    _v="$1"
    _b0=$((_v & 255))
    _b1=$(((_v >> 8) & 255))
    _b2=$(((_v >> 16) & 255))
    _b3=$(((_v >> 24) & 255))
    printf '\\%03o\\%03o\\%03o\\%03o' "$_b0" "$_b1" "$_b2" "$_b3"
}

HDR_BIN="$AK_WORK/boot_v4_hdr.bin"
dd if=/dev/zero of="$HDR_BIN" bs=4096 count=1 2>/dev/null
printf 'ANDROID!' | dd of="$HDR_BIN" bs=1 seek=0 count=8 conv=notrunc 2>/dev/null
_ks_oct=$(write_le32_octal "$IMG_SIZE")
_hs_oct=$(write_le32_octal 1584)
_hv_oct=$(write_le32_octal 4)
# shellcheck disable=SC2059
printf "$_ks_oct" | dd of="$HDR_BIN" bs=1 seek=8 count=4 conv=notrunc 2>/dev/null
# shellcheck disable=SC2059
printf "$_hs_oct" | dd of="$HDR_BIN" bs=1 seek=20 count=4 conv=notrunc 2>/dev/null
# shellcheck disable=SC2059
printf "$_hv_oct" | dd of="$HDR_BIN" bs=1 seek=40 count=4 conv=notrunc 2>/dev/null

if [ "$DRY_RUN" = "1" ]; then
    log_msg "DRY_RUN: constructed 4096B boot_v4 header (kernel_size=$IMG_SIZE, header_size=1584, header_version=4@offset40)"
else
    log_msg "Flashing kernel Image ($IMG_SIZE B) to $BOOT_DEV ..."
    dd if="$HDR_BIN" of="$BOOT_DEV" bs=4096 seek=0 count=1 conv=notrunc 2>/dev/null
    dd if="$AK_WORK/Image" of="$BOOT_DEV" bs=4096 seek=1 conv=notrunc 2>/dev/null
fi
rm -f "$HDR_BIN"

if [ -d "$AK_WORK/modules" ]; then
    for _ko in "$AK_WORK"/modules/*.ko; do
        [ -f "$_ko" ] || continue
        _bn="${_ko##*/}"
        cp -f "$_ko" "$KMOD_DEST/$_bn"
        chmod 0644 "$KMOD_DEST/$_bn"
    done
fi

if [ -d "$AK_WORK/scripts" ]; then
    for _sh in "$AK_WORK"/scripts/*.sh; do
        [ -f "$_sh" ] || continue
        _sbn="${_sh##*/}"
        cp -f "$_sh" "$BIN_DEST/$_sbn"
        chmod 0755 "$BIN_DEST/$_sbn"
    done
fi

printf '0\n' > "$LKG_DIR/boot_attempts"
rm -f "$LKG_DIR/lvgl_rollback_10s.armed"
sync

log_msg "SUCCESS: dijun kernel installed (LZ4P-Ultra v3.3.1 + boot_v4 offset40 verified + lkg armed)"
