import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// Section heading on the Dashboard, with an optional "View all" style action.
class DashboardSectionTitle extends StatelessWidget {
  const DashboardSectionTitle({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: context.textTheme.titleMedium)),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}
