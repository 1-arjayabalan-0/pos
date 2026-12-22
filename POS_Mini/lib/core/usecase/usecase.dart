import 'package:equatable/equatable.dart';

import '../utils/typedefs.dart';

/// Base class for every use case: one class = one business action.
///
/// ```dart
/// class LoginUseCase extends UseCase<User, LoginParams> { ... }
/// final result = await loginUseCase(LoginParams(...));
/// ```
abstract class UseCase<T, Params> {
  const UseCase();

  ResultFuture<T> call(Params params);
}

/// Use for use cases that need no input.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
