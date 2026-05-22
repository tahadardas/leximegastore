# Production Launch Checklist — Lexi Mega Store

## ✅ Pre-Launch Verification

### Code Quality
- [ ] `flutter analyze` passes with **0 issues**
- [ ] `dart format --set-exit-if-changed .` passes
- [ ] `flutter test` passes all tests
- [ ] All `// TODO` / `FIXME` reviewed

### Build
- [ ] `flutter build appbundle --release --dart-define=APP_ENV=production` succeeds
- [ ] `flutter build apk --release --dart-define=APP_ENV=production` succeeds (optional)
- [ ] Release signing configured correctly (`key.properties`)
- [ ] App version bumped (`pubspec.yaml`)

### Android Config
- [ ] `android:label="Lexi Mega Store"` in `AndroidManifest.xml`
- [ ] `usesCleartextTraffic="false"` (already set)
- [ ] `targetSdk` = 36 (latest stable)
- [ ] `compileSdk` = 36
- [ ] Permissions are minimal and justified
- [ ] Deep links verified (`assetlinks.json` on server)

### Firebase
- [ ] API keys restricted in Google Cloud Console
- [ ] SHA-1 and SHA-256 fingerprints added to Firebase Console
- [ ] App Check enabled (Play Integrity)
- [ ] Crashlytics working in release mode
- [ ] No service account files in git history
- [ ] FCM topic messaging works properly

### Backend
- [ ] All endpoints return correct format (see `docs/backend-contract-checklist.md`)
- [ ] Auth (login, register, refresh, logout, me)
- [ ] Products, categories, search
- [ ] Quick Offers CRUD + version
- [ ] Checkout flow (guest + registered)
- [ ] Order creation, tracking
- [ ] Payment proof upload
- [ ] Notifications (FCM token registration)
- [ ] Account deletion (or clear message if unavailable)
- [ ] Error responses use code + message format

### Security
- [ ] No secret keys in code
- [ ] FCM token not logged in production
- [ ] No PII sent to Sentry/Crashlytics
- [ ] `sendDefaultPii = false` (already set)
- [ ] `SENTRY_DSN` passed via `--dart-define`, not hardcoded
- [ ] Release signing keystore not in git
- [ ] `.env` / secrets not in git history

### UI/UX
- [ ] Arabic UI reviewed
- [ ] RTL layout correct
- [ ] Network error states show helpful messages
- [ ] Loading states present
- [ ] Empty states present
- [ ] Notification permission requested at appropriate time
- [ ] Location permission justified (delivery feature)

### Testing on Real Devices
- [ ] Login/register flow tested
- [ ] Product browsing + search tested
- [ ] Add to cart + checkout tested
- [ ] Quick Offers creation + display tested (admin + user devices)
- [ ] Quick Offer cache invalidation via FCM tested
- [ ] Quick Offer expiration tested
- [ ] FCM notification received and handled
- [ ] Deep links open correct pages
- [ ] Offline/retry behavior tested
- [ ] App killed → notification tap → correct navigation
- [ ] Account settings (logout, profile update)

### Legal & Play Store
- [ ] Privacy policy ready and linked
- [ ] Terms of service ready
- [ ] Play Store Data Safety form completed
- [ ] App screenshots (Arabic) prepared
- [ ] App description (Arabic + English) ready
- [ ] Content rating questionnaire completed

### CI/CD
- [ ] GitHub Actions workflow passing
- [ ] Build artifacts generated and tested
- [ ] Secrets configured in GitHub repository

## 🚀 Launch

1. Tag release: `git tag v1.0.0 && git push origin v1.0.0`
2. Build final AAB: `flutter build appbundle --release --dart-define=APP_ENV=production`
3. Upload to Google Play Console
4. Submit for review
5. Monitor Crashlytics after release
6. Monitor Sentry (if enabled)

## 🔁 Post-Launch

- [ ] Monitor API response times
- [ ] Set up uptime monitoring
- [ ] Collect user feedback
- [ ] Plan next iteration

---

> **Ready / Not Ready / Ready with Conditions**: _________________
