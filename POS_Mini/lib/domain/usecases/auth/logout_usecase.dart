import 'package:fpdart/fpdart.dart' show Unit;

import '../../../core/usecase/usecase.dart';
import '../../../core/utils/typedefs.dart';
import '../../repositories/auth_repository.dart';

class LogoutUseCase extends UseCase<Unit, NoParams> {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<Unit> call(NoParams params) => _repository.logout();
}
