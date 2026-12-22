import '../../dto/login_request_dto.dart';
import '../../models/auth_response_model.dart';
import '../../models/user_model.dart';
import '../remote/auth_remote_data_source.dart';

/// Fake auth API for testing without a backend.
/// Used when `AppConfig.useMockData` is true (see core/config/environment.dart).
///
/// Only the data source is faked: repository, storage, blocs and routing
/// run exactly as they will with the real API.
class AuthMockDataSource implements AuthRemoteDataSource {
  const AuthMockDataSource();

  static const Duration _fakeDelay = Duration(milliseconds: 800);

  @override
  Future<AuthResponseModel> login(LoginRequestDto request) async {
    await Future<void>.delayed(_fakeDelay); // show the loading state
    final mobile = request.mobile;
    final last4 = mobile.length >= 4 ? mobile.substring(mobile.length - 4) : mobile;
    return AuthResponseModel(
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      user: UserModel(
        id: 'mock-1',
        name: 'User $last4',
        mobile: mobile,
        role: 'admin',
      ),
    );
  }

  @override
  Future<void> logout() async {}
}
