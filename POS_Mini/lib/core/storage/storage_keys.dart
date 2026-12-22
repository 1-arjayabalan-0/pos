/// All storage keys in one place, so they never collide or get mistyped.
abstract final class StorageKeys {
  // Secure storage (AuthStorage)
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String user = 'user';

  // Shared preferences (LocalStorage)
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';
}
