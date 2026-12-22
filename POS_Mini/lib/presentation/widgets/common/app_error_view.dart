import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import 'app_button.dart';

/// Full-screen error state with a retry button.
/// Pass `failure.message` straight from your bloc state.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
  });

  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(dimens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: dimens.iconSize * 2.5, color: context.colors.error),
            SizedBox(height: dimens.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              SizedBox(height: dimens.lg),
              AppButton(
                label: AppStrings.retry,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
