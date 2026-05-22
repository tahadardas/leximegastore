# Troubleshooting — Lexi Mega Store

## Build Issues

### `Missing release signing config` / Build fails in release mode
- **Cause**: `android/key.properties` is missing or incomplete.
- **Fix**: Create `android/key.properties` following `android/key.properties.example`.
- If deploying via CI/CD, ensure `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` are set in GitHub Secrets.

### `AAPT2 error` / Resource linking failed
- **Cause**: Corrupted drawable or XML resource.
- **Fix**: Run `flutter clean && flutter pub get && flutter build apk --debug` and inspect the error output for the specific resource path.

### `java.lang.OutOfMemoryError: GC overhead limit exceeded`
- **Cause**: Insufficient heap for Gradle.
- **Fix**: Add `org.gradle.jvmargs=-Xmx4g` to `android/gradle.properties`.

### Dependency resolution conflicts
- **Cause**: Two packages require different versions of the same transitive dependency.
- **Fix**: Run `dart pub deps` to see the tree. Add an `overrides:` section in `pubspec.yaml` to pin the version.

## Network Issues

### Requests failing with timeout
- **Cause**: Server unreachable or slow; network guard may also block requests.
- **Fix**:
  1. Check `curl https://leximega.store/api/v1/health` from the device/emulator.
  2. Verify `BASE_URL` dart-define. The app prints the resolved URL in debug logs.
  3. Check `NetworkGuard` status — if the device reports no connectivity, all requests are queued.

### CORS errors (web only)
- **Fix**: Ensure the server sends `Access-Control-Allow-Origin: *` (or your web origin) and `Access-Control-Allow-Headers: Authorization, Content-Type` on the preflight OPTIONS response.

### SSL / Certificate errors
- **Cause**: Self-signed cert, expired cert, or intermediate CA missing.
- **Fix**: Only use a valid TLS certificate from a trusted CA. For development, you can temporarily set `validateStatus` or configure a custom `HttpClientAdapter`, but never ship this to production.

### `SocketException: Connection refused`
- **Cause**: Server not running or wrong URL.
- **Fix**: Verify the server is up (`curl -I https://your-server.com`). Check `lib/config/constants/endpoints.dart` for the correct URL.

## Auth Issues

### Login fails with 401
- **Cause**: Wrong credentials, or the user does not exist.
- **Fix**: Verify credentials via `curl`:
  ```bash
  curl -X POST https://leximega.store/api/v1/auth/login \
    -H "Content-Type: application/json" \
    -d '{"email":"test@example.com","password":"..."}'
  ```

### Token expired mid-session
- **Cause**: Access token TTL exceeded and refresh failed.
- **Fix** (expected behavior): The `AuthInterceptor` and `TokenManager` automatically attempt a refresh. If the refresh token is also expired, the user is redirected to login. Check that the refresh endpoint returns a valid new token pair.

### App stays on lock screen after correct PIN
- **Cause**: Daily unlock policy requires re-authentication after midnight.
- **Fix**: Enter the PIN again. This is expected behavior.

## Cache Issues

### Quick Offers show stale data
- **Cause**: TTL not expired but server has new offers; or FCM invalidation not triggered.
- **Fix**:
  1. Force-close and reopen the app.
  2. If the issue persists, check `CacheStore` logs (`source: cache` vs `source: server`).
  3. Ensure the server's version endpoint (`GET /quick-offers/version`) returns a different hash when offers change.

### Quick Offers not showing at all
- **Cause**: Network error, parse error, or all offers filtered as invalid.
- **Fix**:
  1. Check logs for `QuickOfferValidationException` — the model may reject dates/prices.
  2. Verify the server response matches the `QuickOfferModel` schema (see `docs/backend-contract-checklist.md`).
  3. Check that offers have `status: active` and `startsAt` ≤ now ≤ `endsAt`.

## Firebase Issues

### FCM not receiving push notifications
- **Fix**:
  1. Verify device registration in Firebase Console → Cloud Messaging → Test.
  2. Check that the server is sending to the correct FCM token (see `docs/backend-contract-checklist.md`).
  3. Ensure the app's FCM token is sent to the backend via `POST /auth/device-token`.
  4. Verify SHA-1 and SHA-256 fingerprints in Firebase Console (see `docs/android-release.md`).

### Firebase Analytics shows no data
- **Fix**:
  1. Ensure `google-services.json` is present in `android/app/`.
  2. Verify the package name matches the Firebase project.
  3. Check `firebase_options.dart` was regenerated after any Firebase project change (`flutterfire configure`).

## WordPress / Backend Issues

### Quick Offers version endpoint returns null or error
- **Fix** (server-side): Ensure `class-quick-offers.php` is loaded and the REST route `GET /quick-offers/version` is registered. The endpoint must return:
  ```json
  {"success": true, "data": {"version": "hash", "server_time": "2025-01-01T00:00:00Z", "count": 5}}
  ```

### `_embed` parameter not returning featured images
- **Fix**: The server must support `?_embed` on the `wp/v2/posts` or custom post type endpoint. If the response lacks `_embedded["wp:featuredmedia"]`, the image will be absent.

## Test Issues

### Tests fail with `FlutterError` about `MediaQuery` or `Material`
- **Cause**: Widget tests missing a `MaterialApp` or `MediaQuery` wrapper.
- **Fix**: Wrap the widget under test with `MaterialApp` or use `pumpWidget` with a proper testbed.

### Tests not found / `No tests ran`
- **Cause**: File name does not end in `_test.dart`, or the file only contains helper/import code.
- **Fix**: Helper files use `*_suite.dart` naming and are imported by `widget_test.dart`. Do not rename them to `*_test.dart`.

### `flutter analyze` shows `unused_import`
- **Fix**: Remove the unused import. The CI workflow will fail on warnings.

## Environment Issues

### App loads wrong environment
- **Cause**: `APP_ENV` dart-define not set.
- **Fix**: Pass `--dart-define=APP_ENV=production` (or `development`) in the build/flutter run command. The current environment is printed in debug logs.

## Miscellaneous

### App crashes on startup with `MissingPluginException`
- **Cause**: A plugin was added but not registered for the platform.
- **Fix**: Run `flutter clean && flutter pub get && cd android && ./gradlew clean` (or delete `android/.gradle`).

### Arabic text not displaying correctly
- **Cause**: Missing Arabic font or RTL layout issues.
- **Fix**: The app uses `google_fonts` which includes Arabic glyphs. Ensure `TextDirection.rtl` is applied at the `MaterialApp` level.
