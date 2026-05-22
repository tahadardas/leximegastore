# Android Release Build Guide — Lexi Mega Store

## 1. Generate a Keystore

```bash
# Create a new keystore (one-time)
keytool -genkey -v -keystore ~/leximega-keystore.jks \
  -alias leximega \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storetype JKS
```

You will be prompted for:
- **Keystore password**: Choose a strong password, store it securely
- **Key password**: Can be same as keystore password
- **Distinguished name info**: Your name, org, city, etc.

**Important**: Save the keystore file and passwords. If lost, you cannot update the app on Google Play.

## 2. Create `android/key.properties`

Create `android/key.properties` (DO NOT commit this file):

```properties
storeFile=../leximega-keystore.jks
storePassword=your_store_password
keyAlias=leximega
keyPassword=your_key_password
```

Or use a relative path — the keystore can be outside the project directory.

## 3. Get SHA Fingerprints for Firebase

```bash
# SHA-1
keytool -list -v -keystore ~/leximega-keystore.jks \
  -alias leximega | grep "SHA1"

# SHA-256
keytool -list -v -keystore ~/leximega-keystore.jks \
  -alias leximega | grep "SHA256"
```

Add these to:
- [Firebase Console → Project Settings → Android app](https://console.firebase.google.com/)
- Google Cloud Console API key restrictions (see `docs/firebase-security.md`)

## 4. Build Release AAB

```bash
# Development / Staging
flutter build appbundle --release \
  --dart-define=APP_ENV=development \
  --dart-define=BASE_URL=https://dev.leximega.store

# Production
flutter build appbundle --release \
  --dart-define=APP_ENV=production
```

## 5. Verify App Links (Deep Links)

App links are configured for:
- `leximega.store`
- `www.leximega.store`

Paths: `/s/`, `/product/`, `/index.php/s/`, `/index.php/product/`

To verify:
```bash
# Check assetlinks.json is served from your domain
curl https://leximega.store/.well-known/assetlinks.json
```

Expected response — an array with one or more `statement` objects containing your SHA-256 fingerprint.

## 6. Upload to Google Play

1. Go to [Google Play Console](https://play.google.com/console/)
2. Create or open your app
3. Go to **Production** → **Create new release**
4. Upload the AAB from:
   `build/app/outputs/bundle/release/app-release.aab`
5. Fill in release notes (Arabic + English)
6. Submit for review

## 7. Common Issues

| Issue | Solution |
|-------|----------|
| `Missing release signing config` | Create `android/key.properties` (see step 2) |
| `usesCleartextTraffic` error | Already set to `false` in manifest |
| App not installing | Check `minSdk` / `targetSdk` in `build.gradle.kts` |
| Deep links not opening | Verify `assetlinks.json` and SHA-256 match |
| Firebase not working | Verify SHA-1/SHA-256 in Firebase Console |
