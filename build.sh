#!/bin/bash
set -e
SDK=/usr/lib/android-sdk
BT=$SDK/build-tools/35.0.0
AJAR=$SDK/platforms/android-35/android.jar
cd "$(dirname "$0")"

rm -rf build/tmp build/gen build/classes build/dex
mkdir -p build/gen build/classes build/dex

$BT/aapt2 compile --dir res -o build/tmp-res.zip
$BT/aapt2 link -o build/app-unsigned.apk -I $AJAR --manifest AndroidManifest.xml \
  -R build/tmp-res.zip --java build/gen -A assets \
  --min-sdk-version 24 --target-sdk-version 34 --version-code 1 --version-name 1.0.0 --auto-add-overlay

javac -nowarn -source 8 -target 8 -bootclasspath $AJAR -d build/classes $(find src build/gen -name "*.java")
$BT/d8 --lib $AJAR --min-api 24 --output build/dex $(find build/classes -name "*.class")

cp build/app-unsigned.apk build/app.apk
(cd build/dex && zip -q ../app.apk classes.dex)
$BT/zipalign -f 4 build/app.apk build/app-aligned.apk
$BT/apksigner sign --ks build/nour.keystore --ks-pass pass:nour2026 --key-pass pass:nour2026 \
  --out build/nour-islam-1.0.0.apk build/app-aligned.apk
$BT/apksigner verify build/nour-islam-1.0.0.apk && echo "APK_OK $(du -h build/nour-islam-1.0.0.apk | cut -f1)"
