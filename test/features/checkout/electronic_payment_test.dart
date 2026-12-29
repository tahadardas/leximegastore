import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/payment/data/electronic_payment.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryVault implements PendingPaymentVault {
  final Map<String, String> values = <String, String>{};
  bool failWrites = false;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('secure storage unavailable');
    values[key] = value;
  }
}

const _legacyKey = 'lexi.payment.electronic.pending';
const _legacyJson = '[{"order_id":"5","payment_id":3,"token":"secret-token"}]';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ElectronicPayment at(String state) =>
      ElectronicPayment.fromJson({'payment_id': 1, 'state': state});

  test('only server-confirmed states count as paid', () {
    for (final state in ['created', 'pending', 'unknown', 'failed', '']) {
      expect(at(state).isPaid, isFalse, reason: state);
      expect(at(state).hasBeenReceived, isFalse, reason: state);
    }
    expect(at('paid').isPaid, isTrue);
    expect(at('partially_refunded').isPaid, isTrue);
    expect(at('unknown').hasFailed, isFalse);
  });

  test('refunded payments are history, not ordinary current payments', () {
    // Money was received, but the payment no longer stands as paid.
    for (final state in ['refund_pending', 'refunded']) {
      expect(at(state).hasBeenReceived, isTrue, reason: state);
      expect(at(state).isPaid, isFalse, reason: state);
    }
    expect(at('refund_pending').isRefundPending, isTrue);
    expect(at('partially_refunded').isPartiallyRefunded, isTrue);
    expect(at('partially_refunded').hasBeenReceived, isTrue);
    expect(at('refunded').isFullyRefunded, isTrue);
    expect(at('paid').isFullyRefunded, isFalse);
  });

  test('a pending payment survives an app restart', () async {
    SharedPreferences.setMockInitialValues({});
    final vault = _MemoryVault();
    await PendingElectronicPaymentStore(vault: vault).save(
      const PendingElectronicPayment(orderId: '9', paymentId: 0, token: 't'),
    );

    final store = PendingElectronicPaymentStore(vault: vault);
    final found = await store.find('9');
    expect(found?.token, 't');

    await store.save(found!.copyWith(paymentId: 4));
    expect((await store.all()).single.paymentId, 4);

    await store.remove('9');
    expect(await store.all(), isEmpty);
  });

  test('the access token is kept in secure storage, not preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final vault = _MemoryVault();
    await PendingElectronicPaymentStore(vault: vault).save(
      const PendingElectronicPayment(orderId: '9', paymentId: 0, token: 'abc'),
    );

    expect(vault.values[_legacyKey], contains('abc'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(_legacyKey), isNull);
  });

  test('an open payment from the old storage is moved, not lost', () async {
    SharedPreferences.setMockInitialValues({_legacyKey: _legacyJson});
    final vault = _MemoryVault();
    final store = PendingElectronicPaymentStore(vault: vault);

    final found = await store.find('5');
    expect(found?.token, 'secret-token');
    expect(found?.paymentId, 3);

    // Secure copy written and verified, plain copy removed.
    expect(vault.values[_legacyKey], _legacyJson);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(_legacyKey), isNull);
    // And it still reads back from the secure copy alone.
    expect((await store.find('5'))?.token, 'secret-token');
  });

  test(
    'if secure storage fails, the old copy is kept and still works',
    () async {
      SharedPreferences.setMockInitialValues({_legacyKey: _legacyJson});
      final vault = _MemoryVault()..failWrites = true;
      final store = PendingElectronicPaymentStore(vault: vault);

      expect((await store.find('5'))?.token, 'secret-token');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(_legacyKey), _legacyJson);

      // A new payment saved while secure storage is down is not lost either.
      await store.save(
        const PendingElectronicPayment(orderId: '6', paymentId: 0, token: 'x'),
      );
      expect(
        (await store.all()).map((e) => e.orderId),
        containsAll(['5', '6']),
      );
    },
  );
}
