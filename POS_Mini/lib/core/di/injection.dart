import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/mock/auth_mock_data_source.dart';
import '../../data/datasources/remote/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/login/login_bloc.dart';
import '../config/environment.dart';
import '../connectivity/connectivity_cubit.dart';
import '../network/api_service.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../router/app_router.dart';
import '../storage/auth_storage.dart';
import '../storage/local_storage.dart';
import '../storage/session_manager.dart';
import '../theme/theme_cubit.dart';

/// Service locator. Use `sl<T>()` to get a dependency.
final GetIt sl = GetIt.instance;

/// Registers everything once at startup (called from main.dart).
///
/// Rules:
/// - registerLazySingleton: created on first use, then shared
///   (services, data sources, repositories, use cases, app-wide blocs).
/// - registerFactory: a NEW instance every time (screen blocs), so each
///   screen starts with a clean state and its bloc is closed with it.
///
/// Adding a feature? Copy `_initAuth` into `_initYourFeature`.
Future<void> initDependencies() async {
  await _initCore();
  _initAuth();
  _initApp();
}

Future<void> _initCore() async {
  // External packages
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage())
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<InternetConnection>(InternetConnection.new);

  // Storage: AuthStorage loads the saved session before the app starts.
  final authStorage = AuthStorage(sl());
  await authStorage.init();
  sl
    ..registerSingleton<AuthStorage>(authStorage)
    ..registerLazySingleton<LocalStorage>(() => LocalStorage(sl()))
    ..registerLazySingleton<SessionManager>(
      SessionManager.new,
      dispose: (s) => s.dispose(),
    );

  // Network
  sl
    ..registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(connectivity: sl(), internetConnection: sl()),
      dispose: (n) => n.dispose(),
    )
    ..registerLazySingleton<Dio>(
      () => DioClient.create(
        networkInfo: sl(),
        authStorage: sl(),
        sessionManager: sl(),
      ),
    )
    ..registerLazySingleton<ApiService>(() => ApiService(sl()));
}

void _initAuth() {
  sl
    // Data sources
    // Mock mode: fake API, no backend needed (AppConfig.useMockData).
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AppConfig.useMockData
          ? const AuthMockDataSource()
          : AuthRemoteDataSourceImpl(sl()),
    )
    // Repositories
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), authStorage: sl()),
    )
    // Use cases
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(sl()))
    // Blocs
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(getCurrentUser: sl(), logout: sl(), sessionManager: sl()),
      dispose: (b) => b.close(),
    )
    ..registerFactory<LoginBloc>(() => LoginBloc(sl()));
}

void _initApp() {
  sl
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(sl()), dispose: (c) => c.close())
    ..registerLazySingleton<ConnectivityCubit>(
      () => ConnectivityCubit(sl()),
      dispose: (c) => c.close(),
    )
    ..registerLazySingleton<AppRouter>(() => AppRouter(sl()));
}
