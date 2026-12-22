import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import 'fade_slide_in.dart';

/// Shown when a list has no items. Animates in, and stays clear of the
/// bottom bar automatically (SafeArea).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.title,
    this.message = AppStrings.noData,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String? title;
  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(dimens.xl),
          child: FadeSlideIn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(dimens.lg),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primaryContainer.withValues(alpha: 0.55),
                  ),
                  child: Icon(icon, size: dimens.iconSize * 2, color: colors.primary),
                ),
                SizedBox(height: dimens.lg),
                if (title != null) ...[
                  Text(title!, textAlign: TextAlign.center, style: context.textTheme.titleMedium),
                  SizedBox(height: dimens.xs),
                ],
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                if (action != null) ...[SizedBox(height: dimens.lg), action!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
