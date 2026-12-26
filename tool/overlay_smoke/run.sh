#!/usr/bin/env bash
# Build an isolated test activity around the actual release Kotlin classes and native layouts.
# Invoke after `flutter build apk --release`, with build-tools 36 and platform-tools on PATH.
set -euo pipefail
cd "$(dirname "$0")/../.."
root=$PWD
sourceRoot=$root/android/app/src/main/res
src=$root/tool/overlay_smoke
platform=$ANDROID_HOME/platforms/android-36/android.jar
classes=$(find "$root/build/app" -path '*/release*/com/mindful/android/services/tracking/OverlayBuilder.class' -print -quit)
if [[ -z "$classes" ]]; then echo 'Build the release Kotlin classes first.'; exit 1; fi
classes=${classes%/services/tracking/OverlayBuilder.class}
std=$(find "${GRADLE_USER_HOME:-$HOME/.gradle}/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-stdlib" -name 'kotlin-stdlib-2.4.20.jar' -print -quit)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"
mkdir -p res/{layout,values,values-fa,values-fa-rIR,drawable,drawable-nodpi,mipmap-hdpi} app/com/mindful/android/{services/tracking,utils,enums,models} assets/flutter_assets/assets/fonts
for d in values values-fa values-fa-rIR; do cp "$sourceRoot/$d/strings.xml" "res/$d"; done
cp "$sourceRoot"/values/{colors,dimens}.xml res/values/
cp "$sourceRoot"/drawable/{shape_*,progress_bar}.xml res/drawable/
cp "$sourceRoot"/mipmap-hdpi/ic_launcher.png res/mipmap-hdpi/
cp "$sourceRoot"/layout/overlay*.xml res/layout/
cp "$root"/assets/fonts/Vazirmatn-*.ttf assets/flutter_assets/assets/fonts/
# The release variant injects app_name via Gradle resValue.
printf '%s\n' '<resources><string name="app_name">MindfulFa</string></resources>' >res/values/variant.xml
aapt2 compile --dir res -o resources.zip
aapt2 link --manifest "$src/AndroidManifest.xml" --custom-package com.mindful.android --java gen -I "$platform" -A assets resources.zip -o test.apk
cp "$classes"/services/tracking/OverlayBuilder*.class app/com/mindful/android/services/tracking/
cp "$classes"/utils/{AppLanguage*,MindfulQuotes*,ChannelInvite*,DateTimeUtils*,ThreadUtils*,AppUtils*}.class app/com/mindful/android/utils/
cp "$classes"/enums/{RestrictionType*,ReminderType*}.class app/com/mindful/android/enums/
cp "$classes"/models/RestrictionState*.class app/com/mindful/android/models/
javac -encoding UTF-8 --release 17 -cp "$platform:$std:app" -d app gen/com/mindful/android/R.java "$src/OverlaySmoke.java"
jar cf harness.jar -C app .
d8 --min-api 24 --lib "$platform" harness.jar "$std" --output .
zip -q test.apk classes.dex
zipalign -f 4 test.apk aligned.apk
keytool -genkeypair -keystore temporary.p12 -storepass android -alias smoke -dname CN=EmulatorTest -keyalg RSA -validity 2 >/dev/null 2>&1
apksigner sign --ks temporary.p12 --ks-pass pass:android aligned.apk
if [[ -n "${SMOKE_OUT:-}" ]]; then cp aligned.apk "$SMOKE_OUT"; exit 0; fi
adb install --no-incremental aligned.apk
adb shell am start -W -n com.mindful.android.fa.qa/.OverlaySmoke
for i in {1..60}; do
  adb logcat -d -s OverlaySmoke:I >report
  if grep -qE 'ALL PASSED|FAILED' report; then break; fi
  sleep 1
done
cat report
grep -q 'ALL PASSED' report
