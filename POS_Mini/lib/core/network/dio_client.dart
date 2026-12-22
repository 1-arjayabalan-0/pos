import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/environment.dart';
import '../constants/app_constants.dart';
import '../storage/auth_storage.dart';
import '../storage/session_manager.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'network_info.dart';

/// Builds the single configured [Dio] instance used by [ApiService].
///
/// Interceptor order matters:
/// connectivity (fail fast) -> auth (token + refresh) -> logger (dev only).
///
/// Note: Dio's default transformer already decodes large JSON responses in a
/// background isolate, so big lists don't freeze the UI.
abstract final class DioClient {
  static Dio create({
    required NetworkInfo networkInfo,
    required AuthStorage authStorage,
    required SessionManager sessionManager,
  }) {
    final options = BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    );

    final refreshDio = Dio(options);
    if (AppConfig.enableLogging) refreshDio.interceptors.add(_logger());

    return Dio(options)
      ..interceptors.addAll([
        ConnectivityInterceptor(networkInfo),
        AuthInterceptor(
          authStorage: authStorage,
          sessionManager: sessionManager,
          refreshDio: refreshDio,
        ),
        if (AppConfig.enableLogging) _logger(),
      ]);
  }

  static Interceptor _logger() => PrettyDioLogger(
        requestBody: true,
        responseBody: true,
        // Headers contain the auth token: keep them out of logs.
        requestHeader: false,
        responseHeader: false,
        compact: true,
      );
}
