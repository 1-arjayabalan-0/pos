import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';
import 'bottom_nav_config.dart';
import 'bottom_nav_item.dart';
import 'create_bill_button.dart';

/// Semi-dynamic bottom bar: Bar A on the Dashboard, Bar B elsewhere
/// (see [BottomNavConfig]). Layout: item | item | (+) | item | item,
/// all five the same height and aligned in one row.
///
/// - Switching between Bar A and Bar B cross-fades the items.
/// - Wrapped in a RepaintBoundary: page content repainting (scrolling,
///   animations) never repaints the bar, and vice versa.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.location,
    required this.onItemTap,
    required this.onCreateBill,
  });

  /// Bar height, without the phone's bottom inset.
  static const double barHeight = 68;

  /// Current route path, e.g. /master/items.
  final String location;
  final ValueChanged<BottomNavItemData> onItemTap;
  final VoidCallback onCreateBill;

  @override
  Widget build(BuildContext context) {
    final items = BottomNavConfig.forLocation(location);
    final isDashboardBar = identical(items, BottomNavConfig.dashboardBar);
    final colors = context.colors;

    Widget slot(BottomNavItemData item) => Expanded(
          child: BottomNavItem(
            item: item,
            selected: item.isSelected(location),
            onTap: () {
              HapticFeedback.selectionClick();
              onItemTap(item);
            },
          ),
        );

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: barHeight,
            child: Row(
              children: [
                // Items cross-fade when switching Bar A <-> Bar B;
                // the (+) in the middle stays put.
                Expanded(
                  flex: 2,
                  child: _AnimatedPair(
                    key: ValueKey('left-$isDashboardBar'),
                    children: [slot(items[0]), slot(items[1])],
                  ),
                ),
                Expanded(child: Center(child: CreateBillButton(onPressed: onCreateBill))),
                Expanded(
                  flex: 2,
                  child: _AnimatedPair(
                    key: ValueKey('right-$isDashboardBar'),
                    children: [slot(items[2]), slot(items[3])],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two bar items that fade/slide in when the bar switches (A <-> B).
class _AnimatedPair extends StatelessWidget {
  const _AnimatedPair({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 10), child: child),
      ),
      child: Row(children: children),
    );
  }
}
