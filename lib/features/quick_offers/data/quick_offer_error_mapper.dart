import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import 'datasources/quick_offers_remote_datasource.dart';
import 'models/quick_offer_model.dart';

abstract class QuickOfferErrorMapper {
  /// Maps a caught error to a user-friendly Arabic message.
  static String toArabicMessage(Object error) {
    if (error is QuickOfferApiException) {
      return _mapApiCode(error.code, error.message);
    }

    if (error is QuickOfferValidationException) {
      return error.message;
    }

    if (error is UnauthorizedException) {
      return 'ليست لديك صلاحية لإضافة عرض سريع. يرجى تسجيل الدخول كمدير.';
    }
    if (error is NetworkException) {
      return 'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';
    }
    if (error is TimeoutException) {
      return 'انتهت مهلة الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';
    }
    if (error is ServerException) {
      return _mapServerError(
        error.statusCode,
        _extractCode(error.data),
        error.message,
      );
    }

    if (error is DioException) {
      return _mapDioException(error);
    }

    return 'تعذر حفظ العرض السريع. حاول مرة أخرى.';
  }

  /// Safely extracts a string code from [data] which may be dynamic.
  static String? _extractCode(dynamic data) {
    if (data == null) return null;
    if (data is String) return data;
    if (data is Map) {
      final code = data['code'];
      return code?.toString();
    }
    return data.toString();
  }

  /// Tries to extract error code+message from a DioException response body.
  /// Returns a [QuickOfferServerError] if the body contains a structured error,
  /// or null if the body is not a structured error response.
  static QuickOfferServerError? _extractFromBody(DioException error) {
    final body = error.response?.data;
    if (body is! Map<String, dynamic>) return null;
    final errorMap = body['error'];
    if (errorMap is! Map<String, dynamic>) return null;
    final code = errorMap['code']?.toString() ?? '';
    final message = errorMap['message']?.toString() ?? '';
    if (code.isEmpty) return null;
    return QuickOfferServerError(code, message);
  }

  static String _mapApiCode(String code, String message) {
    switch (code) {
      case 'product_not_found':
        return 'المنتج المحدد غير موجود في المتجر.';
      case 'invalid_price':
        return 'السعر المدخل غير صالح. تأكد من أن سعر العرض أقل من السعر الأصلي وأكبر من الصفر.';
      case 'invalid_dates':
        return 'التواريخ المدخلة غير صالحة. تأكد من أن تاريخ البدء قبل تاريخ الانتهاء.';
      case 'create_failed':
        return 'تعذر إنشاء العرض السريع بسبب خطأ في الخادم. حاول مرة أخرى.';
      case 'duplicate_offer':
      case 'conflict':
        return 'يوجد عرض متعارض أو مكرر لهذا المنتج.';
      case 'not_found':
        return 'العرض السريع غير موجود.';
      case 'cancelled':
        return 'لا يمكن تفعيل عرض ملغي.';
      case 'expired':
        return 'لا يمكن تفعيل عرض منتهي الصلاحية.';
      case 'no_changes':
        return 'لم يتم إجراء أي تغييرات على العرض.';
      case 'update_failed':
        return 'تعذر تحديث العرض السريع. حاول مرة أخرى.';
      case 'delete_failed':
        return 'تعذر حذف العرض السريع. حاول مرة أخرى.';
      case 'INVALID_RESPONSE':
        return 'استجابة غير متوقعة من الخادم. حاول مرة أخرى.';
      default:
        return message.isNotEmpty
            ? message
            : 'حدث خطأ في الخادم. حاول مرة أخرى.';
    }
  }

  static String _mapServerError(int? statusCode, String? code, String message) {
    switch (statusCode) {
      case 400:
      case 422:
        return message.isNotEmpty
            ? message
            : 'بيانات العرض غير صحيحة. تحقق من السعر والتاريخ والمنتج.';
      case 401:
      case 403:
        return 'ليست لديك صلاحية لإضافة عرض سريع. يرجى تسجيل الدخول كمدير.';
      case 404:
        return 'مسار العروض السريعة غير متاح على الخادم.';
      case 409:
        return 'يوجد عرض متعارض أو مكرر لهذا المنتج.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'حدث خطأ في الخادم أثناء حفظ العرض. يرجى مراجعة سجلات الخادم.';
      default:
        return message.isNotEmpty
            ? message
            : 'حدث خطأ في الخادم. حاول مرة أخرى.';
    }
  }

  static String _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';
    }

    if (error.type == DioExceptionType.badResponse && statusCode != null) {
      final extracted = _extractFromBody(error);
      if (extracted != null) {
        return _mapApiCode(extracted.code, extracted.message);
      }
    }

    if (statusCode != null) {
      return _mapServerError(statusCode, null, '');
    }

    return 'تعذر حفظ العرض السريع. حاول مرة أخرى.';
  }
}

/// Structured error from the server JSON response body.
class QuickOfferServerError {
  final String code;
  final String message;

  const QuickOfferServerError(this.code, this.message);
}
