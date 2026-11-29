# Copyright (C) 2017 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

ZEROLTE_PATH := $(call my-dir)

INSTALLED_DTIMAGE_TARGET := $(PRODUCT_OUT)/dt.img

ifneq ($(strip $(BOARD_KERNEL_PREBUILT_DT)),true)
# ---- dt.img built from the kernel source ----
ifeq ($(strip $(TARGET_CUSTOM_DTBTOOL)),)
DTBTOOL_NAME := dtbToolLineage
else
DTBTOOL_NAME := $(TARGET_CUSTOM_DTBTOOL)
endif

DTBTOOL := $(HOST_OUT_EXECUTABLES)/$(DTBTOOL_NAME)$(HOST_EXECUTABLE_SUFFIX)

# Most specific paths must come first in possible_dtb_dirs
possible_dtb_dirs = $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/dts/exynos/ $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/dts/ $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/

define build-dtimage-target
    $(call pretty,"Target dt image: $@")
    $(hide) for dir in $(possible_dtb_dirs); do \
        if [ -d "$$dir" ]; then \
            dtb_dir="$$dir"; \
            break; \
        fi; \
    done; \
    $(DTBTOOL) $(BOARD_DTBTOOL_ARGS) -o $@ -s $(BOARD_KERNEL_PAGESIZE) -p $(KERNEL_OUT)/scripts/dtc/ "$$dtb_dir";
    $(hide) chmod a+r $@
endef

$(INSTALLED_DTIMAGE_TARGET): $(DTBTOOL) $(INSTALLED_KERNEL_TARGET)
	$(build-dtimage-target)
	@echo "Made DT image: $@"
else
# ---- prebuilt dt.img ----
$(INSTALLED_DTIMAGE_TARGET): $(ZEROLTE_PATH)/prebuilt/dt.img
	$(hide) cp -f $< $@
endif

.PHONY: dtimage
dtimage: $(INSTALLED_DTIMAGE_TARGET)

# Appends dt.img to a freshly built image and fixes up the header
ZEROLTE_APPEND_DT := python3 $(ZEROLTE_PATH)/tools/append_dt.py

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS) $(INSTALLED_DTIMAGE_TARGET)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) $(ZEROLTE_APPEND_DT) $@ $(INSTALLED_DTIMAGE_TARGET) $(BOARD_KERNEL_PAGESIZE)
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))
	@echo "Made boot image: $@"

FLASH_IMAGE_TARGET ?= $(PRODUCT_OUT)/recovery.tar

# Android 12 ramdisk'i gzip ile sikistirir ve LZMA_RAMDISK_TARGETS'i yok sayar.
# Imaj bolume sigsin diye ramdisk legacy LZMA ile yeniden sikistirilir
# (kernel decompress tablosunda "lzma" var; "xz" yok, bu yuzden --format=lzma).
ZEROLTE_RAMDISK_LZMA := $(PRODUCT_OUT)/ramdisk-recovery.lzma

$(ZEROLTE_RAMDISK_LZMA): $(recovery_ramdisk)
	@echo "----- Recompressing recovery ramdisk with LZMA ------"
	$(hide) gzip -dc $< | xz --format=lzma -9e -c > $@

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(INSTALLED_DTIMAGE_TARGET) $(ZEROLTE_RAMDISK_LZMA)
	@echo "----- Making recovery image ------"
	$(hide) $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) --ramdisk $(ZEROLTE_RAMDISK_LZMA) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@ $(if $(RECOVERYIMAGE_ID_FILE),--id > $(RECOVERYIMAGE_ID_FILE))
	$(hide) $(ZEROLTE_APPEND_DT) $@ $(INSTALLED_DTIMAGE_TARGET) $(BOARD_KERNEL_PAGESIZE)
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE))
	@echo "Made recovery image: $@"
	$(hide) tar -C $(PRODUCT_OUT) -H ustar -c recovery.img > $(FLASH_IMAGE_TARGET)
	@echo "Made Odin flashable recovery tar: ${FLASH_IMAGE_TARGET}"
