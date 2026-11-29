/*
   Copyright (C) 2017 The Android Open Source Project

   Redistribution and use in source and binary forms, with or without
   modification, are permitted provided that the following conditions are
   met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of The Linux Foundation nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.

   THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
   WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
   MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
   ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
   BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
   CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
   SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
   BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
   WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
   IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <cstring>
#include <string>

#include <android-base/properties.h>

#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>

using android::base::GetProperty;

static void property_override(char const prop[], char const value[]) {
    prop_info *pi = (prop_info *) __system_property_find(prop);
    if (pi)
        __system_property_update(pi, value, strlen(value));
    else
        __system_property_add(prop, strlen(prop), value, strlen(value));
}

// Android 12 keeps one ro.product.*.device per partition
static void set_device_name(char const value[]) {
    property_override("ro.product.device", value);
    property_override("ro.product.system.device", value);
    property_override("ro.product.vendor.device", value);
    property_override("ro.product.odm.device", value);
}

static void load_zerolte_properties() {
    std::string bootloader = GetProperty("ro.bootloader", "");
    if (bootloader.empty())
        bootloader = GetProperty("ro.boot.bootloader", "");

    // Longer / more specific prefixes first
    static const struct { const char *prefix; const char *device; } variants[] = {
        { "G925F",  "zeroltexx"  },
        { "G925I",  "zeroltedv"  },
        { "G925K",  "zeroltektt" },
        { "G925L",  "zeroltelgt" },
        { "G925S",  "zerolteskt" },
        { "G925W8", "zeroltebmc" },
        { "G925T",  "zeroltetmo" },
        { "G9250",  "zeroltechn" },
        { "G9258",  "zeroltechn" },
        { "G9259",  "zeroltectc" },
        { "G925P",  "zeroltespr" },
        { "G925R4", "zerolteusc" },
        { "G925R6", "zeroltelra" },
        { "G925R7", "zerolteacg" },
        { "G925V",  "zeroltevzw" },
    };

    for (const auto &v : variants) {
        if (bootloader.find(v.prefix) == 0) {
            set_device_name(v.device);
            break;
        }
    }
}

// Android 10+ calls the vendor hook from the global namespace.
void vendor_load_properties() {
    load_zerolte_properties();
}

// Android 9 style (namespace android::init) - kept so the same library also
// links if the init in your tree still declares the hook there.
namespace android {
namespace init {
void vendor_load_properties() {
    ::vendor_load_properties();
}
}  // namespace init
}  // namespace android
