import 'package:flutter/widgets.dart';
import 'package:mollar_core/mollar_core.dart';

/// A [NavigatorObserver] that logs route changes via [AppLogger].
///
/// Add this to your [GoRouter]'s `observers` list to get automatic
/// navigation logging in the console during development.
///
/// **Android analogy:** Similar to logging `onActivityStarted` / `onFragmentResumed`.
class LoggingNavigatorObserver extends NavigatorObserver {
  static const _tag = 'Navigation';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    AppLogger.instance.info(
      '-> ${_routeName(route)}',
      tag: _tag,
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    AppLogger.instance.info(
      '<- ${_routeName(route)} (back to ${_routeName(previousRoute)})',
      tag: _tag,
    );
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    AppLogger.instance.info(
      '<-> ${_routeName(oldRoute)} -> ${_routeName(newRoute)}',
      tag: _tag,
    );
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    AppLogger.instance.debug(
      'x ${_routeName(route)} removed',
      tag: _tag,
    );
  }

  String _routeName(Route<dynamic>? route) {
    if (route == null) return '?';
    return route.settings.name ?? route.settings.toString();
  }
}
