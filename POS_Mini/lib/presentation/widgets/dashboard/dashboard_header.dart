import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// Gradient greeting card: "Good morning" + name, today's date and avatar.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.userName});

  final String userName;

  static const List<String> _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final now = DateTime.now();
    final date = '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]} ${now.year}';
    final initial = userName.isEmpty ? '?' : userName[0].toUpperCase();

    return Container(
      padding: EdgeInsets.all(dimens.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(dimens.radius * 2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.tertiary],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting(now.hour)},',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  userName.isEmpty ? 'Welcome' : userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: dimens.sm),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: colors.onPrimary.withValues(alpha: 0.85)),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 26,
            backgroundColor: colors.onPrimary.withValues(alpha: 0.2),
            child: Text(
              initial,
              style: context.textTheme.titleLarge?.copyWith(color: colors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
