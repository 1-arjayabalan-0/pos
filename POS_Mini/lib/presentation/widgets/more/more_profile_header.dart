import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';
import '../../blocs/auth/auth_bloc.dart';

/// Logged-in user's name and email at the top of the More screen.
class MoreProfileHeader extends StatelessWidget {
  const MoreProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'User';
    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.all(dimens.lg),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: context.colors.primaryContainer,
            child: Text(
              name[0].toUpperCase(),
              style: context.textTheme.titleLarge?.copyWith(color: context.colors.onPrimaryContainer),
            ),
          ),
          SizedBox(width: dimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.textTheme.titleMedium),
                if (user != null && user.mobile.isNotEmpty)
                  Text(
                    user.mobile,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
