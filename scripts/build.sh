#!/usr/bin/env bash
# Run in an ESP-IDF 6.1 shell (idf.py on the PATH).
#   [SVS_BRIDGE_VERSION=x.y.z] scripts/build.sh [esp32|esp32s3_supermini]
set -euo pipefail
cd "$(dirname "$0")/.."

src="src/platform/esp32"
case "${1:-esp32}" in
    esp32) board=esp32s3_n16r8; out=build/esp32 ;;
    esp32s3_supermini) board=esp32s3_supermini; out=build/esp32s3_supermini ;;
    *) echo "Usage: $0 [esp32|esp32s3_supermini]" >&2; exit 1 ;;
esac

# Optimization comes from sdkconfig.defaults, not a build type.
idf.py -C "$src" -B "$out" -DSVS_BRIDGE_BOARD="$board" \
    ${SVS_BRIDGE_VERSION:+-DSVS_BRIDGE_VERSION="$SVS_BRIDGE_VERSION"} reconfigure
ninja -C "$out" -k 0 # every error at once, not just the first
# A new board over USB: bootloader, partition table, OTA data and app in one file, at 0x0.
idf.py -C "$src" -B "$out" merge-bin -o "$PWD/$out/svs_bridge-factory.bin"
ls -l "$out/svs_bridge.bin" "$out/svs_bridge-factory.bin"
