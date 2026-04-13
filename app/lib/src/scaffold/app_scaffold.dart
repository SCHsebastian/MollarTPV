import 'dart:async';

import 'package:feature_invoice/feature_invoice.dart';
import 'package:flutter/material.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/router/app_router.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_tpv/src/scaffold/navigation_config.dart';
import 'package:mollar_tpv/src/scaffold/navigation_state.dart';
import 'package:mollar_tpv/src/services/startup_chain_verifier.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';
import 'package:provider/provider.dart';

/// App-level scaffold wrapping content with side rail navigation.
///
/// Manages side rail state (expanded/collapsed), persists it to storage,
/// and provides route-aware highlighting for active nav items.
///
/// Because this widget lives inside MaterialApp.router's `builder`,
/// GoRouter is NOT available via context here — we use the
/// [AppRouter.router] singleton directly instead.
class AppScaffold extends StatefulWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  late final NavigationState _navigationState;
  String _currentLocation = '/';

  @override
  void initState() {
    super.initState();
    _navigationState = NavigationState();
    unawaited(_navigationState.loadState());

    // Read the initial location and listen for changes.
    _currentLocation =
        AppRouter.router.routeInformationProvider.value.uri.path;
    AppRouter.router.routeInformationProvider
        .addListener(_onLocationChanged);

    // Configure AEAT cert, verify hash chains, and start submission queue.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initAeatAndVerify());
    });
  }

  Future<void> _initAeatAndVerify() async {
    // 1. Configure Dio with AEAT TLS client certificate (optional in dev).
    try {
      final certService = sl<AeatCertificateService>();
      await certService.configureDio(sl<MollarDio>().dio);
    } catch (e) {
      AppLogger.instance.warning(
        'AEAT cert not loaded (dev/test): $e',
        tag: 'AppScaffold',
      );
    }

    // 2. Start the submission queue (now with cert-configured Dio).
    sl<SubmissionQueueManager>().start();

    // 3. Verify hash chains.
    await _verifyHashChains();

    // 4. Load device ID and start sync engine.
    await _initSyncEngine();
  }

  Future<void> _initSyncEngine() async {
    final deviceId = await sl<DeviceIdService>().load();
    // DeviceEnrollmentGuard blocks routing until a deviceId is stored,
    // so null here means the app is rendering before the guard redirected —
    // safe to skip; the guard will route to /device-enrollment.
    if (deviceId == null) return;
    await sl<SyncEngineInitializer>()
        .initialize(DeviceId.fromTrusted(deviceId));
  }

  Future<void> _verifyHashChains() async {
    final verifier = sl<StartupChainVerifier>();
    final brokenChains = await verifier.verify();
    if (brokenChains.isNotEmpty && mounted) {
      final count = brokenChains.length;
      unawaited(showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.hashChainWarningTitle),
          content: Text(
            dialogContext.l10n.hashChainWarningBody(count.toString()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.l10n.ok),
            ),
          ],
        ),
      ));
    }
  }

  void _onLocationChanged() {
    if (mounted) {
      setState(() {
        _currentLocation =
            AppRouter.router.routeInformationProvider.value.uri.path;
      });
    }
  }

  @override
  void dispose() {
    AppRouter.router.routeInformationProvider
        .removeListener(_onLocationChanged);
    _navigationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NavigationState>.value(
      value: _navigationState,
      // TODO(multi-device): re-enable SyncStatusBloc when LAN sync is ready
      child: _ScaffoldBody(
        currentLocation: _currentLocation,
        child: widget.child,
      ),
    );
  }
}

/// Inner widget that rebuilds when navigation state changes.
class _ScaffoldBody extends StatelessWidget {
  const _ScaffoldBody({
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static int _selectedIndex(List<SideRailItem> items, String location) {
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.route == '/') {
        if (location == '/') return i;
      } else if (location == item.route ||
          location.startsWith('${item.route}/')) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<NavigationState>();
    final guard = context.watch<OnboardingGuard>();

    // During onboarding, show only the page content (no nav rail).
    if (!guard.isConfigured) {
      return Scaffold(body: SafeArea(child: child));
    }

    final items = navigationItems(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          // ── Wide: left side rail ───────────────────────────────────────
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  MollarSideRail(
                    items: items,
                    currentLocation: currentLocation,
                    isExpanded: navState.isExpanded,
                    onToggleExpanded: navState.toggleExpanded,
                    onNavigate: (routeName) {
                      final item =
                          items.firstWhere((i) => i.routeName == routeName);
                      AppRouter.router.go(item.route);
                    },
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        // TODO(multi-device): re-enable SyncStatusIndicator
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // ── Narrow: bottom NavigationBar ─────────────────────────────────
        final selectedIdx = _selectedIndex(items, currentLocation);
        return Scaffold(
          body: SafeArea(child: child),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIdx,
            onDestinationSelected: (i) =>
                AppRouter.router.go(items[i].route),
            destinations: items
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
