import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/environment.dart';
import 'core/di/injection.dart';
import 'core/utils/app_bloc_observer.dart';
import 'presentation/blocs/auth/auth_bloc.dart';

/// Server is chosen in core/config/environment.dart (AppConfig.current).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Dependency injection (storage, network, repositories, blocs)
  await initDependencies();

  // 2. Bloc logging (dev/staging only)
  if (AppConfig.enableLogging) Bloc.observer = const AppBlocObserver();

  // 3. Check the saved session; the router shows Splash until it's done.
  sl<AuthBloc>().add(const AuthStatusChecked());

  runApp(const PosMiniApp());
}
