import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/errors/app_exception.dart';
import 'package:lexi_mega_store/features/quick_offers/data/datasources/quick_offers_remote_datasource.dart';
import 'package:lexi_mega_store/features/quick_offers/data/quick_offer_error_mapper.dart';
import 'package:lexi_mega_store/features/quick_offers/data/models/quick_offer_model.dart';

void main() {
  group('QuickOfferErrorMapper', () {
    group('QuickOfferApiException', () {
      test('product_not_found returns Arabic product message', () {
        final error = QuickOfferApiException(
          'product_not_found',
          'Product not found.',
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('غير موجود'));
        expect(result, contains('المنتج'));
      });

      test('invalid_price returns Arabic price message', () {
        final error = QuickOfferApiException(
          'invalid_price',
          'Sale price must be lower.',
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('السعر'));
      });

      test('create_failed returns Arabic create message', () {
        final error = QuickOfferApiException(
          'create_failed',
          'Unable to create quick offer.',
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('تعذر'));
      });

      test('duplicate_offer returns Arabic conflict message', () {
        final error = QuickOfferApiException('conflict', 'Duplicate.');
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('متعارض'));
      });

      test('default falls back to server message', () {
        final error = QuickOfferApiException('UNKNOWN', 'Custom server msg');
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('Custom server msg'));
      });
    });

    group('QuickOfferValidationException', () {
      test('returns validation message directly', () {
        final error = QuickOfferValidationException(
          'salePrice',
          'سعر العرض يجب أن يكون أقل من السعر الأصلي.',
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('سعر العرض'));
      });
    });

    group('AppException types', () {
      test('UnauthorizedException returns permission message', () {
        final error = const UnauthorizedException();
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('صلاحية'));
      });

      test('NetworkException returns connection message', () {
        final error = const NetworkException();
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('الاتصال'));
      });

      test('TimeoutException returns timeout message', () {
        final error = const TimeoutException();
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('مهلة'));
      });

      test('ServerException 500 returns server error message', () {
        final error = const ServerException(
          message: 'Internal error',
          statusCode: 500,
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('سجلات الخادم'));
      });

      test('ServerException 401 returns permission message', () {
        final error = const ServerException(statusCode: 401, message: '');
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('صلاحية'));
      });

      test('ServerException with Map data does not crash', () {
        final error = ServerException(
          message: 'error',
          statusCode: 500,
          data: <String, dynamic>{'code': 'create_failed'},
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('سجلات الخادم'));
      });

      test('ServerException with String data still shows 500 message', () {
        final error = ServerException(
          message: 'error',
          statusCode: 500,
          data: 'create_failed',
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('سجلات الخادم'));

        final error2 = ServerException(
          message: 'error',
          statusCode: 403,
          data: 'jwt_auth_bad_config',
        );
        final result2 = QuickOfferErrorMapper.toArabicMessage(error2);
        expect(result2, contains('صلاحية'));
      });
    });

    group('DioException', () {
      test('connectionError returns network message', () {
        final error = DioException(
          type: DioExceptionType.connectionError,
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('الاتصال'));
      });

      test('badResponse 500 without body returns server message', () {
        final error = DioException(
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 500,
            requestOptions: RequestOptions(path: '/test'),
          ),
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('سجلات الخادم'));
      });

      test('badResponse 500 with error body uses server code', () {
        final error = DioException(
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 500,
            data: <String, dynamic>{
              'success': false,
              'error': <String, dynamic>{
                'code': 'create_failed',
                'message': 'Unable to create quick offer.',
              },
            },
            requestOptions: RequestOptions(path: '/test'),
          ),
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('تعذر إنشاء'));
      });

      test('badResponse 500 with server_error code returns Arabic', () {
        final error = DioException(
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 500,
            data: <String, dynamic>{
              'success': false,
              'error': <String, dynamic>{
                'code': 'server_error',
                'message': 'تعذر إنشاء العرض السريع.',
              },
            },
            requestOptions: RequestOptions(path: '/test'),
          ),
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('تعذر'));
      });

      test('badResponse 401 returns permission message', () {
        final error = DioException(
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 401,
            requestOptions: RequestOptions(path: '/test'),
          ),
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('صلاحية'));
      });

      test('badResponse 401 with error body uses server code', () {
        final error = DioException(
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 401,
            data: <String, dynamic>{
              'success': false,
              'error': <String, dynamic>{
                'code': 'invalid_price',
                'message': 'Sale price must be lower.',
              },
            },
            requestOptions: RequestOptions(path: '/test'),
          ),
          requestOptions: RequestOptions(path: '/test'),
        );
        final result = QuickOfferErrorMapper.toArabicMessage(error);
        expect(result, contains('السعر'));
      });
    });

    group('Generic error', () {
      test('unknown error returns fallback message', () {
        final result = QuickOfferErrorMapper.toArabicMessage(Exception('test'));
        expect(result, contains('حاول مرة أخرى'));
      });
    });
  });
}
