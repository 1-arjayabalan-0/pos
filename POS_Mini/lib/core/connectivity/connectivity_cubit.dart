import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../network/network_info.dart';

enum ConnectivityStatus { online, offline }

/// App-wide online/offline state. Drives the "No internet" banner.
class ConnectivityCubit extends Cubit<ConnectivityStatus> {
  ConnectivityCubit(this._networkInfo)
      : super(_networkInfo.isConnected ? ConnectivityStatus.online : ConnectivityStatus.offline) {
    _networkInfo.startMonitoring();
    _subscription = _networkInfo.onStatusChange.listen(
      (connected) => emit(connected ? ConnectivityStatus.online : ConnectivityStatus.offline),
    );
  }

  final NetworkInfo _networkInfo;
  late final StreamSubscription<bool> _subscription;

  bool get isOnline => state == ConnectivityStatus.online;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
