import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart' show DeviceRole;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/dev/dev_seed_page.dart';
import 'package:mollar_tpv/src/logger/logging_navigator_observer.dart';
import 'package:mollar_tpv/src/preferences/app_preferences.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

/// Wraps a widget in a [NoTransitionPage] to disable route animations.
Page<void> _noTransition(GoRouterState state, Widget child) {
  return NoTransitionPage<void>(key: state.pageKey, child: child);
}

abstract final class AppRouter {
  static late final GoRouter router;

  /// Initializes the router with the [OnboardingGuard].
  ///
  /// Must be called after [initDependencies] and [guard.check()].
  static void init(OnboardingGuard guard, {required EnvironmentConfig config}) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: guard,
      observers: [LoggingNavigatorObserver()],
      redirect: (context, state) {
        final location = state.matchedLocation;
        final onSettings = location.startsWith(SettingsRoutes.basePath);
        final onDevSeed = location == '/dev-seed';

        if (!guard.isConfigured && !onSettings && !onDevSeed) {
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
                    state.total,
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
        GoRoute(
          path: ClientRoutes.basePath,
          name: ClientRoutes.baseName,
          pageBuilder: (context, state) => _noTransition(
            state,
            BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientListPage(),
            ),
          ),
        ),
        GoRoute(
          path: ClientRoutes.selectPath,
          name: ClientRoutes.selectName,
          pageBuilder: (context, state) => _noTransition(
            state,
            BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientPickerPage(),
            ),
          ),
        ),

        // --- Feature: Settings ---
        GoRoute(
          path: SettingsRoutes.basePath,
          name: SettingsRoutes.settingsName,
          pageBuilder: (context, state) {
            final prefs = context.read<AppPreferences>();
            return _noTransition(
              state,
              ListenableBuilder(
                listenable: prefs,
                builder: (context, _) => SettingsHubPage(
                  themeMode: prefs.themeMode,
                  locale: prefs.locale,
                  onThemeModeChanged: prefs.setThemeMode,
                  onLocaleChanged: prefs.setLocale,
                  supportedLocales:
                      AppLocalizations.supportedLocales.toList(),
                ),
              ),
            );
          },
          routes: [
            GoRoute(
              path: SettingsRoutes.businessPath,
              name: SettingsRoutes.businessName,
              pageBuilder: (context, state) => _noTransition(
                state,
                BlocProvider(
                  create: (_) => GetIt.instance<BusinessSettingsBloc>()
                    ..add(const BusinessSettingsLoadRequested()),
                  child: BlocListener<BusinessSettingsBloc,
                      BusinessSettingsState>(
                    listenWhen: (previous, current) =>
                        current is BusinessSettingsSaved,
                    listener: (context, state) {
                      GetIt.instance<OnboardingGuard>().markConfigured();
                    },
                    child: const BusinessSettingsPage(),
                  ),
                ),
              ),
            ),

            // --- Settings: Device Management ---
            GoRoute(
              path: 'devices',
              name: 'settings-devices',
              pageBuilder: (context, state) => _noTransition(
                state,
                DeviceManagementPage(
                  devices: const [],
                  pairingCode: null,
                  onRoleChanged: (_, __) {},
                  onRevoke: (_) {},
                  onRefreshPairingCode: () {},
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
