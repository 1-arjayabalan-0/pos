import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:pos_mini/core/constants/app_strings.dart';
import 'package:pos_mini/core/error/error_handler.dart';
import 'package:pos_mini/core/error/exceptions.dart';
import 'package:pos_mini/core/error/failures.dart';
import 'package:pos_mini/core/network/safe_api_call.dart';

DioException _response(int status, [dynamic data]) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(requestOptions: options, statusCode: status, data: data),
  );
}

DioException _type(DioExceptionType type) =>
    DioException(requestOptions: RequestOptions(path: '/test'), type: type);

void main() {
  group('ErrorHandler', () {
    test('maps timeouts, offline and cancel', () {
      expect(ErrorHandler.handle(_type(DioExceptionType.receiveTimeout)), isA<RequestTimeoutException>());
      expect(ErrorHandler.handle(_type(DioExceptionType.connectionError)), isA<NetworkException>());
      expect(ErrorHandler.handle(_type(DioExceptionType.cancel)), isA<CancelledException>());
    });

    test('maps HTTP status codes', () {
      expect(ErrorHandler.handle(_response(401)), isA<UnauthorizedException>());
      expect(ErrorHandler.handle(_response(403)), isA<ForbiddenException>());
      expect(ErrorHandler.handle(_response(404)), isA<NotFoundException>());
      expect(ErrorHandler.handle(_response(500)), isA<ServerException>());
    });

    test('uses the server message when present', () {
      final e = ErrorHandler.handle(_response(500, {'message': 'Stock service down'}));
      expect(e.message, 'Stock service down');
    });

    test('reads field errors from 422', () {
      final e = ErrorHandler.handle(_response(422, {
        'message': 'Invalid data',
        'errors': {
          'email': ['Email already used'],
          'price': 'Must be positive',
        },
      }));
      expect(e, isA<ValidationException>());
      expect((e as ValidationException).fieldErrors, {
        'email': 'Email already used',
        'price': 'Must be positive',
      });
    });

    test('keeps errors raised by interceptors', () {
      final e = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const NetworkException(),
      );
      expect(ErrorHandler.handle(e), isA<NetworkException>());
    });

    test('online but server unreachable says so, not "no internet"', () {
      final e = ErrorHandler.handle(_type(DioExceptionType.connectionError));
      expect(e.message, AppStrings.errorServerUnreachable);
    });

    test('really offline (from interceptor) says no internet', () {
      final e = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const NetworkException(),
      );
      expect(ErrorHandler.handle(e).message, AppStrings.errorNetwork);
    });

    test('maps bad JSON to ParseException', () {
      expect(ErrorHandler.handle(const FormatException()), isA<ParseException>());
    });
  });

  group('safeApiCall', () {
    test('returns Right on success', () async {
      final result = await safeApiCall(() async => 42);
      expect(result, const Right<Failure, int>(42));
    });

    test('returns Left(Failure) on error', () async {
      final result = await safeApiCall<int>(() async => throw _response(404));
      expect(result.isLeft(), isTrue);
      result.match(
        (failure) => expect(failure, isA<NotFoundFailure>()),
        (_) => fail('expected a failure'),
      );
      expect(result, isA<Left<Failure, int>>());
    });
  });
}
