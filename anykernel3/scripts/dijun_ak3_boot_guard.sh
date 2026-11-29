#!/bin/sh
# SPDX-License-Identifier: MIT
# dijun_ak3_boot_guard.sh - 纯 POSIX / Toybox 启动计数与连续 2 次未完成启动写 DJBC 自动回滚守护
# 零外部流编辑或危险递归删除命令依赖（不使用 awk / tr / expr / sed），完全兼容精简 initramfs 与鸿蒙玩具箱环境。

set -eu

LKG_DIR="${DIJUN_LKG_DIR:-/data/unencrypted/kernel-lkg}"
MISC_DEV="${DIJUN_MISC_DEV:-/dev/block/by-name/misc}"
SYSFS_GUARD="${DIJUN_SYSFS_GUARD:-/sys/kernel/dijun_opt4_guard}"
ROLLBACK_SOTA="/data/unencrypted/kernel-lkg/rb.sota"
ATTEMPT_FILE="$LKG_DIR/boot_attempts"
ROLLBACK_ARMED="$LKG_DIR/lvgl_rollback_10s.armed"

ACTION="early-boot"
DRY_RUN="${FORCE_DRY_RUN:-0}"

while [ $# -gt 0 ]; do
    case "$1" in
        --early-boot) ACTION="early-boot"; shift ;;
        --mark-good) ACTION="mark-good"; shift ;;
        --self-test) ACTION="self-test"; shift ;;
        --dry-run) DRY_RUN=1; shift ;;
        --lkg-dir) LKG_DIR="$2"; ATTEMPT_FILE="$LKG_DIR/boot_attempts"; ROLLBACK_ARMED="$LKG_DIR/lvgl_rollback_10s.armed"; shift 2 ;;
        --misc-dev) MISC_DEV="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done

# 纯 POSIX 算术构造 64 字节 Little-Endian DJBC v1 控制块并计算 IEEE 802.3 CRC32
# 布局对齐 dijun_boot_ctrl.h:
#   [0..4)   "DJBC" (0x44 0x4A 0x42 0x43)
#   [4..6)   version = 1
#   [6..8)   flags = 3 (ONESHOT | SAFE_BRI25)
#   [8..12)  target_mode (1=RECOVERY, 3=AUTO_OTA)
#   [12..16) "_b\0\0"
#   [16..20) nonce
#   [20..60) ota_pkg_path (<=39 ASCII bytes, NUL-padded)
#   [60..64) CRC32 over [0..60)
write_djbc_oneshot_to_file() {
    _out_bin="$1"
    _mode="$2"
    _nonce="$3"
    _pkg="$4"

    # 构建 60 字节十进制字节序列
    _bytes="68 74 66 67 1 0 3 0"
    _b0=$((_mode & 255))
    _b1=$(((_mode >> 8) & 255))
    _b2=$(((_mode >> 16) & 255))
    _b3=$(((_mode >> 24) & 255))
    _bytes="$_bytes $_b0 $_b1 $_b2 $_b3 95 98 0 0"

    _n0=$((_nonce & 255))
    _n1=$(((_nonce >> 8) & 255))
    _n2=$(((_nonce >> 16) & 255))
    _n3=$(((_nonce >> 24) & 255))
    _bytes="$_bytes $_n0 $_n1 $_n2 $_n3"

    _rem="$_pkg"
    _idx=0
    while [ "$_idx" -lt 40 ]; do
        if [ -n "$_rem" ] && [ "$_idx" -lt 39 ]; then
            _rest="${_rem#?}"
            _ch="${_rem%"$_rest"}"
            _rem="$_rest"
            _ord=$(printf '%d' "'$_ch")
        else
            _ord=0
        fi
        _bytes="$_bytes $_ord"
        _idx=$((_idx + 1))
    done

    # IEEE 802.3 CRC32
    _crc=4294967295
    for _bv in $_bytes; do
        _crc=$(( (_crc ^ _bv) & 4294967295 ))
        _bit=0
        while [ "$_bit" -lt 8 ]; do
            if [ $(( _crc & 1 )) -ne 0 ]; then
                _crc=$(( ((_crc >> 1) ^ 3988292384) & 4294967295 ))
            else
                _crc=$(( (_crc >> 1) & 4294967295 ))
            fi
            _bit=$((_bit + 1))
        done
    done
    _crc=$(( (_crc ^ 4294967295) & 4294967295 ))

    _c0=$((_crc & 255))
    _c1=$(((_crc >> 8) & 255))
    _c2=$(((_crc >> 16) & 255))
    _c3=$(((_crc >> 24) & 255))
    _all_bytes="$_bytes $_c0 $_c1 $_c2 $_c3"

    : > "$_out_bin"
    _fmt=""
    for _bv in $_all_bytes; do
        _oct=$(printf '%03o' "$_bv")
        _fmt="${_fmt}\\${_oct}"
    done
    # shellcheck disable=SC2059
    printf "$_fmt" > "$_out_bin"
}

safe_write_misc_0x1000() {
    _djbc_bin="$1"
    if [ "$DRY_RUN" = "1" ]; then
        echo "DRY_RUN: would write 64B DJBC block to $MISC_DEV at offset 4096"
        return 0
    fi
    [ -e "$MISC_DEV" ] || { echo "WARN: misc device missing: $MISC_DEV" >&2; return 1; }
    # 校验 misc+0x1000 现存魔数：仅允许全零或已有 DJBC，绝不覆盖未知厂商字节，绝不触碰 0x0000 BCB 与 0x0800 BCAB
    _tmp_cur="$LKG_DIR/.misc_peek_4b"
    _tmp_z4="$LKG_DIR/.misc_zero_4b"
    _tmp_d4="$LKG_DIR/.misc_djbc_4b"
    dd if="$MISC_DEV" of="$_tmp_cur" bs=1 skip=4096 count=4 2>/dev/null || return 1
    if [ -s "$_tmp_cur" ]; then
        printf '\000\000\000\000' > "$_tmp_z4"
        printf 'DJBC' > "$_tmp_d4"
        if ! cmp -s "$_tmp_cur" "$_tmp_z4" && ! cmp -s "$_tmp_cur" "$_tmp_d4"; then
            rm -f "$_tmp_cur" "$_tmp_z4" "$_tmp_d4"
            echo "BLOCKED: misc+0x1000 holds non-zero non-DJBC data" >&2
            return 2
        fi
        rm -f "$_tmp_z4" "$_tmp_d4"
    fi
    rm -f "$_tmp_cur"
    dd if="$_djbc_bin" of="$MISC_DEV" bs=1 seek=4096 count=64 conv=notrunc 2>/dev/null
    sync
}

read_attempt_count() {
    if [ ! -f "$ATTEMPT_FILE" ]; then
        echo 0
        return
    fi
    _val=0
    while read -r _line || [ -n "$_line" ]; do
        case "$_line" in
            ''|*[!0-9]*) ;;
            *) _val="$_line" ;;
        esac
        break
    done < "$ATTEMPT_FILE"
    echo "$_val"
}

if [ "$ACTION" = "self-test" ]; then
    _tdir=$(mktemp -d "${TMPDIR:-/tmp}/ak3_guard_test.XXXXXX")
    _tmisc="$_tdir/misc.img"
    dd if=/dev/zero of="$_tmisc" bs=1024 count=8 2>/dev/null
    # 预置 BCAB 哨兵在 0x0800，验证写入 0x1000 绝不破坏 0x0800
    printf 'BCAB' | dd of="$_tmisc" bs=1 seek=2048 count=4 conv=notrunc 2>/dev/null

    "$0" --lkg-dir "$_tdir/lkg" --misc-dev "$_tmisc" --early-boot >/dev/null
    [ "$(cat "$_tdir/lkg/boot_attempts")" = "1" ] || { echo "FAIL: attempt 1"; exit 1; }
    "$0" --lkg-dir "$_tdir/lkg" --misc-dev "$_tmisc" --early-boot >/dev/null
    [ -f "$_tdir/lkg/lvgl_rollback_10s.armed" ] || { echo "FAIL: rollback not armed on attempt 2"; exit 1; }

    # 验证 0x0800 BCAB 完好且 0x1000 写入了 DJBC
    _bcab=$(dd if="$_tmisc" bs=1 skip=2048 count=4 2>/dev/null)
    _djbc=$(dd if="$_tmisc" bs=1 skip=4096 count=4 2>/dev/null)
    [ "$_bcab" = "BCAB" ] || { echo "FAIL: BCAB corrupted"; exit 1; }
    [ "$_djbc" = "DJBC" ] || { echo "FAIL: DJBC magic missing at 0x1000"; exit 1; }

    "$0" --lkg-dir "$_tdir/lkg" --misc-dev "$_tmisc" --mark-good >/dev/null
    [ "$(cat "$_tdir/lkg/boot_attempts")" = "0" ] || { echo "FAIL: mark-good did not reset counter"; exit 1; }

    rm -f "$_tdir/lkg/boot_attempts" "$_tdir/lkg/lvgl_rollback_10s.armed" "$_tdir/lkg/.djbc_oneshot.bin" "$_tmisc"
    rmdir "$_tdir/lkg" "$_tdir"
    echo "AK3_BOOT_GUARD_SELFTEST_PASS"
    exit 0
fi

mkdir -p "$LKG_DIR"

if [ "$ACTION" = "mark-good" ]; then
    printf '0\n' > "$ATTEMPT_FILE"
    rm -f "$ROLLBACK_ARMED"
    if [ "$DRY_RUN" = "0" ] && [ -w "$SYSFS_GUARD/boot_completed" ]; then
        printf '1\n' > "$SYSFS_GUARD/boot_completed"
    fi
    sync
    echo "BOOT_GUARD_MARKED_GOOD attempts=0"
    exit 0
fi

# early-boot 分支：递增计数，若连续 >= 2 次未完成启动则写 DJBC 拉起 LVGL Recovery 10s 免电脑回滚
CUR=$(read_attempt_count)
NEXT=$((CUR + 1))
printf '%s\n' "$NEXT" > "$ATTEMPT_FILE"
sync

if [ "$NEXT" -ge 2 ]; then
    DJBC_TMP="$LKG_DIR/.djbc_oneshot.bin"
    if [ -f "$ROLLBACK_SOTA" ]; then
        write_djbc_oneshot_to_file "$DJBC_TMP" 3 "$NEXT" "$ROLLBACK_SOTA"
    else
        write_djbc_oneshot_to_file "$DJBC_TMP" 1 "$NEXT" ""
    fi
    safe_write_misc_0x1000 "$DJBC_TMP"
    printf 'armed_countdown_sec=10\nlkg_image=%s/boot_b_lkg.img\nattempts=%s\n' "$LKG_DIR" "$NEXT" > "$ROLLBACK_ARMED"
    sync
    echo "BOOT_GUARD_TRIGGER_LVGL_RECOVERY_10S_ROLLBACK attempts=$NEXT"
    exit 0
fi

echo "BOOT_GUARD_ATTEMPT_RECORDED attempts=$NEXT"
