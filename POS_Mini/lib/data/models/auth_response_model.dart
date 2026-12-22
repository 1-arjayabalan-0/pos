import '../../core/utils/typedefs.dart';
import 'user_model.dart';

/// Login response. Expected shape (adjust keys to your backend):
///
/// ```json
/// { "access_token": "...", "refresh_token": "...", "user": { ... } }
/// ```
/// A `{ "data": { ... } }` wrapper is also accepted.
class AuthResponseModel {
  const AuthResponseModel({
    required this.accessToken,
    required this.user,
    this.refreshToken,
  });

  final String accessToken;
  final String? refreshToken;
  final UserModel user;

  factory AuthResponseModel.fromJson(JsonMap json) {
    final body = json['data'] is Map ? json['data'] as JsonMap : json;
    return AuthResponseModel(
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String?,
      user: UserModel.fromJson(body['user'] as JsonMap),
    );
  }
}
