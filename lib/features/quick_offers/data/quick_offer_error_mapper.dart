import '../../../l10n/l10n_global.dart';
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
      return appL10n.youDoNotHavePermissionTo2;
    }
    if (error is NetworkException) {
      return appL10n.couldNotReachTheServerCheck;
    }
    if (error is TimeoutException) {
      return appL10n.theServerConnectionTimedOutCheck;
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

    return appL10n.couldNotSaveTheQuickOffer;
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
        return appL10n.theSelectedProductDoesNotExist;
      case 'invalid_price':
        return appL10n.invalidPriceTheOfferPriceMust;
      case 'invalid_dates':
        return appL10n.invalidDatesTheStartDateMust;
      case 'create_failed':
        return appL10n.couldNotCreateTheQuickOffer;
      case 'duplicate_offer':
      case 'conflict':
        return appL10n.thereIsAConflictingOrDuplicate;
      case 'not_found':
        return appL10n.quickOfferNotFound;
      case 'cancelled':
        return appL10n.aCancelledOfferCannotBeActivated;
      case 'expired':
        return appL10n.anExpiredOfferCannotBeActivated;
      case 'no_changes':
        return appL10n.noChangesWereMadeToThe;
      case 'update_failed':
        return appL10n.couldNotUpdateTheQuickOffer;
      case 'delete_failed':
        return appL10n.couldNotDeleteTheQuickOffer;
      case 'INVALID_RESPONSE':
        return appL10n.unexpectedResponseFromTheServerPlease;
      default:
        return message.isNotEmpty
            ? message
            : appL10n.aServerErrorOccurredPleaseTry2;
    }
  }

  static String _mapServerError(int? statusCode, String? code, String message) {
    switch (statusCode) {
      case 400:
      case 422:
        return message.isNotEmpty
            ? message
            : appL10n.theOfferDataIsIncorrectCheck;
      case 401:
      case 403:
        return appL10n.youDoNotHavePermissionTo2;
      case 404:
        return appL10n.theQuickOffersRouteIsNot;
      case 409:
        return appL10n.thereIsAConflictingOrDuplicate;
      case 500:
      case 502:
      case 503:
      case 504:
        return appL10n.aServerErrorOccurredWhileSaving;
      default:
        return message.isNotEmpty
            ? message
            : appL10n.aServerErrorOccurredPleaseTry2;
    }
  }

  static String _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return appL10n.couldNotReachTheServerCheck;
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

    return appL10n.couldNotSaveTheQuickOffer;
  }
}

/// Structured error from the server JSON response body.
class QuickOfferServerError {
  final String code;
  final String message;

  const QuickOfferServerError(this.code, this.message);
}
