part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  final LoginStatus status;
  final User? user;
  final String? errorMessage;

  /// Server validation errors per field, e.g. {'email': 'Email not found'}.
  final Map<String, String> fieldErrors;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    User? user,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, fieldErrors];
}
