import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/payment/data/electronic_payment.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only server-confirmed states count as paid', () {
    ElectronicPayment at(String state) =>
        ElectronicPayment.fromJson({'payment_id': 1, 'state': state});

    for (final state in ['created', 'pending', 'unknown', 'failed', '']) {
      expect(at(state).isPaid, isFalse, reason: state);
    }
    expect(at('paid').isPaid, isTrue);
    expect(at('partially_refunded').isPaid, isTrue);
    expect(at('unknown').hasFailed, isFalse);
  });

  test('a pending payment survives an app restart', () async {
    SharedPreferences.setMockInitialValues({});
    await PendingElectronicPaymentStore().save(
      const PendingElectronicPayment(orderId: '9', paymentId: 0, token: 't'),
    );

    final store = PendingElectronicPaymentStore();
    final found = await store.find('9');
    expect(found?.token, 't');

    await store.save(found!.copyWith(paymentId: 4));
    expect((await store.all()).single.paymentId, 4);

    await store.remove('9');
    expect(await store.all(), isEmpty);
  });
}
