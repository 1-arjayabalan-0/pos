import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../widgets/common/empty_view.dart';

/// Route is ready (RoutePaths.forgotPassword). Build the form here and put
/// its widgets in `widgets/forgot_password/`.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.resetPassword)),
      body: const EmptyView(
        icon: Icons.lock_reset_rounded,
        message: AppStrings.comingSoon,
      ),
    );
  }
}
