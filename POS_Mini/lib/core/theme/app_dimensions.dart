import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../responsive/breakpoints.dart';

/// Spacing, radius and size values that adapt to the screen size.
///
/// Attached to the theme as a [ThemeExtension], so any widget can read the
/// right values for the current screen with `context.dimens`:
///
/// ```dart
/// Padding(padding: EdgeInsets.all(context.dimens.md))
/// ```
@immutable
class AppDimensions extends ThemeExtension<AppDimensions> {
  const AppDimensions({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.radius,
    required this.iconSize,
    required this.buttonHeight,
    required this.inputHeight,
    required this.gridColumns,
  });

  /// Spacing scale
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  final double radius;
  final double iconSize;
  final double buttonHeight;
  final double inputHeight;

  /// Suggested number of columns for item grids (e.g. products).
  final int gridColumns;

  static const AppDimensions mobile = AppDimensions(
    xs: 4, sm: 8, md: 12, lg: 16, xl: 24,
    radius: 10, iconSize: 22, buttonHeight: 48, inputHeight: 48,
    gridColumns: 2,
  );

  static const AppDimensions tablet = AppDimensions(
    xs: 6, sm: 10, md: 16, lg: 20, xl: 32,
    radius: 12, iconSize: 24, buttonHeight: 52, inputHeight: 52,
    gridColumns: 4,
  );

  static const AppDimensions desktop = AppDimensions(
    xs: 6, sm: 12, md: 20, lg: 24, xl: 40,
    radius: 12, iconSize: 24, buttonHeight: 52, inputHeight: 52,
    gridColumns: 6,
  );

  static AppDimensions of(DeviceType type) => switch (type) {
        DeviceType.mobile => mobile,
        DeviceType.tablet => tablet,
        DeviceType.desktop => desktop,
      };

  @override
  AppDimensions copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? radius,
    double? iconSize,
    double? buttonHeight,
    double? inputHeight,
    int? gridColumns,
  }) {
    return AppDimensions(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      radius: radius ?? this.radius,
      iconSize: iconSize ?? this.iconSize,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      inputHeight: inputHeight ?? this.inputHeight,
      gridColumns: gridColumns ?? this.gridColumns,
    );
  }

  @override
  AppDimensions lerp(covariant AppDimensions? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;
    return AppDimensions(
      xs: l(xs, other.xs),
      sm: l(sm, other.sm),
      md: l(md, other.md),
      lg: l(lg, other.lg),
      xl: l(xl, other.xl),
      radius: l(radius, other.radius),
      iconSize: l(iconSize, other.iconSize),
      buttonHeight: l(buttonHeight, other.buttonHeight),
      inputHeight: l(inputHeight, other.inputHeight),
      gridColumns: t < 0.5 ? gridColumns : other.gridColumns,
    );
  }
}
