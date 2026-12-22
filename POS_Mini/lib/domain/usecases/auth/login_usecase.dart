import 'package:equatable/equatable.dart';

import '../../../core/usecase/usecase.dart';
import '../../../core/utils/typedefs.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class LoginUseCase extends UseCase<User, LoginParams> {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<User> call(LoginParams params) => _repository.login(
        mobile: params.mobile.trim(),
        pin: params.pin,
      );
}

class LoginParams extends Equatable {
  const LoginParams({required this.mobile, required this.pin});

  final String mobile;
  final String pin;

  @override
  List<Object?> get props => [mobile, pin];
}
