/// All API paths in one place (relative to the environment's base URL).
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';

  // Add feature endpoints here, e.g.
  // static const String products = '/products';
  // static String productById(int id) => '/products/$id';
}
