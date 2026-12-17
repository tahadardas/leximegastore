import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/retry_policy.dart';

void main() {
  const policy = RetryPolicy(maxAttempts: 2);

  DioException transportFailure(String method) {
    return DioException(
      requestOptions: RequestOptions(path: '/resource', method: method),
      type: DioExceptionType.connectionTimeout,
    );
  }

  DioException serverFailure(String method) {
    final request = RequestOptions(path: '/resource', method: method);
    return DioException(
      requestOptions: request,
      response: Response<void>(requestOptions: request, statusCode: 503),
      type: DioExceptionType.badResponse,
    );
  }

  test('retries transient failures for safe read requests', () {
    expect(
      policy.shouldRetry(
        error: transportFailure('GET'),
        request: transportFailure('GET').requestOptions,
        attempt: 0,
      ),
      isTrue,
    );
  });

  test('does not retry POST after an ambiguous transport failure', () {
    final error = transportFailure('POST');

    expect(
      policy.shouldRetry(
        error: error,
        request: error.requestOptions,
        attempt: 0,
      ),
      isFalse,
    );
  });

  test('does not retry POST after a server error', () {
    final error = serverFailure('POST');

    expect(
      policy.shouldRetry(
        error: error,
        request: error.requestOptions,
        attempt: 0,
      ),
      isFalse,
    );
  });
}
