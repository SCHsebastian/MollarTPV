import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';

/// A [BlocObserver] that logs every event dispatched to any BLoC.
///
/// Set once in bootstrap via `Bloc.observer = LoggingBlocObserver()`.
/// All BLoCs and Cubits in the app are automatically logged.
///
/// **Android analogy:** Like a global ViewModel event interceptor.
class LoggingBlocObserver extends BlocObserver {
  static const _tag = 'Bloc';

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    final blocName = bloc.runtimeType.toString();
    final eventName = event.runtimeType.toString();
    AppLogger.instance.info('$blocName <- $eventName', tag: _tag);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    final blocName = bloc.runtimeType.toString();
    AppLogger.instance.error(
      '$blocName error',
      tag: _tag,
      error: error,
      stack: stackTrace,
    );
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    final blocName = bloc.runtimeType.toString();
    final eventName = transition.event.runtimeType.toString();
    AppLogger.instance.debug(
      '$blocName $eventName -> ${transition.nextState.runtimeType}',
      tag: _tag,
    );
  }
}
