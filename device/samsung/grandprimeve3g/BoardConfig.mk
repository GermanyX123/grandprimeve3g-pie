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

# Inherit from SC8830 LineageOS 16.0 platform configuration (gtel3g/scx35-common)
-include device/samsung/scx35-common/BoardConfigCommon.mk

# Inherit from proprietary vendor tree
-include vendor/samsung/grandprimeve3g/BoardConfigVendor.mk

# Telephony / RIL
BOARD_PROVIDES_LIBRIL := true
TARGET_SYSTEM_PROP += device/samsung/grandprimeve3g/system.prop

# Legacy proprietary service compatibility (Android 5.1.1 / SDK 22 blobs on Android 9)
TARGET_PROCESS_SDK_VERSION_OVERRIDE += \
    /system/vendor/bin/hw/android.hardware.camera.provider@2.4-service=22 \
    /system/vendor/bin/hw/android.hardware.media.omx@1.0-service=22

# Device-specific VINTF manifest (Dual SIM slot1 + slot2)
DEVICE_MANIFEST_FILE += device/samsung/grandprimeve3g/configs/manifest.xml

# Bootloader / SoC
TARGET_BOOTLOADER_BOARD_NAME := SC7730SE
SOC_SCX30G_V2 := true

# Partitions (SM-G531H / grandprimeve3g exact layout)
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1572864000
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5872025600
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_HAS_LARGE_FILESYSTEM := true

# Graphics (Mali-400MP2 r4p1 + SPRD HWC on Android 9)
USE_SPRD_DITHER := false
TARGET_USES_SPRD_HIDL_FB_ZERO_COPY := true
DEVICE_PRIMARYPLANE_USE_RGB565 := false
USE_OVERLAY_COMPOSER_GPU := true
TARGET_FORCE_SCREENSHOT_CPU_PATH := true
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3
TARGET_UPDATED_MALI := true

# Legacy SPRD gralloc camera buffer usage bit
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x04000000

# Shims (libGLES_mali.so needs libion_shim.so on Android 9)
TARGET_LD_SHIM_LIBS += \
    /system/vendor/lib/egl/libGLES_mali.so|libion_shim.so

# WiFi (Broadcom BCM4343 / bcmdhd)
BOARD_WLAN_DEVICE := bcmdhd
BOARD_WLAN_DEVICE_REV := bcm4343
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/dhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA := "/vendor/etc/wifi/bcmdhd_sta.bin"
WIFI_DRIVER_FW_PATH_AP := "/vendor/etc/wifi/bcmdhd_apsta.bin"
WIFI_DRIVER_NVRAM_PATH_PARAM := "/sys/module/dhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH := "/vendor/etc/wifi/nvram_net.txt"
WIFI_BAND := 802_11_ABG
BOARD_HAVE_SAMSUNG_WIFI := true
TARGET_NEEDS_NETD_DIRECT_CONNECT_RULE := true

# Sensors (loads /vendor/lib/hw/sensors.vendor.sc8830.so + libyasalgo.so)
TARGET_USES_SENSORS_WRAPPER := true

################################################################################
# Camera (HAL1.0 open-source SPRD scx30g2 camera HAL for SM-G531H sensors)
# NOTE: To switch to a stock 5.1.1 camera.sc8830.so blob wrapper instead,
#       set TARGET_CAMERA_OPEN_SOURCE := false and
#       TARGET_USES_SPRD_LEGACY_CAMERA_WRAPPER := true, and place the stock
#       blob at vendor/samsung/grandprimeve3g/proprietary/lib/hw/camera.vendor.sc8830.so.
################################################################################
TARGET_HAS_LEGACY_CAMERA_HAL1 := true
TARGET_CAMERA_OPEN_SOURCE := true
TARGET_BOARD_BACK_CAMERA_ROTATION := false
TARGET_BOARD_FRONT_CAMERA_ROTATION := false
TARGET_BOARD_CAMERA_ROTATION_CAPTURE := false
TARGET_BOARD_CAMERA_HAL_VERSION := 1.0
CAMERA_SENSOR_TYPE_BACK := "s5k4h5yc_mipi"
CAMERA_SENSOR_TYPE_FRONT := "s5k5e3yx_mipi"
CAMERA_SUPPORT_SIZE := 8M
FRONT_CAMERA_SUPPORT_SIZE := 5M
TARGET_BOARD_NO_FRONT_SENSOR := false
TARGET_BOARD_CAMERA_FLASH_CTRL := false
TARGET_BOARD_CAMERA_READOTP_TO_ISP := true
TARGET_BOARD_CAMERA_OTP_VERSION := 0
TARGET_BOARD_CAMERA_READOTP_METHOD := 1
TARGET_BOARD_CAMERA_FACE_DETECT := true
TARGET_BOARD_CAMERA_FD_LIB := omron
TARGET_BOARD_BACK_CAMERA_INTERFACE := mipi
TARGET_BOARD_FRONT_CAMERA_INTERFACE := mipi
TARGET_BOARD_CAMERA_CAPTURE_MODE := true
TARGET_BOARD_CAMERA_FORCE_ZSL_MODE := true
TARGET_BOARD_CAMERA_SPRD_PRIVATE_ZSL := false
TARGET_BOARD_CAMERA_NO_AUTOFOCUS_DEV := false
TARGET_BOARD_CAMERA_CAPTURE_DENOISE := false
TARGET_BOARD_CAMERA_Y_DENOISE := true
TARGET_BOARD_CAMERA_CAF := true
TARGET_BOARD_USE_ALC_AWB := true
TARGET_BOARD_CAMERA_PRE_ALLOC_CAPTURE_MEM := true
TARGET_BOARD_CAMERA_ISP_SOFTWARE_VERSION := 2
TARGET_BOARD_CAMERA_ANTI_FLICKER := true
TARGET_BOARD_MULTI_CAP_MEM := true
TARGET_BOARD_FRONT_CAMERA_MIPI := phyc
TARGET_BOARD_BACK_CAMERA_MIPI := phyab
TARGET_BOARD_FRONT_CAMERA_CCIR_PCLK := source0
TARGET_BOARD_BACK_CAMERA_CCIR_PCLK := source0
TARGET_BOARD_USE_THRID_LIB := true
TARGET_BOARD_USE_THIRD_AWB_LIB_A := true
TARGET_BOARD_USE_ALC_AE_AWB := false
TARGET_BOARD_USE_THIRD_AF_LIB_A := true
TARGET_BOARD_CAMERA_FACE_BEAUTY := true
TARGET_BOARD_CAMERA_HDR_CAPTURE := true
TARGET_USES_MEDIA_EXTENSIONS := true

# Kernel (SM-G531H Linux 3.10.105)
TARGET_KERNEL_CONFIG := cyanogen_grandprimeve3g_defconfig
TARGET_KERNEL_SOURCE := kernel/samsung/grandprimeve3g

# Screen Resolution (qHD 540x960)
TARGET_SCREEN_HEIGHT := 960
TARGET_SCREEN_WIDTH := 540

# Recovery fstab (sdio_emmc/by-name)
TARGET_RECOVERY_FSTAB := device/samsung/grandprimeve3g/rootdir/fstab.sc8830

# OTA Assert
TARGET_OTA_ASSERT_DEVICE := SM-G531H,SM-G531BT,grandprimeve3g,grandprimeve3gdtv,grandprimeve3gub,grandprimeve3gxx,grandprimeve3gdtvvj

# Dex-preopt tuned for low storage (8 GB eMMC) and 1 GB RAM
WITH_DEXPREOPT := true
WITH_DEXPREOPT_BOOT_IMG_AND_SYSTEM_SERVER_ONLY := true
PRODUCT_DEX_PREOPT_BOOT_FLAGS += --compiler-filter=quicken
PRODUCT_SYSTEM_SERVER_COMPILER_FILTER := quicken
