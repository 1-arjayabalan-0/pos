import 'package:material_ui/material_ui.dart';

import '../responsive/breakpoints.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_text_styles.dart';

/// Builds light/dark themes for each screen size.
///
/// Themes are cached: there are only 6 combinations, so a ThemeData is built
/// once and reused instead of on every resize/rebuild.
abstract final class AppTheme {
  static final Map<(Brightness, DeviceType), ThemeData> _cache = {};

  static ThemeData light(DeviceType type) => of(Brightness.light, type);
  static ThemeData dark(DeviceType type) => of(Brightness.dark, type);

  static ThemeData of(Brightness brightness, DeviceType type) =>
      _cache.putIfAbsent((brightness, type), () => _build(brightness, type));

  static ThemeData _build(Brightness brightness, DeviceType type) {
    final isDark = brightness == Brightness.dark;
    final dims = AppDimensions.of(type);
    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
      surface: isDark ? AppColors.darkBackground : AppColors.lightBackground,
    );
    final textTheme = AppTextStyles.textTheme(type, colors.onSurface);
    final radius = BorderRadius.circular(dims.radius);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: textTheme,
      fontFamily: AppTextStyles.fontFamily,
      visualDensity: type == DeviceType.mobile
          ? VisualDensity.standard
          : VisualDensity.comfortable,
      extensions: [dims],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(64, dims.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, dims.buttonHeight),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHighest.withValues(alpha: isDark ? 0.4 : 0.6),
        contentPadding: EdgeInsets.symmetric(horizontal: dims.md, vertical: dims.md),
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius),
        // Don't stretch snackbars across wide screens.
        width: type == DeviceType.mobile ? null : Breakpoints.maxFormWidth,
      ),
      iconTheme: IconThemeData(size: dims.iconSize),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1, space: 1),
    );
  }
}
