import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/notifications/apple_push_token_gate.dart';

void main() {
  test('returns immediately when APNs token is already available', () async {
    var reads = 0;
    var delays = 0;

    final ready = await waitForApplePushToken(
      readToken: () async {
        reads++;
        return 'apns-token';
      },
      delay: (_) async => delays++,
    );

    expect(ready, isTrue);
    expect(reads, 1);
    expect(delays, 0);
  });

  test('retries until APNs registration completes', () async {
    var reads = 0;

    final ready = await waitForApplePushToken(
      readToken: () async {
        reads++;
        return reads == 3 ? 'apns-token' : null;
      },
      delay: (_) async {},
    );

    expect(ready, isTrue);
    expect(reads, 3);
  });

  test('stops after the bounded APNs wait window', () async {
    var reads = 0;
    var delays = 0;

    final ready = await waitForApplePushToken(
      readToken: () async {
        reads++;
        return null;
      },
      delay: (_) async => delays++,
      maxAttempts: 4,
    );

    expect(ready, isFalse);
    expect(reads, 4);
    expect(delays, 3);
  });
}
