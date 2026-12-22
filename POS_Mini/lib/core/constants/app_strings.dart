/// User-facing text in one place (easy to localize later).
abstract final class AppStrings {
  static const String appName = 'POS Mini';

  // Common
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String ok = 'OK';
  static const String noData = 'Nothing here yet';
  static const String loading = 'Loading...';
  static const String noInternet = 'No internet connection';
  static const String sessionExpired = 'Your session has expired. Please log in again.';

  // Error messages (used by Failures)
  static const String errorNetwork = 'No internet connection. Please check your network and try again.';
  static const String errorServerUnreachable = "Can't reach the server. Please check the server address or try again later.";
  static const String errorTimeout = 'The server is taking too long to respond. Please try again.';
  static const String errorServer = 'Something went wrong on the server. Please try again later.';
  static const String errorUnauthorized = 'Your session has expired. Please log in again.';
  static const String errorForbidden = "You don't have permission to do this.";
  static const String errorNotFound = 'The requested item was not found.';
  static const String errorValidation = 'Please check the entered details.';
  static const String errorParse = 'Received an unexpected response from the server.';
  static const String errorCancelled = 'Request was cancelled.';
  static const String errorUnknown = 'Something went wrong. Please try again.';

  // Auth
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Are you sure you want to log out?';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String loginSubtitle = 'Sign in to continue';
  static const String home = 'Home';

  // Login branding: change these to rename the app on the login screen.
  static const String brandFirst = 'POS';
  static const String brandSecond = 'Mini';
  static const String brandTagline = 'Smart billing for every store';

  static const String forgotPassword = 'Forgot password?';
  static const String noAccount = "Don't have an account?";
  static const String register = 'Register';
  static const String newRegistration = 'New Registration';
  static const String resetPassword = 'Reset Password';
  static const String comingSoon = 'Coming soon';

  // Mobile + PIN
  static const String mobile = 'Mobile Number';
  static const String mobileHint = '10-digit mobile number';
  static const String pin = 'PIN';
  static const String pinHint = '4 to 6 digits';
  static const String changePin = 'Change PIN';

  // Main navigation
  static const String dashboard = 'Dashboard';
  static const String master = 'Master';
  static const String katha = 'Katha';
  static const String stock = 'Stock';
  static const String more = 'More';
  static const String createBill = 'Create Bill';
  static const String newBill = 'New Bill';
  static const String add = 'Add';
  static const String theme = 'Theme';
  static const String themeSystem = 'System';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String pressBackToExit = 'Press back again to exit';
}
