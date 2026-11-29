# Inherit from common AOSP config
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# arm64 cihaz: 64-bit (32-bit 2nd arch ile) uygulama destegi
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)

# Inherit from our custom product configuration
$(call inherit-product, vendor/twrp/config/common.mk)

## Device identifier. This must come after all inclusions
PRODUCT_DEVICE := zerolte
PRODUCT_NAME := twrp_zerolte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := Galaxy S6 Edge
PRODUCT_MANUFACTURER := samsung
