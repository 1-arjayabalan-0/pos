import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { filled, outlined, text }

/// Standard button with a built-in loading state.
/// Height and radius come from the theme, so they adapt to the screen size.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.variant = AppButtonVariant.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  /// Take the full available width.
  final bool expand;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final onTap = isLoading ? null : onPressed;
    final child = isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          )
        : Text(label);
    final iconWidget = (icon == null || isLoading) ? null : Icon(icon, size: 20);

    final button = switch (variant) {
      AppButtonVariant.filled => iconWidget == null
          ? FilledButton(onPressed: onTap, child: child)
          : FilledButton.icon(onPressed: onTap, icon: iconWidget, label: child),
      AppButtonVariant.outlined => iconWidget == null
          ? OutlinedButton(onPressed: onTap, child: child)
          : OutlinedButton.icon(onPressed: onTap, icon: iconWidget, label: child),
      AppButtonVariant.text => iconWidget == null
          ? TextButton(onPressed: onTap, child: child)
          : TextButton.icon(onPressed: onTap, icon: iconWidget, label: child),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
