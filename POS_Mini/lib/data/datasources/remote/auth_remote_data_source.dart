import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/interceptors/auth_interceptor.dart';
import '../../../core/utils/typedefs.dart';
import '../../dto/login_request_dto.dart';
import '../../models/auth_response_model.dart';

/// Talks to the auth API. Throws `AppException` on failure (via ApiService).
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login(LoginRequestDto request);

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);

  final ApiService _api;

  @override
  Future<AuthResponseModel> login(LoginRequestDto request) => _api.post(
        ApiEndpoints.login,
        data: request.toJson(),
        // No token yet, and a 401 here means "wrong password", not "refresh".
        options: Options(extra: {AuthInterceptor.skipAuth: true}),
        parser: (data) => AuthResponseModel.fromJson(data as JsonMap),
      );

  @override
  Future<void> logout() => _api.post(
        ApiEndpoints.logout,
        parser: (_) {},
      );
}
