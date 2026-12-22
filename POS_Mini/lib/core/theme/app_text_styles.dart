import 'package:material_ui/material_ui.dart';

import '../responsive/breakpoints.dart';

/// Font sizes per screen size. Applied through the theme's [TextTheme], so
/// every `Text` using `context.textTheme.xxx` adjusts automatically.
abstract final class AppTextStyles {
  static const String? fontFamily = null; // set when you add a custom font

  /// Multiplier on top of the base (mobile) sizes.
  static double _scale(DeviceType type) => switch (type) {
        DeviceType.mobile => 1.0,
        DeviceType.tablet => 1.08,
        DeviceType.desktop => 1.12,
      };

  static TextTheme textTheme(DeviceType type, Color textColor) {
    final s = _scale(type);
    TextStyle style(double size, FontWeight weight, {double? height}) => TextStyle(
          fontFamily: fontFamily,
          fontSize: (size * s).roundToDouble(),
          fontWeight: weight,
          height: height,
          color: textColor,
        );

    return TextTheme(
      displayLarge: style(48, FontWeight.w700, height: 1.15),
      displayMedium: style(40, FontWeight.w700, height: 1.15),
      displaySmall: style(32, FontWeight.w700, height: 1.2),
      headlineLarge: style(28, FontWeight.w700, height: 1.25),
      headlineMedium: style(24, FontWeight.w600, height: 1.3),
      headlineSmall: style(20, FontWeight.w600, height: 1.3),
      titleLarge: style(18, FontWeight.w600, height: 1.35),
      titleMedium: style(16, FontWeight.w600, height: 1.4),
      titleSmall: style(14, FontWeight.w600, height: 1.4),
      bodyLarge: style(16, FontWeight.w400, height: 1.5),
      bodyMedium: style(14, FontWeight.w400, height: 1.5),
      bodySmall: style(12, FontWeight.w400, height: 1.45),
      labelLarge: style(14, FontWeight.w600, height: 1.4),
      labelMedium: style(12, FontWeight.w500, height: 1.35),
      labelSmall: style(11, FontWeight.w500, height: 1.3),
    );
  }
}
