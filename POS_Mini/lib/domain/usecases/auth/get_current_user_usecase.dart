import '../../../core/usecase/usecase.dart';
import '../../../core/utils/typedefs.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

/// Used at startup to decide: go to Home (session exists) or Login.
class GetCurrentUserUseCase extends UseCase<User?, NoParams> {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<User?> call(NoParams params) => _repository.getCurrentUser();
}
