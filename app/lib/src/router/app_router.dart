import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

abstract final class AppRouter {
  static late final GoRouter router;

  /// Initializes the router with the [OnboardingGuard].
  ///
  /// Must be called after [initDependencies] and [guard.check()].
  static void init(OnboardingGuard guard) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: guard,
      redirect: (context, state) {
        final onSettings =
            state.matchedLocation == SettingsRoutes.basePath;

        if (!guard.isConfigured && !onSettings) {
          return SettingsRoutes.basePath;
        }
        return null;
      },
      routes: [
        // --- Feature: POS (main screen) ---
        GoRoute(
          path: '/',
          name: 'pos',
          builder: (context, state) {
            return MultiBlocProvider(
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
              child: const PosPage(),
            );
          },
        ),

        // --- Feature: Invoice (history) ---
        ...InvoiceRoutes.routes,

        // --- Feature: Catalog ---
        ...CatalogRoutes.routes,

        // --- Feature: Client (picker for F1 invoices) ---
        GoRoute(
          path: ClientRoutes.selectPath,
          name: ClientRoutes.selectName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<ClientBloc>()
                ..add(const ClientsLoadRequested()),
              child: const ClientPickerPage(),
            );
          },
        ),

        // --- Feature: Settings (with client sub-route) ---
        GoRoute(
          path: SettingsRoutes.basePath,
          name: SettingsRoutes.settingsName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<BusinessSettingsBloc>()
                ..add(const BusinessSettingsLoadRequested()),
              child:
                  BlocListener<BusinessSettingsBloc, BusinessSettingsState>(
                listenWhen: (previous, current) =>
                    current is BusinessSettingsSaved,
                listener: (context, state) {
                  GetIt.instance<OnboardingGuard>().markConfigured();
                },
                child: const BusinessSettingsPage(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: 'clients',
              name: 'settings-clients',
              builder: (context, state) {
                return BlocProvider(
                  create: (_) => GetIt.instance<ClientBloc>()
                    ..add(const ClientsLoadRequested()),
                  child: const ClientListPage(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
