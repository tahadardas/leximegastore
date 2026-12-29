import '../../l10n/l10n_global.dart';

/// Base exception for the application.
sealed class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const AppException({required this.message, this.statusCode, this.data});

  @override
  String toString() =>
      '$runtimeType(message: $message, statusCode: $statusCode)';
}

/// Server returned an error response.
class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode, super.data});
}

/// Local cache read/write failure.
class CacheException extends AppException {
  const CacheException({required super.message, super.data});
}

/// User is not authenticated or token expired.
class UnauthorizedException extends AppException {
  UnauthorizedException({String? message, super.statusCode = 401})
    : super(message: message ?? appL10n.unauthorizedAccess);
}

/// No internet connection.
class NetworkException extends AppException {
  NetworkException({String? message})
    : super(message: message ?? appL10n.noInternetConnection);
}

/// Request timed out.
class TimeoutException extends AppException {
  TimeoutException({String? message})
    : super(message: message ?? appL10n.theConnectionTimedOut);
}

/// Generic unexpected error.
class UnknownException extends AppException {
  UnknownException({String? message, super.data})
    : super(message: message ?? appL10n.errorUnexpectedShort);
}
