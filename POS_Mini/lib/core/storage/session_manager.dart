import 'dart:async';

/// Broadcasts "session expired" (refresh token failed) from the network layer
/// to the AuthBloc, without the network layer knowing about blocs.
class SessionManager {
  final StreamController<void> _expiredController = StreamController<void>.broadcast();

  Stream<void> get onSessionExpired => _expiredController.stream;

  void expire() {
    if (!_expiredController.isClosed) _expiredController.add(null);
  }

  Future<void> dispose() => _expiredController.close();
}
