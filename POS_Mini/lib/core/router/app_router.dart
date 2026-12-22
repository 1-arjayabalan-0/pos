import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/bill/create_bill_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/katha/katha_screen.dart';
import '../../presentation/screens/master/master_screen.dart';
import '../../presentation/screens/more/more_screen.dart';
import '../../presentation/screens/section/section_create_screen.dart';
import '../../presentation/screens/shell/main_shell_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/stock/stock_screen.dart';
import 'app_modules.dart';
import 'route_names.dart';

/// All routes + auth guard in one place.
///
/// HOW THE BOTTOM BAR WORKS
/// - Routes inside the ShellRoute = view screens  -> bottom bar SHOWN.
/// - Routes with `parentNavigatorKey: _rootKey` = create/edit screens
///   -> open on top of everything, bottom bar HIDDEN.
///
/// TRANSITIONS
/// - Bottom-bar screens: quick fade + slight zoom.
/// - Section tabs (Master/Katha/Stock): the page stays, only the content
///   animates (SectionSwitcher) and the tab pill slides.
/// - Create screens: slide up from the bottom.
class AppRouter {
  AppRouter(this._authBloc);

  final AuthBloc _authBloc;

  static final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

  late final GoRouter router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: _StreamListenable(
      _authBloc.stream.map((s) => s.status).distinct(),
    ),
    redirect: _redirect,
    routes: [
      // ---------- Before login (no bar) ----------
      GoRoute(path: RoutePaths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: RoutePaths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: RoutePaths.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: RoutePaths.register, builder: (_, _) => const RegisterScreen()),

      // ---------- Main view screens (bar SHOWN) ----------
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) => MainShellScreen(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: RoutePaths.dashboard,
            pageBuilder: (_, state) => _tabPage(state.pageKey, const DashboardScreen()),
          ),
          ..._moduleRoutes(AppModules.master, (s) => MasterScreen(section: s)),
          ..._moduleRoutes(AppModules.katha, (s) => KathaScreen(section: s)),
          ..._moduleRoutes(AppModules.stock, (s) => StockScreen(section: s)),
          GoRoute(
            path: RoutePaths.more,
            pageBuilder: (_, state) => _tabPage(state.pageKey, const MoreScreen()),
          ),
        ],
      ),

      // ---------- Create / edit screens (bar HIDDEN) ----------
      GoRoute(
        path: RoutePaths.createBill,
        parentNavigatorKey: _rootKey,
        pageBuilder: (_, state) => _createPage(state.pageKey, const CreateBillScreen()),
      ),
    ],
  );

  /// Routes for a module with section tabs:
  /// - `/<module>`                  -> redirects to the first section
  /// - `/<module>/<section>`        -> view screen (bar shown)
  /// - `/<module>/<section>/create` -> create screen (bar hidden)
  static List<RouteBase> _moduleRoutes(
    AppModule module,
    Widget Function(ModuleSection section) screen,
  ) {
    return [
      GoRoute(
        path: module.basePath,
        redirect: (_, _) => module.sectionPath(module.firstSection),
      ),
      GoRoute(
        path: '${module.basePath}/:section',
        // Same page key for every section: switching tabs updates the page
        // in place (tabs + content animate) instead of rebuilding it.
        pageBuilder: (_, state) => _tabPage(
          ValueKey(module.basePath),
          screen(module.section(state.pathParameters['section'])),
        ),
        routes: [
          GoRoute(
            path: 'create',
            parentNavigatorKey: _rootKey,
            pageBuilder: (_, state) => _createPage(
              state.pageKey,
              SectionCreateScreen(
                module: module,
                section: module.section(state.pathParameters['section']),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  /// Bottom-bar screens: quick fade with a slight zoom-in.
  static Page<void> _tabPage(LocalKey key, Widget child) => CustomTransitionPage<void>(
        key: key,
        child: child,
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 0.97, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      );

  /// Create screens: slide up from the bottom, like a sheet.
  static Page<void> _createPage(LocalKey key, Widget child) => CustomTransitionPage<void>(
        key: key,
        child: child,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
        },
      );

  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final onSplash = location == RoutePaths.splash;
    final onPublic = RoutePaths.public.contains(location);

    return switch (_authBloc.state.status) {
      AuthStatus.unknown => onSplash ? null : RoutePaths.splash,
      // Logged out: login, forgot password and register are allowed.
      AuthStatus.unauthenticated => onPublic ? null : RoutePaths.login,
      // Logged in: start at the Dashboard.
      AuthStatus.authenticated => (onSplash || onPublic) ? RoutePaths.dashboard : null,
    };
  }
}

/// Turns a Stream into a Listenable for go_router's refreshListenable.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
