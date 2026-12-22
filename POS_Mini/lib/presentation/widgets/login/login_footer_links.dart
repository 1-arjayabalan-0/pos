import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';

/// "Forgot password?" and "Don't have an account? Register" links
/// shown under the Login button. Navigation is decided by the screen.
class LoginFooterLinks extends StatelessWidget {
  const LoginFooterLinks({
    super.key,
    required this.onForgotPassword,
    required this.onRegister,
  });

  final VoidCallback onForgotPassword;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: onForgotPassword,
          child: const Text(AppStrings.forgotPassword),
        ),
        SizedBox(height: context.dimens.xs),
        Divider(color: colors.outlineVariant),
        SizedBox(height: context.dimens.xs),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppStrings.noAccount,
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            TextButton(
              onPressed: onRegister,
              child: const Text(AppStrings.register),
            ),
          ],
        ),
      ],
    );
  }
}
