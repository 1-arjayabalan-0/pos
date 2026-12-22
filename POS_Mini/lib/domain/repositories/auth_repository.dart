import 'package:fpdart/fpdart.dart' show Unit;

import '../../core/utils/typedefs.dart';
import '../entities/user.dart';

/// Contract the domain layer depends on. Implemented in
/// `data/repositories/auth_repository_impl.dart`.
abstract interface class AuthRepository {
  ResultFuture<User> login({required String mobile, required String pin});

  ResultFuture<Unit> logout();

  /// The saved user if a session exists, otherwise `null`. No network call.
  ResultFuture<User?> getCurrentUser();
}
