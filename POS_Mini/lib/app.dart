import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/connectivity/connectivity_cubit.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/app_strings.dart';
import 'core/di/injection.dart';
import 'core/responsive/responsive.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/widgets/common/app_snackbar.dart';
import 'presentation/widgets/common/offline_banner.dart';

class PosMiniApp extends StatelessWidget {
  const PosMiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    // App-wide blocs live in DI as singletons; .value so they aren't closed here.
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<ConnectivityCubit>.value(value: sl<ConnectivityCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          routerConfig: sl<AppRouter>().router,
          scaffoldMessengerKey: AppSnackbar.messengerKey,
          themeMode: themeMode,
          theme: AppTheme.light(DeviceType.mobile),
          darkTheme: AppTheme.dark(DeviceType.mobile),
          builder: (context, child) => _AppShell(child: child!),
        ),
      ),
    );
  }
}

/// Wraps every screen:
/// - swaps in the theme for the current screen size (fonts, spacing adapt)
/// - limits the system font scale so layouts don't break
/// - shows the offline banner
/// - shows "session expired" when logged out automatically
class _AppShell extends StatelessWidget {
  const _AppShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final deviceType = context.deviceType;

    return Theme(
      data: AppTheme.of(brightness, deviceType),
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: AppConstants.minTextScale,
        maxScaleFactor: AppConstants.maxTextScale,
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) => curr.sessionExpired && !prev.sessionExpired,
          listener: (_, _) => AppSnackbar.error(AppStrings.sessionExpired),
          child: Column(
            children: [
              Expanded(child: child),
              const OfflineBanner(),
            ],
          ),
        ),
      ),
    );
  }
}
