#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/google/sailfish

# Enable Soong namespace declared in Android.bp
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Inherit proprietary firmware & TrustZone QSEECom libs (only 4 tiny .so files + firmware!)
$(call inherit-product, vendor/google/sailfish/sailfish-vendor.mk)

# Shipping API level / Treble
PRODUCT_SHIPPING_API_LEVEL := 29
PRODUCT_ENFORCE_VINTF_MANIFEST := true
PRODUCT_FULL_TREBLE_OVERRIDE := true

# A/B update engine
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    otapreopt_script \
    cppreopts.sh

# Mainline AIDL HALs (all 18 open-source C HALs + rmtfs + radio)
PRODUCT_PACKAGES += \
    android.hardware.audio.service-aidl.sailfish \
    android.hardware.biometrics.fingerprint-service.sailfish \
    android.hardware.bluetooth-service.sailfish \
    android.hardware.camera.provider-service.sailfish \
    android.hardware.gatekeeper-service.sailfish \
    android.hardware.gnss-service.sailfish \
    android.hardware.graphics.allocator-service.sailfish \
    android.hardware.graphics.composer3-service.sailfish \
    android.hardware.health-service.sailfish \
    android.hardware.light-service.sailfish \
    android.hardware.media.c2-service.sailfish \
    android.hardware.nfc-service.sailfish \
    android.hardware.power-service.sailfish \
    android.hardware.sensors-service.sailfish \
    android.hardware.usb-service.sailfish \
    android.hardware.vibrator-service.sailfish \
    android.hardware.wifi.hostapd-service.sailfish \
    mapper.sailfish \
    gralloc.default \
    libadreno_utils \
    sailfish_rmtfs \
    sailfish_radio_hal

# Mesa 25.2.8 Freedreno (64-bit + 32-bit EGL/GLES)
PRODUCT_PACKAGES += \
    libEGL_adreno \
    libGLESv1_CM_adreno \
    libGLESv2_adreno \
    libgallium_dri

# Source-built RRO Overlays (nav bar, Wi-Fi wlan0, display insets)
PRODUCT_PACKAGES += \
    SailfishFrameworkOverlay \
    SailfishWifiOverlay

# Standard AOSP Wi-Fi / Bluetooth / Audio / KeyMint software stack
PRODUCT_PACKAGES += \
    wpa_supplicant \
    wpa_supplicant.conf \
    android.hardware.wifi-service \
    android.hardware.security.keymint-service

# Vendor init scripts, fstab & ueventd
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/init/init.sailfish.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.sailfish.rc \
    $(LOCAL_PATH)/configs/init/init.sailfish.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.sailfish.usb.rc \
    $(LOCAL_PATH)/configs/init/fstab.sailfish:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.sailfish \
    $(LOCAL_PATH)/configs/init/ueventd.sailfish.rc:$(TARGET_COPY_OUT_VENDOR)/ueventd.rc

# Media codecs (Mainline Venus V4L2 c2.qcom decoders + AVC encoder)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video.xml

# Feature permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.camera.full.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.full.xml \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.fingerprint.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.barometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.barometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.vulkan.compute-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.compute-0.xml \
    frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level-0.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version-1_1.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    $(LOCAL_PATH)/configs/permissions/sailfish_bluetooth_features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/sailfish_bluetooth_features.xml \
    $(LOCAL_PATH)/configs/permissions/sailfish_telephony_features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/sailfish_telephony_features.xml \
    $(LOCAL_PATH)/configs/permissions/sailfish_nfc_features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/sailfish_nfc_features.xml \
    $(LOCAL_PATH)/configs/permissions/sailfish_unavailable_features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/sailfish_unavailable_features.xml

# Vendor properties (Mesa Freedreno, SurfaceFlinger blurs/VSYNC, Codec2 AIDL, BT profiles)
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=adreno \
    ro.hardware.vulkan=msm8996 \
    ro.hardware.gralloc=default \
    debug.hwui.renderer=skiavk \
    ro.sf.lcd_density=420 \
    ro.surface_flinger.supports_background_blur=1 \
    persist.sys.sf.disable_blurs=0 \
    ro.surface_flinger.has_wide_color_display=false \
    ro.surface_flinger.has_HDR_display=false \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    ro.sf.blurs_are_expensive=0 \
    debug.sf.use_phase_offsets_as_durations=1 \
    debug.sf.late.sf.duration=10500000 \
    debug.sf.late.app.duration=16600000 \
    debug.sf.early.sf.duration=13500000 \
    debug.sf.early.app.duration=16600000 \
    debug.sf.earlyGl.sf.duration=13500000 \
    debug.sf.earlyGl.app.duration=16600000 \
    debug.sf.enable_gl_backpressure=0 \
    debug.hwui.use_buffer_age=true \
    debug.hwui.use_partial_updates=true \
    media.c2.hal.selection=aidl \
    debug.stagefright.c2inputsurface=-1 \
    wifi.interface=wlan0 \
    ro.bluetooth.a2dp_offload.supported=false \
    persist.bluetooth.a2dp_offload.disabled=true \
    bluetooth.profile.a2dp.source.enabled=true \
    bluetooth.profile.avrcp.target.enabled=true \
    bluetooth.profile.hfp.ag.enabled=true \
    bluetooth.profile.hid.host.enabled=true \
    bluetooth.profile.hid.device.enabled=true \
    bluetooth.profile.pan.nap.enabled=true \
    bluetooth.profile.pan.panu.enabled=true \
    bluetooth.profile.opp.enabled=true \
    bluetooth.profile.pbap.server.enabled=true \
    bluetooth.profile.map.server.enabled=true \
    bluetooth.profile.gatt.enabled=true \
    bluetooth.profile.bas.client.enabled=true
