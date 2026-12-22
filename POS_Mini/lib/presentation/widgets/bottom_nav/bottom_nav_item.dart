import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';
import 'bottom_nav_config.dart';

/// A single item in the bottom bar.
/// Selected: pill background grows in, icon turns filled and pops slightly.
class BottomNavItem extends StatelessWidget {
  const BottomNavItem({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final BottomNavItemData item;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: _duration,
              curve: Curves.easeOutCubic,
              width: selected ? 52 : 36,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? colors.primaryContainer : colors.primaryContainer.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedScale(
                scale: selected ? 1.1 : 1.0,
                duration: _duration,
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: _duration,
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    key: ValueKey(selected),
                    color: color,
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: _duration,
              style: (context.textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
