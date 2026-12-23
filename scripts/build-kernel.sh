#!/usr/bin/env bash
set -euo pipefail

# Standalone kernel builder for SM-G531H (grandprimeve3g) Linux 3.10.105
# Usage:
#   ./scripts/build-kernel.sh [kernel_source_dir] [cross_compile_prefix]
# Example (using GCC 4.8 from LineageOS prebuilts):
#   ./scripts/build-kernel.sh kernel/samsung/grandprimeve3g \
#     /path/to/lineage-16.0/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8/bin/arm-eabi-

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KSRC="${1:-$PROJECT_ROOT/refs/kernel-grandprimeve3g-15.1}"
CROSS_COMPILE="${2:-arm-linux-gnueabi-}"
OUT="${OUT:-$PROJECT_ROOT/out-kernel}"
DEFCONFIG="cyanogen_grandprimeve3g_defconfig"
JOBS="$(nproc)"

if [ ! -d "$KSRC" ]; then
    echo "ERROR: Kernel source directory not found: $KSRC"
    exit 1
fi

if ! command -v "${CROSS_COMPILE}gcc" >/dev/null 2>&1; then
    echo "ERROR: Cross-compiler not found: ${CROSS_COMPILE}gcc"
    echo "TIP: On Linux x86_64, use LineageOS arm-eabi-4.8 toolchain (recommended for Linux 3.10)."
    echo "     Or install: sudo apt-get install gcc-arm-linux-gnueabi"
    exit 1
fi

echo "=== Applying kernel bring-up patches ==="
for p in "$PROJECT_ROOT/kernel/patches"/*.patch; do
    [ -f "$p" ] || continue
    if git -C "$KSRC" apply --reverse --check "$p" >/dev/null 2>&1; then
        echo "  already applied: $(basename "$p")"
    elif git -C "$KSRC" apply --check "$p" >/dev/null 2>&1; then
        git -C "$KSRC" apply "$p"
        echo "  applied: $(basename "$p")"
    else
        echo "  WARN: patch did not apply cleanly: $(basename "$p")"
    fi
done

mkdir -p "$OUT"
echo "=== Configuring $DEFCONFIG ==="
make -C "$KSRC" O="$OUT" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" "$DEFCONFIG"

echo "=== Building zImage & DTBs (jobs=$JOBS) ==="
make -C "$KSRC" O="$OUT" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" -j"$JOBS" zImage dtbs

echo "=== Build finished ==="
ls -lh "$OUT/arch/arm/boot/zImage"
ls -lh "$OUT/arch/arm/boot/dts/sprd-scx35_grandprimeve3g"*.dtb 2>/dev/null || true
