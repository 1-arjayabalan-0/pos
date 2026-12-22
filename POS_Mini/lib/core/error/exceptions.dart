import '../constants/app_strings.dart';
import 'failures.dart';

/// Thrown by the data layer (ApiService / data sources).
///
/// Repositories never let these escape: `safeApiCall` converts them into a
/// [Failure] with [toFailure].
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  Failure toFailure();

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

final class NetworkException extends AppException {
  const NetworkException([super.message = AppStrings.errorNetwork]);

  @override
  Failure toFailure() => NetworkFailure(message);
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = AppStrings.errorTimeout]);

  @override
  Failure toFailure() => TimeoutFailure(message);
}

final class ServerException extends AppException {
  const ServerException([super.message = AppStrings.errorServer, int? statusCode])
      : super(statusCode: statusCode);

  @override
  Failure toFailure() => ServerFailure(message, statusCode);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = AppStrings.errorUnauthorized])
      : super(statusCode: 401);

  @override
  Failure toFailure() => UnauthorizedFailure(message);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = AppStrings.errorForbidden])
      : super(statusCode: 403);

  @override
  Failure toFailure() => ForbiddenFailure(message);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = AppStrings.errorNotFound])
      : super(statusCode: 404);

  @override
  Failure toFailure() => NotFoundFailure(message);
}

final class ValidationException extends AppException {
  const ValidationException([
    super.message = AppStrings.errorValidation,
    this.fieldErrors = const {},
    int? statusCode,
  ]) : super(statusCode: statusCode);

  final Map<String, String> fieldErrors;

  @override
  Failure toFailure() => ValidationFailure(message, fieldErrors);
}

final class ParseException extends AppException {
  const ParseException([super.message = AppStrings.errorParse]);

  @override
  Failure toFailure() => ParseFailure(message);
}

final class CancelledException extends AppException {
  const CancelledException([super.message = AppStrings.errorCancelled]);

  @override
  Failure toFailure() => CancelledFailure(message);
}

final class UnknownException extends AppException {
  const UnknownException([super.message = AppStrings.errorUnknown]);

  @override
  Failure toFailure() => UnknownFailure(message);
}
