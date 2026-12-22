import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import 'exceptions.dart';

/// The ONE place that turns any error into an [AppException].
///
/// Handles Dio errors (timeouts, no internet, HTTP status codes), JSON parsing
/// errors and anything unexpected. It also reads the server's own error
/// message when the response has one.
abstract final class ErrorHandler {
  static AppException handle(Object error) {
    return switch (error) {
      AppException() => error,
      DioException() => _fromDio(error),
      FormatException() || TypeError() => const ParseException(),
      _ => const UnknownException(),
    };
  }

  static AppException _fromDio(DioException e) {
    // Errors raised by our own interceptors. ConnectivityInterceptor adds a
    // NetworkException here when the device is really offline.
    final inner = e.error;
    if (inner is AppException) return inner;

    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        const RequestTimeoutException(),
      // The device is online (otherwise the interceptor would have stopped
      // the request), so the server itself can't be reached: wrong URL,
      // DNS failure, server down, or a wrong local IP.
      DioExceptionType.connectionError =>
        const NetworkException(AppStrings.errorServerUnreachable),
      DioExceptionType.cancel => const CancelledException(),
      DioExceptionType.badCertificate =>
        const ServerException('Secure connection to the server failed.'),
      DioExceptionType.badResponse => _fromResponse(e.response),
      DioExceptionType.unknown => inner is FormatException
          ? const ParseException()
          : const NetworkException(AppStrings.errorServerUnreachable),
    };
  }

  static AppException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final data = response?.data;
    final message = _extractMessage(data);

    return switch (status) {
      400 || 422 => ValidationException(
          message ?? AppStrings.errorValidation,
          _extractFieldErrors(data),
          status,
        ),
      401 => UnauthorizedException(message ?? AppStrings.errorUnauthorized),
      403 => ForbiddenException(message ?? AppStrings.errorForbidden),
      404 => NotFoundException(message ?? AppStrings.errorNotFound),
      408 => const RequestTimeoutException(),
      429 => const ServerException(
          'Too many requests. Please wait a moment and try again.',
          429,
        ),
      _ => ServerException(message ?? AppStrings.errorServer, status),
    };
  }

  /// Reads `message` / `error` / `detail` from common API error shapes.
  static String? _extractMessage(dynamic data) {
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail', 'msg']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }
    }
    if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data;
    }
    return null;
  }

  /// Reads `errors: { field: ["msg"] }` or `errors: { field: "msg" }`.
  static Map<String, String> _extractFieldErrors(dynamic data) {
    if (data is! Map) return const {};
    final errors = data['errors'];
    if (errors is! Map) return const {};

    final result = <String, String>{};
    errors.forEach((key, value) {
      if (value is List && value.isNotEmpty) {
        result['$key'] = '${value.first}';
      } else if (value is String) {
        result['$key'] = value;
      }
    });
    return result;
  }
}
