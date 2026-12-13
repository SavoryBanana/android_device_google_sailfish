#!/usr/bin/env bash
# Sync mainline AIDL HAL C sources & Mesa 25.2.8 Freedreno prebuilts from
# kernel/google/sailfish/tools/sailfish into device/google/sailfish/hal/.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
KERNEL_TOOLS="${1:-$(cd "$SCRIPT_DIR/../../../../../tools/sailfish" 2>/dev/null && pwd || true)}"

if [ -z "$KERNEL_TOOLS" ] || [ ! -d "$KERNEL_TOOLS/health_hal" ]; then
    echo "Usage: $0 /path/to/sailfish-linux-6.18/tools/sailfish"
    exit 1
fi

echo "=== Syncing HAL C sources from $KERNEL_TOOLS ==="
for d in audio_hal bluetooth_hal camera_hal codec2_hal composer_hal \
         fingerprint_hal gatekeeper_hal gnss_hal gralloc_hal health_hal \
         hostapd_hal lights_hal nfc_hal power_hal radio_hal rmtfs \
         sensors_hal usb_hal vibrator_hal adreno_utils; do
    if [ -d "$KERNEL_TOOLS/$d" ]; then
        mkdir -p "$SCRIPT_DIR/src/$d"
        cp -f "$KERNEL_TOOLS/$d/"*.c "$SCRIPT_DIR/src/$d/" 2>/dev/null || true
        cp -f "$KERNEL_TOOLS/$d/"*.h "$SCRIPT_DIR/src/$d/" 2>/dev/null || true
    fi
done

echo "=== Syncing Mesa 25.2.8 Freedreno 64-bit & 32-bit prebuilts ==="
mkdir -p "$SCRIPT_DIR/mesa/lib64" "$SCRIPT_DIR/mesa/lib"
cp -f "$KERNEL_TOOLS/mesa/lib64/"*.so "$SCRIPT_DIR/mesa/lib64/"
cp -f "$KERNEL_TOOLS/mesa/lib/"*.so "$SCRIPT_DIR/mesa/lib/"

echo "[+] Sync complete!"
