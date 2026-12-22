import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';

/// What the domain / presentation layers see when something goes wrong.
///
/// Every failure carries a user-friendly [message] that a bloc can emit
/// directly to the UI.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Cancelled requests (e.g. screen closed) should usually be ignored by blocs.
  bool get isCancelled => this is CancelledFailure;

  @override
  List<Object?> get props => [message, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = AppStrings.errorNetwork]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = AppStrings.errorTimeout]);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = AppStrings.errorServer, int? statusCode])
      : super(statusCode: statusCode);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = AppStrings.errorUnauthorized])
      : super(statusCode: 401);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = AppStrings.errorForbidden])
      : super(statusCode: 403);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = AppStrings.errorNotFound])
      : super(statusCode: 404);
}

/// 400 / 422: [fieldErrors] maps a field name to its first error message,
/// so forms can show the error under the right input.
final class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = AppStrings.errorValidation,
    this.fieldErrors = const {},
  ]);

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

final class ParseFailure extends Failure {
  const ParseFailure([super.message = AppStrings.errorParse]);
}

final class CancelledFailure extends Failure {
  const CancelledFailure([super.message = AppStrings.errorCancelled]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = AppStrings.errorUnknown]);
}
