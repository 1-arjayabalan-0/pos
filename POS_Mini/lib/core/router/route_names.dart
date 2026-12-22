/// Route paths.
///
/// `context.go(path)`   -> switch main screens (bottom bar items).
/// `context.push(path)` -> open a screen on top (create/edit), back returns.
///
/// Module section paths (/master/items, /stock/low/create ...) come from
/// `AppModules` in app_modules.dart.
abstract final class RoutePaths {
  // Before login
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String register = '/register';

  /// Screens a logged-out user is allowed to open.
  static const Set<String> public = {login, forgotPassword, register};

  // Main screens: inside the shell, bottom bar VISIBLE
  static const String dashboard = '/dashboard';
  static const String master = '/master';
  static const String katha = '/katha';
  static const String stock = '/stock';
  static const String more = '/more';

  // Create / edit screens: outside the shell, bottom bar HIDDEN
  static const String createBill = '/bill/create';
}
