import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_dimensions.dart';

/// Short-hands so screens stay clean:
/// `context.colors.primary`, `context.textTheme.titleLarge`, `context.dimens.md`
extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppDimensions get dimens => Theme.of(this).extension<AppDimensions>()!;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  void hideKeyboard() => FocusScope.of(this).unfocus();
}

extension CurrencyX on num {
  /// 1234.5 -> "₹1,234.50"
  String toCurrency({
    String symbol = AppConstants.currencySymbol,
    int decimals = AppConstants.currencyDecimals,
  }) {
    final isNegative = this < 0;
    final parts = abs().toStringAsFixed(decimals).split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final fraction = parts.length > 1 ? '.${parts[1]}' : '';
    return '${isNegative ? '-' : ''}$symbol$whole$fraction';
  }
}

extension StringX on String {
  String get capitalized => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
