# Building the Persian edition

Use Flutter 3.50.4 (Dart 3.14.4), JDK 17, Android SDK platform 36, build-tools 36.0.0, NDK 28.2.13676358 and Gradle 9.5.0. Install the SDK licenses. Set `ANDROID_HOME`, `JAVA_HOME` and include the Android build-tools, platform-tools and Flutter on `PATH`. The application ID is `com.mindfulfa.android`; the Kotlin namespace remains `com.mindful.android`.

```sh
flutter pub get
flutter gen-l10n
python3 tool/check_resources.py
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test --reporter expanded
```

Run `flutter run` on an emulator or Android device for development. For a universal release set `KEYSTORE_FILE` (absolute path), `KEY_ALIAS`, `STORE_PASSWORD` and `KEY_PASSWORD` privately in the build environment. Never commit, log or distribute these secrets. A different key cannot update an existing installation. The public source tree and distribution archives do not contain a signing identity.

```sh
flutter build apk --release --no-pub
apksigner sign --ks "$KEYSTORE_FILE" --ks-key-alias "$KEY_ALIAS" \
  --ks-pass env:STORE_PASSWORD --key-pass env:KEY_PASSWORD \
  --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false \
  --out MindfulFa-1.3.0-universal.apk build/app/outputs/flutter-apk/app-release.apk
python3 tool/check_apk.py MindfulFa-1.3.0-universal.apk
```

The APK checker requires `readelf` and Python 3. It checks the signature, package and label, native libraries, alignment and the Android startup constructors used by reflection. For widget previews use an existing output directory with `flutter test --dart-define=PREVIEW_DIR=/absolute/path`.

## Android overlay check

After the release build, start a fresh English-language Android emulator, then run `bash tool/overlay_smoke/run.sh`. The script uses JDK 17 and the Android build tools to package the release Kotlin classes (before shrinking), layout XML, strings and fonts in a separate disposable test app. No overlay or accessibility permission is needed to render this test activity. It checks all restriction reasons, app language switches, RTL, timing and invitation preferences. Its test data and signing identity have no connection to the production app. Use a fresh test emulator or remove only `com.mindful.android.fa.qa` before rerunning (the throwaway test key is different each time).
