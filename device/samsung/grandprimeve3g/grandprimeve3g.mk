# Copyright (C) 2014 The CyanogenMod Project
# Copyright (C) 2026 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

LOCAL_PATH := device/samsung/grandprimeve3g

# Telephony base
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Android Go / Low-RAM defaults for 1 GB RAM phone (overrides scx35-common)
$(call inherit-product, $(SRC_TARGET_DIR)/product/go_defaults_common.mk)

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Inherit from merged proprietary vendor tree (grandprimeve3g + scx30g2-common)
$(call inherit-product-if-exists, vendor/samsung/grandprimeve3g/grandprimeve3g-vendor.mk)

# Inherit from SC8830 LineageOS 16.0 platform configuration
$(call inherit-product, device/samsung/scx35-common/common.mk)

# Re-assert low-RAM profile AFTER scx35-common (which sets ro.config.low_ram=false)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    ro.config.max_starting_bg=4 \
    ro.sys.fw.bg_apps_limit=12 \
    ro.statsd.enable=false

# Telephony / RIL (Dual SIM WCDMA Spreadtrum SC7730SE)
PRODUCT_PACKAGES += \
    SamsungServiceMode \
    librilutils \
    libril_shim \
    libphoneserver_shim \
    libatchannel \
    libsecril-client \
    libsecril-shim \
    modemd \
    modem_control

PRODUCT_PROPERTY_OVERRIDES += \
    ro.radio.modemtype=w \
    rild.libpath=/system/vendor/lib/libsecril-shim.so \
    ro.com.android.mobiledata=false

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.telephony.gsm.xml \
    $(LOCAL_PATH)/ril/init/at_distributor.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/at_distributor.rc \
    $(LOCAL_PATH)/ril/init/data.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/data.rc \
    $(LOCAL_PATH)/ril/init/dns.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/dns.rc \
    $(LOCAL_PATH)/ril/init/engpc.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/engpc.rc \
    $(LOCAL_PATH)/ril/init/grandprimeve3g-ril.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/grandprimeve3g-ril.rc \
    $(LOCAL_PATH)/ril/init/kill_phone.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/kill_phone.rc \
    $(LOCAL_PATH)/ril/init/modem_control.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/modem_control.rc \
    $(LOCAL_PATH)/ril/init/modemd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/modemd.rc \
    $(LOCAL_PATH)/ril/init/nvitemd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/nvitemd.rc \
    $(LOCAL_PATH)/ril/init/phoneserver.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/phoneserver.rc \
    $(LOCAL_PATH)/ril/init/refnotify.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/refnotify.rc \
    $(LOCAL_PATH)/ril/init/rild.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/rild.legacy.rc \
    $(LOCAL_PATH)/ril/init/smd_symlink.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/smd_symlink.rc

# Boot animation resolution
TARGET_SCREEN_HEIGHT := 960
TARGET_SCREEN_WIDTH := 540

# Keylayouts
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/sec_touchscreen.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sec_touchscreen.kl \
    $(LOCAL_PATH)/keylayout/samsung-keypad.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/samsung-keypad.kl \
    $(LOCAL_PATH)/keylayout/sci-keypad.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sci-keypad.kl

# Media
PRODUCT_PACKAGES += \
    media_profiles_V1_0.xml

PRODUCT_PROPERTY_OVERRIDES += \
    media.stagefright.legacyencoder=true \
    media.stagefright.less-secure=true

# Camera
PRODUCT_PACKAGES += \
    Snap \
    camera.sc8830

# Sensors (wrapper loads sensors.vendor.sc8830.so + libyasalgo.so)
PRODUCT_PACKAGES += \
    sensors.sc8830

# Hardware permissions (SM-G531H includes a compass sensor!)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.sensor.compass.xml

# WiFi (Broadcom BCM4343)
$(call inherit-product, hardware/broadcom/wlan/bcmdhd/config/config-bcm.mk)

# Root filesystem & SPRD offline charger
PRODUCT_PACKAGES += \
    fstab.sc8830 \
    sprd_charger

# Product identifiers
PRODUCT_NAME := full_grandprimeve3g
PRODUCT_DEVICE := grandprimeve3g
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_MODEL := SM-G531H
