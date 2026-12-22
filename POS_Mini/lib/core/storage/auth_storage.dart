import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'storage_keys.dart';

/// Stores the login session (tokens + user) in encrypted secure storage.
///
/// Values are also kept in memory after [init], so the auth interceptor can
/// read the token on every request without waiting on disk.
class AuthStorage {
  AuthStorage(this._storage);

  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;
  String? _userJson;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  /// The logged-in user as raw JSON (decoded by the data layer).
  String? get userJson => _userJson;

  bool get hasSession => _accessToken != null && _accessToken!.isNotEmpty;

  /// Call once at startup (done in DI) to load the saved session.
  Future<void> init() async {
    try {
      final values = await _storage.readAll();
      _accessToken = values[StorageKeys.accessToken];
      _refreshToken = values[StorageKeys.refreshToken];
      _userJson = values[StorageKeys.user];
    } catch (_) {
      // Corrupted storage (e.g. after reinstall/backup restore): start fresh.
      await clear();
    }
  }

  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    String? userJson,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _userJson = userJson;
    await Future.wait([
      _storage.write(key: StorageKeys.accessToken, value: accessToken),
      _storage.write(key: StorageKeys.refreshToken, value: refreshToken),
      _storage.write(key: StorageKeys.user, value: userJson),
    ]);
  }

  /// Used after a token refresh: the user stays the same.
  Future<void> updateTokens({required String accessToken, String? refreshToken}) async {
    _accessToken = accessToken;
    if (refreshToken != null) _refreshToken = refreshToken;
    await Future.wait([
      _storage.write(key: StorageKeys.accessToken, value: accessToken),
      if (refreshToken != null)
        _storage.write(key: StorageKeys.refreshToken, value: refreshToken),
    ]);
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _userJson = null;
    await Future.wait([
      _storage.delete(key: StorageKeys.accessToken),
      _storage.delete(key: StorageKeys.refreshToken),
      _storage.delete(key: StorageKeys.user),
    ]);
  }
}
