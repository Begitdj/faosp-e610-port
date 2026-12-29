include device/lge/msm7x27a-common/BoardConfigCommon.mk

LGE_PROJECT := l

# inherit from the proprietary version
-include vendor/lge/e610/BoardConfigVendor.mk
TARGET_BOOTLOADER_BOARD_NAME := e610

BOARD_KERNEL_CMDLINE := androidboot.hardware=m4 androidboot.selinux=permissive androidboot.emmc=true audit=0

# NFC is not wired up in this port; use the non-NFC defconfig for all
# unified m4 variants (E610/E612/E617).
TARGET_KERNEL_CONFIG := cyanogenmod_m4_nonfc_defconfig

TARGET_RECOVERY_FSTAB := device/lge/e610/rootdir/root/fstab.m4

BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := device/lge/e610/bluetooth

# Recovery
DEVICE_RESOLUTION := 320x480
RECOVERY_GRAPHICS_USE_LINELENGTH := true
TARGET_RECOVERY_PIXEL_FORMAT := "RGB_565"
BOARD_USES_MMCUTILS := true
BOARD_HAS_NO_MISC_PARTITION := true
BOARD_HAS_NO_SELECT_BUTTON := true

# /system - 600MB
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 629575516

# Unified m4 image: product props are set at runtime by libinit_m4
# (vendor_load_properties) instead of build.prop.
TARGET_UNIFIED_DEVICE := true
TARGET_INIT_VENDOR_LIB := libinit_m4

# OTA asserts for the unified m4 image variants
TARGET_OTA_ASSERT_DEVICE := E610,e610,E612,e612,E617,e617,m4
