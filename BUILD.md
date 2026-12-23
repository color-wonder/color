# Build & Signing Guide

C.O.L.O.R. uses region flavors (`global`, `cn`) combined with Android channel flavors (`stable`, `early`, `dev`). Android defines six Gradle product flavors, and iOS defines two schemes (`global` and `cn`).

## Product Flavors

### Android

| Flavor | Application ID | Channel | Typical Usage |
| --- | --- | --- | --- |
| `globalDev` | `com.colorlab.color.dev` | Dev | Overseas local development (isolated data) |
| `cnDev` | `com.colorlab.color.cn.dev` | Dev | China local development (isolated data) |
| `globalEarly` | `com.colorlab.color.early` | Early | Overseas pre-release builds |
| `cnEarly` | `com.colorlab.color.cn.early` | Early | China pre-release builds |
| `global` | `com.colorlab.color` | Stable | Overseas release builds |
| `cn` | `com.colorlab.color.cn` | Stable | China release builds |

### iOS

| Scheme | Bundle ID | Typical Usage |
| --- | --- | --- |
| `global` | `com.colorlab.color` | Overseas builds |
| `cn` | `com.colorlab.color.cn` | China domestic builds |

## Prerequisites

- Flutter SDK `>=3.6.0 <4.0.0` (verified with **3.41.9 / Dart 3.11.5**)
- JDK **17** (required for Android builds)
- Android Studio with Android SDK platforms 34/35/36, build-tools 35/36, CMake 3.22.1, NDK `28.2.13676358`
- Xcode 15+ (for iOS builds)

Key Android build baselines:
- `minSdk`: `26`
- Gradle: `8.14` / AGP: `8.11.1`
- `ndkVersion`: `28.2.13676358`

```bash
git clone https://github.com/color-wonder/color.git
cd color
flutter pub get
# For iOS only:
cd ios && pod install && cd ..
```

## Run Locally

```bash
# Android (recommended isolated dev flavors)
flutter run --flavor cnDev
flutter run --flavor globalDev

# Android early / stable channels
flutter run --flavor cnEarly
flutter run --flavor globalEarly
flutter run --flavor cn
flutter run --flavor global

# iOS
flutter run --flavor global
flutter run --flavor cn
```

## Build Artifacts

### Android APKs & App Bundles

```bash
# Debug APKs
flutter build apk --debug --flavor cnDev
flutter build apk --debug --flavor globalDev

# Release APKs
flutter build apk --release --flavor cn
flutter build apk --release --flavor global
flutter build apk --release --flavor cnEarly
flutter build apk --release --flavor globalEarly

# Release App Bundles (Google Play)
flutter build appbundle --release --flavor global
flutter build appbundle --release --flavor cn
```

### iOS

```bash
flutter build ipa --release --flavor global
flutter build ipa --release --flavor cn
```

## Signing Configuration

### Android

Release builds read signing credentials from ignored properties files under `android/`. Dev flavors rely on debug signing automatically.

| Flavor(s) | Properties File | Signing Config |
| --- | --- | --- |
| `global` | `android/key-global.properties` | `globalRelease` |
| `cn` | `android/key-cn.properties` | `cnRelease` |
| `globalEarly`, `cnEarly` | `android/key-early.properties` | `earlyRelease` |
| `globalDev`, `cnDev` | Debug signing | — |

Template for each `key-*.properties` file:

```properties
storeFile=<path-to-keystore.jks>
storePassword=<store-password>
keyAlias=<key-alias>
keyPassword=<key-password>
```

Generate a release keystore:

```bash
keytool -genkeypair -v \
  -keystore android/app/<release-key>.jks \
  -alias <key-alias> \
  -keyalg RSA -keysize 2048 \
  -validity 10000
```

Inspect certificate fingerprints:

```bash
keytool -list -v -keystore android/app/<release-key>.jks
```

> **Security notice:** Never commit `*.jks`, `*.keystore`, or `key-*.properties` files to version control.

### iOS

Configure signing through your Apple Developer account in Xcode, matching the bundle IDs (`com.colorlab.color`, `com.colorlab.color.cn`) and corresponding provisioning profiles.

## Flavor Checks in Dart

Use `AppFlavor` to guard region- or channel-specific behavior:

```dart
import 'package:color/config/app_flavor.dart';

if (AppFlavor.isCN) {
  // China-specific behavior
}

if (AppFlavor.isDev) {
  // Dev-channel behavior
}
```
