import '../../core/utils/typedefs.dart';

/// Request body for login. DTOs only go TO the API, so they only need toJson.
class LoginRequestDto {
  const LoginRequestDto({required this.mobile, required this.pin});

  final String mobile;
  final String pin;

  JsonMap toJson() => {
        'mobile': mobile,
        'pin': pin,
      };
}
