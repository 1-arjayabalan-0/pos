import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/usecases/auth/login_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Screen bloc: created fresh for each Login screen (factory in DI).
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._login) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
    on<LoginFieldChanged>(_onFieldChanged);
  }

  final LoginUseCase _login;

  Future<void> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    if (state.isLoading) return; // ignore double taps

    emit(state.copyWith(status: LoginStatus.loading, fieldErrors: const {}));

    final result = await _login(
      LoginParams(mobile: event.mobile, pin: event.pin),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: failure.message,
        fieldErrors: failure is ValidationFailure ? failure.fieldErrors : const {},
      )),
      (user) => emit(state.copyWith(status: LoginStatus.success, user: user)),
    );
  }

  void _onFieldChanged(LoginFieldChanged event, Emitter<LoginState> emit) {
    if (!state.fieldErrors.containsKey(event.field)) return;
    emit(state.copyWith(
      fieldErrors: Map.of(state.fieldErrors)..remove(event.field),
    ));
  }
}
