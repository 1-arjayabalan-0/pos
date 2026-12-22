import 'package:dio/dio.dart';

import '../../error/exceptions.dart';
import '../network_info.dart';

/// Fails a request immediately when offline, instead of waiting for a timeout.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._networkInfo);

  final NetworkInfo _networkInfo;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Fast path: last known status is online.
    if (_networkInfo.isConnected || await _networkInfo.checkNow()) {
      return handler.next(options);
    }
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: const NetworkException(),
      ),
    );
  }
}
