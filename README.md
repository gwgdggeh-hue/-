# نور الإسلام — تطبيق أندرويد إسلامي شامل

تطبيق أندرويد أصلي (WebView + واجهة ويب مدمجة) يعمل **بدون إنترنت** بالكامل، بواجهة عربية كلاسيكية (أخضر داكن + ذهبي).

## المحتويات

| القسم | الوصف |
|---|---|
| المصحف | القرآن الكريم كامل (114 سورة / 6236 آية) بخط الأميري، بحث بالسور، تكبير الخط، حفظ العلامات، متابعة آخر قراءة |
| أوقات الصلاة | حساب فلكي محلي (بدون إنترنت) + اختيار المدينة أو GPS، 7 طرق حساب (مصرية / رابطة العالم الإسلامي / أم القرى …)، عدّاد تنازلي للصلاة القادمة |
| القبلة | اتجاه القبلة بالدرجات + المسافة إلى مكة المكرمة |
| الأذكار | أذكار الصباح والمساء والنوم والاستيقاظ وبعد الصلاة + عدّاد لكل ذكر |
| الأدعية | أدعية مصنّفة (رزق، همّ، شفاء، والدين، حماية، قرآنية) |
| السبحة | سبحة إلكترونية مع 7 صيغ ذكر وحفظ الإجمالي |
| الزكاة | حاسبة زكاة (2.5%) مع خصم المطالبات |
| التقويم | تقويم هجري (أم القرى) + المناسبات + الصيام المستحب |
| الإشعارات | تنبيهات الصلاة الخمس + تذكير أذكار الصباح والمساء (AlarmManager، تعمل بعد إعادة تشغيل الجهاز) |
| التبرع | صفحة شنطة رمضان + أرقام الكاش 01112244710 / 01131484772 مع نسخ وواتساب |
| التواصل | بيانات المطور: محمود كليب — 01112244710 (اتصال / واتساب) |
| لوحة التحكم | إحصائيات القراءة، التسبيح، الأيام المتتابعة، تقدّم ختم القرآن، الآيات المحفوظة |

## بيانات البناء

- Package: `com.nour.islam`
- Version: 1.0.0 (versionCode 1)
- minSdk 24 (أندرويد 7.0) — targetSdk 34
- الحجم: ~0.5 ميجابايت

## بناء APK من المصدر

المشروع لا يعتمد على Gradle — البناء مباشر عبر أدوات Android SDK:

```bash
# المتطلبات: JDK 17 + Android SDK (build-tools 35، platform android-35)
export SDK=/path/to/android-sdk
export BT=$SDK/build-tools/35.0.0
export AJAR=$SDK/platforms/android-35/android.jar

$BT/aapt2 compile --dir res -o build/res.zip
$BT/aapt2 link -o build/app-unsigned.apk -I $AJAR --manifest AndroidManifest.xml \
  -R build/res.zip --java build/gen -A assets \
  --min-sdk-version 24 --target-sdk-version 34 --version-code 1 --version-name 1.0.0

javac -source 8 -target 8 -bootclasspath $AJAR -d build/classes \
  $(find src build/gen -name "*.java")

$BT/d8 --lib $AJAR --min-api 24 --output build/dex $(find build/classes -name "*.class")

cp build/app-unsigned.apk build/app.apk
(cd build/dex && zip -q ../app.apk classes.dex)
$BT/zipalign -f 4 build/app.apk build/app-aligned.apk
$BT/apksigner sign --ks my.keystore --out NourAlIslam.apk build/app-aligned.apk
```

أو ببساطة: `bash build.sh` (يستخدم مفتاح التوقيع الموجود داخل المشروع).

> لتحديث التطبيق لاحقًا على هواتف المستخدمين يجب استخدام نفس ملف التوقيع `build/nour.keystore`
> (كلمة المرور: `nour2026`، alias: `nour`). احتفظ به في مكان آمن.

## بنية المشروع

```
AndroidManifest.xml
src/com/nour/islam/
  MainActivity.java          # WebView + جسر JavaScript (اتصال، واتساب، نسخ، إشعارات)
  AlarmScheduler.java        # جدولة إشعارات الصلاة
  NotificationReceiver.java  # عرض الإشعار
  BootReceiver.java          # إعادة الجدولة بعد إعادة التشغيل
res/                         # الأيقونة والثيم
assets/
  index.html                 # كل الشاشات
  css/style.css              # التصميم الكلاسيكي
  js/app.js                  # المنطق: المواقيت، الهجري، القرآن، الأذكار…
  data/quran.js              # نص المصحف كامل
  data/adhkar.js             # الأذكار والأدعية
  data/cities.js             # المدن والإحداثيات
  fonts/Amiri-Regular.ttf    # خط المصحف
```

## ملاحظات

- كل البيانات محفوظة على الجهاز فقط (localStorage) — لا يوجد سيرفر ولا تسجيل خارجي.
- أوقات الصلاة محسوبة فلكيًا على الجهاز، وتُضبط باختيار المدينة أو GPS.
- لتغيير أرقام التبرع أو بيانات المطور: ابحث في `assets/index.html` و`assets/js/app.js` عن الرقم ثم عدّله، ثم أعد البناء.
