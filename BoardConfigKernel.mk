#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

KERNEL_PREBUILT_PATH := device/xiaomi/taiko-kernel

# Stock GKI 6.12.30-android16-5. The generic ramdisk is empty on this device
# (there is no init_boot either), so the stock boot image is used as is.
TARGET_NO_KERNEL := true
BOARD_PREBUILT_BOOTIMAGE := $(KERNEL_PREBUILT_PATH)/images/boot.img
BOARD_PREBUILT_DTBOIMAGE := $(KERNEL_PREBUILT_PATH)/images/dtbo.img
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PREBUILT_PATH)/dtb

# UAPI headers only, nothing is compiled from here.
TARGET_KERNEL_SOURCE := $(KERNEL_PREBUILT_PATH)/kernel-headers
TARGET_KERNEL_VERSION := 6.12

# GKI modules carry the signature that MODULE_SIG_PROTECT checks (rfkill and
# libarc4 are in vendor_dlkm too). llvm-strip would throw it away.
BOARD_DO_NOT_STRIP_VENDOR_MODULES := true
BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true

# Set to false to skip the Xiaomi scheduler modules (metis and its dependents).
TAIKO_LOAD_METIS ?= true

# KernelSU-Next as a loadable module, see kernelsu/README.md. The device tree puts it
# into the vendor_boot PLATFORM ramdisk.
TAIKO_WITH_KERNELSU ?= true

# vendor_boot
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(KERNEL_PREBUILT_PATH)/vendor_ramdisk/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PREBUILT_PATH)/vendor_ramdisk/modules.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PREBUILT_PATH)/vendor_ramdisk/modules.load.recovery))

# Recovery has no vendor_dlkm, so give it the touchscreen drivers as well. They
# are not in modules.load, a normal boot still loads them from vendor_dlkm.
RECOVERY_TOUCH_MODULES := \
    xiaomi.ko \
    xiaomi_headset_touch_notifier.ko \
    nt36xxx_spi.ko \
    focaltech_tp.ko

BOARD_VENDOR_RAMDISK_KERNEL_MODULES += $(addprefix $(KERNEL_PREBUILT_PATH)/vendor_dlkm/,$(RECOVERY_TOUCH_MODULES))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD += $(RECOVERY_TOUCH_MODULES)

# vendor_dlkm
BOARD_VENDOR_KERNEL_MODULES := $(wildcard $(KERNEL_PREBUILT_PATH)/vendor_dlkm/*.ko)
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PREBUILT_PATH)/vendor_dlkm/modules.load))

# system_dlkm. Without an explicit list the build installs an empty modules.load,
# and zram/bluetooth would never be loaded.
BOARD_SYSTEM_KERNEL_MODULES := $(wildcard $(KERNEL_PREBUILT_PATH)/system_dlkm/*.ko)
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PREBUILT_PATH)/system_dlkm/modules.load))

# metis relies on hooks of scheduler.ko, which recovery does not have.
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := \
    $(filter-out metis.ko mi_schedule.ko,$(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD))

ifneq ($(TAIKO_LOAD_METIS),true)
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(KERNEL_PREBUILT_PATH)/vendor_dlkm/modules.blocklist
endif
