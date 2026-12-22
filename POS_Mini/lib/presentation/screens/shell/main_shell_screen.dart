import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/router/route_names.dart';
import '../../widgets/bottom_nav/app_bottom_nav_bar.dart';
import '../../widgets/bottom_nav/bottom_bar_space.dart';
import '../../widgets/common/app_snackbar.dart';

/// Wraps every main (view) screen and shows the bottom bar.
///
/// Create/edit screens are NOT inside this shell, so they get no bar.
/// Back button: main screen -> Dashboard; Dashboard -> press twice to exit.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, required this.location, required this.child});

  /// Current route path, used to pick Bar A / Bar B and the highlight.
  final String location;
  final Widget child;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const Duration _exitWindow = Duration(seconds: 2);
  DateTime? _lastBackPress;

  bool get _onDashboard => widget.location == RoutePaths.dashboard;

  void _onBackPressed(bool didPop, Object? result) {
    if (didPop) return;

    if (!_onDashboard) {
      context.go(RoutePaths.dashboard);
      return;
    }

    final now = DateTime.now();
    final pressedRecently =
        _lastBackPress != null && now.difference(_lastBackPress!) < _exitWindow;
    if (pressedRecently) {
      SystemNavigator.pop();
    } else {
      _lastBackPress = now;
      AppSnackbar.info(AppStrings.pressBackToExit);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBackPressed,
      child: Scaffold(
        // Page draws behind the bar, so the raised (+) floats over content.
        // Pages get the bar's height as bottom padding (lists, FABs, SafeArea).
        extendBody: true,
        body: BottomBarSpace(
          height: AppBottomNavBar.barHeight,
          child: widget.child,
        ),
        bottomNavigationBar: AppBottomNavBar(
          location: widget.location,
          onItemTap: (item) => context.go(item.path),
          onCreateBill: () => context.push(RoutePaths.createBill),
        ),
      ),
    );
  }
}
