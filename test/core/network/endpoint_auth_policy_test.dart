import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/endpoint_auth_policy.dart';

void main() {
  group('attachesTokenWhenAvailable', () {
    test('is true for checkout routes so orders link to the account', () {
      expect(
        EndpointAuthPolicy.attachesTokenWhenAvailable(
          '/wp-json/lexi/v1/checkout/create-order',
        ),
        isTrue,
      );
      expect(
        EndpointAuthPolicy.attachesTokenWhenAvailable(
          '/lexi/v1/checkout/guest',
        ),
        isTrue,
      );
    });

    test('is false for other public routes', () {
      expect(
        EndpointAuthPolicy.attachesTokenWhenAvailable('/lexi/v1/products'),
        isFalse,
      );
      expect(
        EndpointAuthPolicy.attachesTokenWhenAvailable('/lexi/v1/auth/login'),
        isFalse,
      );
    });
  });
}
