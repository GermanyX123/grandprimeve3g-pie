#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE=grandprimeve3g
VENDOR=samsung

MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then
    MY_DIR="${PWD}"
fi

LINEAGE_ROOT="${MY_DIR}/../../.."
HELPER="${LINEAGE_ROOT}/vendor/lineage/build/tools/extract_utils.sh"

if [ ! -f "${HELPER}" ]; then
    echo "Unable to find extract_utils.sh at ${HELPER}"
    exit 1
fi

. "${HELPER}"

blob_fixup() {
    local BLOB="${1}"
    local FILE="${2}"

    case "${BLOB}" in
        lib/egl/libGLES_mali.so)
            python3 "${MY_DIR}/blob-patches/patch-mali-grandprimeve3g.py" "${FILE}"
            ;;
        bin/engpc|bin/gpsd|lib/hw/gps.default.so)
            python3 "${MY_DIR}/blob-patches/patch-legacy-vendor-paths.py" "${BLOB}" "${FILE}"
            ;;
    esac
}

SRC=adb
CLEAN_VENDOR=true
EXTRACT_ARGS=()

while [ "$#" -gt 0 ]; do
    case "${1}" in
        -n|--no-cleanup) CLEAN_VENDOR=false ;;
        -k|--kang) EXTRACT_ARGS+=("${1}") ;;
        -s|--section)
            if [ "$#" -lt 2 ]; then
                echo "ERROR: --section requires a section name"
                exit 1
            fi
            EXTRACT_ARGS+=("${1}" "${2}")
            CLEAN_VENDOR=false
            shift
            ;;
        -*) echo "ERROR: unknown option: ${1}"; exit 1 ;;
        *) SRC="${1}" ;;
    esac
    shift
done

setup_vendor "${DEVICE}" "${VENDOR}" "${LINEAGE_ROOT}" false "${CLEAN_VENDOR}"
extract "${MY_DIR}/proprietary-files.txt" "${SRC}" "${EXTRACT_ARGS[@]}"
"${MY_DIR}/setup-makefiles.sh"
