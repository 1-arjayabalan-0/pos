import 'dart:convert';

import 'package:fpdart/fpdart.dart' show Right, Unit, unit;

import '../../core/network/safe_api_call.dart';
import '../../core/storage/auth_storage.dart';
import '../../core/utils/typedefs.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_data_source.dart';
import '../dto/login_request_dto.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remote,
    required this._authStorage,
  });

  final AuthRemoteDataSource _remote;
  final AuthStorage _authStorage;

  @override
  ResultFuture<User> login({required String mobile, required String pin}) {
    return safeApiCall(() async {
      final response = await _remote.login(
        LoginRequestDto(mobile: mobile, pin: pin),
      );
      await _authStorage.saveSession(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userJson: jsonEncode(response.user.toJson()),
      );
      return response.user.toEntity();
    });
  }

  @override
  ResultFuture<Unit> logout() async {
    // Tell the server, but always clear the local session even if it fails.
    await safeApiCall(_remote.logout);
    await _authStorage.clear();
    return const Right(unit);
  }

  @override
  ResultFuture<User?> getCurrentUser() async {
    final userJson = _authStorage.userJson;
    if (!_authStorage.hasSession || userJson == null) return const Right(null);

    try {
      final user = UserModel.fromJson(jsonDecode(userJson) as JsonMap);
      return Right(user.toEntity());
    } catch (_) {
      // Saved data is unreadable: treat as logged out.
      await _authStorage.clear();
      return const Right(null);
    }
  }
}
