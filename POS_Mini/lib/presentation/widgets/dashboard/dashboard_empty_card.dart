import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// Small "nothing here yet" card used inside Dashboard sections.
class DashboardEmptyCard extends StatelessWidget {
  const DashboardEmptyCard({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    return Container(
      padding: EdgeInsets.all(dimens.lg),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(dimens.radius * 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: context.colors.outline),
          SizedBox(width: dimens.md),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
