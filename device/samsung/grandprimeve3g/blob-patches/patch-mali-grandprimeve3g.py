#!/usr/bin/env python3
"""
Surgical Android 9 Pie compatibility patcher for Samsung SM-G531H
(grandprimeve3g) stock libGLES_mali.so (Mali-400MP2 r4p1).

1. Ensures /system/lib/libboost.so -> /vendor/lib/libboost.so
2. Forces framebuffer numBuffers to 3 instead of reading an incompatible
   Android 9 framebuffer struct field (ldr r2, [lr, #184] -> mov r2, #3),
   which prevents PLBU heap init failure on SurfaceFlinger boot.
"""

import hashlib
import sys
from pathlib import Path

RAW_SHA1 = "75c6ec4cd11f60c4e2f1fab71b3eae2fa6563c02"
PATCHED_SHA1 = "07157e175bb8625d0d0081c03a41454876067587"

OLD_NUM_BUFFERS = bytes.fromhex(
    "b8 20 9e e5 "  # ldr r2, [lr, #184]
    "2c 20 84 e5 "  # str r2, [r4, #44]
    "30 20 84 e5 "  # str r2, [r4, #48]
    "02 30 a0 e1"   # mov r3, r2
)

NEW_NUM_BUFFERS = bytes.fromhex(
    "03 20 a0 e3 "  # mov r2, #3
    "2c 20 84 e5 "  # str r2, [r4, #44]
    "30 20 84 e5 "  # str r2, [r4, #48]
    "02 30 a0 e1"   # mov r3, r2
)


def sha1(data: bytes) -> str:
    return hashlib.sha1(data).hexdigest()


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit(f"usage: {sys.argv[0]} <libGLES_mali.so>")

    path = Path(sys.argv[1])
    if not path.is_file():
        raise SystemExit(f"ERROR: file not found: {path}")

    data = path.read_bytes()
    before = sha1(data)
    print(f"Mali SHA1 before: {before}")

    changed = False

    # 1. Ensure vendor path for libboost.so
    old_path = b"/system/lib/libboost.so"
    new_path = b"/vendor/lib/libboost.so"
    if data.count(old_path) == 1 and data.count(new_path) == 0:
        data = data.replace(old_path, new_path, 1)
        changed = True
        print("  patched /system/lib/libboost.so -> /vendor/lib/libboost.so")
    elif data.count(old_path) == 0 and data.count(new_path) == 1:
        print("  libboost path already set to /vendor/lib/libboost.so")
    else:
        raise SystemExit("ERROR: unexpected libboost path state in libGLES_mali.so")

    # 2. Patch framebuffer numBuffers -> 3
    old_count = data.count(OLD_NUM_BUFFERS)
    new_count = data.count(NEW_NUM_BUFFERS)
    if old_count == 1 and new_count == 0:
        offset = data.find(OLD_NUM_BUFFERS)
        print(f"  patching numBuffers at offset 0x{offset:x} (ldr r2,[lr,#184] -> mov r2,#3)")
        data = data.replace(OLD_NUM_BUFFERS, NEW_NUM_BUFFERS, 1)
        changed = True
    elif old_count == 0 and new_count == 1:
        print("  numBuffers already patched")
    else:
        raise SystemExit(
            f"ERROR: unexpected numBuffers pattern state (old={old_count}, new={new_count})"
        )

    if changed:
        path.write_bytes(data)

    after = sha1(path.read_bytes())
    print(f"Mali SHA1 after:  {after}")
    if before in (RAW_SHA1, PATCHED_SHA1) and after != PATCHED_SHA1:
        raise SystemExit(
            f"ERROR: patched Mali SHA1 mismatch (got {after}, expected {PATCHED_SHA1})"
        )
    print("SM-G531H libGLES_mali.so Android 9 compatibility patch OK")


if __name__ == "__main__":
    main()
