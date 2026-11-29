## TWRP device tree for Galaxy S6 Edge (SM-G925x, zerolte)

Branch: twrp-12.1 (TWRP 3.7.x, AOSP 12.1 based minimal manifest)

```
git clone <this repo> device/samsung/zerolte
source build/envsetup.sh
lunch twrp_zerolte-eng
mka recoveryimage
```

Output: `out/target/product/zerolte/recovery.tar` (Odin / AP slot).
