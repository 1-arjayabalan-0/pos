import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/more/more_menu_tile.dart';
import '../../widgets/more/more_profile_header.dart';
import '../../widgets/more/theme_mode_selector.dart';

/// More: profile, settings and logout (bottom bar shown).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    final confirmed = await AppDialog.confirm(
      context,
      title: AppStrings.logout,
      message: AppStrings.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (confirmed) authBloc.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.more)),
      body: ListView(
        children: [
          const MoreProfileHeader(),
          const Divider(),
          MoreMenuTile(
            icon: Icons.pin_outlined,
            title: AppStrings.changePin,
            onTap: () => AppSnackbar.info(AppStrings.comingSoon),
          ),
          const ThemeModeSelector(),
          const Divider(),
          MoreMenuTile(
            icon: Icons.logout_rounded,
            title: AppStrings.logout,
            isDestructive: true,
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
