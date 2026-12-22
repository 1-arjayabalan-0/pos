import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../widgets/common/empty_view.dart';

/// Route is ready (RoutePaths.register). Build the form here and put
/// its widgets in `widgets/register/`.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.newRegistration)),
      body: const EmptyView(
        icon: Icons.person_add_alt_1_rounded,
        message: AppStrings.comingSoon,
      ),
    );
  }
}
