#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV="$PROJECT_ROOT/device/samsung/grandprimeve3g"
VEN="$PROJECT_ROOT/vendor/samsung/grandprimeve3g"

FAIL=0
check_file() {
    if [ ! -f "$1" ]; then
        echo "MISSING: $1"
        FAIL=1
    fi
}

echo "=== 1. Checking required project files ==="
for f in \
    "$PROJECT_ROOT/local_manifests/grandprimeve3g.xml" \
    "$DEV/Android.mk" \
    "$DEV/AndroidProducts.mk" \
    "$DEV/BoardConfig.mk" \
    "$DEV/grandprimeve3g.mk" \
    "$DEV/lineage_grandprimeve3g.mk" \
    "$DEV/system.prop" \
    "$DEV/vendorsetup.sh" \
    "$DEV/apply-patches.sh" \
    "$DEV/extract-files.sh" \
    "$DEV/setup-makefiles.sh" \
    "$DEV/proprietary-files.txt" \
    "$DEV/configs/manifest.xml" \
    "$DEV/rootdir/fstab.sc8830" \
    "$DEV/rootdir/Android.mk" \
    "$DEV/ril/init/grandprimeve3g-ril.rc" \
    "$DEV/blob-patches/patch-mali-grandprimeve3g.py" \
    "$VEN/BoardConfigVendor.mk" \
    "$VEN/grandprimeve3g-vendor.mk" \
    "$VEN/grandprimeve3g-vendor-blobs.mk"; do
    check_file "$f"
done

echo "=== 2. Validating XML files ==="
python3 - "$PROJECT_ROOT" <<'PY'
import sys, xml.etree.ElementTree as ET
from pathlib import Path
root = Path(sys.argv[1])
xmls = [
    root / "local_manifests/grandprimeve3g.xml",
    root / "device/samsung/grandprimeve3g/configs/manifest.xml",
    root / "device/samsung/grandprimeve3g/media/media_profiles_V1_0.xml",
    root / "device/samsung/grandprimeve3g/overlay/frameworks/base/core/res/res/values/config.xml",
    root / "device/samsung/grandprimeve3g/overlay/frameworks/base/core/res/res/xml/power_profile.xml",
    root / "device/samsung/grandprimeve3g/overlay/packages/apps/Snap/res/values/config.xml",
]
for x in xmls:
    ET.parse(x)
    print(f"  XML OK: {x.relative_to(root)}")
PY

echo "=== 3. Checking shell script syntax ==="
for s in \
    "$DEV/vendorsetup.sh" \
    "$DEV/apply-patches.sh" \
    "$DEV/extract-files.sh" \
    "$DEV/setup-makefiles.sh" \
    "$PROJECT_ROOT/scripts/setup-build-env.sh" \
    "$PROJECT_ROOT/scripts/sync-and-build.sh" \
    "$PROJECT_ROOT/scripts/build-kernel.sh" \
    "$PROJECT_ROOT/scripts/check-project.sh"; do
    bash -n "$s"
    echo "  SH  OK: ${s#$PROJECT_ROOT/}"
done

echo "=== 4. Checking Python blob patchers syntax ==="
for p in "$DEV/blob-patches/"*.py; do
    python3 -m py_compile "$p"
    echo "  PY  OK: ${p#$PROJECT_ROOT/}"
done

echo "=== 5. Checking Mali patch state & all vendor blobs ==="
python3 - "$PROJECT_ROOT" <<'PY'
import hashlib, re, sys
from pathlib import Path
root = Path(sys.argv[1])
mk = (root / "vendor/samsung/grandprimeve3g/grandprimeve3g-vendor-blobs.mk").read_text()
entries = re.findall(r"(vendor/samsung/grandprimeve3g/proprietary/[^\s:\\]+)", mk)
missing = [e for e in entries if not (root / e).is_file()]
print(f"  Vendor blobs: {len(entries)} total, {len(missing)} missing")
if missing:
    for m in missing:
        print("    MISSING:", m)
    sys.exit(1)

mali = root / "vendor/samsung/grandprimeve3g/proprietary/lib/egl/libGLES_mali.so"
mali_bytes = mali.read_bytes()
patched_pattern = bytes.fromhex("03 20 a0 e3 2c 20 84 e5 30 20 84 e5 02 30 a0 e1")
assert mali_bytes.count(patched_pattern) == 1, "Mali numBuffers patch missing!"
assert mali_bytes.count(b"/vendor/lib/libboost.so") == 1, "Mali libboost vendor path missing!"
print(f"  Mali OK: SHA1={hashlib.sha1(mali_bytes).hexdigest()}")

sensors = root / "vendor/samsung/grandprimeve3g/proprietary/lib/hw/sensors.vendor.sc8830.so"
yasalgo = root / "vendor/samsung/grandprimeve3g/proprietary/lib/libyasalgo.so"
assert sensors.is_file() and yasalgo.is_file(), "Sensors wrapper target or libyasalgo missing!"
print("  Sensors wrapper blob OK (sensors.vendor.sc8830.so + libyasalgo.so)")
PY

echo "=== 6. Checking references to gtel3g leftovers in grandprimeve3g tree ==="
if grep -rn "gtel3g\|SM-T561\|T561" "$DEV" "$PROJECT_ROOT/local_manifests" \
    --exclude-dir=blob-patches --exclude=BoardConfig.mk --exclude=grandprimeve3g.mk \
    --exclude=grandprimeve3g.xml; then
    echo "WARN: Found leftover gtel3g references above (review them)."
else
    echo "  No unintended gtel3g leftovers found!"
fi

if [ "$FAIL" -ne 0 ]; then
    echo "VALIDATION FAILED"
    exit 1
fi
echo "=== ALL CHECKS PASSED ==="
