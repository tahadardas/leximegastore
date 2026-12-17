import 'dart:async';

typedef ApplePushTokenReader = Future<String?> Function();
typedef ApplePushRetryDelay = Future<void> Function(Duration duration);

/// Waits briefly for APNs registration before asking Firebase for an FCM token.
///
/// Recent Firebase Messaging SDKs require the APNs token to be available first
/// on Apple platforms. Token refresh remains the long-term fallback if APNs
/// registration finishes after this bounded startup window.
Future<bool> waitForApplePushToken({
  required ApplePushTokenReader readToken,
  ApplePushRetryDelay delay = Future<void>.delayed,
  int maxAttempts = 6,
  Duration retryDelay = const Duration(milliseconds: 500),
}) async {
  if (maxAttempts <= 0) {
    return false;
  }

  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    final token = (await readToken() ?? '').trim();
    if (token.isNotEmpty) {
      return true;
    }

    if (attempt + 1 < maxAttempts) {
      await delay(retryDelay);
    }
  }

  return false;
}
