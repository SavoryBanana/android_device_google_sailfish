#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/google/sailfish

# Architecture (Snapdragon 821 / MSM8996 Pro — Kryo 64-bit + 32-bit)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := kryo

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := kryo

TARGET_BOARD_PLATFORM := msm8996
TARGET_BOOTLOADER_BOARD_NAME := sailfish
TARGET_NO_BOOTLOADER := true

# A/B Seamless Updates
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    system \
    vendor

# Kernel (Mainline Linux 6.18 — github.com/SavoryBanana/sailfish-linux-6.18)
TARGET_KERNEL_SOURCE := kernel/google/sailfish
TARGET_KERNEL_CONFIG := sailfish_defconfig
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
BOARD_KERNEL_IMAGE_NAME := Image-dtb
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x02400000
BOARD_KERNEL_TAGS_OFFSET := 0x02200000
BOARD_MKBOOTIMG_ARGS := --header_version 0
BOARD_KERNEL_CMDLINE := \
    console=ttyMSM0,115200,n8 \
    earlycon=msm_serial_dm,0x75b0000 \
    androidboot.hardware=sailfish \
    androidboot.bootdevice=624000.ufshc \
    androidboot.selinux=permissive \
    lpm_levels.sleep_disabled=1

# Partitions (exact Pixel 1 sailfish UFS partition sizes)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_VENDORIMAGE_PARTITION_SIZE := 314572800
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor

# Display & Graphics (Mainline DRM/KMS + Mesa 25.2.8 Freedreno + AIDL Composer3/Gralloc5)
TARGET_SCREEN_DENSITY := 420
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3
TARGET_USES_VULKAN := false

# Wi-Fi (Mainline ath10k QCA6174 + nl80211)
BOARD_WLAN_DEVICE := qcwcn
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true

# Bluetooth (Mainline hci_qca / HCI_CHANNEL_USER + AIDL IBluetoothHci)
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_QCOM := false

# VINTF (100% Mainline AIDL — zero legacy Android 10 HIDL vendor services)
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/configs/vintf/manifest.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := \
    hardware/google/pixel/vintf/device_framework_compatibility_matrix.xml

# SELinux
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
SELINUX_IGNORE_NEVERALLOWS := true

# Verified Boot (unlocked bootloader bringup)
BOARD_AVB_ENABLE := false

# Recovery / TWRP
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/configs/init/fstab.sailfish
TARGET_RECOVERY_PIXEL_FORMAT := RGBA_8888

# Inherit proprietary vendor makefiles
include vendor/google/sailfish/BoardConfigVendor.mk
