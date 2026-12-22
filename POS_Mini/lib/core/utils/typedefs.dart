import 'package:fpdart/fpdart.dart' show Either;

import '../error/failures.dart';

/// Return type of every repository method and use case.
typedef ResultFuture<T> = Future<Either<Failure, T>>;

/// Raw JSON object coming from / going to the API.
typedef JsonMap = Map<String, dynamic>;
