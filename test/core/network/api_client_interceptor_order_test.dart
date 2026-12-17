import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/api_client.dart';
import 'package:lexi_mega_store/core/network/network_guard.dart';
import 'package:lexi_mega_store/core/network/request_queue.dart';
import 'package:lexi_mega_store/core/network/retry_interceptor.dart';
import 'package:lexi_mega_store/core/network/retry_policy.dart';
import 'package:lexi_mega_store/core/network/token_manager.dart';
import 'package:lexi_mega_store/core/storage/secure_store.dart';

void main() {
  test('releases request queue slots before retrying failed requests', () {
    final client = ApiClient(
      secureStore: SecureStore(),
      tokenManager: TokenManager.instance,
      networkGuard: NetworkGuard.instance,
      requestQueue: RequestQueue(maxConcurrent: 1),
      retryPolicy: const RetryPolicy(maxAttempts: 1),
    );
    final interceptors = client.dio.interceptors;

    final queueIndex = interceptors.indexWhere(
      (interceptor) => interceptor is RequestQueueInterceptor,
    );
    final retryIndex = interceptors.indexWhere(
      (interceptor) => interceptor is RetryInterceptor,
    );

    expect(queueIndex, isNonNegative);
    expect(retryIndex, isNonNegative);
    expect(
      queueIndex,
      lessThan(retryIndex),
      reason:
          'Dio runs error interceptors in registration order. The queue must '
          'release its slot before RetryInterceptor starts another request.',
    );
  });
}
