import 'package:dio/dio.dart';

import '../error/error_handler.dart';

/// Converts raw response data (`response.data`) into your model.
typedef ResponseParser<T> = T Function(dynamic data);

/// The ONLY class that talks to Dio. Remote data sources use this.
///
/// - Every method takes a [ResponseParser] that turns JSON into a model.
/// - Every error (HTTP, timeout, offline, bad JSON) is thrown as an
///   `AppException` via [ErrorHandler], so the repository's `safeApiCall`
///   can turn it into a `Failure`.
/// - Pass a [CancelToken] to cancel a request when a screen/bloc closes.
///
/// ```dart
/// final products = await api.get(
///   ApiEndpoints.products,
///   query: {'page': 1},
///   parser: (data) => (data['data'] as List)
///       .map((e) => ProductModel.fromJson(e as JsonMap))
///       .toList(),
/// );
/// ```
class ApiService {
  ApiService(this._dio);

  final Dio _dio;

  Future<T> get<T>(
    String path, {
    required ResponseParser<T> parser,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.get<dynamic>(path, queryParameters: query, options: options, cancelToken: cancelToken),
        parser,
      );

  Future<T> post<T>(
    String path, {
    required ResponseParser<T> parser,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.post<dynamic>(path, data: data, queryParameters: query, options: options, cancelToken: cancelToken),
        parser,
      );

  Future<T> put<T>(
    String path, {
    required ResponseParser<T> parser,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.put<dynamic>(path, data: data, queryParameters: query, options: options, cancelToken: cancelToken),
        parser,
      );

  Future<T> patch<T>(
    String path, {
    required ResponseParser<T> parser,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.patch<dynamic>(path, data: data, queryParameters: query, options: options, cancelToken: cancelToken),
        parser,
      );

  Future<T> delete<T>(
    String path, {
    required ResponseParser<T> parser,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.delete<dynamic>(path, data: data, queryParameters: query, options: options, cancelToken: cancelToken),
        parser,
      );

  /// Multipart upload (images, files). Build [formData] with
  /// `FormData.fromMap({'file': await MultipartFile.fromFile(path)})`.
  Future<T> upload<T>(
    String path, {
    required FormData formData,
    required ResponseParser<T> parser,
    ProgressCallback? onSendProgress,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send(
        () => _dio.post<dynamic>(
          path,
          data: formData,
          options: options,
          onSendProgress: onSendProgress,
          cancelToken: cancelToken,
        ),
        parser,
      );

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() request,
    ResponseParser<T> parser,
  ) async {
    try {
      final response = await request();
      return parser(response.data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ErrorHandler.handle(error), stackTrace);
    }
  }
}
