part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => const [];
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({required this.mobile, required this.pin});

  final String mobile;
  final String pin;

  @override
  List<Object?> get props => [mobile, pin];
}

/// Clears a server-side field error once the user edits that field.
final class LoginFieldChanged extends LoginEvent {
  const LoginFieldChanged(this.field);

  final String field;

  @override
  List<Object?> get props => [field];
}
