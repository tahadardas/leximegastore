# Lexi Mega Store

Flutter/Dart app for Lexi Mega Store.

## Requirements

- Flutter SDK with Dart compatible with `pubspec.yaml`
- Android Studio or the required platform toolchain for your target device
- Java 17 for Android builds

## Setup

```bash
flutter pub get
flutter run
```

## Firebase

The Android Firebase client configuration is tracked at:

```text
android/app/google-services.json
```

The FlutterFire client options are tracked at:

```text
lib/firebase_options.dart
```

Do not commit Firebase Admin SDK service-account files, private keys, `.env` files, keystores, or `key.properties`.

## Release Signing

For local release builds, copy `android/key.properties.example` to `android/key.properties` and point it to your local keystore. The real `key.properties` and keystore files are ignored by Git.
