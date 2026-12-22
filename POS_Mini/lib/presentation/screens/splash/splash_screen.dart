import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';

/// Shown while AuthBloc checks the saved session. The router moves away
/// automatically once the status is known: no timers here.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.point_of_sale_rounded,
              size: context.dimens.iconSize * 3.5,
              color: context.colors.primary,
            ),
            SizedBox(height: context.dimens.lg),
            Text(AppStrings.appName, style: context.textTheme.headlineMedium),
            SizedBox(height: context.dimens.xl),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
