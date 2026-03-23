import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/scaffold/navigation_config.dart';
import 'package:mollar_tpv/app/scaffold/navigation_state.dart';
import 'package:mollar_tpv/core/design_system/organisms/mollar_side_rail.dart';
import 'package:provider/provider.dart';

/// App-level scaffold wrapping content with side rail navigation.
///
/// Manages side rail state (expanded/collapsed), persists it to storage,
/// and provides route-aware highlighting for active nav items.
class AppScaffold extends StatefulWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  late final NavigationState _navigationState;

  @override
  void initState() {
    super.initState();
    _navigationState = NavigationState();
    unawaited(_navigationState.loadState());
  }

  @override
  void dispose() {
    _navigationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NavigationState>.value(
      value: _navigationState,
      child: _ScaffoldContent(child: widget.child),
    );
  }
}

/// Inner widget that rebuilds when navigation state changes.
class _ScaffoldContent extends StatelessWidget {
  const _ScaffoldContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<NavigationState>();

    return _RouteAwareScaffold(
      navState: navState,
      child: child,
    );
  }
}

/// Watches the GoRouter location and displays the scaffold accordingly.
class _RouteAwareScaffold extends StatefulWidget {
  const _RouteAwareScaffold({
    required this.navState,
    required this.child,
  });

  final NavigationState navState;
  final Widget child;

  @override
  State<_RouteAwareScaffold> createState() => _RouteAwareScaffoldState();
}

class _RouteAwareScaffoldState extends State<_RouteAwareScaffold> {
  late GoRouter _router;
  String _currentLocation = '/';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newRouter = GoRouter.maybeOf(context);
    if (newRouter != null) {
      _router = newRouter;
      _currentLocation = _router.routeInformationProvider.value.uri.path;
      _router.routeInformationProvider.addListener(_onLocationChanged);
    }
  }

  void _onLocationChanged() {
    if (mounted) {
      setState(() {
        _currentLocation =
            _router.routeInformationProvider.value.uri.path;
      });
    }
  }

  @override
  void dispose() {
    _router.routeInformationProvider.removeListener(_onLocationChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    return Scaffold(
      body: Row(
        children: [
          MollarSideRail(
            items: navigationItems,
            currentLocation: _currentLocation,
            isExpanded: widget.navState.isExpanded,
            onToggleExpanded: widget.navState.toggleExpanded,
            onNavigate: (routeName) {
              if (router != null) {
                final item = navigationItems
                    .firstWhere((i) => i.routeName == routeName);
                router.go(item.route);
              }
            },
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
