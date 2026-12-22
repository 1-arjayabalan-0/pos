/// App-wide constant values.
abstract final class AppConstants {
  // Network
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Lists
  static const int pageSize = 20;

  // Input
  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const int minPasswordLength = 6;
  static const int mobileLength = 10;
  static const int pinMinLength = 4;
  static const int pinMaxLength = 6;

  // Money
  static const String currencySymbol = '₹';
  static const int currencyDecimals = 2;

  // Text scaling limits (accessibility font size) so layouts don't break.
  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.3;
}
