# مشروع Android 9 Pie (LineageOS 16.0 Go) لهاتف Samsung Galaxy Grand Prime VE (SM-G531H / `grandprimeve3g`)

> **تحذير مهم:** هذا المشروع مخصّص حصرياً لهاتف **`SM-G531H` (`grandprimeve3g`)** ذي معالج **Spreadtrum SC7730SE / SC8830**، وليس لهاتف `SM-G530H` (معالج Qualcomm Snapdragon 410). لا تفلّش هذا النظام على `SM-G530H`.

---

## مواصفات الجهاز المستهدف
| العنصر | القيمة |
| --- | --- |
| الموديل | Samsung Galaxy Grand Prime VE (`SM-G531H` / `SM-G531BT`) |
| الاسم الكودي | `grandprimeve3g` |
| المعالج | Spreadtrum SC7730SE / SC8830 (Quad-core Cortex-A7 1.3 GHz) |
| معالج الرسوميات | Mali-400MP2 (r4p1) |
| الذاكرة العشوائية | 1 GB RAM (لذلك تم تفعيل إعدادات **Android Go / `low_ram`**) |
| الشاشة | 540×960 (qHD)، كثافة 240 dpi |
| الكاميرا | خلفية 8MP (`s5k4h5yc_mipi`) + أمامية 5MP (`s5k5e3yx_mipi`) |
| الشبكة | شريحتان Dual SIM (WCDMA) |
| النواة | Linux `3.10.105` |
| نظام الأساس | **LineageOS 16.0 (Android 9 Pie)** مبني على منصة `gtel3g` SC8830 |

---

## هيكل المشروع
```text
grandprimeve3g-pie/
├── README.md                              # هذا الدليل
├── local_manifests/
│   └── grandprimeve3g.xml                 # مانيفست LineageOS 16.0 (يصحح أخطاء gtel3g.xml)
├── device/samsung/grandprimeve3g/         # شجرة الجهاز المُعدّلة لـ LineageOS 16.0 Go
│   ├── Android.mk / AndroidProducts.mk
│   ├── BoardConfig.mk                     # إعدادات الهاردوير، الأقسام، الكاميرا، Mali، الواي فاي
│   ├── grandprimeve3g.mk                  # الحزم، Android Go، البوصلة، RIL، الميديا
│   ├── lineage_grandprimeve3g.mk          # تعريف منتج lineage_grandprimeve3g
│   ├── system.prop                        # Dual SIM، 540x960، zRAM 512M، 1GB Dalvik heap
│   ├── configs/manifest.xml               # VINTF IRadio/ISap/IOemHook (slot1 + slot2)
│   ├── rootdir/fstab.sc8830               # مسارات أقسام SM-G531H (sdio_emmc/by-name)
│   ├── ril/init/                          # خدمات مودم Spreadtrum + grandprimeve3g-ril.rc
│   ├── media/                             # media_profiles_V1_0.xml
│   ├── keylayout/                         # أزرار الشاشة واللوحة
│   ├── overlay/                           # البطارية 2600mAh، الذاكرة، الكاميرا
│   ├── patches/                           # رقع frameworks/base (الصوت + Wallpaper Go) و MediaProvider
│   ├── blob-patches/                      # باتش Mali-400MP2 المُتحقَّق منه وباتشات الكاميرا/GPS
│   ├── extract-files.sh / setup-makefiles.sh / apply-patches.sh / vendorsetup.sh
│   └── tools/debug/collect_g531h_logs.sh  # أداة جمع اللوجات للتصحيح على الجهاز
├── vendor/samsung/grandprimeve3g/         # شجرة الـ Vendor المدمجة (45 ملف جاهز + Mali مُرقَّع!)
│   ├── BoardConfigVendor.mk
│   ├── grandprimeve3g-vendor.mk
│   ├── grandprimeve3g-vendor-blobs.mk
│   └── proprietary/
├── kernel/
│   ├── patches/0001-selinux-disable-always-enforce.patch
│   └── kernel-diff-notes.txt              # مقارنة defconfig بين SM-G531H و gtel3g-16.0
└── scripts/
    ├── setup-build-env.sh                 # تثبيت حزم البناء على Ubuntu/Debian + repo + ccache
    ├── sync-and-build.sh                  # سحب LineageOS 16.0 + دمج المشروع + البناء
    ├── build-kernel.sh                    # ترجمة النواة منفردة
    └── check-project.sh                   # فحص سلامة XML والسكربتات والملفات والباتشات
```

---

## أهم التعديلات المُنفَّذة بالفعل لهاتف SM-G531H
1. **دمج شجرتَي الـ Vendor (`grandprimeve3g` + `scx30g2-common`)** داخل `vendor/samsung/grandprimeve3g/` (45/45 ملف متحقق منه).
2. **ترقيع مكتبة الرسوميات `libGLES_mali.so` جراحياً** لـ Android 9 Pie عند العنوان `0xe27c`:
   - استبدال `ldr r2, [lr, #184]` بـ `mov r2, #3` لإجبار `numBuffers = 3` ومنع انهيار SurfaceFlinger / PLBU heap.
   - قبل الترقيع: `SHA1 = 75c6ec4cd11f60c4e2f1fab71b3eae2fa6563c02`
   - بعد الترقيع: `SHA1 = 07157e175bb8625d0d0081c03a41454876067587`
   - تم التحقق من وجود مسار `/vendor/lib/libboost.so` مسبقاً.
3. **دعم المستشعرات والبوصلة**: إعادة تسمية `sensors.sc8830.so` إلى `sensors.vendor.sc8830.so` لتعمل مع `sensorswrapper.cpp` في `hardware/sprd` مع تضمين `libyasalgo.so` وصلاحية `android.hardware.sensor.compass.xml`.
4. **مسارات الأقسام الصحيحة**: استخدام `/dev/block/platform/sdio_emmc/by-name/...` في `fstab.sc8830` و`system.prop` (وليس `sprd-sdhci.3` الخاص بـ SM-T561).
5. **دعم الشريحتين (Dual SIM)**: ضبط `ro.msms.phone_count=2` و`ro.modem.w.count=2` مع VINTF `slot1` + `slot2`.
6. **تهيئة Android Go لـ 1GB RAM**: تفعيل `go_defaults_common.mk`، `ro.config.low_ram=true`، zRAM `512M` بضغط `lz4`، وتحسين `ImageWallpaper` لـ `RGB_565` (لتوفير الرام)، وإلغاء multi-user UI.
7. **إصلاح `local_manifests/grandprimeve3g.xml`**: تصحيح خطأ `reivision` وخطأ اسم مستودع النواة الموجودة في مانيفست `gtel3g.xml` الأصلي.
8. **رقعة النواة**: إزالة إجبار `-DCONFIG_ALWAYS_ENFORCE=true` من `security/selinux/Makefile` لتسهيل الإقلاع الأولي وتصحيح أخطاء SELinux. (ملاحظة: نواة `3.10.105` تدعم `POLICYDB_VERSION_XPERMS_IOCTL = 30` بالفعل!).

---

## متطلبات البناء النهائي للروم الكامل
- نظام **Linux x86_64** (يفضل Ubuntu 20.04 أو 22.04)
- مساحة قرص فارغة: **200 GB** على الأقل (للكود + `out/` + `ccache`)
- ذاكرة RAM: **16 GB** على الأقل (مع Swap 8–16 GB)

## خطوات البناء
### 1) التحقق من المشروع
```bash
./scripts/check-project.sh
```

### 2) تجهيز بيئة البناء (مرة واحدة)
```bash
./scripts/setup-build-env.sh
```

### 3) سحب LineageOS 16.0 وبناء الروم
```bash
./scripts/sync-and-build.sh ~/lineage-16.0 userdebug
```
سيتم توليد ملف الـ ZIP القابل للتفليش في:
```text
~/lineage-16.0/out/target/product/grandprimeve3g/lineage-16.0-*-UNOFFICIAL-grandprimeve3g.zip
```

### (اختياري) ترجمة النواة منفردة
```bash
./scripts/build-kernel.sh kernel/samsung/grandprimeve3g \
  ~/lineage-16.0/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8/bin/arm-eabi-
```

---

## التفليش والاختبار (عبر TWRP)
1. خُذ **نسخة احتياطية كاملة (Nandroid Backup)** في TWRP قبل أي شيء (خصوصاً `efs` و`boot` و`system`).
2. اعمل Wipe لكل من: `System`، `Data`، `Cache`، `Dalvik/ART Cache`.
3. فلّش ملف الروم `.zip` (يمكنك لاحقاً تجربة **OpenGApps/BiTGApps Go ARM 9.0** بحجم pico بعد التأكد من إقلاع الروم وحده).
4. أول إقلاع قد يستغرق 5–10 دقائق.

### جمع اللوجات عند حدوث أي مشكلة
```bash
adb root
adb push device/samsung/grandprimeve3g/tools/debug/collect_g531h_logs.sh /data/local/tmp/
adb shell chmod 0755 /data/local/tmp/collect_g531h_logs.sh
adb shell /system/bin/sh /data/local/tmp/collect_g531h_logs.sh
# لإيقاف الجمع وسحب الملفات:
adb shell touch /cache/g531h-logs/current/STOP
adb pull /cache/g531h-logs .
```

---

## ملاحظات ومتابعة Bring-up المتوقعة على أول تجربة فعلية
- هذا المشروع **جاهز للبناء والتجربة الأولى (Initial Bring-up)**، ولم يتم بعد اختباره على هاتف SM-G531H فعلي أو بناء ملف الـ ZIP الكامل (لأن البناء الكامل يحتاج 200 GB قرص).
- عند أول تشغيل قد تحتاج لضبط بعض النقاط من اللوجات:
  - **الكاميرا**: مُفعَّلة حالياً عبر `TARGET_CAMERA_OPEN_SOURCE := true` (حساسات `s5k4h5yc_mipi` / `s5k5e3yx_mipi`). إذا لم تترجم أو لم تعمل في `hardware/sprd:lineage-16.0`، استخرج `camera.sc8830.so` من الروم الرسمي 5.1.1 واتبع التعليق داخل `BoardConfig.mk` للتحويل إلى `TARGET_USES_SPRD_LEGACY_CAMERA_WRAPPER := true`.
  - **الصوت (`audio_hw.xml`)**: يتم توريث ملفات الصوت من `scx35-common`؛ لو ظهر `audioserver` crash أو ضعف/انعدام صوت، استبدل ملفات `configs/audio/` بنسخة SM-G531H بصيغة SC8830 الجديدة.
  - **الواي فاي (`bcmdhd`)**: لو اتصل ثم فصل فوراً مع بعض الراوترات، تأكد من وجود `pmf=0` في إعدادات `wpa_supplicant`.
  - **SELinux**: ابدأ دائماً بوضع `Permissive` أثناء `userdebug`، ثم اجمع الـ `avc: denied` وحوّلها لقواعد في `sepolicy/` قبل الإقفال إلى `Enforcing`.
