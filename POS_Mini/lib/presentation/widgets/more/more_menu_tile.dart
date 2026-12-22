import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// One row in the More menu.
class MoreMenuTile extends StatelessWidget {
  const MoreMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? context.colors.error : context.colors.onSurface;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: context.textTheme.bodyLarge?.copyWith(color: color)),
      trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right_rounded)),
      onTap: onTap,
    );
  }
}
