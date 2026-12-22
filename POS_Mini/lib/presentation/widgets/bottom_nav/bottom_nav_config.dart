import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';

/// One item of the bottom bar.
class BottomNavItemData {
  const BottomNavItemData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;

  /// Highlighted when the current location is this path or a sub-path
  /// (e.g. Master stays highlighted on /master/customers).
  bool isSelected(String location) =>
      location == path || location.startsWith('$path/');
}

/// Which bar to show where. The center (+) Create Bill button is always in
/// the middle, so each bar lists 4 items: 2 left, 2 right.
abstract final class BottomNavConfig {
  static const _dashboard = BottomNavItemData(
    label: AppStrings.dashboard,
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    path: RoutePaths.dashboard,
  );
  static const _master = BottomNavItemData(
    label: AppStrings.master,
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2_rounded,
    path: RoutePaths.master,
  );
  static const _katha = BottomNavItemData(
    label: AppStrings.katha,
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    path: RoutePaths.katha,
  );
  static const _stock = BottomNavItemData(
    label: AppStrings.stock,
    icon: Icons.warehouse_outlined,
    selectedIcon: Icons.warehouse_rounded,
    path: RoutePaths.stock,
  );
  static const _more = BottomNavItemData(
    label: AppStrings.more,
    icon: Icons.more_horiz_rounded,
    selectedIcon: Icons.more_horiz_rounded,
    path: RoutePaths.more,
  );

  /// Bar A: on the Dashboard  ->  Master | Katha | (+) | Stock | More
  static const List<BottomNavItemData> dashboardBar = [_master, _katha, _stock, _more];

  /// Bar B: everywhere else  ->  Dashboard | Master | (+) | Katha | More
  static const List<BottomNavItemData> defaultBar = [_dashboard, _master, _katha, _more];

  static List<BottomNavItemData> forLocation(String location) =>
      location == RoutePaths.dashboard ? dashboardBar : defaultBar;
}
