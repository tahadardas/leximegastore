import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/dio_client.dart';
import 'package:lexi_mega_store/features/cart/domain/entities/cart_item.dart';
import 'package:lexi_mega_store/features/cart/presentation/controllers/cart_controller.dart';
import 'package:lexi_mega_store/features/checkout/presentation/controllers/checkout_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers checkout the way the server does for removed products.
class _RejectingClient implements DioClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #post) throw UnimplementedError();
    final request = RequestOptions(path: '/checkout/create-order');
    return Future<Response<dynamic>>.error(
      DioException(
        requestOptions: request,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 422,
          data: <String, dynamic>{
            'success': false,
            'error': {
              'code': 'invalid_items',
              'message': 'أحد المنتجات غير متاح حالياً.',
              'details': {
                'unavailable_items': [
                  {'product_id': 2, 'variation_id': 0},
                  {'product_id': 3, 'variation_id': 31},
                ],
              },
            },
          },
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a removed product is named and can be taken out alone', () async {
    SharedPreferences.setMockInitialValues({
      'lexi_cart_items': CartItem.encodeList(const [
        CartItem(productId: 1, name: 'Kept', price: 10),
        CartItem(productId: 2, name: 'Deleted', price: 10),
        CartItem(productId: 3, variationId: 31, name: 'Old colour', price: 10),
        CartItem(productId: 3, variationId: 32, name: 'Kept colour', price: 10),
      ]),
    });
    final container = ProviderContainer(
      overrides: [dioClientProvider.overrideWithValue(_RejectingClient())],
    );
    addTearDown(container.dispose);
    await container.read(cartControllerProvider.future);

    var succeeded = false;
    await container
        .read(checkoutControllerProvider.notifier)
        .placeOrder(
          billing: const CheckoutBillingData(
            firstName: 'Test',
            lastName: 'Buyer',
            phone: '0999000111',
            address1: 'Main',
            cityName: 'Damascus',
          ),
          shippingCityId: 1,
          onCodSuccess: (_) => succeeded = true,
          onElectronicPayment: (_) => succeeded = true,
          onShamCash:
              ({
                required orderId,
                required total,
                required currency,
                required phone,
                required accountName,
                required qrValue,
                required barcodeValue,
                required instructionsAr,
                required uploadEndpoint,
              }) => succeeded = true,
        );

    final state = container.read(checkoutControllerProvider);
    expect(succeeded, isFalse);
    expect(state.unavailableItems.map((e) => e.name), [
      'Deleted',
      'Old colour',
    ]);
    expect(
      container.read(cartControllerProvider).requireValue.items,
      hasLength(4),
      reason: 'nothing is removed without the customer asking',
    );

    final cart = container.read(cartControllerProvider.notifier);
    await cart.removeItem(state.unavailableItems.first.cartKey);
    expect(
      container
          .read(cartControllerProvider)
          .requireValue
          .items
          .map((e) => e.name),
      ['Kept', 'Old colour', 'Kept colour'],
    );
  });
}
