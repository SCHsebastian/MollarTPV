import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_sync/mollar_sync.dart' show DeviceInfo;
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/dev/dev_seed_page.dart';
import 'package:mollar_tpv/src/device_enrollment/device_enrollment_page.dart';
import 'package:mollar_tpv/src/device_enrollment/initial_sync_page.dart';
import 'package:mollar_tpv/src/device_enrollment/use_cases/enroll_as_terminal_use_case.dart';
import 'package:mollar_tpv/src/logger/logging_navigator_observer.dart';
import 'package:mollar_tpv/src/preferences/app_preferences.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_tpv/src/sync/sync_engine_initializer.dart';

/// Wraps a widget in a [NoTransitionPage] to disable route animations.
Page<void> _noTransition(GoRouterState state, Widget child) {
  return NoTransitionPage<void>(key: state.pageKey, child: child);
}

abstract final class AppRouter {
  static late final GoRouter router;

  /// Initializes the router with the [OnboardingGuard].
  ///
  /// Must be called after [initDependencies] and [guard.check()].
  static void init(
    OnboardingGuard guard,
    DeviceEnrollmentGuard deviceEnrollmentGuard, {
    required EnvironmentConfig config,
  }) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: Listenable.merge([deviceEnrollmentGuard, guard]),
      observers: [LoggingNavigatorObserver()],
      redirect: (context, state) {
        final location = state.matchedLocation;
        final onEnrollment = location.startsWith('/device-enrollment');
        final onSettings = location.startsWith(SettingsRoutes.basePath);
        final onDevSeed = location == '/dev-seed';

        // Step 1: device must choose a role before anything else.
        if (!deviceEnrollmentGuard.isEnrolled && !onEnrollment && !onDevSeed) {
          return '/device-enrollment';
        }

        // Step 2: business config must be saved (existing onboarding logic).
        if (!guard.isConfigured && !onSettings && !onDevSeed && !onEnrollment) {
          if (config.environment == AppEnvironment.dev) {
            return '/dev-seed';
          }
          return '${SettingsRoutes.basePath}/${SettingsRoutes.businessPath}';
        }

        return null;
      },
      routes: [
        // --- Dev: Seed screen (dev mode only) ---
        if (config.environment == AppEnvironment.dev)
          GoRoute(
            path: '/dev-seed',
            name: 'devSeed',
            pageBuilder: (context, state) => _noTransition(
              state,
              BlocProvider(
                create: (_) => GetIt.instance<DevSeedBloc>(),
                child: const DevSeedPage(),
              ),
            ),
          ),

        // --- Feature: POS (main screen) ---
        GoRoute(
          path: '/',
          name: 'pos',
          pageBuilder: (context, state) => _noTransition(
            state,
            MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
                BlocProvider.value(
                  value: GetIt.instance<CartBloc>(),
                ),
              ],
              child: BlocListener<CartBloc, CartState>(
                listenWhen: (prev, curr) =>
                    curr.showPaymentSheet && !prev.showPaymentSheet,
                listener: (context, state) async {
                  // Wait for end of frame so the narrow-layout cart
                  // modal can pop before we push the payment sheet.
                  // Without this, the cart listener's pop() removes
                  // the payment sheet instead of the cart.
                  await WidgetsBinding.instance.endOfFrame;
                  if (!context.mounted) return;
                  final payments = await PaymentBottomSheet.show(
                    context,
                    state.total.value,
                  );
                  if (!context.mounted) return;
                  if (payments != null && payments.isNotEmpty) {
                    context
                        .read<CartBloc>()
                        .add(CartPaymentConfirmed(payments: payments));
                  } else {
                    context
                        .read<CartBloc>()
                        .add(const CartPaymentDismissed());
                  }
                },
                child: const PosPage(),
              ),
            ),
          ),
        ),

        // --- Feature: Invoice (history) ---
        ...InvoiceRoutes.routes,

        // --- Feature: Catalog ---
        ...CatalogRoutes.routes,

        // --- Feature: Client ---
        ...ClientRoutes.routes,

        // --- Device Enrollment (first-launch only) ---
        GoRoute(
          path: '/device-enrollment',
          name: 'deviceEnrollment',
          pageBuilder: (context, state) => _noTransition(
            state,
            const DeviceEnrollmentPage(),
          ),
          routes: [
            GoRoute(
              path: 'pairing',
              name: 'deviceEnrollmentPairing',
              pageBuilder: (context, state) => _noTransition(
                state,
                PairingPage(
                  onPaired: (DeviceInfo deviceInfo) async {
                    final result =
                        await GetIt.instance<EnrollAsTerminalUseCase>()(
                      deviceInfo,
                    );
                    await result.fold(
                      (failure) async => AppLogger.instance.warning(
                        'Terminal enrolment failed: $failure',
                        tag: 'AppRouter',
                      ),
                      (deviceId) async {
                        await GetIt.instance<SyncEngineInitializer>()
                            .initialize(deviceId);
                        AppRouter.router.go('/device-enrollment/syncing');
                      },
                    );
                  },
                ),
              ),
            ),
            GoRoute(
              path: 'syncing',
              name: 'deviceEnrollmentSyncing',
              pageBuilder: (context, state) => _noTransition(
                state,
                const InitialSyncPage(),
              ),
            ),
          ],
        ),

        // --- Feature: Settings ---
        ...SettingsRoutes.routes(
          hubBuilder: (context) {
            final prefs = context.read<AppPreferences>();
            return ListenableBuilder(
              listenable: prefs,
              builder: (context, _) => SettingsHubPage(
                themeMode: prefs.themeMode,
                locale: prefs.locale,
                onThemeModeChanged: prefs.setThemeMode,
                onLocaleChanged: prefs.setLocale,
                supportedLocales: AppLocalizations.supportedLocales.toList(),
              ),
            );
          },
          onBusinessSaved: () =>
              GetIt.instance<OnboardingGuard>().markConfigured(),
          onPaired: (_) {
            // Pairing from Settings (device already enrolled) — no-op.
            // First-launch pairing is handled by /device-enrollment/pairing.
          },
        ),
      ],
    );
  }
}
