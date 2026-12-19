import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/retry_policy.dart';
import 'package:lexi_mega_store/features/checkout/data/checkout_attempt_store.dart';
import 'package:lexi_mega_store/features/checkout/domain/checkout_next_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const cart = <String, dynamic>{'items': 'a'};
  const otherCart = <String, dynamic>{'items': 'b'};

  group('next action', () {
    test('missing or unknown actions are never a success', () {
      expect(CheckoutActionType.parse(null), isNull);
      expect(CheckoutActionType.parse(''), isNull);
      expect(CheckoutActionType.parse('sham_something'), isNull);
      expect(CheckoutActionType.parse('cod'), isNull);
    });

    test('electronic actions do not complete the purchase', () {
      expect(CheckoutActionType.parse('done')!.completesPurchase, isTrue);
      expect(
        CheckoutActionType.parse('upload_proof')!.completesPurchase,
        isTrue,
      );
      expect(
        CheckoutActionType.parse('open_payment_url')!.completesPurchase,
        isFalse,
      );
      expect(
        CheckoutActionType.parse('payment_pending')!.completesPurchase,
        isFalse,
      );
    });
  });

  group('checkout attempt', () {
    test('a retry after restart reuses the key', () async {
      final first = await CheckoutAttemptStore().begin(cart);
      await CheckoutAttemptStore().markSent();
      final retry = await CheckoutAttemptStore().begin(cart);

      expect(retry.key, first.key);
      expect(retry.session, first.session);
      expect(retry.replacesUnresolved, isFalse);
    });

    test('a changed cart after a lost reply warns once', () async {
      final store = CheckoutAttemptStore();
      final first = await store.begin(cart);
      await store.markSent();

      final warned = await store.begin(otherCart);
      expect(warned.replacesUnresolved, isTrue);
      await store.acknowledgeUnresolved();

      final next = await store.begin(otherCart);
      expect(next.replacesUnresolved, isFalse);
      expect(next.key, isNot(first.key));
    });

    test('cleared and expired attempts get a new key', () async {
      var now = DateTime(2026, 1, 1);
      final store = CheckoutAttemptStore(now: () => now);
      final first = await store.begin(cart);
      now = now.add(const Duration(hours: 25));
      final second = await store.begin(cart);
      await store.clear();
      final third = await store.begin(cart);

      expect({first.key, second.key, third.key}, hasLength(3));
    });
  });

  group('POST replay', () {
    RequestOptions post(String route, [Object? data]) => RequestOptions(
      path: '/index.php?rest_route=$route',
      baseUrl: 'https://leximega.store',
      method: 'POST',
      data: data,
    );

    test('financial requests need an idempotency key', () {
      const policy = RetryPolicy();
      expect(
        policy.canReplayMutation(post('/lexi/v1/checkout/create-order')),
        isFalse,
      );
      expect(
        policy.canReplayMutation(
          post('/lexi/v1/checkout/create-order', {'idempotency_key': 'k'}),
        ),
        isTrue,
      );
      expect(
        policy.canReplayMutation(post('/lexi/v1/payments/shamcash/proof')),
        isFalse,
      );
      expect(policy.canReplayMutation(post('/lexi/v1/support')), isTrue);
    });
  });
}
