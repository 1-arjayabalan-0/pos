/// Screen-size categories used across the app.
enum DeviceType { mobile, tablet, desktop }

/// Width breakpoints (logical pixels).
///
/// - mobile:  < 600   (phones)
/// - tablet:  600-1023 (tablets, small POS terminals)
/// - desktop: >= 1024 (large POS screens, web, desktop)
abstract final class Breakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;

  /// Content never stretches wider than this on huge screens.
  static const double maxContentWidth = 1440;

  /// Forms (login, dialogs) look best at this width on big screens.
  static const double maxFormWidth = 440;

  static DeviceType fromWidth(double width) {
    if (width >= desktop) return DeviceType.desktop;
    if (width >= tablet) return DeviceType.tablet;
    return DeviceType.mobile;
  }
}
