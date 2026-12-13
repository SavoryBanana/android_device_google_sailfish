#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from generic 64-bit telephony product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit LineageOS common configuration
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit sailfish device configuration
$(call inherit-product, device/google/sailfish/device.mk)

# Device identifier
PRODUCT_NAME := lineage_sailfish
PRODUCT_DEVICE := sailfish
PRODUCT_MANUFACTURER := Google
PRODUCT_BRAND := google
PRODUCT_MODEL := Pixel

PRODUCT_GMS_CLIENTID_BASE := android-google
TARGET_VENDOR := google

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="sailfish-user 10 QP1A.191005.007.A3 5972272 release-keys" \
    BuildFingerprint=google/sailfish/sailfish:10/QP1A.191005.007.A3/5972272:user/release-keys \
    DeviceName=sailfish \
    DeviceProduct=sailfish
