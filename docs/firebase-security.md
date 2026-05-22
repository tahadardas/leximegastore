# Firebase Security — Lexi Mega Store

> **Important**: Firebase client API keys and `google-services.json` are **not** secrets.
> They are public client-side config tokens. However, they **must** be restricted
> in Google Cloud Console to prevent abuse.

## Required Restrictions

### 1. Restrict Firebase API Keys

1. Open [Google Cloud Console → APIs & Services → Credentials](https://console.cloud.google.com/apis/credentials)
2. Find the API key used by Firebase (auto-created when you enable Firebase)
3. Under **Application restrictions** → select **Android apps**
4. Add:
   - **Package name**: `com.taha.leximega`
   - **SHA-1 fingerprint**: Your production keystore SHA-1
   - **SHA-256 fingerprint**: Your production keystore SHA-256
5. Under **API restrictions**, restrict to:
   - Firebase Cloud Messaging API
   - Firebase Installations API
   - Google Maps API (if used)

### 2. Enable App Check (Strongly Recommended)

- [Firebase App Check](https://firebase.google.com/docs/app-check)
- Uses Play Integrity on Android
- Blocks unauthorized clients from accessing your Firebase resources

### 3. Service Accounts (⚠️ NEVER COMMIT)

- Firebase service account JSON files (`*-firebase-adminsdk-*.json`)
- Google Cloud service accounts
- These are **admin credentials** — if compromised, an attacker can read/write all Firebase data

These are already in `.gitignore`:
```
*-firebase-adminsdk-*.json
*service-account*.json
```

### 4. If a Service Account Was Ever Committed

1. Assume it's compromised.
2. Go to [Google Cloud Console → IAM & Admin → Service Accounts](https://console.cloud.google.com/iam-admin/serviceaccounts)
3. Delete the exposed key.
4. Create a new key.
5. Rotate any secrets that depend on it (server-side).

### 5. Files Tracked vs Ignored

| File | Tracked? | Notes |
|------|----------|-------|
| `android/app/google-services.json` | ✅ Tracked | Required for build (client config) |
| `ios/Runner/GoogleService-Info.plist` | ✅ Tracked | Required for build (client config) |
| `lib/firebase_options.dart` | ✅ Tracked | Generated client config |
| `*-firebase-adminsdk-*.json` | ❌ Ignored | Admin credentials — never commit |
| `*service-account*.json` | ❌ Ignored | Admin credentials — never commit |

## Verification

```bash
# Ensure no service account files are tracked
git ls-files --cached | grep -E 'firebase-adminsdk|service-account'

# Should produce no output
```
