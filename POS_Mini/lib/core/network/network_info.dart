import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Knows whether the device can actually reach the internet
/// (not just "Wi-Fi is on").
abstract interface class NetworkInfo {
  /// Last known status. Instant; no network call.
  bool get isConnected;

  /// Emits only when the status changes.
  Stream<bool> get onStatusChange;

  /// Forces a fresh check (used before failing a request).
  Future<bool> checkNow();

  void startMonitoring();

  Future<void> dispose();
}

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl({
    required this._connectivity,
    required this._internetConnection,
  });

  final Connectivity _connectivity;
  final InternetConnection _internetConnection;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<InternetStatus>? _internetSub;

  // Optimistic: assume online until proven otherwise, so startup never blocks.
  bool _isConnected = true;

  @override
  bool get isConnected => _isConnected;

  @override
  Stream<bool> get onStatusChange => _controller.stream;

  @override
  void startMonitoring() {
    if (_internetSub != null) return;

    // Real internet reachability (polls while listened to).
    _internetSub = _internetConnection.onStatusChange.listen(
      (status) => _update(status == InternetStatus.connected),
    );

    // Instant reaction when Wi-Fi / mobile data is switched off or on.
    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      final noInterface = results.every((r) => r == ConnectivityResult.none);
      if (noInterface) {
        _update(false);
      } else {
        checkNow();
      }
    });
  }

  @override
  Future<bool> checkNow() async {
    final connected = await _internetConnection.hasInternetAccess;
    _update(connected);
    return connected;
  }

  void _update(bool connected) {
    if (connected == _isConnected) return;
    _isConnected = connected;
    if (!_controller.isClosed) _controller.add(connected);
  }

  @override
  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    await _internetSub?.cancel();
    await _controller.close();
  }
}
