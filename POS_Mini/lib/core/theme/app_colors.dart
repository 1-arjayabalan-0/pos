import 'package:material_ui/material_ui.dart';

/// Brand + status colors. The full light/dark palettes are generated from
/// [seed] in AppTheme, so change [seed] to re-brand the whole app.
abstract final class AppColors {
  static const Color seed = Color(0xFF1E5EFF);

  // Status colors (not part of Material's ColorScheme).
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF0EA5E9);
  static const Color offline = Color(0xFF424242);

  // Neutral surfaces
  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color darkBackground = Color(0xFF101318);
}
