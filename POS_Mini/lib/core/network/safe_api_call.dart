import 'package:fpdart/fpdart.dart' show Left, Right;

import '../error/error_handler.dart';
import '../utils/app_logger.dart';
import '../utils/typedefs.dart';

/// Wrap every repository call with this: no repeated try/catch.
///
/// ```dart
/// ResultFuture<User> login(...) => safeApiCall(() async {
///   final res = await _remote.login(dto);
///   return res.user.toEntity();
/// });
/// ```
///
/// Success -> `Right(value)`. Any error -> `Left(Failure)` with a
/// user-friendly message.
ResultFuture<T> safeApiCall<T>(Future<T> Function() call) async {
  try {
    return Right(await call());
  } catch (error, stackTrace) {
    final exception = ErrorHandler.handle(error);
    AppLogger.error('API call failed: $exception', error, stackTrace);
    return Left(exception.toFailure());
  }
}
