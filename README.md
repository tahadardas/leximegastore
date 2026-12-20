# Lexi Mega Store

Arabic e-commerce mobile app built with Flutter + WordPress/WooCommerce backend.

## Requirements

- **Flutter SDK**: 3.44.0 (stable channel)
- **Dart SDK**: 3.12.0 (the package constraint remains `^3.10.7`)
- **Java**: 17 (for Android builds)
- **Android Studio** or IntelliJ with Flutter plugin

## Quick Start

```bash
# Install dependencies
flutter pub get

# Run in development mode
flutter run --dart-define=APP_ENV=development

# Run pointing to a custom backend
flutter run --dart-define=BASE_URL=https://staging.leximega.store
```

## dart-define Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_ENV` | `production` | Environment: `development`, `production`, `release` |
| `BASE_URL` | (empty) | Explicit override — wins over `APP_ENV` |
| `DEV_BASE_URL` | `https://dev.leximega.store` | Development backend URL |
| `PROD_BASE_URL` | `https://leximega.store` | Production backend URL |
| `SENTRY_DSN` | (empty) | Sentry DSN — enables Sentry if set |
| `APP_VERSION` | version in `pubspec.yaml` | Override app version for Sentry |

## Tests

```bash
# Run all tests
flutter test

# With coverage
flutter test --coverage
```

Existing test files:
- `test/widget_test.dart` — Entry point running all test suites
- `test/helpers/extract_list_test.dart` — API response list extraction
- `test/helpers/extract_map_test.dart` — API response map extraction
- `test/helpers/extract_data_test.dart` — API response data unwrapping
- `test/helpers/sanitizer_test.dart` — Logger sanitizer (passwords, tokens, phones)
- `test/helpers/environment_test.dart` — URL selection logic
- `test/helpers/endpoint_test.dart` — Endpoint path construction
- `test/features/` — Feature-specific tests (products, categories, orders, cart, etc.)

## Production Build

```bash
# 1. Ensure release signing is configured
# See: docs/android-release.md

# 2. Build release AAB
flutter build appbundle --release \
  --dart-define=APP_ENV=production

# 3. Build release APK (optional)
flutter build apk --release \
  --dart-define=APP_ENV=production
```

The build will **fail** if `android/key.properties` is missing (no debug fallback).

## Firebase Setup

Firebase client config is **tracked** in git:
- `android/app/google-services.json`
- `lib/firebase_options.dart`

These are public client config files — **not** secrets.

### Required Firebase Restrictions

1. Restrict API keys in [Google Cloud Console](https://console.cloud.google.com/apis/credentials)
   - Android package name: `com.taha.leximega`
   - Production keystore SHA-1 and SHA-256
2. Enable **App Check** (Play Integrity) in Firebase Console
3. Never commit Firebase Admin SDK service accounts

See `docs/firebase-security.md` for details.

## Release Signing

```bash
# 1. Generate a keystore (one-time)
keytool -genkey -v -keystore ~/leximega-keystore.jks \
  -alias leximega -keyalg RSA -keysize 2048 -validity 10000

# 2. Create android/key.properties (DO NOT commit)
# See: android/key.properties.example

# 3. Build
flutter build appbundle --release
```

Detailed guide: `docs/android-release.md`

## CI/CD

GitHub Actions workflow (`.github/workflows/flutter_ci.yml`):
- On push/PR to `main`: analyze, format check, test
- On push to `main`: build release AAB

Required GitHub Secrets:
- `KEYSTORE_BASE64` — Base64-encoded keystore file
- `KEYSTORE_PASSWORD` — Keystore password
- `KEY_ALIAS` — Key alias
- `KEY_PASSWORD` — Key password
- `SENTRY_DSN` — Sentry DSN (optional)

## Project Structure

```
lib/
├── app/              # App bootstrap, router, keys
├── config/           # Environment, constants, endpoints
│   ├── env/          # AppEnvironment (base URL selection)
│   └── constants/    # Endpoints, shared constants
├── core/             # Cross-cutting concerns
│   ├── cache/        # Hive-backed cache store
│   ├── logging/      # AppLogger, sanitizer, Sentry/Crashlytics
│   ├── network/      # DioClient, ApiClient, token management
│   ├── notifications/# FCM push service
│   ├── session/      # App session state
│   ├── storage/      # Secure storage (flutter_secure_storage)
│   └── utils/        # Currency, text, URL helpers
├── design_system/    # Brand tokens, typography, spacing
├── features/         # Feature modules
│   ├── auth/         # Login, register, profile
│   ├── cart/         # Cart management, coupons
│   ├── checkout/     # Checkout flow
│   ├── home/         # Home sections, banners
│   ├── orders/       # Order history, details, invoices
│   ├── product/      # Product listing, details, reviews
│   ├── categories/   # Category browsing
│   ├── quick_offers/ # Server-driven flash deals
│   └── ...           # Other features
├── shared/           # Shared widgets, services
└── ui/               # Base UI components
```

## Security Notes

- FCM tokens are **never logged in production** (`kDebugMode` only)
- Logger sanitizer masks passwords, tokens, authorization headers, phone numbers
- `sendDefaultPii = false` in Sentry config
- Crashlytics is enabled only in release mode
- Network requests enforce HTTPS (`usesCleartextTraffic=false`)
- No secrets hardcoded in the app

## Environment Selection

The app selects its backend URL in this order:
1. If `BASE_URL` dart-define is set → use it
2. If `APP_ENV` is `production` or `release` → use `PROD_BASE_URL`
3. Otherwise → use `DEV_BASE_URL`

## Production Checklist

See `PRODUCTION_CHECKLIST.md` for the full pre-launch verification.
