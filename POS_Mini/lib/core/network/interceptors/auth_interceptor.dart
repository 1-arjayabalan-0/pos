import 'package:dio/dio.dart';

import '../../storage/auth_storage.dart';
import '../../storage/session_manager.dart';
import '../api_endpoints.dart';

/// 1. Adds `Authorization: Bearer <token>` to every request.
/// 2. On 401: refreshes the token ONCE (other requests wait in the queue),
///    then retries the failed request with the new token.
/// 3. If the refresh is rejected: clears the session and tells the app to
///    log out (via [SessionManager]).
///
/// To call an endpoint without a token (e.g. login), pass
/// `Options(extra: {AuthInterceptor.skipAuth: true})`.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._authStorage,
    required this._sessionManager,
    required this._refreshDio,
  });

  static const String skipAuth = 'skipAuth';
  static const String _retried = '_retried';
  static const String _header = 'Authorization';

  final AuthStorage _authStorage;
  final SessionManager _sessionManager;

  /// A plain Dio without this interceptor: used for refresh + retry so they
  /// can't loop back into this queue.
  final Dio _refreshDio;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _authStorage.accessToken;
    if (options.extra[skipAuth] != true && token != null) {
      options.headers[_header] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;

    if (!isUnauthorized || request.extra[skipAuth] == true || request.extra[_retried] == true) {
      return handler.next(err);
    }

    // Another queued request already refreshed the token: just retry.
    final currentToken = _authStorage.accessToken;
    final sentToken = (request.headers[_header] as String?)?.replaceFirst('Bearer ', '');
    if (currentToken != null && currentToken != sentToken) {
      return _retry(request, currentToken, handler);
    }

    final result = await _refreshToken();
    switch (result) {
      case _RefreshSuccess(:final accessToken):
        return _retry(request, accessToken, handler);
      case _RefreshRejected():
        await _authStorage.clear();
        _sessionManager.expire();
        return handler.next(err);
      case _RefreshFailed():
        // Network problem during refresh: don't log the user out.
        return handler.next(err);
    }
  }

  Future<_RefreshResult> _refreshToken() async {
    final refreshToken = _authStorage.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return const _RefreshRejected();

    try {
      // Adjust the body / response keys to match your backend.
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      final data = response.data ?? const {};
      final newAccess = data['access_token'] as String?;
      if (newAccess == null || newAccess.isEmpty) return const _RefreshRejected();

      await _authStorage.updateTokens(
        accessToken: newAccess,
        refreshToken: data['refresh_token'] as String?,
      );
      return _RefreshSuccess(newAccess);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      return status == 400 || status == 401 || status == 403
          ? const _RefreshRejected()
          : const _RefreshFailed();
    } catch (_) {
      return const _RefreshRejected();
    }
  }

  Future<void> _retry(
    RequestOptions request,
    String token,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final response = await _refreshDio.fetch<dynamic>(
        request.copyWith(
          headers: {...request.headers, _header: 'Bearer $token'},
          extra: {...request.extra, _retried: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

sealed class _RefreshResult {
  const _RefreshResult();
}

final class _RefreshSuccess extends _RefreshResult {
  const _RefreshSuccess(this.accessToken);
  final String accessToken;
}

/// Server said the refresh token is invalid -> log out.
final class _RefreshRejected extends _RefreshResult {
  const _RefreshRejected();
}

/// Couldn't reach the server -> keep the session.
final class _RefreshFailed extends _RefreshResult {
  const _RefreshFailed();
}
