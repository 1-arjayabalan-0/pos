import 'package:material_ui/material_ui.dart';

import 'breakpoints.dart';

export 'breakpoints.dart';

/// Screen-size helpers on [BuildContext].
///
/// Uses `MediaQuery.sizeOf`, so a widget only rebuilds when the size changes
/// (not on keyboard/padding changes) — cheaper than `MediaQuery.of`.
///
/// ```dart
/// if (context.isMobile) ...
/// final columns = context.responsive(mobile: 2, tablet: 4, desktop: 6);
/// ```
extension ResponsiveContextX on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  DeviceType get deviceType => Breakpoints.fromWidth(screenWidth);

  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  /// Tablet or desktop.
  bool get isLargeScreen => !isMobile;

  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Picks a value for the current screen size.
  /// [tablet] falls back to [mobile]; [desktop] falls back to [tablet].
  T responsive<T>({required T mobile, T? tablet, T? desktop}) {
    return switch (deviceType) {
      DeviceType.mobile => mobile,
      DeviceType.tablet => tablet ?? mobile,
      DeviceType.desktop => desktop ?? tablet ?? mobile,
    };
  }
}
