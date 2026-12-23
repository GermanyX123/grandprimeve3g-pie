#!/usr/bin/env bash
set -euo pipefail

# One-command LineageOS 16.0 (Android 9 Pie Go) sync + inject + patch + build
# Usage:
#   ./scripts/sync-and-build.sh /path/to/lineage-16.0 [userdebug|eng|user]

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LINEAGE_DIR="${1:-$HOME/lineage-16.0}"
VARIANT="${2:-userdebug}"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$LINEAGE_DIR"
cd "$LINEAGE_DIR"

if [ ! -d ".repo" ]; then
    echo "=== Initializing LineageOS 16.0 repo ==="
    repo init -u https://github.com/LineageOS/android.git -b lineage-16.0 --depth=1
fi

echo "=== Installing grandprimeve3g local manifest ==="
mkdir -p .repo/local_manifests
cp "$PROJECT_ROOT/local_manifests/grandprimeve3g.xml" .repo/local_manifests/grandprimeve3g.xml

echo "=== Syncing sources (jobs=$JOBS) ==="
repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags

echo "=== Copying ported device & vendor trees into LineageOS tree ==="
rm -rf device/samsung/grandprimeve3g vendor/samsung/grandprimeve3g
mkdir -p device/samsung vendor/samsung
cp -a "$PROJECT_ROOT/device/samsung/grandprimeve3g" device/samsung/grandprimeve3g
cp -a "$PROJECT_ROOT/vendor/samsung/grandprimeve3g" vendor/samsung/grandprimeve3g

echo "=== Applying SM-G531H kernel patch (disable ALWAYS_ENFORCE for bring-up) ==="
for p in "$PROJECT_ROOT/kernel/patches"/*.patch; do
    [ -f "$p" ] || continue
    if git -C kernel/samsung/grandprimeve3g apply --reverse --check "$p" >/dev/null 2>&1; then
        echo "  already applied: $(basename "$p")"
    else
        git -C kernel/samsung/grandprimeve3g apply "$p"
        echo "  applied: $(basename "$p")"
    fi
done

echo "=== Setting up build environment & applying source patches ==="
export USE_CCACHE=1
export CCACHE_COMPRESS=1
export LC_ALL=C
set +u
source build/envsetup.sh
lunch "lineage_grandprimeve3g-${VARIANT}"
set -u

echo "=== Building LineageOS 16.0 Go for SM-G531H (grandprimeve3g) ==="
mka bacon -j"$JOBS"
echo "=== DONE! Output ZIP is in: $LINEAGE_DIR/out/target/product/grandprimeve3g/ ==="
