import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_logger.dart';

/// Logs every bloc transition and error. Only registered when logging is on.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onTransition(Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    super.onTransition(bloc, transition);
    AppLogger.debug('${bloc.runtimeType}: ${transition.event.runtimeType} '
        '-> ${transition.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error('${bloc.runtimeType} error', error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
