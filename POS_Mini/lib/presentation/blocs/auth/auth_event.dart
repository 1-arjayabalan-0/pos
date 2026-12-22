part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// App start: check whether a saved session exists.
final class AuthStatusChecked extends AuthEvent {
  const AuthStatusChecked();
}

/// Login screen succeeded.
final class AuthLoggedIn extends AuthEvent {
  const AuthLoggedIn(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Fired by the network layer when the token can't be refreshed.
final class _AuthSessionExpired extends AuthEvent {
  const _AuthSessionExpired();
}
