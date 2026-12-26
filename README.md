# LineageOS / AOSP Device Tree for Google Pixel (`sailfish`) — Mainline Linux 6.18

This directory is a standalone **`device/google/sailfish`** tree built around:
- **Mainline Linux 6.18** (`kernel/google/sailfish` → `github.com/SavoryBanana/sailfish-linux-6.18`)
- **Mesa 25.2.8 Freedreno + Turnip A5xx** (64-bit + 32-bit EGL/GLES + Vulkan `skiavk` — zero proprietary Adreno blobs)
- **18 Open-Source Mainline AIDL HALs** + `sailfish_rmtfs` + `sailfish_radio_hal` (zero legacy Android 10 HIDL services)
- **Ultra-minimal proprietary vendor tree** (`vendor/google/sailfish`): only hardware firmware + 4 TrustZone QSEECom libs (`150 KB` total)

## Quick Start

### 1. Sync HAL C sources & Mesa prebuilts (already synced if you ran this locally)
```bash
./hal/sync_from_kernel_tools.sh /path/to/sailfish-linux-6.18/tools/sailfish
```

### 2. Generate `vendor/google/sailfish` from your stock `vendor_a_stock.img`
```bash
./extract-files.sh ~/Desktop/vendor_a_stock.img
```

### 3. Push as separate LineageOS repositories (optional)
```bash
# Device tree repo (android_device_google_sailfish)
cd lineage/device/google/sailfish
git init && git add . && git commit -m "sailfish: initial mainline Linux 6.18 LineageOS device tree"

# Vendor tree repo (proprietary_vendor_google_sailfish)
cd ../../../vendor/google/sailfish
git init && git add . && git commit -m "sailfish: initial minimal firmware + TrustZone vendor blobs"
```

### 4. Local manifest for a LineageOS checkout (`.repo/local_manifests/sailfish.xml`)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <project name="SavoryBanana/sailfish-linux-6.18" path="kernel/google/sailfish" remote="github" revision="main" />
  <project name="SavoryBanana/android_device_google_sailfish" path="device/google/sailfish" remote="github" revision="main" />
  <project name="SavoryBanana/proprietary_vendor_google_sailfish" path="vendor/google/sailfish" remote="github" revision="main" />
</manifest>
```

### 5. Build LineageOS
```bash
source build/envsetup.sh
lunch lineage_sailfish-userdebug
mka bacon
```
