enum Environment { dev, staging, prod }

abstract final class AppConfig {
  // >>> Change ONLY this line to switch the server.
  static const Environment current = Environment.dev;

  // >>> true = no backend needed: any valid email + 4-6 digit PIN logs in
  //    with a fake user. Set to false when your API is ready.
  static const bool useMockData = true;

  static const String _devUrl = 'https://dev-api.example.com/api/v1';
  static const String _stagingUrl = 'https://staging-api.example.com/api/v1';
  static const String _prodUrl = 'https://api.example.com/api/v1';

  static String get baseUrl => switch (current) {
        Environment.dev => _devUrl,
        Environment.staging => _stagingUrl,
        Environment.prod => _prodUrl,
      };

  /// API / bloc logs are shown everywhere except prod.
  static bool get enableLogging => current != Environment.prod;
}
