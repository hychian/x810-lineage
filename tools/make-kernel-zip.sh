#!/usr/bin/env bash
# Build a recovery-flashable, kernel-only package from a full LineageOS OTA zip.
#
# The package writes boot, vendor_boot and dtbo, and updates the vendor_dlkm and
# system_dlkm dynamic partitions (kernel modules) with the OTA's own updater, so
# it works in recoveries where /dev/block/mapper/* cannot be written with dd.
#
# Usage: make-kernel-zip.sh <lineage-ota.zip> <output.zip>
set -euo pipefail
ROM=$1
OUT=$(readlink -f "$2")
HERE=$(dirname "$(readlink -f "$0")")
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT

unzip -q "$ROM" -d "$W" META-INF/com/google/android/update-binary \
    boot.img vendor_boot.img dtbo.img 'vendor_dlkm.*' 'system_dlkm.*' \
    dynamic_partitions_op_list
grep -E "^resize (vendor|system)_dlkm " "$W/dynamic_partitions_op_list" > "$W/ops"
mv "$W/ops" "$W/dynamic_partitions_op_list"
cp "$HERE/kernel-zip/updater-script" "$W/META-INF/com/google/android/updater-script"

rm -f "$OUT"
(cd "$W" && zip -q -r -0 "$OUT" META-INF && zip -q -r -9 "$OUT" . -x 'META-INF/*')
echo "$OUT"
